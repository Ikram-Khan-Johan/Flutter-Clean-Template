part of '../models.dart';

/// Mirrors the API payload. Every field is nullable: the backend is not
/// trusted, and the remapper decides each fallback.
@freezed
abstract class PostResponseModel with _$PostResponseModel {
  const factory PostResponseModel({
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'userId') int? userId,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'body') String? body,
  }) = _PostResponseModel;

  factory PostResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PostResponseModelFromJson(json);
}
