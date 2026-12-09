import 'package:flutter/widgets.dart';
import 'package:flutter_clean_template/core/error/response_error.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';

/// Turns a [ResponseError] into user-facing text. The switch is exhaustive,
/// so adding a [ResponseError] case fails to compile until it is handled.
class ErrorLocalization {
  const ErrorLocalization._(this.context);

  final BuildContext context;

  String responseError(ResponseError responseError) {
    final l10n = context.l10n;

    return switch (responseError) {
      BadResponse() => l10n.errorBadRequest,
      NotFound() => l10n.errorNotFound,
      UnAuthorized() => l10n.errorUnauthorized,
      NoInternetConnection() => l10n.errorNoInternet,
      UnExpected() => l10n.errorUnexpected,
      SendTimeOut() => l10n.errorSendTimeout,
      ConnectionTimeOut() => l10n.errorConnectionTimeout,
      ReceiveTimeOut() => l10n.errorReceiveTimeout,
      Cancel() => l10n.errorCancel,
      Unknown() => l10n.errorUnknown,
      Conflict() => l10n.errorConflict,
      UnProcessable() => l10n.errorUnprocessable,
      TooManyRequest() => l10n.errorTooManyRequests,
      InternalServerError() => l10n.errorInternalServerError,
      BadGateway() => l10n.errorBadGateway,
      ErrorWithMessage(errorMessage: final message) => message,
    };
  }
}

extension ErrorLocalizationContext on BuildContext {
  ErrorLocalization get errorLocalization => ErrorLocalization._(this);
}
