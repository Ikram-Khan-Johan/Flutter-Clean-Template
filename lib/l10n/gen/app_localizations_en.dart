// dart format off
// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Clean Template';

  @override
  String get tabPosts => 'Posts';

  @override
  String get tabSettings => 'Settings';

  @override
  String get postsTitle => 'Posts';

  @override
  String get postDetailsTitle => 'Post';

  @override
  String postAuthor(int userId) {
    return 'Author #$userId';
  }

  @override
  String get postsEmptyTitle => 'No posts yet';

  @override
  String get postsEmptyDescription => 'Pull down to check again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsEnvironment => 'Environment';

  @override
  String get settingsBaseUrl => 'Base URL';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get errorBadRequest => 'The request was invalid.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorUnauthorized => 'Your session has expired. Please sign in again.';

  @override
  String get errorNoInternet => 'No internet connection.';

  @override
  String get errorUnexpected => 'Something unexpected happened.';

  @override
  String get errorSendTimeout => 'Sending the request took too long.';

  @override
  String get errorConnectionTimeout => 'Connecting to the server took too long.';

  @override
  String get errorReceiveTimeout => 'The server took too long to respond.';

  @override
  String get errorCancel => 'The request was cancelled.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get errorConflict => 'That conflicts with existing data.';

  @override
  String get errorUnprocessable => 'Some of the details aren\'t valid.';

  @override
  String get errorTooManyRequests => 'Too many requests. Please wait a moment.';

  @override
  String get errorInternalServerError => 'The server ran into a problem.';

  @override
  String get errorBadGateway => 'The server is unreachable right now.';
}
