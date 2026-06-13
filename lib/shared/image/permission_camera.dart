import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cluemap/shared/page_router.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:cluemap/shared/image/class_multi_image_file.dart';

Future<MultiImageFile?> openCamera(BuildContext context) async {
  // get the current permission status
  var status = await Permission.camera.status;

  // if the permission is denied (first time or previously denied)
  if (status.isDenied) {
    status = await Permission.camera.request();
  }

  if (status.isPermanentlyDenied || status.isRestricted) {
    debugPrint("カメラの許可が拒否されています。設定画面へ誘導します。");
    if (!context.mounted) return null;
    await openAppSettings();
    return null;
  }

  if (status.isGranted) {
    if (!context.mounted) return null;
    final result = await context.push(AppRoutes.camera);
    debugPrint(
        "openCamera: result type = ${result.runtimeType}, value = $result");
    if (result is MultiImageFile) {
      debugPrint(
          "openCamera: MultiImageFile returned successfully, path = ${result.path}");
      return result;
    }
    debugPrint("openCamera: result is not MultiImageFile or is null");
    return null;
  }

  debugPrint("カメラの許可が得られませんでした。 (status: $status)");
  return null;
}
