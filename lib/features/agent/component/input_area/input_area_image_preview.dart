import 'package:flutter/material.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// Horizontal list of image thumbnails with remove buttons.
/// Used above the text field in [InputArea].
class InputAreaImagePreview extends StatelessWidget {
  const InputAreaImagePreview({
    super.key,
    required this.imageFiles,
    required this.onRemoved,
    this.onTap,
  });

  final List<MultiImageFile> imageFiles;
  final ValueChanged<int> onRemoved;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    if (imageFiles.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 88,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        scrollDirection: Axis.horizontal,
        itemCount: imageFiles.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () => onTap?.call(index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ImageFromMultiImageFile(
                      image: imageFiles[index],
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: GestureDetector(
                    onTap: () => onRemoved(index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.op50,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
