import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:cluemap/features/map/state_map.dart';

bool _isScaleBarVisible = false;

Future<void> setScaleBarVisibility(MapboxMap mapboxMap,
    {required bool visible}) async {
  if (_isScaleBarVisible == visible) return;
  _isScaleBarVisible = visible;
  await mapboxMap.scaleBar.updateSettings(ScaleBarSettings(enabled: visible));
}

// -----------------------------------------------------------------------------
// 地図の初期化：権限、現在地、Puck (file_system: operation/map_initializer.dart)
// -----------------------------------------------------------------------------

/// 位置情報が許可されているときだけ、現在地 Puck と初期カメラを適用する。
/// 起動時の [initializeMap] と、後から許可されたときのモーダル完了後の両方から呼ぶ。
Future<void> applyMapLocationPuckAndCameraIfPermitted(
  ProviderContainer container,
  BuildContext context,
  MapboxMap mapboxMap,
) async {
  final status = await Permission.locationWhenInUse.status;
  if (!context.mounted) return;
  if (!status.isGranted) return;

  await mapboxMap.location.updateSettings(
    LocationComponentSettings(
      enabled: true,
      puckBearing: PuckBearing.HEADING,
      puckBearingEnabled: true,
      locationPuck: LocationPuck(
        locationPuck2D: LocationPuck2D(
          topImage: (await rootBundle.load('assets/images/puck_main.png'))
              .buffer
              .asUint8List(),
          bearingImage:
              (await rootBundle.load('assets/images/puck_bearing.png'))
                  .buffer
                  .asUint8List(),
          shadowImage: (await rootBundle.load('assets/images/puck_shadow.png'))
              .buffer
              .asUint8List(),
          scaleExpression: "1.62",
        ),
      ),
    ),
  );
  if (!context.mounted) return;

  try {
    final lastPosition = await geo.Geolocator.getLastKnownPosition();
    if (!context.mounted) return;
    if (lastPosition != null) {
      await mapboxMap.setCamera(CameraOptions(
        center: Point(
          coordinates:
              Position(lastPosition.longitude, lastPosition.latitude),
        ),
        zoom: 14.0,
      ));
      container.read(isMapLoadingProvider.notifier).state = false;
    }

    final currentPosition = await geo.Geolocator.getCurrentPosition();
    if (!context.mounted) return;
    await mapboxMap.flyTo(
      CameraOptions(
        center: Point(
          coordinates: Position(
            currentPosition.longitude,
            currentPosition.latitude,
          ),
        ),
        zoom: 15.0,
      ),
      MapAnimationOptions(duration: 1000),
    );
  } catch (_) {
  } finally {
    container.read(isMapLoadingProvider.notifier).state = false;
  }
}

/// 地図生成時の初期化処理を実行する。
/// OS の位置情報ダイアログはここでは出さず、[Permission.locationWhenInUse.status] のみ参照する。
///
/// [container]: [WidgetRef] は親が dispose すると `await` 後に使えないため、
/// [ProviderScope.containerOf] で取得した [ProviderContainer] を渡す。
///
/// [context]: Mapbox のネイティブ呼び出しは画面破棄後に channel-error になり得るため、
/// 長い `await` の後は [BuildContext.mounted] を見てスキップする。
Future<void> initializeMap(
  ProviderContainer container,
  BuildContext context,
  MapboxMap mapboxMap, {
  required double topSafeArea,
  required double bottomPadding,
  required double bottomSafeInset,
  required bool isIOS,
}) async {
  // 0. Map インスタンスを即保存（イベントリスナーから参照可能にする）
  container.read(mapboxMapProvider.notifier).state = mapboxMap;

  double initialTopMargin = topSafeArea + kBaseMargin;
  if (isIOS) {
    initialTopMargin -= topSafeArea;
  }

  // 1. スケールバーを即座に非表示化（初期ロード中のデフォルト表示を防ぐ）
  _isScaleBarVisible = false;
  await mapboxMap.scaleBar.updateSettings(
    ScaleBarSettings(
      enabled: false,
      position: OrnamentPosition.TOP_LEFT,
      marginTop: initialTopMargin,
      marginLeft: 16,
      isMetricUnits: true,
      refreshInterval: 100,
      showTextBorder: true,
      borderWidth: 1.2,
      textColor: 0xFF7F8A8A,
      primaryColor: 0xFF7F8A8A,
      secondaryColor: 0xFFFCFCFC,
    ),
  );

  // 2. ロゴと Attribution の位置（BottomNavigationBar に被らないように）
  final effectiveBottomPadding = isIOS ? bottomSafeInset + 45.0 : bottomPadding;

  await mapboxMap.logo.updateSettings(
    LogoSettings(
      marginBottom: effectiveBottomPadding + kBaseMargin,
      marginLeft: kBaseMargin,
    ),
  );
  await mapboxMap.attribution.updateSettings(
    AttributionSettings(
      marginBottom: effectiveBottomPadding + kBaseMargin,
      marginRight: kBaseMargin,
    ),
  );

  // 位置情報はリクエストせず、既に許可されていれば Puck / カメラを適用
  final permissionStatus = await Permission.locationWhenInUse.status;
  if (!context.mounted) return;

  if (permissionStatus.isGranted) {
    await applyMapLocationPuckAndCameraIfPermitted(
      container,
      context,
      mapboxMap,
    );
  } else {
    container.read(isMapLoadingProvider.notifier).state = false;
  }

  if (!context.mounted) return;

  // 3. コンパスは非表示
  mapboxMap.compass.updateSettings(CompassSettings(enabled: false));

  if (!context.mounted) return;

  // 4. アノテーションマネージャー（ピン表示用）の初期化
  final annotationManager =
      await mapboxMap.annotations.createPointAnnotationManager();
  if (!context.mounted) return;
  container.read(pointAnnotationManagerProvider.notifier).state =
      annotationManager;
}
