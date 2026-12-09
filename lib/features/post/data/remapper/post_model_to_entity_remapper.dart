import 'package:flutter_clean_template/features/post/data/models/models.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';

/// DTO → entity. All null handling lives here, so the entity is complete.
extension PostModelToEntity on PostResponseModel {
  PostEntity toEntity() => PostEntity(
    id: id ?? 0,
    userId: userId ?? 0,
    title: title ?? '',
    body: body ?? '',
  );
}

extension PostModelListToEntity on List<PostResponseModel> {
  List<PostEntity> toEntities() => map((model) => model.toEntity()).toList();
}
