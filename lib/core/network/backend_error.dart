/// The error envelope a failed backend response carries.
///
/// Recognises every shape actually seen from the backend, most specific
/// first:
///  1. Laravel-style validation errors — `{"errors": {"field": ["msg"]}}`.
///     Every field's messages are kept in [fieldErrors] so a caller can look
///     one up by key (`error.fieldErrors['phone']`) instead of only ever
///     seeing whichever field happened to fail first. [message] is still set
///     — to the first field's first message, since that names exactly what
///     was wrong (e.g. "The phone must be a valid mobile
///     number."), which the accompanying top-level `message` ("The given
///     data was invalid.") does not — for callers that only show one string.
///  2. `{"meta": {"message": {"message": "..."}}}`.
///  3. A bare `{"message": "..."}`.
class BackendError {
  BackendError({required this.message, this.fieldErrors = const {}});

  final String message;

  /// Field name → its validation messages, in the order the backend sent
  /// them. Empty when this failure wasn't a field-validation error.
  final Map<String, List<String>> fieldErrors;

  factory BackendError.fromJson(Map<String, dynamic> json) {
    final errorsJson = json['errors'];
    if (errorsJson is Map<String, dynamic>) {
      final fieldErrors = <String, List<String>>{
        for (final entry in errorsJson.entries)
          if (entry.value is List && (entry.value as List).isNotEmpty)
            entry.key: (entry.value as List)
                .map((message) => message.toString())
                .toList(),
      };

      if (fieldErrors.isNotEmpty) {
        return BackendError(
          message: fieldErrors.values.first.first,
          fieldErrors: fieldErrors,
        );
      }
    }

    final metaMessage = json['meta']?['message'];
    if (metaMessage is Map && metaMessage['message'] is String) {
      return BackendError(message: metaMessage['message'] as String);
    }

    final topLevelMessage = json['message'];
    if (topLevelMessage is String) {
      return BackendError(message: topLevelMessage);
    }

    throw const FormatException('Unrecognised backend error shape');
  }
}
