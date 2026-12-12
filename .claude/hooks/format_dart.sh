#!/bin/bash
# PostToolUse hook (Edit|Write|MultiEdit): formats the Dart file Claude just
# changed, so formatting never shows up as a separate diff. Never blocks.
input=$(cat)
if command -v jq >/dev/null 2>&1; then
  path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
else
  path=$(echo "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
fi

case "$path" in
  *.g.dart | *.freezed.dart | *.gr.dart | *.config.dart | */lib/l10n/gen/*) exit 0 ;;
  *.dart) [ -f "$path" ] && command -v dart >/dev/null 2>&1 && dart format "$path" >/dev/null 2>&1 ;;
esac
exit 0
