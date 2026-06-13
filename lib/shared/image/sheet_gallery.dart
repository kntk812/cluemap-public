import 'package:image_picker/image_picker.dart';

import 'package:cluemap/shared/image/class_multi_image_file.dart';

/// Picks a single image from the device gallery (system picker).
///
/// Returns null if the user cancels or on error.
Future<MultiImageFile?> openGallerySingleImage() async {
  final picker = ImagePicker();
  final xFile = await picker.pickImage(source: ImageSource.gallery);
  if (xFile == null) return null;
  return MultiImageFile.fromCameraPath(xFile.path);
}

/// Picks one or more images from the device gallery.
/// Returns [List<MultiImageFile>] on success (may be empty if user selects nothing),
/// or null if cancelled or on error.
/// TODO: Replace this system gallery picker with a custom modal implementation (e.g., using photo_manager) in the future.
Future<List<MultiImageFile>?> openGallery() async {
  final picker = ImagePicker();
  final xFiles = await picker.pickMultiImage();
  if (xFiles.isEmpty) return null;
  return xFiles
      .map((x) => MultiImageFile.fromCameraPath(x.path))
      .toList();
}
