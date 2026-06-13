import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

const int _kMaxAvatarRasterSide = 1024;

/// Reads [sourcePath], crops to a centered square, applies a circular crop with
/// antialiasing, composites edge pixels onto [cornerColor] for JPEG, and writes
/// a new temporary JPEG file.
///
/// Returns null on decode/IO failure.
Future<String?> writeCircleCroppedAvatarJpeg(
  String sourcePath, {
  required Color cornerColor,
  int quality = 88,
}) async {
  try {
    final bytes = await File(sourcePath).readAsBytes();
    var image = img.decodeImage(bytes);
    if (image == null) return null;

    image = image.frames.first;

    if (image.width != image.height) {
      final side = math.min(image.width, image.height);
      final ox = (image.width - side) ~/ 2;
      final oy = (image.height - side) ~/ 2;
      image = img.copyCrop(image, x: ox, y: oy, width: side, height: side);
    }

    final side = image.width;
    if (side > _kMaxAvatarRasterSide) {
      image = img.copyResize(
        image,
        width: _kMaxAvatarRasterSide,
        height: _kMaxAvatarRasterSide,
        interpolation: img.Interpolation.average,
      );
    }

    image.backgroundColor = img.ColorRgb8(
      _channel255(cornerColor.r),
      _channel255(cornerColor.g),
      _channel255(cornerColor.b),
    );

    final circled = img.copyCropCircle(image, antialias: true);
    _flattenAlphaOnColor(circled, cornerColor);

    final jpeg = img.encodeJpg(circled, quality: quality);
    final dir = await getTemporaryDirectory();
    final outPath = p.join(dir.path, 'avatar_circle_${const Uuid().v4()}.jpg');
    await File(outPath).writeAsBytes(jpeg, flush: true);
    return outPath;
  } catch (_) {
    return null;
  }
}

int _channel255(double channel) =>
    (channel * 255.0).round().clamp(0, 255);

void _flattenAlphaOnColor(img.Image im, Color c) {
  final cr = _channel255(c.r);
  final cg = _channel255(c.g);
  final cb = _channel255(c.b);
  for (var y = 0; y < im.height; y++) {
    for (var x = 0; x < im.width; x++) {
      final p = im.getPixel(x, y);
      final a = p.a / 255.0;
      if (a >= 0.999) continue;
      final r = (p.r * a + cr * (1.0 - a)).round().clamp(0, 255);
      final g = (p.g * a + cg * (1.0 - a)).round().clamp(0, 255);
      final b = (p.b * a + cb * (1.0 - a)).round().clamp(0, 255);
      im.setPixelRgba(x, y, r, g, b, 255);
    }
  }
}
