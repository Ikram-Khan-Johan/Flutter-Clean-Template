#!/bin/bash
# Scaffolds a complete feature slice following the template's architecture:
#   domain  — entity + aggregator, repository interface, use case
#   data    — DTO + aggregator, remapper, data source interface,
#             remote (Retrofit) + mock (JSON fixture) impls,
#             per-feature factory (interface, mock, remote, @module provider),
#             repository impl
#   presentation — cubit + freezed state, Screen with three layouts, view
# then registers the fixture folder in pubspec.yaml, adds the route, and runs
# build_runner.
#
# Usage: ./create_feature.sh <feature_name> [endpoint]
#   ./create_feature.sh order_history /orders
set -e

FEATURE_NAME=$1
ENDPOINT=${2:-/$1}

if [ -z "$FEATURE_NAME" ]; then
  echo "❌ Usage: ./create_feature.sh <feature_name> [endpoint]"
  echo "   Example: ./create_feature.sh order_history /orders"
  exit 1
fi

F=$(echo "$FEATURE_NAME" | tr '[:upper:]' '[:lower:]')
if ! [[ $F =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "❌ Feature name must be snake_case (letters, digits, underscores)."
  exit 1
fi
C=$(echo "$F" | awk -F_ '{ for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2); print "" }')
L="$(echo "${C:0:1}" | tr '[:upper:]' '[:lower:]')${C:1}"

APP_PKG=$(grep -m1 '^name:' pubspec.yaml | awk '{print $2}')
P="package:$APP_PKG"
DIR="lib/features/$F"

if [ -d "$DIR" ]; then
  echo "❌ $DIR already exists."
  exit 1
fi

mkdir -p "$DIR/domain/entity" "$DIR/domain/repository" "$DIR/domain/use_cases"
mkdir -p "$DIR/data/models/response_model" "$DIR/data/remapper" "$DIR/data/repository_impl"
mkdir -p "$DIR/data/data_source/remote" "$DIR/data/data_source/mock" "$DIR/data/data_source/factory"
mkdir -p "$DIR/presentation/cubit" "$DIR/presentation/components"
mkdir -p "assets/mock/$F"

# ---------------------------------------------------------------- domain
cat <<EOF > "$DIR/domain/entity/entities.dart"
import 'package:freezed_annotation/freezed_annotation.dart';

part '${F}_entity.dart';

part 'entities.freezed.dart';
EOF

cat <<EOF > "$DIR/domain/entity/${F}_entity.dart"
part of 'entities.dart';

@freezed
abstract class ${C}Entity with _\$${C}Entity {
  const factory ${C}Entity({
    required int id,
    required String title,
  }) = _${C}Entity;
}
EOF

cat <<EOF > "$DIR/domain/repository/${F}_repository.dart"
import '$P/features/$F/domain/entity/entities.dart';

abstract class ${C}Repository {
  Future<List<${C}Entity>> get${C}List();
}
EOF

cat <<EOF > "$DIR/domain/use_cases/get_${F}_list_use_case.dart"
import 'package:injectable/injectable.dart';
import '$P/core/use_case/base_use_case.dart';
import '$P/features/$F/domain/entity/entities.dart';
import '$P/features/$F/domain/repository/${F}_repository.dart';

@singleton
class Get${C}ListUseCase with BaseUseCase<Future<List<${C}Entity>>> {
  Get${C}ListUseCase(this._repository);

  final ${C}Repository _repository;

  @override
  Future<List<${C}Entity>> execute() => _repository.get${C}List();
}
EOF

# ---------------------------------------------------------------- data
cat <<EOF > "$DIR/data/models/models.dart"
import 'package:freezed_annotation/freezed_annotation.dart';

part 'response_model/${F}_response_model.dart';

part 'models.freezed.dart';
part 'models.g.dart';
EOF

cat <<EOF > "$DIR/data/models/response_model/${F}_response_model.dart"
part of '../models.dart';

@freezed
abstract class ${C}ResponseModel with _\$${C}ResponseModel {
  const factory ${C}ResponseModel({
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'title') String? title,
  }) = _${C}ResponseModel;

  factory ${C}ResponseModel.fromJson(Map<String, dynamic> json) =>
      _\$${C}ResponseModelFromJson(json);
}
EOF

cat <<EOF > "$DIR/data/remapper/${F}_model_to_entity_remapper.dart"
import '$P/features/$F/data/models/models.dart';
import '$P/features/$F/domain/entity/entities.dart';

extension ${C}ModelToEntity on ${C}ResponseModel {
  ${C}Entity toEntity() => ${C}Entity(id: id ?? 0, title: title ?? '');
}

extension ${C}ModelListToEntity on List<${C}ResponseModel> {
  List<${C}Entity> toEntities() => map((model) => model.toEntity()).toList();
}
EOF

cat <<EOF > "$DIR/data/data_source/${F}_data_source.dart"
import '$P/features/$F/data/models/models.dart';

abstract class ${C}DataSource {
  Future<List<${C}ResponseModel>> get${C}List();
}
EOF

cat <<EOF > "$DIR/data/data_source/remote/${F}_remote_data_source.dart"
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '$P/core/enum/dio_client_type.dart';
import '$P/features/$F/data/data_source/${F}_data_source.dart';
import '$P/features/$F/data/models/models.dart';

part '${F}_remote_data_source.g.dart';

@RestApi()
@LazySingleton()
abstract class ${C}RemoteDataSource implements ${C}DataSource {
  @factoryMethod
  factory ${C}RemoteDataSource(@Named(DioClientType.authenticated) Dio dio) =
      _${C}RemoteDataSource;

  @override
  @GET('$ENDPOINT')
  Future<List<${C}ResponseModel>> get${C}List();
}
EOF

cat <<EOF > "$DIR/data/data_source/mock/${F}_mock_data_source.dart"
import 'package:injectable/injectable.dart';
import '$P/core/helper/mock_data_helper.dart';
import '$P/features/$F/data/data_source/${F}_data_source.dart';
import '$P/features/$F/data/models/models.dart';

@LazySingleton()
class ${C}MockDataSource implements ${C}DataSource {
  static const _listFixture = 'assets/mock/$F/${F}_list.json';

  @override
  Future<List<${C}ResponseModel>> get${C}List() async {
    await MockDataHelper.simulateLatency();
    final json = await MockDataHelper.loadJsonList(_listFixture);
    return json.map(${C}ResponseModel.fromJson).toList();
  }
}
EOF

cat <<EOF > "$DIR/data/data_source/factory/${F}_data_source_factory.dart"
import '$P/features/$F/data/data_source/${F}_data_source.dart';

abstract class ${C}DataSourceFactory {
  ${C}DataSource create${C}DataSource();
}
EOF

cat <<EOF > "$DIR/data/data_source/factory/${F}_mock_data_source_factory.dart"
import '$P/features/$F/data/data_source/${F}_data_source.dart';
import '$P/features/$F/data/data_source/factory/${F}_data_source_factory.dart';
import '$P/features/$F/data/data_source/mock/${F}_mock_data_source.dart';

class ${C}MockDataSourceFactory implements ${C}DataSourceFactory {
  ${C}MockDataSourceFactory(this._${L});

  final ${C}MockDataSource _${L};

  @override
  ${C}DataSource create${C}DataSource() => _${L};
}
EOF

cat <<EOF > "$DIR/data/data_source/factory/${F}_remote_data_source_factory.dart"
import '$P/features/$F/data/data_source/${F}_data_source.dart';
import '$P/features/$F/data/data_source/factory/${F}_data_source_factory.dart';
import '$P/features/$F/data/data_source/remote/${F}_remote_data_source.dart';

class ${C}RemoteDataSourceFactory implements ${C}DataSourceFactory {
  ${C}RemoteDataSourceFactory(this._${L});

  final ${C}RemoteDataSource _${L};

  @override
  ${C}DataSource create${C}DataSource() => _${L};
}
EOF

cat <<EOF > "$DIR/data/data_source/factory/${F}_data_source_provider.dart"
import 'package:injectable/injectable.dart';
import '$P/core/env/app_environment.dart';
import '$P/features/$F/data/data_source/factory/${F}_data_source_factory.dart';
import '$P/features/$F/data/data_source/factory/${F}_mock_data_source_factory.dart';
import '$P/features/$F/data/data_source/factory/${F}_remote_data_source_factory.dart';
import '$P/features/$F/data/data_source/mock/${F}_mock_data_source.dart';
import '$P/features/$F/data/data_source/remote/${F}_remote_data_source.dart';

@module
abstract class ${C}DataSourceProvider {
  @Environment(AppEnvironment.development)
  @Singleton(as: ${C}DataSourceFactory)
  ${C}MockDataSourceFactory mockFactory(${C}MockDataSource ${L}) =>
      ${C}MockDataSourceFactory(${L});

  @Environment(AppEnvironment.staging)
  @Environment(AppEnvironment.production)
  @Singleton(as: ${C}DataSourceFactory)
  ${C}RemoteDataSourceFactory remoteFactory(${C}RemoteDataSource ${L}) =>
      ${C}RemoteDataSourceFactory(${L});
}
EOF

cat <<EOF > "$DIR/data/repository_impl/${F}_repository_impl.dart"
import 'package:injectable/injectable.dart';
import '$P/features/$F/data/data_source/${F}_data_source.dart';
import '$P/features/$F/data/data_source/factory/${F}_data_source_factory.dart';
import '$P/features/$F/data/remapper/${F}_model_to_entity_remapper.dart';
import '$P/features/$F/domain/entity/entities.dart';
import '$P/features/$F/domain/repository/${F}_repository.dart';

@Singleton(as: ${C}Repository)
class ${C}RepositoryImpl implements ${C}Repository {
  ${C}RepositoryImpl(${C}DataSourceFactory factory)
    : _dataSource = factory.create${C}DataSource();

  final ${C}DataSource _dataSource;

  @override
  Future<List<${C}Entity>> get${C}List() async {
    final response = await _dataSource.get${C}List();
    return response.toEntities();
  }
}
EOF

cat <<EOF > "assets/mock/$F/${F}_list.json"
[
  { "id": 1, "title": "Mock $C 1" },
  { "id": 2, "title": "Mock $C 2" }
]
EOF

# ---------------------------------------------------------------- presentation
cat <<EOF > "$DIR/presentation/cubit/${F}_state.dart"
import 'package:freezed_annotation/freezed_annotation.dart';
import '$P/core/state_status/base_status.dart';
import '$P/features/$F/domain/entity/entities.dart';

part '${F}_state.freezed.dart';

@freezed
abstract class ${C}State with _\$${C}State {
  const factory ${C}State({
    @Default(BaseStatus.initial()) BaseStatus status,
    @Default(<${C}Entity>[]) List<${C}Entity> items,
  }) = _${C}State;
}
EOF

cat <<EOF > "$DIR/presentation/cubit/${F}_cubit.dart"
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '$P/core/error/response_error.dart';
import '$P/core/state_status/base_status.dart';
import '$P/features/$F/domain/use_cases/get_${F}_list_use_case.dart';
import '$P/features/$F/presentation/cubit/${F}_state.dart';

@injectable
class ${C}Cubit extends Cubit<${C}State> {
  ${C}Cubit(this._get${C}List) : super(const ${C}State());

  final Get${C}ListUseCase _get${C}List;

  Future<void> load() async {
    emit(state.copyWith(status: const BaseStatus.loading()));
    try {
      final items = await _get${C}List.execute();
      emit(state.copyWith(status: const BaseStatus.success(), items: items));
    } catch (e, s) {
      emit(state.copyWith(status: BaseStatus.failure(ResponseError.from(e, s))));
    }
  }
}
EOF

cat <<EOF > "$DIR/presentation/${F}_view.dart"
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '$P/core/error/error_localization.dart';
import '$P/features/$F/presentation/cubit/${F}_cubit.dart';
import '$P/features/$F/presentation/cubit/${F}_state.dart';
import '$P/l10n/l10n.dart';
import '$P/shared/widgets/empty_state_widget.dart';

class ${C}View extends StatelessWidget {
  const ${C}View({this.columns = 1, super.key});

  final int columns;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO: localise the title with ./l10n keys.
      appBar: AppBar(title: const Text('$C')),
      body: BlocBuilder<${C}Cubit, ${C}State>(
        builder: (context, state) {
          final failure = state.status.failureOrNull;
          if (failure != null) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              title: context.l10n.somethingWentWrong,
              description: context.errorLocalization.responseError(failure),
              onRetry: context.read<${C}Cubit>().load,
            );
          }
          if (!state.status.isSuccess) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              childAspectRatio: 5 / columns,
            ),
            itemCount: state.items.length,
            itemBuilder: (context, index) =>
                ListTile(title: Text(state.items[index].title)),
          );
        },
      ),
    );
  }
}
EOF

cat <<EOF > "$DIR/presentation/${F}_screen.dart"
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '$P/core/injector/injector.dart';
import '$P/features/$F/presentation/${F}_view.dart';
import '$P/features/$F/presentation/cubit/${F}_cubit.dart';
import '$P/shared/base_widgets/widgets.dart';

@RoutePage()
class ${C}Screen extends Screen {
  const ${C}Screen({super.key});

  @override
  Widget buildViewWrapper({required Widget child}) {
    return BlocProvider(
      create: (_) => injector<${C}Cubit>()..load(),
      child: child,
    );
  }

  @override
  Widget buildMobilePortraitView(BuildContext context) => const ${C}View();

  @override
  Widget buildMobileLandscapeView(BuildContext context) =>
      const ${C}View(columns: 2);

  @override
  Widget buildTabletView(BuildContext context) => const ${C}View(columns: 3);
}
EOF

# ---------------------------------------------------------------- wiring
# Mock fixtures: development flavor only.
python3 - "$F" <<'PY'
import sys
feature = sys.argv[1]
entry = f"    - path: assets/mock/{feature}/\n      flavors:\n        - development\n"
with open('pubspec.yaml') as fh:
    text = fh.read()
if f"assets/mock/{feature}/" not in text:
    anchor = "  assets:\n"
    i = text.find(anchor)
    if i == -1:
        text = text.rstrip('\n') + "\n\n  assets:\n" + entry
    else:
        # Skip the anchor line and any comment lines directly under it.
        j = i + len(anchor)
        lines = text[j:].split('\n')
        k = 0
        while k < len(lines) and lines[k].strip().startswith('#'):
            k += 1
        j += sum(len(l) + 1 for l in lines[:k])
        text = text[:j] + entry + text[j:]
    with open('pubspec.yaml', 'w') as fh:
        fh.write(text)
PY

# Route: added as a full-screen route at the end of the root list.
python3 - "$C" "${F//_/-}" <<'PY'
import sys
camel, path = sys.argv[1], sys.argv[2]
router = 'lib/app/route/app_router.dart'
with open(router) as fh:
    text = fh.read()
if f"{camel}Route.page" not in text:
    closing = "\n  ];\n}"
    i = text.rfind(closing)
    if i == -1:
        print(f"⚠️  Add AutoRoute(page: {camel}Route.page) to {router} by hand.")
    else:
        line = f"\n    AutoRoute(page: {camel}Route.page, path: '/{path}'),"
        text = text[:i] + line + text[i:]
        with open(router, 'w') as fh:
            fh.write(text)
PY

echo "🔹 Running build_runner…"
flutter pub get >/dev/null
dart run build_runner build --delete-conflicting-outputs

echo "🎉 Feature '$F' created in $DIR"
echo "   Mock fixture: assets/mock/$F/${F}_list.json"
echo "   Route:        ${C}Route  (context.router.push(const ${C}Route()))"
