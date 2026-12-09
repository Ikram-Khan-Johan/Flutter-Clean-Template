import 'dart:async';

import 'package:injectable/injectable.dart';

/// Says when the signed-in session ended without the user signing out: the
/// backend refused to renew it, so no request can be authenticated again
/// until the user signs in.
///
/// Raised by `AuthTokenInterceptor`, which has already deleted the tokens and
/// the signed-in flag by then. The app shell listens and finishes the
/// sign-out — account data, the cart, and leaving the signed-in screens.
@singleton
class SessionExpiryNotifier {
  final _expired = StreamController<void>.broadcast();

  /// Emits once per session that ended this way.
  Stream<void> get onExpired => _expired.stream;

  void notifyExpired() => _expired.add(null);
}
