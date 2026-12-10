---
paths:
  - "lib/features/**/presentation/**"
  - "lib/shared/**"
  - "lib/app/**"
  - "lib/l10n/arb/**"
---

# Presentation layer rules

Reference: `lib/features/post/presentation/`.

## Files
- `<name>_screen.dart`: `@RoutePage()`, `extends Screen`. Provides cubits in `buildViewWrapper` via `BlocProvider(create: (_) => injector<XCubit>()..load())`. Implements `buildMobilePortraitView`, `buildMobileLandscapeView` and `buildTabletView`.
- `<name>_view.dart`: the `Scaffold` and the `BlocBuilder`. The screen passes layout knobs to it (`columns`, `maxContentWidth`); the view never checks the layout itself.
- `components/`: widgets private to this feature. They take entities or primitives and callbacks; they never read a cubit or call a use case.
- `cubit/<name>_cubit.dart` + `cubit/<name>_state.dart`.

## Cubits and state
- `@injectable class XCubit extends Cubit<XState>`. It depends on use cases only, never on repositories, data sources or Dio.
- State: `@freezed abstract class XState` with `@Default(BaseStatus.initial()) BaseStatus status` plus data fields. Unlike entities, **state** may use `@Default` and nullable fields: `PostEntity? post` means "not loaded yet".
- Every async method follows this pattern exactly:
  ```dart
  emit(state.copyWith(status: const BaseStatus.loading()));
  try {
    final result = await _useCase.execute(...);
    emit(state.copyWith(status: const BaseStatus.success(), data: result));
  } catch (e, s) {
    emit(state.copyWith(status: BaseStatus.failure(ResponseError.from(e, s))));
  }
  ```
- A screen with several independent actions (e.g. load the order and confirm a pickup) can keep a separate `BaseStatus` field for each action, such as `status` and `submitStatus`.
- Paginated lists: `extends BasePaginationCubit<XEntity, XInputEntity>`, implement only `fetchPage`, provide with `..refresh()`, render with `PaginationView` (see `PostListCubit` / `PostListView`).
- Forms: use `BaseStatus.valid()`, `invalid()` and `buttonClicked()` for validation state. Read a field error with `error.fieldError('field')`.

## Rendering states
- Failure: `EmptyStateWidget(icon: Icons.error_outline, title: context.l10n.somethingWentWrong, description: context.errorLocalization.responseError(failure), onRetry: ...)`. Read the failure with `state.status.failureOrNull`.
- Empty: `EmptyStateWidget` with feature-specific l10n title and description.
- Loading: `const Center(child: CircularProgressIndicator.adaptive())`.
- One-off effects (snackbar, navigate after a submit) use `BlocListener` / `BlocConsumer` with `listenWhen` on the status, never logic inside `builder`.

## Strings, theme, layout
- Every user-visible string comes from `context.l10n.<key>`, including app bar titles, buttons, hints, labels, tooltips, snackbars and dialog text. Add keys to `lib/l10n/arb/app_en.arb` in camelCase, prefixed with the feature (`orderDetailsTitle`). Use placeholders (`"orderNumber": "Order #{id}"` plus an `@orderNumber` block) instead of concatenation.
- `./create_feature.sh` leaves a hardcoded title and a `TODO: localise` in the view. Replace both.
- Colours and text styles come from `Theme.of(context)` (`colorScheme`, `textTheme`). No hex colours, and no `TextStyle(fontSize: ...)` unless you derive it from the theme.
- Widgets never null-check entity fields (`?? ''`). The entity is already complete.

## Navigation
- Register each new `@RoutePage()` in `lib/app/route/app_router.dart`. A page reached from a tab goes as a child of that tab's `EmptyShellRoute`. Full-screen flows (login, onboarding, camera, delivery proof) go at the root. `create_feature.sh` adds routes at the root, so move them if needed.
- Arguments are typed constructor parameters. Use `@PathParam('id')` for anything that should be deep-linkable.
- Navigate with `context.router.push(XRoute(...))`, `context.router.replace(...)` or `context.router.pop()`.

## shared/
- `shared/` widgets take primitives, core types or generics with a projection callback. They never import `features/`.
- Promote a widget to `shared/` only once a second feature needs it.
