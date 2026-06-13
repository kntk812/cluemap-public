import 'package:flutter/material.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/shared/image/permission_camera.dart';
import 'package:cluemap/shared/image/sheet_gallery.dart';

/// Pick an image from the camera and call [onPicked] if selected.
Future<void> pickImageFromCamera(
  BuildContext context, {
  required void Function(MultiImageFile) onPicked,
}) async {
  final result = await openCamera(context);
  if (result != null) {
    onPicked(result);
  }
}

/// Pick one or more images from the gallery and call [onPicked] with the selected images.
Future<void> pickImageFromGallery({
  required void Function(List<MultiImageFile>) onPicked,
}) async {
  final result = await openGallery();
  if (result != null && result.isNotEmpty) {
    onPicked(result);
  }
}

/// Pick a single gallery image and call [onPicked] if selected.
Future<void> pickSingleImageFromGallery({
  required void Function(MultiImageFile) onPicked,
}) async {
  final result = await openGallerySingleImage();
  if (result != null) {
    onPicked(result);
  }
}