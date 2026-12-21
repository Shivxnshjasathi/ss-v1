import 'package:flutter_test/flutter_test.dart';
import 'package:sampatti_bazar/core/router/auth_guard.dart';

void main() {
  test('signed-out users may open public routes', () {
    for (final route in publicRoutes) {
      expect(authRedirect(signedIn: false, location: route), isNull);
    }
  });

  test('signed-out users are sent to login from protected routes', () {
    for (final route in ['/home', '/profile/settings', '/chats/abc', '/onboarding']) {
      expect(authRedirect(signedIn: false, location: route), '/login');
    }
  });

  test('signed-in users are never redirected', () {
    for (final route in ['/', '/login', '/home', '/properties/detail/1']) {
      expect(authRedirect(signedIn: true, location: route), isNull);
    }
  });

  test('unverified password accounts are held on the verify screen', () {
    String? go(String location) => authRedirect(
          signedIn: true,
          needsEmailVerification: true,
          location: location,
        );
    expect(go('/home'), verifyEmailRoute);
    expect(go('/onboarding'), verifyEmailRoute);
    expect(go(verifyEmailRoute), isNull);
    expect(go('/login'), isNull);
  });
}
