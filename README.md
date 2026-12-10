# Flutter Clean Template

A feature-first Clean Architecture starter for Flutter apps:

- **Flavors**: `development`, `staging` and `production`, each with its own entry point and config.
- **Network**: Dio + Retrofit, with an unauthenticated client and an authenticated client. The authenticated client attaches the bearer token and refreshes it on a 401.
- **Errors**: every failure is normalised into one `ResponseError` and localised for the UI.
- **Mock / remote data sources**: each feature has an Abstract Factory that serves JSON fixtures in `development` and the real API in `staging` and `production`. The development flavor runs fully offline.
- **Navigation**: auto_route with typed arguments, deep-linkable path params, and a tab shell where each tab keeps its own stack.
- **State**: cubits holding a `BaseStatus`, plus a `BasePaginationCubit` that handles paging.
- **Responsive screens**: a `Screen` base class with portrait, landscape and tablet layouts, chosen by window size.
- **Tooling**: a feature scaffolder, a package renamer, and git hooks for branch and commit naming.

It ships with one example feature, `post`, backed by [JSONPlaceholder](https://jsonplaceholder.typicode.com): a paginated list that opens a details page.

---

## Quick start

```bash
./rename_package.sh my_app        # optional: renames the Dart package everywhere
./setup.sh                        # pub get, codegen, git hooks

flutter run --flavor development -t lib/main_development.dart   # mock data, offline
flutter run --flavor staging     -t lib/main_staging.dart
flutter run --flavor production  -t lib/main_production.dart
```

**`--flavor` is mandatory.** The mock fixtures in `pubspec.yaml` are declared with `flavors: [development]`, so they never ship in staging or production builds. Without `--flavor` they are left out entirely and the development mocks fail.

Then adapt the template to your project:

| What | Where |
|---|---|
| Base URL per flavor | `lib/core/env/<flavor>/<flavor>_config.dart` |
| Refresh-token endpoint | `AppNetwork.refreshTokenPath`. If your backend replies in a different shape, adjust `AuthTokenInterceptor._readTokens`. |
| Shape of an error body | `BackendError.fromJson` (`lib/core/network/backend_error.dart`) |
| Pagination envelope keys | `Meta` / `Links` (`lib/core/network/models/pagination.dart`) |
| Android app id and per-flavor names | `android/app/build.gradle.kts` (`productFlavors`) |
| iOS bundle ids and per-flavor names | Runner target build settings (see [iOS flavors](#ios-flavors)) |
| Theme | `lib/app/app.dart` (a seeded Material 3 theme to start from) |

---

## Folder structure

```
lib/
  main_development.dart / main_staging.dart / main_production.dart
  app/                       # app shell: may depend on features, never the reverse
    app.dart                 # MaterialApp.router
    route/app_router.dart    # every route (+ generated app_router.gr.dart)
  core/                      # cross-cutting, feature-agnostic infrastructure
    constants/               # AppNetwork, AppPagination (+ constants.dart barrel)
    cubit/pagination/        # BasePaginationCubit + state
    enum/dio_client_type.dart
    env/                     # AppEnvironment names, Env base + one config per flavor
    error/                   # ResponseError, ErrorLocalization
    helper/                  # MockDataHelper, SecureStorageService
    injector/                # get_it container, @module providers (Dio, storage, logger)
    network/                 # BackendError, Meta/Links, interceptors, SessionExpiryNotifier
    state_status/            # BaseStatus
    use_case/                # BaseUseCase / BaseUseCaseWithParams
  shared/                    # UI reused across features (never imports features/)
    base_widgets/            # Screen + WindowSize, PaginationView
    widgets/                 # EmptyStateWidget
  features/
    <feature>/
      domain/                # pure Dart: no Flutter, no data imports
        entity/              # freezed entities + ONE aggregator (entities.dart)
        repository/          # abstract interfaces
        use_cases/           # one operation each
      data/
        data_source/
          <feature>_data_source.dart   # interface
          remote/            # Retrofit @RestApi impl
          mock/              # JSON-fixture impl
          factory/           # interface + mock impl + remote impl + @module provider
        models/              # ONE aggregator (models.dart) over response_model/ (request_model/, local_model/)
        remapper/            # DTO → entity extensions (all null handling)
        repository_impl/
      presentation/
        cubit/
        components/          # widgets private to the feature
        <feature>_screen.dart  # extends Screen, provides the cubit
        <feature>_view.dart    # the layout(s)
  l10n/                      # ARB files + context.l10n
assets/mock/<feature>/       # fixtures for the development flavor
```

### Dependency rules

- `presentation → domain ← data`. The domain layer never imports Flutter or anything from `data/`.
- **A feature owns its full vertical slice.** Nothing outside a feature reaches into its `data/` or `presentation/`. If feature A needs feature B, A depends only on B's `domain/`.
- **Anything two features need moves out**: UI goes to `shared/`, infrastructure to `core/`. Never create a "common" feature.
- `app/` may import features. Features never import `app/`, except for the generated `app_router.gr.dart` route classes.
- `shared/` never imports `features/`. Shared widgets take primitives, generics with a projection callback, or core types.

---

## How a request flows

```
Widget ─► Cubit ─► UseCase ─► Repository (interface, domain/)
                                  │
                       RepositoryImpl (data/) ── factory.createXDataSource()
                                  │
             ┌────────────────────┴─────────────────────┐
     development flavor                         staging / production
   XMockDataSource                            XRemoteDataSource (Retrofit)
   assets/mock/<feature>/*.json               Dio ─► interceptors ─► API
             └────────────────────┬─────────────────────┘
                     DTO (all-nullable, fromJson)
                                  │ remapper: null → '' / 0 / false / []
                     Entity (all required, no logic)
```

### Network layer

`NetworkModule` (`core/injector/module.dart`) registers two named `Dio` singletons:

| Client | Interceptors, in order | Use for |
|---|---|---|
| `DioClientType.unauthenticated` | `NetworkLogInterceptor` (dev/stg only), `BackendErrorInterceptor` | public endpoints, login |
| `DioClientType.authenticated` | `AuthTokenInterceptor`, then the same two | everything behind a login |

- **Order matters.** `BackendErrorInterceptor` rejects on failure, which ends the chain, so any logging must be registered before it.
- `NetworkLogInterceptor` is turned on by flavor, not by `kDebugMode`, so a production flavor never prints response bodies. It redacts the `Authorization` and cookie headers.
- `AuthTokenInterceptor` reads the token from `SecureStorageService` on every request, so login and logout take effect immediately.
  - On a 401 it refreshes once. Concurrent 401s share that single refresh, so a rotating refresh token is never spent twice.
  - It then retries the request.
  - If the refresh token is missing or rejected, it clears the tokens and fires `SessionExpiryNotifier.onExpired`. Listen to that in the app shell to route the user to login.
- A Retrofit data source picks its client with `@Named(DioClientType.authenticated)` or `@Named(DioClientType.unauthenticated)` on its `@factoryMethod`.

### Errors

Every cubit catches with the same pattern:

```dart
} catch (e, s) {
  emit(state.copyWith(status: BaseStatus.failure(ResponseError.from(e, s))));
}
```

`ResponseError.from` normalises anything that can be thrown:
- a `ResponseError` that `BackendErrorInterceptor` already attached to the `DioException`
- a `BackendError` body
- a socket error or timeout
- an HTTP status code
- a `String`

A backend body with field errors becomes `errorWithMessage(message, fieldErrors)`; read one field's message with `error.fieldError('email')`.

The UI shows an error with `context.errorLocalization.responseError(error)`. That switch is exhaustive, so adding a `ResponseError` case won't compile until it has an l10n key and an arm in the switch.

### Mock vs remote: the per-feature Abstract Factory

There is no global data-source factory. Each feature has four files in `data/data_source/factory/`:

1. `<feature>_data_source_factory.dart`: the interface, with one `createXDataSource()` for each data source the feature owns.
2. `<feature>_mock_data_source_factory.dart`: returns the `mock/` implementations.
3. `<feature>_remote_data_source_factory.dart`: returns the `remote/` implementations.
4. `<feature>_data_source_provider.dart`: a `@module` that binds `@Singleton(as: XDataSourceFactory)` to the mock factory for `@Environment(development)` and to the remote factory for staging and production.

The repository takes the factory in its constructor and never knows which implementation it got. Mock data sources load fixtures with `MockDataHelper`:
- `loadJsonObject` / `loadJsonList` read a fixture.
- `paginate` and `meta` fake paging.
- `simulateLatency` adds a short delay.

The fixtures decode with the same `fromJson` DTOs as the remote source, so they must mirror the real payload.

**To add a data source to an existing feature:**
1. Write the interface and its `remote/` and `mock/` implementations.
2. Add a fixture under `assets/mock/<feature>/`.
3. Add `createXDataSource()` to all four factory files.
4. Run `dart run build_runner build`.

### DI conventions (injectable + get_it)

| Kind | Annotation |
|---|---|
| Use case | `@singleton` (stateless, so one instance serves every cubit) |
| Repository impl | `@Singleton(as: XRepository)` |
| Remote / mock data source | `@LazySingleton()` |
| Cubit | `@injectable` (a new one per screen) |
| Third-party objects | a getter or method in a `@module` |

Re-run `dart run build_runner build` after any DI annotation changes. Keep helper methods inside a `@module` private: injectable registers every public member as a provider.

---

## Navigation (auto_route)

Every screen is `@RoutePage()` and registered in `lib/app/route/app_router.dart`. `replaceInRouteName: 'Screen|Page,Route'` turns `PostDetailsScreen` into `PostDetailsRoute`.

```dart
// typed arguments
context.router.push(PostDetailsRoute(postId: post.id));
context.router.pop();
```

- **Path params:** `PostDetailsScreen({@PathParam('id') required this.postId})`, routed at `posts/:id`. The same screen opens from code and from a deep link (`/posts/7`).
- **Tabs with their own stacks:** `DashboardScreen` is an `AutoTabsRouter`. A tab that pushes pages gets an `EmptyShellRoute` (`postsTabRoute`), with its pages registered as children. A pushed page then opens inside the tab, and the tab bar stays.
  - `DashboardLayout` (a `Screen`) shows a bottom `NavigationBar` on phones in portrait and a `NavigationRail` everywhere else.
- **Full-screen routes** that sit above the tabs, such as login or onboarding, go at the root of the routes list.
- Run `dart run build_runner build` after adding a `@RoutePage()`.

---

## State

- `BaseStatus`: `initial`, `loading`, `success`, `failure(ResponseError)`, plus the form states `valid`, `invalid` and `buttonClicked`. Read a failure with `status.failureOrNull`.
- Cubit states are freezed classes that hold a `BaseStatus`.
- **Paginated lists** extend `BasePaginationCubit<T, P>` and implement only `fetchPage`:

```dart
@override
Future<List<PostEntity>> fetchPage({required int page, required int perPage}) =>
    _getPosts.execute(params.copyWith(page: page, perPage: perPage));
```

The base cubit handles:
- appending pages, and stopping at a short page
- pull-to-refresh
- `setParams` / `patchParams` for filters
- dropping stale responses
- keeping already-loaded pages when a later page fails

`PaginationView` renders the cubit's state: the first-load spinner, empty and error states, refresh, a load-more trigger, and a 1-column list or N-column rows.

---

## Presentation

- Routed screens extend `Screen` instead of `StatelessWidget`:
  - Provide the cubit in `buildViewWrapper`.
  - Implement `buildMobilePortraitView`, `buildMobileLandscapeView` and `buildTabletView`.
- The layout is chosen from the window's width and height (Material window size classes), never from the device type or the aspect ratio. This means split screen and resizable windows work without special handling.
- Use `EmptyStateWidget` for every empty and error state. Pass `onRetry` when the state is recoverable.
- Spinners are `CircularProgressIndicator.adaptive()`.
- Strings come from `context.l10n`. Add keys to `lib/l10n/arb/app_en.arb` (plus any other locales); they are generated on `flutter pub get`.

---

## Adding a feature

```bash
./create_feature.sh order_history /orders
```

This generates a complete slice that compiles:
- domain: entity, repository, use case
- data: DTO, remapper, data source interface, remote and mock implementations, all four factory files, repository impl
- presentation: cubit and state, a `Screen` with three layouts
- a fixture at `assets/mock/order_history/order_history_list.json`

It also registers the fixture folder in `pubspec.yaml` (development only), adds `OrderHistoryRoute` to the router and runs build_runner. Replace the placeholder `id` / `title` fields with your real ones. The generated remote data source uses the authenticated client; switch it to the unauthenticated one for public endpoints.

A presentation-only feature (like `settings` or `dashboard`) needs only `presentation/`.

---

## Testing

`test/` mirrors `lib/`. Each layer is tested in isolation by mocking the layer directly beneath it with `mocktail`:

| Test | What it shows |
|---|---|
| `test/features/post/data/post_repository_impl_test.dart` | repository: mocks the factory + data source, checks mapping and null fallbacks |
| `test/features/post/presentation/post_details_cubit_test.dart` | cubit: mocks the use case, checks the emitted states |
| `test/core/error/response_error_test.dart` | status codes and validation bodies |
| `test/shared/base_widgets/screen_test.dart` | layout resolution |
| `test/app/app_smoke_test.dart` | the real DI graph on mock data: list → details on a phone, rail on a tablet |

```bash
flutter test                           # unit tests; the smoke test is skipped
flutter test --flavor development      # also runs the smoke test (needs the fixtures)
```

---

## Commands

```bash
dart run build_runner build --delete-conflicting-outputs   # after freezed/json/retrofit/injectable/route changes
dart run build_runner watch --delete-conflicting-outputs
flutter analyze
flutter build apk --flavor production -t lib/main_production.dart
```

Generated files (`*.g.dart`, `*.freezed.dart`, `injector.config.dart`, `app_router.gr.dart`, `lib/l10n/gen/`) are meant to be committed; never edit them by hand.

## Working with Claude Code

The repo carries the rules Claude follows, so any teammate's Claude builds features the same way:

| File | Role |
|---|---|
| `CLAUDE.md` | the core rules and the definition of done, loaded in every session |
| `.claude/rules/{domain,data,presentation,testing}.md` | layer-specific rules, loaded when Claude touches those paths |
| `.claude/skills/implement-feature/` | the step-by-step workflow for a feature or endpoint ("implement the order history feature from this API doc") |
| `.claude/settings.json` | allows the routine commands; hooks block edits to generated files and `dart format` every edited file |
| `scripts/check_architecture.sh` | checks the rules a grep can catch; part of the definition of done, and runnable by hand or in CI |

For best results, give Claude a real sample response for each endpoint and say whether it needs a login.

## Git conventions (after `./setup.sh`)

- Branch names start with `feat/`, `fix/`, `refactor/` or `chore/`. `main`, `master`, `dev` and `develop` are exempt.
- Commit messages follow Conventional Commits: `type: description`, where `type` is one of `feat fix refactor chore docs style test perf ci build revert wip`.

## iOS flavors

iOS mirrors the Android flavors. `Runner.xcodeproj` has `Debug-`, `Release-` and `Profile-<flavor>` build configurations and one shared scheme per flavor (`development`, `staging`, `production`), so `flutter run --flavor <name>` works on both platforms.

| Flavor | Bundle id | App name |
|---|---|---|
| development | `<base>.dev` | Template Dev |
| staging | `<base>.stg` | Template Stg |
| production | `<base>` | Template |

- Bundle ids are `PRODUCT_BUNDLE_IDENTIFIER` on each Runner configuration; the app name is the `APP_DISPLAY_NAME` build setting, which `Info.plist` reads as `$(APP_DISPLAY_NAME)`. Change them in Xcode (Runner target → Build Settings, filtered to a configuration) and keep them in step with `productFlavors` in `android/app/build.gradle.kts`.
- The plain `Runner` scheme still builds with production identity, but always pass `--flavor`.
- A new flavor needs its three configurations (duplicate the existing ones in Xcode → Project → Info) and a scheme copied from an existing one with its build configurations swapped.
