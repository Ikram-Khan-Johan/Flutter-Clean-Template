---
paths:
  - "lib/features/**/domain/**"
---

# Domain layer rules

Pure Dart. Reference: `lib/features/post/domain/`.

## Imports
- Allowed: `freezed_annotation`, `injectable`, `core/use_case/`, this feature's `domain/`, another feature's `domain/`.
- Forbidden: `package:flutter/...`, anything under `data/` or `presentation/`, `dio`, `retrofit`, `json_annotation`.

## Entities (`domain/entity/`)
- One aggregator, `entities.dart`, holds `part '<name>_entity.dart';` for each entity plus `part 'entities.freezed.dart';`. Callers import `entities.dart`, never a part.
- Each entity file starts with `part of 'entities.dart';`.
- `@freezed abstract class XEntity with _$XEntity { const factory XEntity({required ...}) = _XEntity; }`
- Every field is `required` and non-nullable. No `@Default`, no optional parameters, no `fromJson`, no getters, no methods, no `const XEntity._()`.
- If the backend can omit a value, the entity still holds a non-null value; the remapper chooses it (`''`, `0`, `false`, `const []`). If "missing" really means something different from "empty" (e.g. no assigned rider yet), model it explicitly: a nested entity holding an `isAssigned` bool, or a separate enum. Never use nullable entity fields.
- Enums from the backend (order status, payment type) become a Dart `enum` in `domain/entity/`, with an `unknown` value the remapper falls back to.

## Input entities
- A use case that needs more than one parameter takes an input entity: `XInputEntity` (see `PostsInputEntity`), same rules as an entity.
- Paginated queries put `page` and `perPage` in the input entity, alongside their filters.

## Repository interface (`domain/repository/`)
- `abstract class XRepository` with methods that return entities, `Future<XEntity>` / `Future<List<XEntity>>` / `Future<void>`.
- Never return DTOs, `Response`, `Map` or `dynamic`.

## Use cases (`domain/use_cases/`)
- One operation each. File `<verb>_<noun>_use_case.dart`, class `<Verb><Noun>UseCase`.
- `@singleton`.
- No params: `with BaseUseCase<Future<T>>`. With params: `with BaseUseCaseWithParams<Future<T>, P>`. The type argument is the full return type, `Future` included.
- The body delegates to the repository. Business rules that combine repositories or validate input go here, not in the cubit.
