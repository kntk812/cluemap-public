import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cluemap/features/map/section_map.dart';
import 'package:cluemap/shared/request_modal/location_permission/home_location_permission_host.dart';
import 'package:cluemap/shared/request_modal/offline/home_offline_host.dart';
import 'package:cluemap/features/home/components/pseudo_home_search_bar.dart';
import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/features/home/modal/home_sheet_stack_overlay.dart';
import 'package:cluemap/features/bottom_nav_bar_height.dart';
import 'package:cluemap/shared/theme/light_theme.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final sheetStack = ref.watch(sheetStackProvider);
    final hasSheetStack = sheetStack.isNotEmpty;
    final navBarTotalHeight = bottomNavBarTotalHeight(context);

    return PopScope(
      canPop: !hasSheetStack,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        final stack = ref.read(sheetStackProvider);
        if (stack.isNotEmpty) {
          ref.read(sheetStackProvider.notifier).pop();
        }
      },
      child: Container(
        color: white,
        child: SizedBox.expand(
          child: Stack(
            children: [
              // Mapbox Map
              const MapSection(),

              // SearchBar
              Positioned(
                bottom: 36.0 + (hasSheetStack ? 0.0 : navBarTotalHeight),
                left: 16.0,
                right: 16.0,
                child: const HomeSearchBar(),
              ),
              const HomeSheetStackOverlay(),
              const HomeOfflineHost(),
              const HomeLocationPermissionHost(),
            ],
          ),
        ),
      ),
    );
  }
}
