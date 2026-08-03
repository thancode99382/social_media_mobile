import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  final StatefulNavigationShell shell;
  const HomeScreen({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final selectedSize = 24.r;
    final unselectedSize = 22.r;

    final unselected =
        context.isDark ? AppColors.darkTextSecondary : Colors.black;

    return Scaffold(
      body: shell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: shell.currentIndex,
        items: [
          _item(CupertinoIcons.house, CupertinoIcons.house_fill, selectedSize,
              unselectedSize),
          _item(CupertinoIcons.bubble_left, CupertinoIcons.bubble_left_fill,
              selectedSize, unselectedSize),
          _item(CupertinoIcons.bell, CupertinoIcons.bell_fill, selectedSize,
              unselectedSize),
          _item(CupertinoIcons.person, CupertinoIcons.person_fill, selectedSize,
              unselectedSize),
        ],
        showSelectedLabels: false,
        showUnselectedLabels: false,
        unselectedItemColor: unselected,
        onTap: (index) {
          shell.goBranch(index, initialLocation: index == shell.currentIndex);
        },
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  BottomNavigationBarItem _item(IconData icon, IconData selectedIcon,
      double selectedSize, double unselectedSize) {
    return BottomNavigationBarItem(
      icon: Icon(icon, size: unselectedSize),
      activeIcon: ShaderMask(
        shaderCallback: (rect) => AppColors.primaryGradient
            .createShader(Rect.fromLTWH(0, 0, rect.height, rect.width)),
        blendMode: BlendMode.srcIn,
        child: Icon(
          selectedIcon, // use filled (bold) variant
          size: selectedSize,
        ),
      ),
      label: '',
    );
  }
}
