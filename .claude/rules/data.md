---
paths:
  - "lib/features/**/data/**"
  - "assets/mock/**"
---

# Data layer rules

Reference: `lib/features/post/data/`.

## DTOs (`data/models/`)
- One aggregator, `models.dart`: `part 'response_model/<name>_response_model.dart';` (and `request_model/...`) plus `part 'models.freezed.dart';` and `part 'models.g.dart';`.
- Response models: `@freezed`, **every field nullable**, every field has `@JsonKey(name: '<exact backend key>')`, plus `factory X.fromJson(...)`. Nested objects are their own response models; lists are `List<XResponseModel>?`.
- Request models (bodies you send) live in `request_model/`, named `XRequestModel`, with `fromJson` and `toJson`. Fields there may be non-nullable. Mark optional ones with `@JsonKey(includeIfNull: false)`.
- Model the payload exactly as the API sends it: wrapper objects (`{ "data": ..., "meta": ... }`) get their own response model. Reuse `Meta` / `Links` from `core/network/models/pagination.dart` for paginated envelopes.

## Remappers (`data/remapper/`)
- `<name>_model_to_entity_remapper.dart`: `extension XModelToEntity on XResponseModel { XEntity toEntity() => ... }`, plus `extension XModelListToEntity on List<XResponseModel> { List<XEntity> toEntities() ... }`.
- **All** null handling happens here: `?? ''`, `?? 0`, `?? 0.0`, `?? false`, `?.toEntities() ?? const []`, enum parsing with an `unknown` fallback.
- Going the other way (input entity → request model) uses `<name>_entity_to_model_remapper.dart` with `toRequestModel()`.
- Parse dates once here (`DateTime.tryParse(x ?? '')`), not in widgets. If the entity needs a `DateTime`, decide the fallback explicitly and document it.

## Data sources (`data/data_source/`)
- Interface `<feature>_data_source.dart`: `abstract class XDataSource`, returns DTOs.
- `remote/`: `@RestApi() @LazySingleton() abstract class XRemoteDataSource implements XDataSource`, with a `@factoryMethod factory XRemoteDataSource(@Named(DioClientType.authenticated) Dio dio) = _XRemoteDataSource;`. Use `DioClientType.unauthenticated` only for public endpoints (login, OTP, app config). Add `part '<file>.g.dart';`.
- Paths are relative to `Env.baseUrl`; never hardcode a host. Use `@Path`, `@Query`, `@Body`, as in the post feature.
- `mock/`: `@LazySingleton() class XMockDataSource implements XDataSource`. Load fixtures with `MockDataHelper.loadJsonObject` / `loadJsonList`, call `MockDataHelper.simulateLatency()`, decode with the same `fromJson`. Fake paging with `MockDataHelper.paginate`; throw `ResponseError.notFound()` for a missing id. For writes (POST/PUT), return a fixture response; don't keep state unless the flow needs it.
- Fixtures live in `assets/mock/<feature>/<name>.json`. They mirror the **real** payload, including the envelope and realistic values, so the remote and mock paths decode the same way.
- Register a new fixture folder once in `pubspec.yaml` under `flutter: assets:` as `- path: assets/mock/<feature>/` with `flavors: [development]`.

## Factory (`data/data_source/factory/`): all four files change together
1. `<f>_data_source_factory.dart`: `XDataSource createXDataSource();` for each data source.
2. `<f>_mock_data_source_factory.dart`: returns the mock impl.
3. `<f>_remote_data_source_factory.dart`: returns the remote impl.
4. `<f>_data_source_provider.dart`: the `@module` binding the mock factory for `AppEnvironment.development` and the remote factory for `staging` and `production`.

Adding a second data source to a feature means adding a constructor parameter and a `create…` method to each of the four.

## Repository impl (`data/repository_impl/`)
- `@Singleton(as: XRepository) class XRepositoryImpl implements XRepository`.
- The constructor takes `XDataSourceFactory` and calls `create…()` in its initializer list. Never inject a concrete data source.
- Each method calls the data source and returns `.toEntity()` / `.toEntities()`. It doesn't catch errors; they propagate to the cubit, where `ResponseError.from` normalises them.
