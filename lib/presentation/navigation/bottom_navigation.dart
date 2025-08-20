import 'package:flutter/material.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

/// A reusable scaffold that hosts a BottomNavigationBar and an IndexedStack of nested Navigators.
/// - Each tab has its own Navigator, so in-tab navigation keeps the bottom bar visible.
/// - Keeps each tab's state alive using [IndexedStack].
/// - Leverages theme's BottomNavigationBarTheme.
class BottomNavigationScaffold extends StatefulWidget {
  final List<Widget> pages;
  final List<BottomNavigationBarItem> items;
  final int initialIndex;
  final ValueChanged<int>? onTabChanged;
  final double? barHeight;
  final double? selectedIconSize;
  final double? unselectedIconSize;

  const BottomNavigationScaffold({
    super.key,
    required this.pages,
    required this.items,
    this.initialIndex = 0,
    this.onTabChanged,
    this.barHeight,
    this.selectedIconSize,
    this.unselectedIconSize,
  }) : assert(pages.length == items.length,
            'Pages and items must have same length');

  @override
  State<BottomNavigationScaffold> createState() =>
      _BottomNavigationScaffoldState();
}

class _BottomNavigationScaffoldState extends State<BottomNavigationScaffold> {
  late int _currentIndex = widget.initialIndex;

  late final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    widget.pages.length,
    (_) => GlobalKey<NavigatorState>(),
  );

  Future<bool> _onWillPop() async {
    final NavigatorState? currentNavigator =
        _navigatorKeys[_currentIndex].currentState;
    if (currentNavigator != null && currentNavigator.canPop()) {
      currentNavigator.pop();
      return false; // handled here
    }
    return true; // let system handle (exit or previous route)
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.cs.primary;
    final unselected =
        context.isDark ? AppColors.darkTextSecondary : AppColors.gray400;

    // Build items with gradient applied to active icon
    final itemsWithGradient = List<BottomNavigationBarItem>.generate(
      widget.items.length,
      (index) {
        final item = widget.items[index];
        final selectedIconTheme = widget.selectedIconSize != null
            ? IconThemeData(size: widget.selectedIconSize)
            : const IconThemeData();
        final unselectedIconTheme = widget.unselectedIconSize != null
            ? IconThemeData(size: widget.unselectedIconSize)
            : const IconThemeData();

        // Active icon (apply gradient)
        Widget active = item.activeIcon;
        if (active is Icon) {
          active = ShaderMask(
            shaderCallback: (rect) => AppColors.primaryGradient
                .createShader(Rect.fromLTWH(0, 0, rect.width, rect.height)),
            blendMode: BlendMode.srcIn,
            child: Icon(
              active.icon,
              size: selectedIconTheme.size ?? active.size,
            ),
          );
        }

        // Unselected icon (gray)
        Widget icon = item.icon;
        if (icon is Icon) {
          icon = Icon(
            icon.icon,
            size: unselectedIconTheme.size ?? icon.size,
            color: unselected,
          );
        }

        return BottomNavigationBarItem(
          icon: icon,
          activeIcon: active,
          label: item.label,
          tooltip: item.tooltip,
          backgroundColor: item.backgroundColor,
        );
      },
    );

    final bar = BottomNavigationBar(
      currentIndex: _currentIndex,
      items: itemsWithGradient,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      selectedItemColor: selected, // not used by gradient but keeps semantics
      unselectedItemColor: unselected,
      onTap: (index) {
        if (index == _currentIndex) {
          _navigatorKeys[index]
              .currentState
              ?.popUntil((route) => route.isFirst);
          return;
        }
        setState(() => _currentIndex = index);
        widget.onTabChanged?.call(index);
      },
      type: BottomNavigationBarType.fixed,
    );

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: List.generate(widget.pages.length, (index) {
            return Navigator(
              key: _navigatorKeys[index],
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (_) => widget.pages[index],
                  settings: settings,
                );
              },
            );
          }),
        ),
        bottomNavigationBar: widget.barHeight != null
            ? SizedBox(height: widget.barHeight, child: bar)
            : bar,
      ),
    );
  }
}
