import 'package:flutter/material.dart';

import '../app_routes.dart';

class AuthRouteStackObserver extends NavigatorObserver {
  AuthRouteStackObserver._();
  static final AuthRouteStackObserver instance = AuthRouteStackObserver._();

  final List<String?> _stack = [];

  List<String?> get stack => List.unmodifiable(_stack);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_stack.isNotEmpty) {
      _stack.removeLast();
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null && _stack.isNotEmpty) {
      _stack[_stack.length - 1] = newRoute.settings.name;
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = route.settings.name;
    for (var i = _stack.length - 1; i >= 0; i--) {
      if (_stack[i] == name) {
        _stack.removeAt(i);
        return;
      }
    }
  }
}

bool showAuthAwareBackButton(BuildContext context) {
  final nav = Navigator.of(context);
  if (!nav.canPop()) {
    return false;
  }
  final stack = AuthRouteStackObserver.instance.stack;
  if (stack.length < 2) {
    return true;
  }
  final routeBelow = stack[stack.length - 2];
  if (routeBelow == AppRoutes.login || routeBelow == AppRoutes.register) {
    return false;
  }
  return true;
}

Widget authAwareBackIconButton(
  BuildContext context, {
  required Color color,
}) {
  if (!showAuthAwareBackButton(context)) {
    return const SizedBox.shrink();
  }
  return IconButton(
    onPressed: () => Navigator.pop(context),
    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
    color: color,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
  );
}
