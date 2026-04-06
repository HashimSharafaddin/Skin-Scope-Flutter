

import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';

class MyObserver extends AutoRouterObserver {
  final List<String> _removedRoutes = [];

  @override
  void didRemove(Route route, Route? previousRoute) {
    super.didRemove(route, previousRoute);
    _removedRoutes.add(route.settings.name ?? '');
    // Custom behavior or logging
    print('Removed route: ${route.settings.name}');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    // Prevent navigating back to the removed route
    if (_isRouteRemoved(route)) {
      // _removeRouteFromNavigatorStack(route);
    }

    if (_isDashboardSubRoute(route)) {
      _navigateToMainRoute(route.navigator);
    }
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    // Custom behavior or logging
    print('Navigated to: ${route.settings.name}');
  }



  bool _isDashboardSubRoute(Route route) {
    // Check if the route is a sub-route of the dashboard
    return route.settings.name != null &&
        route.settings.name!.contains('content-management');
  }

  void _navigateToMainRoute(NavigatorState? navigator) {
    if (navigator != null) {
      navigator.pushNamedAndRemoveUntil('/hash/dashboard', (route) => false);
    }
  }

  bool _isRouteRemoved(Route route) {
    // Check if the route is in the list of removed routes
    return _removedRoutes.contains(route.settings.name);
  }

  void _removeRouteFromNavigatorStack(Route route) {
    // Remove the route from the navigator stack
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _removedRoutes.remove(route.settings.name);
    });
  }

}