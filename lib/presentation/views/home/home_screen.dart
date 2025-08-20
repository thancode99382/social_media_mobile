import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/presentation/navigation/bottom_navigation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationScaffold(
      selectedIconSize: 24.r,
      unselectedIconSize: 20.r,
      barHeight: 60.h,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house_fill),
            activeIcon: Icon(CupertinoIcons.house_fill),
            label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bubble_left_fill),
            activeIcon: Icon(CupertinoIcons.bubble_left_fill),
            label: 'Messages'),
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.bell_fill),
            activeIcon: Icon(CupertinoIcons.bell_fill),
            label: 'Alerts'),
        BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person_solid),
            activeIcon: Icon(CupertinoIcons.person_solid),
            label: 'Profile'),
      ],
      pages: const [
        _HomeTab(),
        _MessagesTab(),
        _NotificationsTab(),
        _ProfileTab(),
      ],
    );
  }
}

// bell_fill bubble_left_fill person_solid house_fill

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final color = context.cs.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Feed'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                context.push(Routes.personInfo);
              },
              child: const CircleAvatar(
                radius: 16,
                child: Icon(CupertinoIcons.person_solid, size: 18),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Home Feed',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: color),
        ),
      ),
    );
  }
}

class _MessagesTab extends StatelessWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context) {
    return const _SimpleCentered(text: 'Messages');
  }
}

class _CreatePostTab extends StatelessWidget {
  const _CreatePostTab();

  @override
  Widget build(BuildContext context) {
    return const _SimpleCentered(text: 'Create Post');
  }
}

class _NotificationsTab extends StatelessWidget {
  const _NotificationsTab();

  @override
  Widget build(BuildContext context) {
    return const _SimpleCentered(text: 'Notifications');
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return const _SimpleCentered(text: 'Profile');
  }
}

class _SimpleCentered extends StatelessWidget {
  final String text;
  const _SimpleCentered({required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(text)),
      body: Center(
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: color),
        ),
      ),
      floatingActionButton: text == 'Messages'
          ? FloatingActionButton(
              onPressed: () {},
              child: const Icon(CupertinoIcons.bubble_left_fill),
            )
          : null,
    );
  }
}

class PersonInfoScreen extends StatelessWidget {
  const PersonInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Person Info')),
      body: Center(
        child: Text(
          'Person details here',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: color),
        ),
      ),
    );
  }
}
