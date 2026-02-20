import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  static NavigationService get instance => _instance;

  NavigationService._internal();

  GoRouter? _router;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void setRouter(GoRouter router) {
    _router = router;
  }

  GoRouter get router {
    if (_router == null) {
      throw Exception('NavigationService.router is not initialized');
    }
    return _router!;
  }

  BuildContext get context {
    if (navigatorKey.currentContext == null) {
      throw Exception('Navigator context is null');
    }
    return navigatorKey.currentContext!;
  }

  Future<T?> push<T extends Object?>(String location, {Object? extra}) {
    return router.push<T>(location, extra: extra);
  }

  void go(String location, {Object? extra}) {
    router.go(location, extra: extra);
  }

  Future<T?> pushReplacement<T extends Object?>(String location, {Object? extra}) {
    return router.pushReplacement<T>(location, extra: extra);
  }

  void pop<T extends Object?>([T? result]) {
    if (router.canPop()) {
      router.pop(result);
    }
  }
}

