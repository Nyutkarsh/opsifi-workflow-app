import 'dart:math';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// FaceNet-512 embedding model — identical logic to the Kotlin FaceNetModel.
class FaceNetModel {
  static const int imgSize = 160;
  static const int embeddingDim = 512;
  static const double matchThreshold = 0.65;

  Interpreter? _interpreter;
  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    if (_interpreter != null) return;
    try {
      final options = InterpreterOptions()..threads = 4;
      _interpreter = await Interpreter.fromAsset(
        'assets/facenet_512.tflite',
        options: options,
      );
      print('✅ FaceNet-512 model loaded');
    } catch (e) {
      print('❌ Failed to load FaceNet model: $e');
    }
  }

  /// Generate a 512-dim embedding for the given face crop.
  List<double>? getFaceEmbedding(img.Image faceImage) {
    if (_interpreter == null) {
      print('❌ FaceNet interpreter not initialised');
      return null;
    }
    try {
      final resized =
          img.copyResize(faceImage, width: imgSize, height: imgSize);
      final input = _toStandardisedInput(resized);
      final output =
          List.generate(1, (_) => List<double>.filled(embeddingDim, 0.0));
      _interpreter!.run(input, output);
      return output[0];
    } catch (e) {
      print('❌ Error generating embedding: $e');
      return null;
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  /// Build [1, 160, 160, 3] float input with per-image standardisation.
  List<List<List<List<double>>>> _toStandardisedInput(img.Image image) {
    final pixels = Float32List(imgSize * imgSize * 3);
    int idx = 0;
    for (int y = 0; y < imgSize; y++) {
      for (int x = 0; x < imgSize; x++) {
        final p = image.getPixel(x, y);
        pixels[idx++] = p.r.toDouble();
        pixels[idx++] = p.g.toDouble();
        pixels[idx++] = p.b.toDouble();
      }
    }

    // Standardise (exact same as Kotlin StandardizeOp)
    double mean = 0.0;
    for (final v in pixels) mean += v;
    mean /= pixels.length;

    double sumSquaredDiff = 0.0;
    for (final v in pixels) {
      final diff = v - mean;
      sumSquaredDiff += diff * diff;
    }
    double std = sqrt(sumSquaredDiff / pixels.length);

    // Apply minimum std threshold (same as Android)
    final minStd = 1.0 / sqrt(pixels.length.toDouble());
    std = std > minStd ? std : minStd;

    for (int i = 0; i < pixels.length; i++) {
      pixels[i] = (pixels[i] - mean) / std;
    }

    // Reshape to [1, 160, 160, 3]
    return List.generate(
      1,
      (_) => List.generate(
        imgSize,
        (y) => List.generate(
          imgSize,
          (x) => List.generate(
            3,
            (c) => pixels[(y * imgSize + x) * 3 + c],
          ),
        ),
      ),
    );
  }

  // ── Static helpers ───────────────────────────────────────────────────────────

  /// Cosine similarity between two 512-dim embeddings.
  static double cosineSimilarity(List<double> e1, List<double> e2) {
    if (e1.length != e2.length) return 0.0;
    double dot = 0.0, mag1 = 0.0, mag2 = 0.0;
    for (int i = 0; i < e1.length; i++) {
      dot += e1[i] * e2[i];
      mag1 += e1[i] * e1[i];
      mag2 += e2[i] * e2[i];
    }
    mag1 = sqrt(mag1);
    mag2 = sqrt(mag2);
    if (mag1 == 0.0 || mag2 == 0.0) return 0.0;
    return dot / (mag1 * mag2);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
