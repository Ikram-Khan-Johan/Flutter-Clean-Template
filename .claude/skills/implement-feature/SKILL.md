---
name: implement-feature
description: Build a new feature slice, or add an endpoint, screen or data source to an existing feature, in this Flutter Clean Architecture app. Use whenever asked to implement, add, build or wire up a feature, screen, API call or endpoint, e.g. "add the order history screen", "integrate GET /deliveries", "add a pickup confirmation call to orders".
---

# Implement a feature

Work through these steps in order. `CLAUDE.md` and `.claude/rules/*.md` hold the rules; this file is the order of work. `lib/features/post/` is the worked example of every step.

## 1. Pin down the inputs

Before writing code, make sure you have each of these. Read them from the request, a linked API doc, a Figma link or the existing code.

| Input | Why |
|---|---|
| Feature name (snake_case) | folder, class prefix, fixture folder |
| Each endpoint: method, path, auth or public, query/path params, request body | remote data source and use cases |
| A **real sample response** for each endpoint, including the envelope | DTOs and the mock fixture |
| Which fields the UI shows, and which may be missing | entity fields and remapper fallbacks |
| Is the list paginated? Which keys? | `BasePaginationCubit` + input entity |
| Screens: where they're reached from (tab or full-screen), what they navigate to | routes |
| Design (Figma or a description) | view and components |

If a **sample response** or the **auth requirement** is missing, ask before writing code. Guessing the payload shape produces DTOs that decode the mock but break against the real API. For anything else that's missing, pick the convention the post feature uses and list the assumption in your final summary.

## 2. Scaffold (new feature only)

```bash
./create_feature.sh <snake_name> <first_endpoint_path>
```

This generates the whole slice with a placeholder `id`/`title` entity, a fixture, a pubspec entry and a root route, then runs build_runner. If you're extending an existing feature, skip to step 3 and add files next to the existing ones.

## 3. Domain (`.claude/rules/domain.md`)

1. Entities: replace the placeholder fields with the real ones. All `required`, non-nullable. Add backend enums as Dart enums with an `unknown` value.
2. Input entities for any use case with more than one parameter, or with paging.
3. Repository interface: one method per operation, entities in and out.
4. One use case per operation, `@singleton`.

## 4. Data (`.claude/rules/data.md`)

1. Fixture first: paste the real sample response into `assets/mock/<f>/<name>.json`. Rename the scaffolded `<f>_list.json` if it's the wrong name.
2. Response models matching the fixture exactly: nullable fields, `@JsonKey(name:)` on every field, nested models for nested objects. Request models for bodies.
3. Remappers: DTO → entity, with every fallback chosen deliberately.
4. Data source interface → `remote/` (pick the authenticated or unauthenticated client) → `mock/` reading the fixture.
5. Update all four factory files if you added a data source.
6. Repository impl.
7. Run `dart run build_runner build --delete-conflicting-outputs` and fix any errors before moving on.

## 5. Presentation (`.claude/rules/presentation.md`)

1. State + cubit. Use `BasePaginationCubit` for paginated lists.
2. ARB keys for every string. Remove the scaffold's hardcoded title and its `TODO: localise`.
3. `components/` for list tiles, cards and sections. The view composes them; the screen picks the layout.
4. Three layouts: portrait, landscape and tablet. Landscape and tablet usually reuse the view with more columns or a `maxContentWidth`. A master-detail split on tablet is a good choice for list → details.
5. Route: register it in `app_router.dart` in the right place (tab child or root) with typed or `@PathParam` arguments. Wire navigation from the screen that opens it.

## 6. Tests (`.claude/rules/testing.md`)

At minimum: a repository impl test (full DTO, all-null DTO, error propagation) and a test for each cubit (success and failure).

## 7. Verify. Don't skip this.

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
./scripts/check_architecture.sh
flutter test --flavor development
```

Fix everything they report, then run them again. If something still fails, say so in your report with the output.

## 8. Report

End with a short summary:
- **What was built:** endpoints → use cases → screens, and the route path.
- **Files:** grouped by layer. Leave out generated files.
- **Assumptions:** anything you chose without being told (fallback values, auth client, route placement, fields left out).
- **Verification:** each command from step 7 and its result.
- **Follow-ups:** e.g. "no real sample response for `POST /pickup`; the fixture is a guess, so confirm against the API".

Don't commit unless asked. If asked, use a `feat/<feature>` branch and a `feat: …` message.
