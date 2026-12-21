import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Console logging in debug builds, Crashlytics breadcrumbs and analytics in
/// release. Crashlytics has no web implementation, so every call to it is
/// guarded; telemetry failures never reach the caller.
class LoggerService {
  static final Logger _logger = Logger(
    level: kReleaseMode ? Level.off : Level.debug,
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  static bool get _crashlyticsEnabled => !kIsWeb;

  static void _breadcrumb(String message) {
    if (!_crashlyticsEnabled) return;
    try {
      FirebaseCrashlytics.instance.log(message);
    } catch (_) {}
  }

  /// Log a debug message
  static void d(String message, {dynamic error, StackTrace? stack}) {
    _logger.d(message, error: error, stackTrace: stack);
  }

  /// Log an info message
  static void i(String message) {
    _logger.i(message);
    _breadcrumb('INFO: $message');
  }

  /// Log a warning message
  static void w(String message) {
    _logger.w(message);
    _breadcrumb('WARNING: $message');
  }

  /// Log an error message
  static void e(String message, {dynamic error, StackTrace? stack, bool fatal = false}) {
    _logger.e(message, error: error, stackTrace: stack);
    if (!_crashlyticsEnabled) return;
    try {
      FirebaseCrashlytics.instance
          .recordError(error ?? message, stack, reason: message, fatal: fatal);
    } catch (_) {}
  }

  /// Track a screen view
  static Future<void> trackScreen(String screenName) async {
    i('Screen Viewed: $screenName');
    try {
      await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
    } catch (_) {}
  }

  /// Track a custom event
  static Future<void> trackEvent(String name, {Map<String, Object>? parameters}) async {
    i('Event: $name');
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters);
    } catch (_) {}
  }

  /// Set user ID for analytics and crashlytics
  static Future<void> setUserId(String userId) async {
    try {
      await FirebaseAnalytics.instance.setUserId(id: userId);
      if (_crashlyticsEnabled) {
        await FirebaseCrashlytics.instance.setUserIdentifier(userId);
      }
    } catch (_) {}
  }
}
