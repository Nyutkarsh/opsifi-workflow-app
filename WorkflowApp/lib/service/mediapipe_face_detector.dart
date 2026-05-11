import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Simplified MediaPipe-style face detector using blaze_face_short_range.tflite
/// This is a basic implementation - for production, use the improved FaceDetectorService
/// which has been enhanced to match Android cropping behavior
class MediaPipeFaceDetector {
  static const int _inputSize = 128; // BlazeFace input size
  static const double _minConfidence = 0.5;

  Interpreter? _interpreter;
  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    if (_interpreter != null) return;
    try {
      final options = InterpreterOptions()..threads = 2;
      _interpreter = await Interpreter.fromAsset(
        'assets/blaze_face_short_range.tflite',
        options: options,
      );
      print('✅ MediaPipe BlazeFace model loaded');
    } catch (e) {
      print('❌ Failed to load BlazeFace model: $e');
    }
  }

  /// Get single cropped face from image (simplified implementation)
  /// For production use, recommend using the enhanced FaceDetectorService instead
  Future<img.Image?> getCroppedFace(img.Image bitmap) async {
    if (_interpreter == null) {
      print('❌ BlazeFace interpreter not loaded');
      return null;
    }

    // For now, return a simple center crop as placeholder
    // This is a simplified implementation - full BlazeFace requires complex anchor decoding
    print(
        '⚠️ MediaPipe implementation is simplified. Using center crop as fallback.');

    final size =
        (bitmap.width < bitmap.height ? bitmap.width : bitmap.height) * 0.6;
    final centerX = bitmap.width ~/ 2;
    final centerY = bitmap.height ~/ 2;
    final left =
        (centerX - size / 2).toInt().clamp(0, bitmap.width - size.toInt());
    final top =
        (centerY - size / 2).toInt().clamp(0, bitmap.height - size.toInt());

    try {
      return img.copyCrop(bitmap,
          x: left,
          y: top,
          width: size.toInt().clamp(1, bitmap.width - left),
          height: size.toInt().clamp(1, bitmap.height - top));
    } catch (e) {
      print('❌ BlazeFace crop error: $e');
      return null;
    }
  }

  /// Get all cropped faces (simplified - returns single center crop)
  Future<List<img.Image>> getAllCroppedFaces(img.Image bitmap) async {
    final face = await getCroppedFace(bitmap);
    return face != null ? [face] : <img.Image>[];
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}

/// Simplified face detection result
class FaceDetection {
  final int left, top, right, bottom;
  final double confidence;

  FaceDetection({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.confidence,
  });

  int get width => right - left;
  int get height => bottom - top;

  @override
  String toString() =>
      'Face(${left},${top},${right},${bottom}) conf=${confidence.toStringAsFixed(2)}';
}
