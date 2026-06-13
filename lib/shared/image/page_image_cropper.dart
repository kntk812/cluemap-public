import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// A custom image cropping page built with Flutter UI.
/// Returns the cropped image as [Uint8List] if successful.
class PageImageCropper extends StatefulWidget {
  const PageImageCropper({
    super.key,
    required this.image,
  });

  final Uint8List image;

  @override
  State<PageImageCropper> createState() => _PageImageCropperState();
}

class _PageImageCropperState extends State<PageImageCropper> {
  final _controller = CropController();
  bool _isCropping = false;

  void _onCrop() {
    setState(() => _isCropping = true);
    _controller.crop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Android: edge / predictive back often fires while pinching the crop area.
    // Only the close (×) button dismisses; iOS keeps swipe-to-dismiss via canPop.
    final blockAndroidSystemBack =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return PopScope(
      canPop: !blockAndroidSystemBack && !_isCropping,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Symbols.close_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    TextButton(
                      onPressed: _isCropping ? null : _onCrop,
                      child: _isCropping
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              l10n.auth_createUser_birthdatePickerDone,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Crop(
                  image: widget.image,
                  controller: _controller,
                  onCropped: (result) {
                    if (!context.mounted) return;
                    switch (result) {
                      case CropSuccess(:final croppedImage):
                        Navigator.of(context).pop(croppedImage);
                      case CropFailure():
                        setState(() => _isCropping = false);
                    }
                  },
                  aspectRatio: 1 / 1,
                  maskColor: Colors.black.withValues(alpha: 0.8),
                  baseColor: Colors.black,
                  radius: 0, // We simulate circle with the overlay
                  interactive: true,
                  overlayBuilder: (context, rect) {
                    return IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
