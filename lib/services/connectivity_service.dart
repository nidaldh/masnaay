import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Connectivity status enum
enum ConnectivityStatus {
  connected,
  disconnected,
  unknown,
}

/// Connectivity service for monitoring network connectivity
/// Implements ChangeNotifier for state management
class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();

  factory ConnectivityService() {
    return _instance;
  }

  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  ConnectivityStatus _status = ConnectivityStatus.unknown;
  bool _isInitialized = false;
  DateTime? _lastConnectionChange;

  /// Get current connectivity status
  ConnectivityStatus get status => _status;

  /// Check if currently connected
  bool get isConnected => _status == ConnectivityStatus.connected;

  /// Check if currently disconnected
  bool get isDisconnected => _status == ConnectivityStatus.disconnected;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Get last connection change timestamp
  DateTime? get lastConnectionChange => _lastConnectionChange;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Get initial connectivity status
      await _checkConnectivity();

      // Start listening to connectivity changes
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        _onConnectivityChanged,
        onError: (error) {
          if (kDebugMode) {
            print('Connectivity stream error: $error');
          }
        },
      );

      _isInitialized = true;

      if (kDebugMode) {
        print('ConnectivityService initialized. Current status: $_status');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing ConnectivityService: $e');
      }
      rethrow;
    }
  }

  /// Check current connectivity status
  Future<void> _checkConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _updateStatus(_mapConnectivityResults(results));
    } catch (e) {
      if (kDebugMode) {
        print('Error checking connectivity: $e');
      }
      _updateStatus(ConnectivityStatus.unknown);
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final newStatus = _mapConnectivityResults(results);
    _updateStatus(newStatus);
  }

  /// Map ConnectivityResult list to ConnectivityStatus
  ConnectivityStatus _mapConnectivityResults(List<ConnectivityResult> results) {
    if (results.isEmpty) return ConnectivityStatus.disconnected;

    // Check if any result indicates connection
    for (final result in results) {
      switch (result) {
        case ConnectivityResult.wifi:
        case ConnectivityResult.mobile:
        case ConnectivityResult.ethernet:
          return ConnectivityStatus.connected;
        case ConnectivityResult.bluetooth:
        case ConnectivityResult.vpn:
        case ConnectivityResult.other:
          // For now, treat these as connected
          // Can be refined based on specific requirements
          return ConnectivityStatus.connected;
        case ConnectivityResult.none:
          // Continue checking other results
          break;
      }
    }

    // If we get here, either all results are 'none' or empty list
    return ConnectivityStatus.disconnected;
  }

  /// Update connectivity status and notify listeners
  void _updateStatus(ConnectivityStatus newStatus) {
    if (_status != newStatus) {
      final oldStatus = _status;
      _status = newStatus;
      _lastConnectionChange = DateTime.now();

      if (kDebugMode) {
        print('Connectivity changed: $oldStatus -> $_status');
      }

      notifyListeners();
    }
  }

  /// Manually check connectivity (useful for testing or on-demand checks)
  Future<ConnectivityStatus> checkConnectivity() async {
    await _checkConnectivity();
    return _status;
  }

  /// Get detailed connectivity information
  Future<Map<String, dynamic>> getConnectivityInfo() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final status = _mapConnectivityResults(results);

      return {
        'status': status.toString(),
        'isConnected': status == ConnectivityStatus.connected,
        'lastChange': _lastConnectionChange?.toIso8601String(),
        'isInitialized': _isInitialized,
        'rawResults': results.map((r) => r.toString()).toList(),
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting connectivity info: $e');
      }
      return {
        'status': ConnectivityStatus.unknown.toString(),
        'isConnected': false,
        'lastChange': _lastConnectionChange?.toIso8601String(),
        'isInitialized': _isInitialized,
        'error': e.toString(),
      };
    }
  }

  /// Wait for connectivity to be available
  /// Returns true if connected within timeout, false otherwise
  Future<bool> waitForConnection(
      {Duration timeout = const Duration(seconds: 30)}) async {
    if (isConnected) return true;

    final completer = Completer<bool>();
    Timer? timeoutTimer;

    // Set timeout
    timeoutTimer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(false);
      }
    });

    // Listen for connectivity changes
    void listener() {
      if (isConnected && !completer.isCompleted) {
        timeoutTimer?.cancel();
        completer.complete(true);
      }
    }

    addListener(listener);

    try {
      return await completer.future;
    } finally {
      removeListener(listener);
      timeoutTimer.cancel();
    }
  }

  /// Check if we have a stable connection
  /// This can be used to determine if it's safe to perform network operations
  Future<bool> hasStableConnection(
      {Duration stabilityDuration = const Duration(seconds: 5)}) async {
    if (!isConnected) return false;

    // If we just connected, wait a bit to ensure stability
    if (_lastConnectionChange != null) {
      final timeSinceChange = DateTime.now().difference(_lastConnectionChange!);
      if (timeSinceChange < stabilityDuration) {
        await Future.delayed(stabilityDuration - timeSinceChange);
        // Check again after waiting
        return isConnected;
      }
    }

    return isConnected;
  }

  /// Dispose resources
  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  /// Reset service (useful for testing)
  void reset() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _status = ConnectivityStatus.unknown;
    _isInitialized = false;
    _lastConnectionChange = null;
    notifyListeners();
  }
}
