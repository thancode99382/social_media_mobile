import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/views/auth/auth_view.dart';
import 'package:social_media_mobile/presentation/views/home/home_screen.dart';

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

final GoRouter appRouter = GoRouter(
  initialLocation: Routes.login,
  routes: [
    GoRoute(
      path: Routes.login,
      pageBuilder: (context, state) => state.slidePage(const AuthView()),
    ),
    GoRoute(
      path: Routes.main,
      pageBuilder: (context, state) => state.slidePage(const HomeScreen()),
    ),
    GoRoute(
      path: Routes.personInfo,
      pageBuilder: (context, state) =>
          state.slidePage(const PersonInfoScreen()),
    ),
  ],
);
