#!/bin/bash
# One-time setup after cloning: git hooks + executable scripts + codegen.
set -e
if git rev-parse --git-dir >/dev/null 2>&1; then
  git config core.hooksPath scripts/git-hooks
else
  echo "ℹ️  Not a git repository yet: run 'git init' and ./setup.sh again to install the hooks."
fi
chmod +x scripts/git-hooks/* scripts/check_architecture.sh .claude/hooks/*.sh create_feature.sh rename_package.sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
echo "✅ Hooks installed, dependencies fetched, code generated."
