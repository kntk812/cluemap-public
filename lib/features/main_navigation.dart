import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/home/modal/home_modal_state.dart'
    show HomeSheetKind, sheetStackProvider;
import 'package:cluemap/features/home/home_page.dart';
import 'package:cluemap/features/explorer/explorer_page.dart';
import 'package:cluemap/features/calendar/calendar_page.dart';
import 'package:cluemap/features/dm/dm_list/page_dm_list.dart';
import 'package:cluemap/features/bottom_nav_bar_height.dart';
import 'package:cluemap/features/agent/component/sidebar/agent_chat_sidebar.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/page_router.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _currentIndex = 0;
  int? _pressedIndex;

  /// Maps bottom-nav index (0,1,3,4) to [IndexedStack] child index. Add (2) is not a tab page.
  int _stackIndexForNav(int navIndex) {
    return switch (navIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final sheetStack = ref.watch(sheetStackProvider);
    final isPlaceSheetOpen =
        sheetStack.isNotEmpty && sheetStack.last.kind == HomeSheetKind.place;
    final navBarHeight = bottomNavBarContentHeight(context);

    final List<Widget> pages = [
      const HomePage(),
      const ExplorerPage(),
      const DmListPage(),
      const CalendarPage(),
    ];

    return Scaffold(
      key: MainNavigation.scaffoldKey,
      drawer: const AgentChatSidebar(),
      drawerEnableOpenDragGesture: false,
      extendBody: true,
      resizeToAvoidBottomInset: false,
      backgroundColor: colorScheme.onPrimary,
      body: IndexedStack(
        index: _stackIndexForNav(_currentIndex),
        children: pages,
      ),
      bottomNavigationBar: isPlaceSheetOpen
          ? null
          : Container(
              // Ensure background color covers SafeArea inset area too.
              color: colorScheme.onPrimary,
              child: SafeArea(
                top: false,
                bottom: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: NavigationBar(
                    selectedIndex: _currentIndex,
                    onDestinationSelected: (index) async {
                      if (index == 2) {
                        setState(() => _pressedIndex = index);
                        await Future.delayed(const Duration(milliseconds: 100));
                        if (!mounted) return;
                        setState(() => _pressedIndex = null);
                        if (!context.mounted) return;
                        await context.push(AppRoutes.createPost);
                        return;
                      }
                      setState(() {
                        _pressedIndex = index;
                      });
                      await Future.delayed(const Duration(milliseconds: 100));
                      if (!mounted) return;
                      setState(() {
                        _currentIndex = index;
                        _pressedIndex = null;
                      });
                    },
                    height: navBarHeight,
                    destinations: [
                      _iconDestination(
                        index: 0,
                        label: l10n.nav_home,
                        iconData: Symbols.home_rounded,
                      ),
                      _iconDestination(
                        index: 1,
                        label: l10n.nav_explorer,
                        iconData: Symbols.explore_rounded,
                      ),
                      _addDestination(
                        index: 2,
                        label: l10n.nav_add,
                        colorScheme: colorScheme,
                      ),
                      _iconDestination(
                        index: 3,
                        label: l10n.nav_mail,
                        iconData: Symbols.mail_rounded,
                      ),
                      _iconDestination(
                        index: 4,
                        label: l10n.nav_calendar,
                        iconData: Symbols.calendar_today_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  NavigationDestination _iconDestination({
    required int index,
    required String label,
    required IconData iconData,
  }) {
    final isSelected = _currentIndex == index;
    final isPressed = _pressedIndex == index;

    return NavigationDestination(
      icon: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 2),
            AnimatedScale(
              duration: const Duration(milliseconds: 120),
              scale: isPressed ? 0.92 : 1.0,
              curve: Curves.easeOut,
              child: SizedBox(
                height: 30,
                width: 30,
                child: Center(
                  child: Icon(
                    iconData,
                    fill: isSelected ? 1 : 0,
                    weight: 600,
                    opticalSize: 40,
                    size: 28.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      label: label,
    );
  }

  NavigationDestination _addDestination({
    required int index,
    required String label,
    required ColorScheme colorScheme,
  }) {
    final isPressed = _pressedIndex == index;

    return NavigationDestination(
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 2),
          AnimatedScale(
            duration: const Duration(milliseconds: 120),
            scale: isPressed ? 0.85 : 1.0,
            curve: Curves.easeOut,
            child: Container(
              width: 56,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Icon(
                Symbols.add_rounded,
                weight: 600,
                opticalSize: 40,
                size: 32,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      label: label,
    );
  }
}
