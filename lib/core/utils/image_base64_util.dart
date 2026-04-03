import "dart:convert";
import "dart:io";

import "package:image/image.dart" as img;

enum SquareStrategy {
  fitPad,
  centerCrop,
}

class ImageBase64Util {
  static const int _maxBase64TextBytes = 64 * 1024;

  static Future<String> toBase64ForServer({
    required File file,
    int maxSide = 340,
    SquareStrategy squareStrategy = SquareStrategy.fitPad,
    int padColorR = 255,
    int padColorG = 255,
    int padColorB = 255,
  }) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw Exception("이미지를 디코딩할 수 없습니다.");
    }

    final opaque = _removeAlpha(decoded);

    final squared = squareStrategy == SquareStrategy.centerCrop
        ? _centerCropSquare(src: opaque, maxSide: maxSide)
        : _padFitSquare(
            src: opaque,
            maxSide: maxSide,
            padColor: img.ColorRgb8(padColorR, padColorG, padColorB),
          );

    var current = squared;
    var quality = 92;

    while (true) {
      final jpg = img.encodeJpg(current, quality: quality);
      final b64 = base64Encode(jpg);

      if (b64.length <= _maxBase64TextBytes) {
        return b64;
      }

      if (quality > 40) {
        quality -= 8;
        continue;
      }

      final nextW = (current.width * 0.85).round();
      final nextH = (current.height * 0.85).round();
      if (nextW < 120 || nextH < 120) {
        return b64;
      }

      current = img.copyResize(
        current,
        width: nextW,
        height: nextH,
        interpolation: img.Interpolation.average,
      );
      quality = 80;
    }
  }

  static img.Image _removeAlpha(img.Image src) {
    if (src.numChannels < 4) return src;
    final out = img.Image(width: src.width, height: src.height);
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final p = src.getPixel(x, y);
        out.setPixelRgb(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt());
      }
    }
    return out;
  }

  static img.Image _centerCropSquare({
    required img.Image src,
    required int maxSide,
  }) {
    final resized = _resizeToCover(src, maxSide);

    final x = ((resized.width - maxSide) / 2).round();
    final y = ((resized.height - maxSide) / 2).round();

    return img.copyCrop(
      resized,
      x: x < 0 ? 0 : x,
      y: y < 0 ? 0 : y,
      width: maxSide,
      height: maxSide,
    );
  }

  static img.Image _resizeToCover(img.Image src, int target) {
    final w = src.width;
    final h = src.height;

    if (w == target && h == target) return src;

    final scale = (w < h) ? (target / w) : (target / h);
    final newW = (w * scale).round();
    final newH = (h * scale).round();

    return img.copyResize(
      src,
      width: newW,
      height: newH,
      interpolation: img.Interpolation.average,
    );
  }

  static img.Image _padFitSquare({
    required img.Image src,
    required int maxSide,
    required img.ColorRgb8 padColor,
  }) {
    final fitted = _resizeToFit(src, maxSide);

    final canvas = img.Image(width: maxSide, height: maxSide);
    img.fill(canvas, color: padColor);

    final left = ((maxSide - fitted.width) / 2).round();
    final top = ((maxSide - fitted.height) / 2).round();

    img.compositeImage(canvas, fitted, dstX: left, dstY: top);
    return canvas;
  }

  static img.Image _resizeToFit(img.Image src, int maxSide) {
    final w = src.width;
    final h = src.height;

    if (w <= maxSide && h <= maxSide) return src;

    final scale = (w > h) ? (maxSide / w) : (maxSide / h);
    final newW = (w * scale).round();
    final newH = (h * scale).round();

    return img.copyResize(
      src,
      width: newW,
      height: newH,
      interpolation: img.Interpolation.average,
    );
  }
}
