part of 'entities.dart';

/// Pure data: every field `required`, no defaults, no logic. The remapper
/// fills in empty values, so nothing downstream handles null.
@freezed
abstract class PostEntity with _$PostEntity {
  const factory PostEntity({
    required int id,
    required int userId,
    required String title,
    required String body,
  }) = _PostEntity;
}
