import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/views/auth/auth_view.dart';
import 'package:social_media_mobile/presentation/views/home/home_screen.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/home_tab.dart';
import 'package:social_media_mobile/presentation/views/tabs/messages/messages_tab.dart';
import 'package:social_media_mobile/presentation/views/tabs/notifications/notifcation_tab.dart';
import 'package:social_media_mobile/presentation/views/tabs/profile/profile_tab.dart';
import 'package:social_media_mobile/presentation/views/profile/person_info_screen.dart';
import 'package:social_media_mobile/presentation/viewmodels/auth_vm.dart';

enum SlideDirection { right, left, up, down }

extension GoRouterStateX on GoRouterState {
  SlideRouteTransition slidePage(
    Widget child, {
    SlideDirection direction = SlideDirection.left,
  }) {
    return SlideRouteTransition(
      key: this.pageKey,
      child: child,
      direction: direction,
    );
  }
}

class SlideRouteTransition extends CustomTransitionPage<void> {
  SlideRouteTransition({
    required super.key,
    required super.child,
    SlideDirection direction = SlideDirection.left,
  }) : super(
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            );

            Offset begin;
            switch (direction) {
              case SlideDirection.right:
                begin = const Offset(-1.0, 0.0);
                break;
              case SlideDirection.left:
                begin = const Offset(1.0, 0.0);
                break;
              case SlideDirection.up:
                begin = const Offset(0.0, 1.0);
                break;
              case SlideDirection.down:
                begin = const Offset(0.0, -1.0);
                break;
            }
            final tween = Tween(begin: begin, end: Offset.zero);
            final offsetAnimation = tween.animate(curve);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _shellNavigatorMessagesKey =
    GlobalKey<NavigatorState>(debugLabel: 'messages');
final _shellNavigatorAlertsKey =
    GlobalKey<NavigatorState>(debugLabel: 'alerts');
final _shellNavigatorProfileKey =
    GlobalKey<NavigatorState>(debugLabel: 'profile');

GoRouter buildRouter(AuthVM auth) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: auth.isLoggedIn ? Routes.home : Routes.login,
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final loggingIn = state.matchedLocation == Routes.login;

      if (!loggedIn && !loggingIn) return Routes.login;
      if (loggedIn && loggingIn) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.login,
        pageBuilder: (context, state) => state.slidePage(const AuthView()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeScreen(shell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: Routes.home,
                pageBuilder: (context, state) =>
                    state.slidePage(const HomeTab()),
                routes: [
                  GoRoute(
                    path: Routes.personInfo,
                    pageBuilder: (context, state) =>
                        state.slidePage(const PersonInfoScreen()),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorMessagesKey,
            routes: [
              GoRoute(
                path: Routes.messages,
                pageBuilder: (context, state) =>
                    state.slidePage(const MessagesTab()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorAlertsKey,
            routes: [
              GoRoute(
                path: Routes.alerts,
                pageBuilder: (context, state) =>
                    state.slidePage(const NotificationTab()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: Routes.profile,
                pageBuilder: (context, state) =>
                    state.slidePage(const ProfileTab()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
