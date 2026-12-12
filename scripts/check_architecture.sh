#!/bin/bash
# Checks the architecture rules from CLAUDE.md that a grep can catch.
# Prints each violation as file:line and exits 1 if there are any.
#
# Usage: ./scripts/check_architecture.sh
cd "$(dirname "$0")/.." || exit 2

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

violations=0
GEN_EXCLUDES=(--exclude='*.g.dart' --exclude='*.freezed.dart' --exclude='*.gr.dart' --exclude='*.config.dart')

# fail <rule> <lines>: print lines (file:line:text) under a rule heading.
fail() {
  local rule=$1 lines=$2
  [ -z "$lines" ] && return
  echo -e "${RED}✗ ${rule}${NC}"
  echo "$lines" | sed 's/^/    /'
  violations=$((violations + $(echo "$lines" | wc -l)))
}

# grep_dart <regex> <dirs...>: matching lines in hand-written Dart files.
grep_dart() {
  local regex=$1
  shift
  local dirs=()
  for d in "$@"; do [ -e "$d" ] && dirs+=("$d"); done
  [ ${#dirs[@]} -eq 0 ] && return
  grep -rnE --include='*.dart' "${GEN_EXCLUDES[@]}" "$regex" "${dirs[@]}" 2>/dev/null
}

features=()
for dir in lib/features/*/; do
  [ -d "$dir" ] && features+=("$(basename "$dir")")
done

# --------------------------------------------------------------- 1. entities
entity_dirs=(lib/features/*/domain/entity)
fail "Rule 1: entities have no @Default" \
  "$(grep_dart '@Default' "${entity_dirs[@]}")"
fail "Rule 1: entity fields are non-nullable" \
  "$(grep_dart 'required [A-Za-z0-9_<>, ]+\? ' "${entity_dirs[@]}")"
fail "Rule 1: entity fields are all 'required'" \
  "$(grep_dart '^\s+[A-Za-z][A-Za-z0-9_<>, ?]*\s+[a-z][A-Za-z0-9_]*,\s*$' "${entity_dirs[@]}" | grep -v 'required ')"
fail "Rule 1: entities hold no getters" \
  "$(grep_dart '\bget\s+[a-zA-Z_]+\s*(=>|\{)' "${entity_dirs[@]}")"

# --------------------------------------------------------------- 2. null handling
fail "Rule 2: no null fallbacks in widgets (do it in the remapper)" \
  "$(grep_dart "\?\?\s*(''|\"\"|0|0\.0|false|const \[\]|\[\])" lib/features/*/presentation)"

# --------------------------------------------------------------- 3. DI annotations
for f in lib/features/*/domain/use_cases/*.dart; do
  [ -f "$f" ] && ! grep -q '@singleton' "$f" && fail "Rule 3: use cases are @singleton" "$f"
done
for f in lib/features/*/data/repository_impl/*.dart; do
  [ -f "$f" ] && ! grep -q '@Singleton(as:' "$f" && fail "Rule 3: repository impls are @Singleton(as: XRepository)" "$f"
done
for f in lib/features/*/presentation/cubit/*_cubit.dart; do
  [ -f "$f" ] && ! grep -q '@injectable' "$f" && fail "Rule 3: cubits are @injectable" "$f"
done

# --------------------------------------------------------------- 4. data sources + fixtures
for feature in "${features[@]}"; do
  ds="lib/features/$feature/data/data_source"
  [ -d "$ds" ] || continue
  for kind in data_source mock_data_source remote_data_source; do
    [ -f "$ds/factory/${feature}_${kind}_factory.dart" ] ||
      fail "Rule 4: factory file missing" "$ds/factory/${feature}_${kind}_factory.dart"
  done
  [ -f "$ds/factory/${feature}_data_source_provider.dart" ] ||
    fail "Rule 4: factory provider missing" "$ds/factory/${feature}_data_source_provider.dart"
  [ -d "$ds/mock" ] || fail "Rule 4: mock data source missing" "$ds/mock/"
  [ -d "$ds/remote" ] || fail "Rule 4: remote data source missing" "$ds/remote/"
  if ! ls "assets/mock/$feature/"*.json >/dev/null 2>&1; then
    fail "Rule 4: no fixture in assets/mock/$feature/" "assets/mock/$feature/"
  fi
  if ! grep -A3 -E "path: assets/mock/$feature/\s*$" pubspec.yaml | grep -q -- '- development'; then
    fail "Rule 4: fixture folder not registered in pubspec.yaml with flavors: [development]" "assets/mock/$feature/"
  fi
done
fail "Rule 4: no hardcoded hosts (paths are relative to Env.baseUrl)" \
  "$(grep_dart "https?://" lib/features)"

# --------------------------------------------------------------- 5. dependency direction
fail "Rule 5: domain/ imports no Flutter, data/, presentation/ or network packages" \
  "$(grep_dart "^import '(package:flutter/|package:dio/|package:retrofit/|package:json_annotation/|.*/(data|presentation)/)" lib/features/*/domain)"
fail "Rule 5: shared/ never imports features/" \
  "$(grep_dart "^import 'package:[a-z0-9_]+/features/" lib/shared)"
# Tab shells (AutoTabsRouter) may also import app_router.dart for the tabs'
# EmptyShellRoutes.
fail "Rule 5: features never import app/ (except app_router.gr.dart)" \
  "$(grep_dart "^import 'package:[a-z0-9_]+/app/" lib/features | grep -v 'app_router.gr.dart' |
    while IFS= read -r line; do
      grep -q 'AutoTabsRouter' "${line%%:*}" && echo "$line" | grep -q 'app_router.dart' || echo "$line"
    done)"
for feature in "${features[@]}"; do
  fail "Rule 5: '$feature' reaches into another feature's data/ or presentation/" \
    "$(grep_dart "^import 'package:[a-z0-9_]+/features/[a-z0-9_]+/(data|presentation)/" "lib/features/$feature" |
      grep -vE "package:[a-z0-9_]+/features/$feature/")"
done

# --------------------------------------------------------------- 6. screens
while IFS= read -r f; do
  grep -q 'AutoTabsRouter' "$f" && continue # tab shells are exempt
  if ! grep -A1 '@RoutePage' "$f" | grep -q 'extends Screen'; then
    fail "Rule 6: routed screens extend Screen" "$f"
    continue
  fi
  for method in buildMobilePortraitView buildMobileLandscapeView buildTabletView; do
    grep -q "$method" "$f" || fail "Rule 6: screen implements all three layouts ($method missing)" "$f"
  done
done < <(grep -rlE --include='*.dart' "${GEN_EXCLUDES[@]}" '@RoutePage\(' lib/features 2>/dev/null)

# --------------------------------------------------------------- 8. spinners
fail "Rule 8: spinners are CircularProgressIndicator.adaptive()" \
  "$(grep_dart 'CircularProgressIndicator\(' lib)"

# --------------------------------------------------------------- 9. navigation
fail "Rule 9: navigate with auto_route (context.router), not Navigator" \
  "$(grep_dart '(Navigator\.(of|pop|push|maybePop)|MaterialPageRoute|CupertinoPageRoute)' lib)"

# --------------------------------------------------------------- 10. strings
fail "Rule 10: no hardcoded user-facing strings (use context.l10n)" \
  "$(grep_dart "(\bText\(\s*|\b(title|label|hintText|labelText|helperText|errorText|tooltip|semanticLabel|semanticsLabel|message)\s*:\s*)['\"][^'\"\$]*[A-Za-z]" lib/features/*/presentation lib/shared lib/app)"
fail "Rule 10: scaffold TODO left in place" \
  "$(grep_dart 'TODO: localise' lib)"

# --------------------------------------------------------------- 13. imports
fail "Rule 13: use package: imports, not relative ones" \
  "$(grep_dart "^import '\.\.?/" lib test)"

echo
if [ "$violations" -eq 0 ]; then
  echo -e "${GREEN}✓ Architecture checks passed.${NC}"
  exit 0
fi
echo -e "${YELLOW}$violations violation(s). See CLAUDE.md and .claude/rules/.${NC}"
exit 1
