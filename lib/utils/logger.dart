import 'package:flutter/foundation.dart';

/// A simple logging utility for the application
class Logger {
  static const String _tag = 'Mahaly';

  /// Log debug messages (only in debug mode)
  static void debug(String message, [String? tag]) {
    if (kDebugMode) {
      final logTag = tag != null ? '$_tag-$tag' : _tag;
      debugPrint('[$logTag] $message');
    }
  }

  /// Log info messages (only in debug mode)
  static void info(String message, [String? tag]) {
    if (kDebugMode) {
      final logTag = tag != null ? '$_tag-$tag' : _tag;
      debugPrint('[$logTag] INFO: $message');
    }
  }

  /// Log warning messages (only in debug mode)
  static void warning(String message, [String? tag]) {
    if (kDebugMode) {
      final logTag = tag != null ? '$_tag-$tag' : _tag;
      debugPrint('[$logTag] WARNING: $message');
    }
  }

  /// Log error messages (always logged)
  static void error(String message,
      [String? tag, Object? error, StackTrace? stackTrace]) {
    final logTag = tag != null ? '$_tag-$tag' : _tag;
    debugPrint('[$logTag] ERROR: $message');
    if (error != null) {
      debugPrint('[$logTag] Error details: $error');
    }
    if (stackTrace != null) {
      debugPrint('[$logTag] Stack trace: $stackTrace');
    }
  }

  /// Log offline-related messages (controlled by feature flag)
  static void offline(String message) {
    // This will be controlled by OfflineFeatureHelper.shouldEnableDebugLogs('offline')
    // For now, just use debug logging
    debug(message, 'offline');
  }
}
