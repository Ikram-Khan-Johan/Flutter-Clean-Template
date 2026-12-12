# CLAUDE.md

Unimart Rider: a feature-first Clean Architecture Flutter app. [README.md](README.md) explains the architecture, the request flow, navigation, state and the commands. `lib/features/post/` is the reference implementation: when unsure how something is done, copy what `post` does.

**Implementing a feature or a new endpoint?** Follow the `implement-feature` skill ([.claude/skills/implement-feature/SKILL.md](.claude/skills/implement-feature/SKILL.md)). Layer-specific rules load from [.claude/rules/](.claude/rules/) when you touch those files.

## Rules every change follows

1. **Entities are data only.** Every field of a freezed entity is `required` and non-nullable, with no `@Default` and no optional parameters. An entity holds no computed getters, formatting or fallbacks.
2. **Remappers do the null handling.** DTOs stay all-nullable. The remapper substitutes `''`, `0`, `0.0`, `false` or `const []`, so a widget never writes `?? ''`.
3. **Use cases are `@singleton`.** Repository impls are `@Singleton(as: XRepository)`. Data sources are `@LazySingleton()`. Cubits are `@injectable`.
4. **Data sources come through the feature's factory.** Each one gets an interface plus `remote/` and `mock/` impls, wired into all four `factory/` files. Every mock reads a fixture from `assets/mock/<feature>/` that mirrors the real payload, and that folder is registered in `pubspec.yaml` with `flavors: [development]`.
5. **Dependency direction is `presentation → domain ← data`.** `domain/` imports no Flutter and nothing from `data/`. Cross-feature access goes through the other feature's `domain/` only. `shared/` never imports `features/`, and features never import `app/` (except `app_router.gr.dart`, plus `app_router.dart` in the tab shell for its `EmptyShellRoute`s). Code two features need moves to `shared/` (UI) or `core/` (infrastructure), never into a "common" feature.
6. **Every routed screen extends `Screen`** and implements all three layouts: portrait, landscape and tablet. Only a tab shell (`AutoTabsRouter`, like `DashboardScreen`) is exempt.
7. **Errors:** catch with `catch (e, s)` and `BaseStatus.failure(ResponseError.from(e, s))`; the stack trace lets unexpected errors (bad payloads, bugs) reach `ErrorReporter` instead of vanishing. Show errors with `context.errorLocalization.responseError(error)`. Never catch-and-ignore; never show `e.toString()`.
8. **Empty and error states use `EmptyStateWidget`.** Spinners are `CircularProgressIndicator.adaptive()`.
9. **Navigate with auto_route only.** Push typed routes, e.g. `PostDetailsRoute(postId: id)`; pop with `context.router.pop()`. Never `Navigator` or `MaterialPageRoute`.
10. **No hardcoded user-facing strings.** Add an ARB key to `lib/l10n/arb/app_en.arb` and read it with `context.l10n`.
11. **Re-run `dart run build_runner build --delete-conflicting-outputs`** after touching freezed, json, retrofit, injectable or route code. Never edit generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `injector.config.dart`, `lib/l10n/gen/`) by hand; a hook blocks it. Generated files are committed.
12. **Run `--flavor` on every run, build and smoke test.** `development` uses the mocks and runs offline.
13. **Imports are absolute `package:` imports.** Relative paths only in `part` / `part of`.
14. **Paginated lists extend `BasePaginationCubit`** and render with `PaginationView`. Don't hand-roll paging.
15. **Stay in scope.** Don't refactor `core/`, `shared/` or other features while building a feature. If one of them needs a change, make the smallest one and say so in your summary.

## Definition of done

A change is finished only when all of these pass, run in this order:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze                    # zero issues, including infos
./scripts/check_architecture.sh    # the rules above that grep can check
flutter test --flavor development  # unit tests + the DI smoke test
```

Report which of them you ran and their result. If one fails and you can't fix it, say so with the output; don't call the work done.

## Commands

- New feature slice: `./create_feature.sh <snake_name> [endpoint]`, then finish it with the `implement-feature` skill.
- Run: `flutter run --flavor development -t lib/main_development.dart` (also `staging`, `production`).
- Git: branches `feat/` `fix/` `refactor/` `chore/`; commits follow Conventional Commits (`feat: …`). Don't commit or push unless asked.
