import 'package:flutter/material.dart';
import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

/// Full-page or modal for previewing/annotating images before send.
/// Used by [ChatBubble] and [InputArea] when adding descriptions to images.
class PageImagePreview extends StatelessWidget {
  const PageImagePreview({
    super.key,
    required this.imageFiles,
    this.onDescriptionsChanged,
  });

  final List<MultiImageFile> imageFiles;
  final void Function(int index, String description)? onDescriptionsChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.image_preview)),
      body: ListView.builder(
        itemCount: imageFiles.length,
        itemBuilder: (context, index) {
          final file = imageFiles[index];
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ImageFromMultiImageFile(
                  image: file,
                  fit: BoxFit.contain,
                  height: 200,
                ),
                if (onDescriptionsChanged != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: l10n.image_addDescription,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => onDescriptionsChanged!(index, v),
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
