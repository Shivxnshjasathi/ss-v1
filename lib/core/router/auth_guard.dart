import 'dart:async';

import 'package:flutter/foundation.dart';

/// Routes reachable without a session.
const Set<String> publicRoutes = {'/', '/welcome', '/login', '/otp'};

const String verifyEmailRoute = '/verify-email';

/// Returns where to send the user, or null to allow [location].
///
/// Signed-out users are sent to `/login` for anything outside [publicRoutes].
/// Password accounts with an unverified email are held on [verifyEmailRoute].
/// The splash screen (`/`) decides where other signed-in users land.
String? authRedirect({
  required bool signedIn,
  required String location,
  bool needsEmailVerification = false,
}) {
  if (publicRoutes.contains(location)) return null;
  if (!signedIn) return '/login';
  if (needsEmailVerification && location != verifyEmailRoute) {
    return verifyEmailRoute;
  }
  return null;
}

/// Re-runs the router redirect whenever [stream] emits (sign-in, sign-out, email verified).
class StreamRefreshListenable extends ChangeNotifier {
  StreamRefreshListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
