# CLAUDE.md

Feature-first Clean Architecture Flutter app. Read [README.md](README.md) for the architecture, the request flow, navigation and the commands.

## Rules every change follows

1. **Entities are data only.** Every field of a freezed entity is `required`, with no `@Default` and no optional parameters. An entity holds no computed getters, formatting or fallbacks.
2. **Remappers do the null handling.** DTOs stay all-nullable. The remapper substitutes `''`, `0`, `false` or `const []`, so a widget never writes `?? ''`.
3. **Use cases are `@singleton`.** Repository impls are `@Singleton(as: XRepository)`. Cubits are `@injectable`.
4. **Data sources come through the feature's factory.** Each one gets an interface plus `remote/` and `mock/` impls, wired into all four `factory/` files. Every mock reads a fixture from `assets/mock/<feature>/`, and that folder is registered in `pubspec.yaml` with `flavors: [development]`.
5. **Cross-feature access goes through `domain/` only.** `shared/` never imports `features/`, and features never import `app/` (except for the generated route classes).
6. **Every routed screen extends `Screen`** and implements all three layouts: portrait, landscape and tablet.
7. **Errors:** catch with `BaseStatus.failure(ResponseError.from(e))` and show them with `context.errorLocalization.responseError(error)`.
8. **Empty and error states use `EmptyStateWidget`.** Spinners are `CircularProgressIndicator.adaptive()`.
9. **Pop with `context.router.pop()`.** Push typed routes, e.g. `PostDetailsRoute(postId: id)`.
10. **No hardcoded user-facing strings.** Add an ARB key and read it with `context.l10n`.
11. **Re-run `dart run build_runner build --delete-conflicting-outputs`** after touching freezed, json, retrofit, injectable or route code. Never edit generated files by hand.
12. **Run `--flavor` on every run, build and smoke test.**

New feature: `./create_feature.sh <name> [endpoint]`.
