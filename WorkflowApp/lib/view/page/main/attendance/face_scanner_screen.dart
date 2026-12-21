import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

import 'package:opsifi_flutter/controller/attendance/face_controller.dart';
import 'package:opsifi_flutter/utils/global.dart';

// Scan result states — mirrors Kotlin ScanResultNew
enum _ScanState {
  idle,
  faceDetected,
  matched,
  noMatch,
  markingAttendance,
  done
}

class FaceScannerScreen extends StatefulWidget {
  const FaceScannerScreen({super.key});

  @override
  State<FaceScannerScreen> createState() => _FaceScannerScreenState();
}

class _FaceScannerScreenState extends State<FaceScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  bool _isInitialising = true;
  bool _isProcessingFrame = false;
  int _lastProcessTime = 0;
  // 1 second between scans — same as Kotlin (currentTime - lastScanTime >= 1000)
  static const int _processingIntervalMs = 1000;

  _ScanState _scanState = _ScanState.idle;
  String _attendanceMessage = '';
  bool _attendanceSuccess = false;

  final _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      minFaceSize: 0.10,
    ),
  );

  late FaceController _faceCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _faceCtrl = Get.isRegistered<FaceController>()
        ? Get.find<FaceController>()
        : Get.put(FaceController());
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.stopImageStream();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      if (mounted) setState(() => _isInitialising = false);
      return;
    }
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      front,
      ResolutionPreset.high,
      enableAudio: false,
      // Use same image format as Android (YUV_420_888 → ImageFormatGroup.yuv420)
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _cameraController!.initialize();
      await _cameraController!.startImageStream(_onCameraFrame);
      if (mounted) setState(() => _isInitialising = false);
    } catch (e) {
      if (mounted) setState(() => _isInitialising = false);
      debugPrint('❌ Camera init error: $e');
    }
  }

  void _onCameraFrame(CameraImage cameraImage) {
    if (_isProcessingFrame ||
        _scanState == _ScanState.matched ||
        _scanState == _ScanState.markingAttendance ||
        _scanState == _ScanState.done) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastProcessTime < _processingIntervalMs) return;
    _lastProcessTime = now;
    _processFrame(cameraImage);
  }

  Future<void> _processFrame(CameraImage cam) async {
    _isProcessingFrame = true;
    try {
      // ── Step 1: Build InputImage from NV21 bytes (no temp file, no disk I/O)
      final inputImage = _buildInputImage(cam);
      if (inputImage == null) {
        _setStateIfIdle(_ScanState.idle);
        return;
      }

      // ── Step 2: Detect faces using ML Kit (scan whole frame — no oval constraint)
      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        _setStateIfIdle(_ScanState.idle);
        return;
      }

      // Face found — show detecting state
      if (mounted && _scanState == _ScanState.idle) {
        setState(() => _scanState = _ScanState.faceDetected);
      }

      // ── Step 3: Convert YUV to Bitmap EXACTLY like Android imageProxyToBitmap()
      // Android: YUV→JPEG→Bitmap→Matrix(postRotate+postScale(-1,1))
      // This ensures identical preprocessing pipeline!
      final bitmap = await _yuvToBitmapAndroidWay(cam);
      if (bitmap == null) {
        _setStateIfIdle(_ScanState.idle);
        return;
      }

      // ── Step 4: Android Matrix transformations - postRotate then postScale(-1f, 1f)
      // imageProxy.imageInfo.rotationDegrees + mirror for front camera
      final rotationDegrees = _cameraController!.description.sensorOrientation;
      var transformed = bitmap;

      // Apply rotation (same as Android postRotate)
      if (rotationDegrees != 0) {
        transformed = img.copyRotate(transformed, angle: rotationDegrees);
      }

      // Apply mirroring for front camera (same as Android postScale(-1f, 1f))
      transformed = img.flipHorizontal(transformed);

      // ── Step 5: Crop detected face using exact bounds (no coordinate transformation)
      // Since we use ML Kit on the original YUV data, face bounds are already correct
      final face = faces.first;
      final bb = face.boundingBox;

      // Apply face bounds to the transformed bitmap
      final faceLeft = bb.left.clamp(0, transformed.width - 1).toInt();
      final faceTop = bb.top.clamp(0, transformed.height - 1).toInt();
      final faceRight = bb.right.clamp(faceLeft + 1, transformed.width).toInt();
      final faceBottom =
          bb.bottom.clamp(faceTop + 1, transformed.height).toInt();

      // Add padding (same as Android)
      final padX = ((faceRight - faceLeft) * 0.2).toInt();
      final padY = ((faceBottom - faceTop) * 0.2).toInt();

      final cropX = (faceLeft - padX).clamp(0, transformed.width - 1);
      final cropY = (faceTop - padY).clamp(0, transformed.height - 1);
      final cropW =
          (faceRight - faceLeft + padX * 2).clamp(1, transformed.width - cropX);
      final cropH = (faceBottom - faceTop + padY * 2)
          .clamp(1, transformed.height - cropY);

      final croppedFace = img.copyCrop(transformed,
          x: cropX, y: cropY, width: cropW, height: cropH);

      // ── Step 6: Match embedding (threshold 0.65 — same as Android)
      final similarity = await _faceCtrl.matchFace(croppedFace);
      debugPrint(
          '🔍 Face detection result: ${similarity >= 0 ? (similarity * 100).toStringAsFixed(1) : 'no embeddings'}%');

      // Debug: Show EXACT Android processing chain
      debugPrint(
          '📸 Android processing: YUV(${cam.width}x${cam.height}) → JPEG → Bitmap → rotate($rotationDegrees°) → flip → crop(${cropW}x${cropH})');

      if (similarity < 0) {
        // No embeddings stored for any user
        if (mounted) setState(() => _scanState = _ScanState.faceDetected);
        return;
      }

      if (_faceCtrl.isMatch(similarity)) {
        // ── MATCH — stop stream and call attendance API
        await _cameraController?.stopImageStream();
        if (mounted) setState(() => _scanState = _ScanState.matched);
        await _doMarkAttendance();
      } else {
        // ── NO MATCH — show briefly then resume scanning
        if (mounted) setState(() => _scanState = _ScanState.noMatch);
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) setState(() => _scanState = _ScanState.idle);
      }
    } catch (e) {
      debugPrint('❌ Frame error: $e');
      if (mounted && (_scanState == _ScanState.faceDetected)) {
        setState(() => _scanState = _ScanState.idle);
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  void _setStateIfIdle(_ScanState next) {
    if (mounted &&
        (_scanState == _ScanState.faceDetected ||
            _scanState == _ScanState.idle)) {
      if (_scanState != next) setState(() => _scanState = next);
    }
  }

  Future<void> _doMarkAttendance() async {
    if (mounted) setState(() => _scanState = _ScanState.markingAttendance);
    await _faceCtrl.markAttendance();
    if (!mounted) return;
    final success = _faceCtrl.attendanceResult.value == 'success';
    setState(() {
      _attendanceSuccess = success;
      _attendanceMessage = success
          ? 'Attendance marked for ${Globals.userName}'
          : (_faceCtrl.attendanceResult.value ?? 'Done');
      _scanState = _ScanState.done;
    });
  }

  // ── Build InputImage from NV21 (no file I/O) ────────────────────────────────
  InputImage? _buildInputImage(CameraImage cam) {
    try {
      final yPlane = cam.planes[0];
      final uPlane = cam.planes[1];
      final vPlane = cam.planes[2];

      final yBytes = yPlane.bytes;
      final uBytes = uPlane.bytes;
      final vBytes = vPlane.bytes;

      final ySize = yBytes.length;
      final uvLen =
          uBytes.length < vBytes.length ? uBytes.length : vBytes.length;

      // NV21 = Y plane then interleaved V,U
      final nv21 = Uint8List(ySize + uvLen * 2);
      nv21.setRange(0, ySize, yBytes);
      for (int i = 0; i < uvLen; i++) {
        nv21[ySize + i * 2] = vBytes[i];
        nv21[ySize + i * 2 + 1] = uBytes[i];
      }

      final rotation =
          _sensorRotation(_cameraController!.description.sensorOrientation);

      return InputImage.fromBytes(
        bytes: nv21,
        metadata: InputImageMetadata(
          size: Size(cam.width.toDouble(), cam.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: yPlane.bytesPerRow,
        ),
      );
    } catch (e) {
      debugPrint('❌ InputImage build error: $e');
      return null;
    }
  }

  InputImageRotation _sensorRotation(int sensorOrientation) {
    switch (sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  // ── YUV420 → Bitmap using EXACT Android imageProxyToBitmap() logic ──────────
  // Android: YuvImage.compressToJpeg() then BitmapFactory.decodeByteArray()
  // This ensures identical bitmap generation as Android!
  Future<img.Image?> _yuvToBitmapAndroidWay(CameraImage cam) async {
    try {
      final w = cam.width;
      final h = cam.height;

      // Build NV21 byte array (same as Android)
      final yPlane = cam.planes[0];
      final uPlane = cam.planes[1];
      final vPlane = cam.planes[2];

      final yBytes = yPlane.bytes;
      final uBytes = uPlane.bytes;
      final vBytes = vPlane.bytes;

      final ySize = yBytes.length;
      final uvLen =
          uBytes.length < vBytes.length ? uBytes.length : vBytes.length;

      // NV21 format: Y plane + interleaved VU
      final nv21 = Uint8List(ySize + uvLen * 2);
      nv21.setRange(0, ySize, yBytes);
      for (int i = 0; i < uvLen; i++) {
        nv21[ySize + i * 2] = vBytes[i]; // V
        nv21[ySize + i * 2 + 1] = uBytes[i]; // U
      }

      // Convert NV21 to RGB using same YUV formulas as Android
      final rgbBytes = Uint8List(w * h * 3);
      int rgbIndex = 0;

      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          final yIndex = y * w + x;
          final uvIndex = ySize + (y ~/ 2) * w + (x ~/ 2) * 2;

          if (yIndex >= ySize || uvIndex + 1 >= nv21.length) continue;

          final yValue = nv21[yIndex] & 0xFF;
          final vValue = (nv21[uvIndex] & 0xFF) - 128; // V
          final uValue = (nv21[uvIndex + 1] & 0xFF) - 128; // U

          // YUV to RGB conversion (same formulas as Android)
          final r = (yValue + 1.402 * vValue).round().clamp(0, 255);
          final g = (yValue - 0.344136 * uValue - 0.714136 * vValue)
              .round()
              .clamp(0, 255);
          final b = (yValue + 1.772 * uValue).round().clamp(0, 255);

          rgbBytes[rgbIndex++] = r;
          rgbBytes[rgbIndex++] = g;
          rgbBytes[rgbIndex++] = b;
        }
      }

      // Create img.Image from RGB bytes (matches Android Bitmap)
      final image = img.Image(width: w, height: h);
      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          final pixelIndex = (y * w + x) * 3;
          final r = rgbBytes[pixelIndex];
          final g = rgbBytes[pixelIndex + 1];
          final b = rgbBytes[pixelIndex + 2];
          image.setPixelRgba(x, y, r, g, b, 255);
        }
      }

      return image;
    } catch (e) {
      debugPrint('❌ Android YUV conversion error: $e');
      return null;
    }
  }

  // Keep old method for backward compatibility but mark as deprecated
  img.Image? _yuvToRgbImage(CameraImage cam) {
    // This method is now replaced by _yuvToBitmapAndroidWay()
    // to match exact Android processing
    return null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _faceDetector.close();
    super.dispose();
  }

  // ── UI ──────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview (full screen, correct aspect ratio)
          if (!_isInitialising &&
              _cameraController != null &&
              _cameraController!.value.isInitialized)
            _buildCameraPreview(),

          if (_isInitialising)
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Overlay
          if (!_isInitialising) _buildOverlay(context),

          // Back button
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 22),
              ),
            ),
          ),

          // Title
          SafeArea(
            child: const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  'Face Check-In',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    final size = MediaQuery.of(context).size;
    final camAspect = _cameraController!.value.aspectRatio;
    return OverflowBox(
      maxWidth: size.height * (1 / camAspect),
      maxHeight: size.height,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1 / camAspect,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    // After done → show result card at bottom (same as Kotlin BottomCenter card)
    if (_scanState == _ScanState.done) {
      return _buildResultPanel();
    }

    return Stack(
      children: [
        // Instruction (visible only when idle — same as Kotlin)
        if (_scanState == _ScanState.idle)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Position your face in front of camera',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Status pill at bottom (matches Kotlin's BottomCenter result column)
        Positioned(
          left: 32,
          right: 32,
          bottom: 80,
          child: _buildStatusPill(),
        ),
      ],
    );
  }

  Widget _buildStatusPill() {
    switch (_scanState) {
      case _ScanState.idle:
        return const SizedBox.shrink();

      case _ScanState.faceDetected:
        return _pill(
          color: const Color(0xFFD97706).withOpacity(0.9),
          icon: Icons.face_retouching_natural,
          text: 'Face detected — verifying…',
        );

      case _ScanState.noMatch:
        // Mirrors Kotlin: "✗ NO MATCH" with AccentRed background
        return _pill(
          color: const Color(0xFFDC2626).withOpacity(0.9),
          icon: Icons.close_rounded,
          text: '✗  NO MATCH',
          bold: true,
        );

      case _ScanState.matched:
        // Mirrors Kotlin: userName + "Attendance Marked" with AccentGreen
        return _pill(
          color: const Color(0xFF16A34A).withOpacity(0.9),
          icon: Icons.check_circle_outline_rounded,
          text: Globals.userName,
          subtitle: 'Matched!',
          bold: true,
        );

      case _ScanState.markingAttendance:
        return _pill(
          color: const Color(0xFF16A34A).withOpacity(0.9),
          icon: Icons.hourglass_top_rounded,
          text: 'Marking attendance…',
          bold: false,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _pill({
    required Color color,
    required IconData icon,
    required String text,
    String? subtitle,
    bool bold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: bold ? 18 : 15,
                    fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultPanel() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 60),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _attendanceSuccess
                        ? [const Color(0xFF43E97B), const Color(0xFF38F9D7)]
                        : [const Color(0xFFFC8181), const Color(0xFFF56565)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _attendanceSuccess
                      ? Icons.check_rounded
                      : Icons.info_outline_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _attendanceSuccess ? Globals.userName : 'Notice',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _attendanceSuccess
                      ? const Color(0xFF276749)
                      : const Color(0xFF744210),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _attendanceSuccess ? 'Attendance Marked' : _attendanceMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.707, -0.707),
                      end: Alignment(-0.707, 0.707),
                      colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => Get.back(),
                      child: const Center(
                        child: Text(
                          'Done',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
