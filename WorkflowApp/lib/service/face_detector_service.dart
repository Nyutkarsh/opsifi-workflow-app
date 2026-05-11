import 'dart:io';
import 'dart:ui' show Rect;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Wraps Google ML Kit Face Detection.
/// Mirrors Kotlin's MediaPipeFaceDetector — fast, on-device, no internet needed.
class FaceDetectorService {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      minFaceSize: 0.1,
    ),
  );

  /// Returns a cropped face bitmap from [bitmap], or null if no face found.
  /// Updated to match Android MediaPipe cropping behavior exactly
  Future<img.Image?> getCroppedFace(img.Image bitmap) async {
    final faces = await _detectFaces(bitmap);
    if (faces.isEmpty) {
      print('🔍 No faces detected in image ${bitmap.width}x${bitmap.height}');
      return null;
    }

    // Use first face (same as Android MediaPipe getCroppedFace)
    final face = faces.first;
    final boundingBox = face.boundingBox;

    print(
        '🔍 Face detected at (${boundingBox.left.toInt()}, ${boundingBox.top.toInt()}) size ${boundingBox.width.toInt()}x${boundingBox.height.toInt()}');

    return _cropFaceExact(bitmap, boundingBox);
  }

  /// Returns all cropped face bitmaps found in [bitmap].
  Future<List<img.Image>> getAllCroppedFaces(img.Image bitmap) async {
    final faces = await _detectFaces(bitmap);
    final crops = <img.Image>[];
    for (final face in faces) {
      final crop = _cropFaceExact(bitmap, face.boundingBox);
      if (crop != null) crops.add(crop);
    }
    return crops;
  }

  /// Detect faces from an image file path directly (faster — no temp file).
  Future<img.Image?> getCroppedFaceFromFile(String filePath) async {
    try {
      final inputImage = InputImage.fromFilePath(filePath);
      final faces = await _faceDetector.processImage(inputImage);
      if (faces.isEmpty) return null;

      final bytes = await File(filePath).readAsBytes();
      final bitmap = img.decodeImage(bytes);
      if (bitmap == null) return null;
      return _cropFaceExact(bitmap, faces.first.boundingBox);
    } catch (e) {
      print('❌ FaceDetector error: $e');
      return null;
    }
  }

  // ── Private ──────────────────────────────────────────────────────────────────

  Future<List<Face>> _detectFaces(img.Image bitmap) async {
    // ML Kit needs a file or bytes; write to a temp JPEG for reliability.
    final tempDir = await getTemporaryDirectory();
    final tempFile =
        File('${tempDir.path}/fd_${DateTime.now().millisecondsSinceEpoch}.jpg');
    try {
      await tempFile.writeAsBytes(img.encodeJpg(bitmap, quality: 85));
      final inputImage = InputImage.fromFilePath(tempFile.path);
      return await _faceDetector.processImage(inputImage);
    } catch (e) {
      print('❌ FaceDetector error: $e');
      return [];
    } finally {
      if (tempFile.existsSync()) tempFile.deleteSync();
    }
  }

  /// Crop face from bitmap using exact Android MediaPipe behavior
  /// Validates bounds and ensures positive dimensions (mirrors Android isValidRect)
  img.Image? _cropFaceExact(img.Image bitmap, Rect boundingBox) {
    final int left = boundingBox.left.toInt().clamp(0, bitmap.width - 1);
    final int top = boundingBox.top.toInt().clamp(0, bitmap.height - 1);
    final int right = boundingBox.right.toInt().clamp(left + 1, bitmap.width);
    final int bottom = boundingBox.bottom.toInt().clamp(top + 1, bitmap.height);

    final int width = right - left;
    final int height = bottom - top;

    // Same validation as Android MediaPipe isValidRect
    if (left < 0 ||
        top < 0 ||
        right > bitmap.width ||
        bottom > bitmap.height ||
        width <= 0 ||
        height <= 0) {
      print(
          '❌ Invalid face bounds: (${left},${top},${right},${bottom}) in ${bitmap.width}x${bitmap.height}');
      return null;
    }

    try {
      final cropped =
          img.copyCrop(bitmap, x: left, y: top, width: width, height: height);
      print(
          '✅ Cropped face: ${width}x${height} from ${bitmap.width}x${bitmap.height}');
      return cropped;
    } catch (e) {
      print('❌ Face crop error: $e');
      return null;
    }
  }

  void close() {
    _faceDetector.close();
  }
}
