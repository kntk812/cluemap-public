import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class PageCamera extends ConsumerStatefulWidget {
  const PageCamera({super.key});

  @override
  ConsumerState<PageCamera> createState() => _PageCameraState();
}

class _PageCameraState extends ConsumerState<PageCamera> {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  List<CameraDescription> _cameras = [];

  // 現在選択されているカメラのインデックス (0: 背面, 1: 前面 が一般的)
  int _selectedCameraIndex = 0;

  // 現在のフラッシュモード
  FlashMode _flashMode = FlashMode.off;

  // 撮影処理中かどうか（連打防止用）
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    // 全画面表示の設定
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    // カメラのセットアップ開始
    _setupCamera();
  }

  // 利用可能なカメラを取得して初期化
  Future<void> _setupCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        // 最初は背面カメラ（通常index 0）で初期化
        _selectedCameraIndex = 0;
        await _initCameraController(_cameras[_selectedCameraIndex]);
      } else {
        debugPrint("カメラが見つかりませんでした");
      }
    } catch (e) {
      debugPrint("カメラ取得エラー: $e");
    }
  }

  // 指定されたカメラでコントローラーを初期化する共通処理
  Future<void> _initCameraController(
      CameraDescription cameraDescription) async {
    // 既存のコントローラーがあれば破棄
    if (_controller != null) {
      await _controller!.dispose();
    }

    // 新しいコントローラーを作成
    _controller = CameraController(
      cameraDescription,
      ResolutionPreset.max, // 最高画質
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await _controller!.initialize();
      // フラッシュの初期値を設定
      await _controller!.setFlashMode(_flashMode);

      if (!mounted) return;
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("カメラ初期化エラー: $e");
    }
  }

  // カメラ切り替え処理
  Future<void> _onSwitchCamera() async {
    if (_cameras.length < 2) return; // 切り替えるカメラがない場合は何もしない

    setState(() {
      _isCameraInitialized = false;
      // インデックスを循環させる (0 -> 1 -> 0 ...)
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });

    await _initCameraController(_cameras[_selectedCameraIndex]);
  }

  // フラッシュ切り替え処理
  Future<void> _onToggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    // オフ -> 自動 -> トーチ(常時点灯) -> オフ... の順で切り替え
    FlashMode newMode;
    if (_flashMode == FlashMode.off) {
      newMode = FlashMode.auto;
    } else if (_flashMode == FlashMode.auto) {
      newMode = FlashMode.torch;
    } else {
      newMode = FlashMode.off;
    }

    try {
      await _controller!.setFlashMode(newMode);
      setState(() {
        _flashMode = newMode;
      });
    } catch (e) {
      debugPrint("フラッシュ設定エラー: $e");
      // インカメなどフラッシュ非対応の場合のエラーハンドリング
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.image_flashNotSupported)),
      );
    }
  }

  // 撮影処理
  Future<void> _onTakePicture() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _isTakingPicture) {
      return;
    }

    setState(() {
      _isTakingPicture = true;
    });

    try {
      // 撮影実行（path ベースで管理）
      final XFile file = await _controller!.takePicture();
      if (!mounted) return;
      final multiImageFile = MultiImageFile.fromCameraPath(file.path);
      context.pop(multiImageFile);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.image_errorCapture(e.toString())),
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // フラッシュアイコンの見た目を状態に応じて返すヘルパー
  IconData _getFlashIcon() {
    switch (_flashMode) {
      case FlashMode.off:
        return Symbols.flash_off_rounded;
      case FlashMode.auto:
        return Symbols.flash_auto_rounded;
      case FlashMode.torch:
        return Symbols.flash_on_rounded;
      default:
        return Symbols.flash_off_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double rectWidth = size.width * 0.8;
    final double rectHeight = rectWidth * 1.3;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: _isCameraInitialized
          ? Stack(
              children: [
                // カメラプレビュー
                SizedBox(
                  width: size.width,
                  height: size.height,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller!.value.previewSize!.height,
                      height: _controller!.value.previewSize!.width,
                      child: CameraPreview(_controller!),
                    ),
                  ),
                ),

                // 中央のターゲット枠
                Center(
                  child: CustomPaint(
                    foregroundPainter: CornerBorderPainter(),
                    child: SizedBox(
                      width: rectWidth,
                      height: rectHeight,
                    ),
                  ),
                ),

                // 上部ヘッダー
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 16.0),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ClipOval(
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.op15,
                                    border: Border.all(
                                      color: Colors.white.op20,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: () => context.pop(),
                                    icon: const Icon(
                                      Symbols.close_rounded,
                                      fill: 1,
                                      weight: 700,
                                      opticalSize: 48,
                                      size: 32,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 下部コントロール
                Positioned(
                  bottom: 48,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Flash Button
                        ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              width: 56,
                              height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.op15,
                                    border: Border.all(
                                      color: Colors.white.op20,
                                      width: 0.5,
                                    ),
                                  ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                onPressed: _onToggleFlash,
                                icon: Icon(_getFlashIcon(),
                                    weight: 500,
                                    grade: 200,
                                    color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                        ),

                        // Shutter Button
                        GestureDetector(
                          onTap: _onTakePicture,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              color: Colors.transparent,
                            ),
                            child: _isTakingPicture
                                ? const Padding(
                                    padding: EdgeInsets.all(20.0),
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 6),
                                  )
                                : Container(
                                    margin: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        // Switch Camera Button
                        ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              width: 56,
                              height: 56,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.op15,
                                    border: Border.all(
                                      color: Colors.white.op20,
                                      width: 0.5,
                                    ),
                                  ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                onPressed: _onSwitchCamera,
                                icon: const Icon(Symbols.cached_rounded,
                                    weight: 700,
                                    grade: 200,
                                    color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(
                  color: Colors.white, strokeWidth: 6),
            ),
    );
  }
}

// CornerBorderPainter はそのまま変更なし
class CornerBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double cornerRadius = 24.0;
    final double straightLength = 20.0;
    const double pi = 3.1415926535897932;
    const double halfPi = pi / 2;

    // 左上
    Rect topLeftRect = Rect.fromLTWH(0, 0, cornerRadius * 2, cornerRadius * 2);
    canvas.drawArc(topLeftRect, pi, halfPi, false, paint);
    canvas.drawLine(Offset(0, cornerRadius),
        Offset(0, cornerRadius + straightLength), paint);
    canvas.drawLine(Offset(cornerRadius, 0),
        Offset(cornerRadius + straightLength, 0), paint);

    // 右上
    Rect topRightRect = Rect.fromLTWH(
        size.width - cornerRadius * 2, 0, cornerRadius * 2, cornerRadius * 2);
    canvas.drawArc(topRightRect, -halfPi, halfPi, false, paint);
    canvas.drawLine(Offset(size.width, cornerRadius),
        Offset(size.width, cornerRadius + straightLength), paint);
    canvas.drawLine(Offset(size.width - cornerRadius, 0),
        Offset(size.width - cornerRadius - straightLength, 0), paint);

    // 左下
    Rect bottomLeftRect = Rect.fromLTWH(
        0, size.height - cornerRadius * 2, cornerRadius * 2, cornerRadius * 2);
    canvas.drawArc(bottomLeftRect, halfPi, halfPi, false, paint);
    canvas.drawLine(Offset(0, size.height - cornerRadius),
        Offset(0, size.height - cornerRadius - straightLength), paint);
    canvas.drawLine(Offset(cornerRadius, size.height),
        Offset(cornerRadius + straightLength, size.height), paint);

    // 右下
    Rect bottomRightRect = Rect.fromLTWH(size.width - cornerRadius * 2,
        size.height - cornerRadius * 2, cornerRadius * 2, cornerRadius * 2);
    canvas.drawArc(bottomRightRect, 0, halfPi, false, paint);
    canvas.drawLine(Offset(size.width, size.height - cornerRadius),
        Offset(size.width, size.height - cornerRadius - straightLength), paint);
    canvas.drawLine(Offset(size.width - cornerRadius, size.height),
        Offset(size.width - cornerRadius - straightLength, size.height), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
