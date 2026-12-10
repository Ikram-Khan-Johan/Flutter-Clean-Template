---
paths:
  - "test/**"
---

# Testing rules

`test/` mirrors `lib/`. Each test mocks only the layer directly beneath the code under test, using `mocktail`. References: `test/features/post/`.

## Required for every feature with a data layer
- `test/features/<f>/data/<f>_repository_impl_test.dart`
  - Mock `XDataSourceFactory` and `XDataSource`; stub `factory.createXDataSource`.
  - One test maps a fully-populated DTO to the expected entity.
  - One test maps an **all-null** DTO (`XResponseModel()`) and asserts every fallback (`''`, `0`, `false`, `[]`, `unknown`).
  - One test checks that data source errors propagate.
- `test/features/<f>/presentation/<name>_cubit_test.dart` for each cubit
  - Mock the use case.
  - Success emits `[loading, success(data)]`; use `expectLater(cubit.stream, emitsInOrder([...]))` started before the call.
  - Failure: when the use case throws, `state.status.failureOrNull` holds the normalised `ResponseError`.
  - A pagination cubit: test that `fetchPage` forwards `page`, `perPage` and the current params to the use case.

## Conventions
- Mock classes are private: `class _MockX extends Mock implements X {}`.
- Use `const` entities and DTOs in expectations. Freezed equality does the comparison.
- Don't hit the network, `rootBundle` or `injector` in unit tests. Only `test/app/app_smoke_test.dart` builds the real DI graph, and it needs `--flavor development`.
- If you add a screen to the tab shell, extend the smoke test to open it.
- Run `flutter test --flavor development` before reporting done.
