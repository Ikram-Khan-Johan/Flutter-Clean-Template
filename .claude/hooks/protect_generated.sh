#!/bin/bash
# PreToolUse hook (Edit|Write|MultiEdit): blocks hand edits to generated code.
# Exit 2 blocks the tool call and shows stderr to Claude.
input=$(cat)
if command -v jq >/dev/null 2>&1; then
  path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
else
  path=$(echo "$input" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
fi

case "$path" in
  *.g.dart | *.freezed.dart | *.gr.dart | *.config.dart | */lib/l10n/gen/*)
    echo "Blocked: $path is generated. Change the source file instead, then run: dart run build_runner build --delete-conflicting-outputs (or flutter gen-l10n for lib/l10n/gen)." >&2
    exit 2
    ;;
esac
exit 0
