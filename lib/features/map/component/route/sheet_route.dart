import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/features/map/component/route/route_directions_providers.dart';
import 'package:cluemap/features/map/component/route/route_directions_service.dart';
import 'package:cluemap/features/map/component/route/route_external_maps.dart';
import 'package:cluemap/features/map/component/route/route_models.dart';
import 'package:cluemap/features/map/component/route/route_preview_format.dart';
import 'package:cluemap/features/map/component/route/route_request_builder.dart';
import 'package:cluemap/features/map/component/route/route_sheet_args.dart';
import 'package:cluemap/features/map/class/class_latlang.dart';
import 'package:cluemap/features/map/component/route/polyline_decode.dart';
import 'package:cluemap/features/map/component/route/transit_directions_provider.dart';
import 'package:cluemap/features/map/state_map.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

import 'package:cluemap/features/map/component/route/component/route_header.dart';
import 'package:cluemap/features/map/component/route/component/route_mode_tabs.dart';
import 'package:cluemap/features/map/component/route/component/route_summary.dart';
import 'package:cluemap/features/map/component/route/component/route_weather_banner.dart';
import 'package:cluemap/features/map/component/route/component/route_timeline_card.dart';
import 'package:cluemap/features/map/component/route/component/route_bottom_actions.dart';
import 'package:cluemap/features/map/component/route/component/route_error_panel.dart';

// -----------------------------------------------------------------------------
// ルートシート (file_system: component/route/sheet_route.dart)
// デザイン: 移動手段タブ（車/徒歩/自転車）・所要時間・道順リスト・ナビ開始/投稿/経由地
// -----------------------------------------------------------------------------

/// ルート結果を表示するシート（車・徒歩・自転車など）
class SheetRoute extends ConsumerStatefulWidget {
  final ScrollController? scrollController;

  /// Includes destination and resolved origin; null if the stack args were invalid.
  final RouteSheetArgs? routeArgs;

  const SheetRoute({
    super.key,
    this.scrollController,
    this.routeArgs,
  });

  @override
  ConsumerState<SheetRoute> createState() => _SheetRouteState();
}

class _SheetRouteState extends ConsumerState<SheetRoute> {
  RouteMode _mode = RouteMode.car;

  bool _loading = false;
  RouteResult? _currentResult;
  RouteDirectionsLoadFailure? _failure;
  int _requestSeq = 0;

  /// Last successful duration label per mode (from normalized [RouteResult]).
  final Map<RouteMode, String> _tabDurationByMode = {};

  /// Last successful [RouteResult] per mode (for map polyline + instant tab restore).
  final Map<RouteMode, RouteResult> _lastSuccessByMode = {};

  void _popSheetStack() {
    ref.read(sheetStackProvider.notifier).pop();
  }

  void _clearMapRoutePreview() {
    ref.read(mapRoutePreviewProvider.notifier).state = null;
  }

  void _applyMapRoutePreview(
    RouteResult result, {
    bool fitCamera = true,
  }) {
    final mapStrokes = result.mapStrokes;
    if (mapStrokes != null && mapStrokes.isNotEmpty) {
      ref.read(mapRoutePreviewProvider.notifier).state = MapRoutePreviewState(
        strokes: mapStrokes,
        fitCamera: fitCamera,
      );
      return;
    }

    final mode = result.request.mode;
    final encoded = result.encodedPolyline;
    if ((mode == RouteMode.car ||
            mode == RouteMode.walk ||
            mode == RouteMode.bike) &&
        encoded != null &&
        encoded.isNotEmpty) {
      final coords = decodeEncodedPolyline(encoded);
      if (coords.length >= 2) {
        final points = coords
            .map(
              (p) => LatLng(
                  latitude: p.lat.toDouble(), longitude: p.lng.toDouble()),
            )
            .toList(growable: false);
        ref.read(mapRoutePreviewProvider.notifier).state = MapRoutePreviewState(
          strokes: [
            RouteMapStroke(kind: RouteMapStrokeKind.profile, points: points),
          ],
          fitCamera: fitCamera,
        );
        return;
      }
    }
    _clearMapRoutePreview();
  }

  /// When switching tabs, show the last successful route for that mode immediately
  /// (no camera jump). Network refresh follows via [_loadRoutePreview].
  void _restoreMapPreviewForMode(RouteMode mode) {
    final cached = _lastSuccessByMode[mode];
    if (cached != null) {
      _applyMapRoutePreview(cached, fitCamera: false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoutePreview());
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _onModeSelected(RouteMode mode) async {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _loading = true;
      _currentResult = null;
      _failure = null;
    });
    _restoreMapPreviewForMode(mode);
    await _loadRoutePreview();
  }

  Future<void> _loadRoutePreview({bool forceRefresh = false}) async {
    final args = widget.routeArgs;
    if (args == null) return;

    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(routeDirectionsServiceProvider);
    final transitPort = ref.read(transitDirectionsPortProvider);

    final seq = ++_requestSeq;
    setState(() {
      _loading = true;
      if (forceRefresh) _failure = null;
    });

    final request = buildRouteRequestFromSheetArgs(args: args, mode: _mode);
    final outcome = await service.load(
      request: request,
      transitPort: transitPort,
      emptyStepLabel: l10n.route_stepEmpty,
      forceRefresh: forceRefresh,
    );

    if (!mounted || seq != _requestSeq) return;

    switch (outcome) {
      case RouteDirectionsLoadSuccess(:final result):
        _lastSuccessByMode[result.request.mode] = result;
        setState(() {
          _loading = false;
          _failure = null;
          _currentResult = result;
          _tabDurationByMode[_mode] =
              formatRouteDurationLine(l10n, result.duration);
        });
        _applyMapRoutePreview(result);
      case final RouteDirectionsLoadFailure failure:
        setState(() {
          _loading = false;
          _failure = failure;
          _currentResult = null;
        });
        final cached = _lastSuccessByMode[_mode];
        if (cached != null) {
          _applyMapRoutePreview(cached, fitCamera: false);
        } else {
          _clearMapRoutePreview();
        }
    }
  }

  Future<void> _onRetry() => _loadRoutePreview(forceRefresh: true);

  Future<void> _onStartNavigation() async {
    await _openExternalMaps();
  }

  Future<void> _openExternalMaps() async {
    final args = widget.routeArgs;
    if (args == null) return;
    final dest = args.mapPlace.latLng;
    await launchRouteInExternalMaps(
      originLatitude: args.originLatitude,
      originLongitude: args.originLongitude,
      destinationLatitude: dest.latitude,
      destinationLongitude: dest.longitude,
      mode: _mode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final transitAvailable = ref.watch(transitDirectionsPortProvider) != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _popSheetStack();
        }
      },
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: widget.scrollController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RouteHeader(
                mode: _mode,
                onPop: _popSheetStack,
              ),
              RouteModeTabs(
                currentMode: _mode,
                onModeSelected: _onModeSelected,
                transitAvailable: transitAvailable,
                tabDurationByMode: _tabDurationByMode,
              ),
              if (_failure != null)
                RouteErrorPanel(
                  loading: _loading,
                  mode: _mode,
                  failure: _failure,
                  onRetry: _onRetry,
                  onModeSelected: _onModeSelected,
                  onOpenExternalMaps: _openExternalMaps,
                ),
              if (widget.routeArgs != null)
                RouteWeatherBanner(
                  latitude: widget.routeArgs!.mapPlace.latLng.latitude,
                  longitude: widget.routeArgs!.mapPlace.latLng.longitude,
                ),
              RouteSummary(
                loading: _loading,
                currentResult: _currentResult,
                failure: _failure,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: RouteTimelineCard(
                  currentResult: _currentResult,
                  failure: _failure,
                ),
              ),
              RouteBottomActions(
                loading: _loading,
                currentResult: _currentResult,
                mode: _mode,
                onStartNavigation: _onStartNavigation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
