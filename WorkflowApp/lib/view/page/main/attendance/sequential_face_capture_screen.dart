import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Full-screen camera that captures all 3 face photos in one session.
/// Front → Left → Right, then shows a review screen before confirming.
/// Returns `List<File>` (3 items) via Navigator.pop, or null if cancelled.
class SequentialFaceCaptureScreen extends StatefulWidget {
  const SequentialFaceCaptureScreen({super.key});

  @override
  State<SequentialFaceCaptureScreen> createState() =>
      _SequentialFaceCaptureScreenState();
}

class _SequentialFaceCaptureScreenState
    extends State<SequentialFaceCaptureScreen> {
  CameraController? _camera;
  bool _initialising = true;
  bool _capturing = false;

  // 0=front, 1=left, 2=right, 3=review
  int _step = 0;
  final List<File> _captured = [];

  static const _stepLabels = ['Front View', 'Left Profile', 'Right Profile'];
  static const _stepInstructions = [
    'Look straight at the camera',
    'Turn your head slightly to the left',
    'Turn your head slightly to the right',
  ];
  static const _stepIcons = [
    Icons.face_outlined,
    Icons.face_retouching_natural,
    Icons.face_2_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      if (mounted) setState(() => _initialising = false);
      return;
    }
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _camera = CameraController(
      front,
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await _camera!.initialize();
      if (mounted) setState(() => _initialising = false);
    } catch (e) {
      debugPrint('❌ Sequential capture camera init: $e');
      if (mounted) setState(() => _initialising = false);
    }
  }

  Future<void> _capturePhoto() async {
    if (_camera == null || !_camera!.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final xFile = await _camera!.takePicture();
      File imageFile = File(xFile.path);

      // Mirror fix for front-facing selfie (same as existing code)
      final bytes = await imageFile.readAsBytes();
      final bitmap = img.decodeImage(bytes);
      if (bitmap != null) {
        final fixed = img.flipHorizontal(bitmap);
        final fixedBytes = img.encodeJpg(fixed, quality: 90);
        await imageFile.writeAsBytes(fixedBytes);
      }

      _captured.add(imageFile);

      if (_captured.length == 3) {
        setState(() {
          _step = 3; // review
          _capturing = false;
        });
      } else {
        setState(() {
          _step = _captured.length; // next shot (1 or 2)
          _capturing = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Sequential capture error: $e');
      setState(() => _capturing = false);
    }
  }

  void _retakeAll() {
    setState(() {
      _captured.clear();
      _step = 0;
    });
  }

  void _confirm() {
    Navigator.of(context).pop(_captured);
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 3) return _buildReviewScreen();
    return _buildCameraScreen();
  }

  // ── Camera step screen ────────────────────────────────────────────────────

  Widget _buildCameraScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          if (!_initialising && _camera != null && _camera!.value.isInitialized)
            _buildCameraPreview(),

          if (_initialising)
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Top overlay: back + progress dots + instruction card
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(null),
                      ),
                      const Spacer(),
                      // Animated progress dots
                      Row(
                        children: List.generate(3, (i) {
                          final done = i < _captured.length;
                          final active = i == _captured.length;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: done
                                ? 28
                                : active
                                    ? 12
                                    : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: done
                                  ? const Color(0xFF7e61ca)
                                  : active
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48), // balance back button
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Instruction card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_stepIcons[_step],
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_step + 1}/3  ${_stepLabels[_step]}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _stepInstructions[_step],
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom: captured thumbnails strip + shutter
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Captured thumbnails strip
                    if (_captured.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _captured.length,
                            (i) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFF7e61ca), width: 2),
                                image: DecorationImage(
                                  image: FileImage(_captured[i]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.bottomRight,
                                child: Container(
                                  margin: const EdgeInsets.all(3),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7e61ca),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    ['F', 'L', 'R'][i],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Shutter button
                    GestureDetector(
                      onTap: _capturing ? null : _capturePhoto,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          color: _capturing
                              ? Colors.grey.withOpacity(0.4)
                              : Colors.white.withOpacity(0.15),
                        ),
                        child: _capturing
                            ? const Center(
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : Center(
                                child: Container(
                                  width: 58,
                                  height: 58,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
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
    final camAspect = _camera!.value.aspectRatio;
    return OverflowBox(
      maxWidth: size.height * (1 / camAspect),
      maxHeight: size.height,
      child: Center(
        child: AspectRatio(
          aspectRatio: 1 / camAspect,
          child: CameraPreview(_camera!),
        ),
      ),
    );
  }

  // ── Review screen ─────────────────────────────────────────────────────────

  Widget _buildReviewScreen() {
    const labels = ['Front', 'Left', 'Right'];
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review Photos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A202C),
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Make sure your face is clearly visible.',
                          style:
                              TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Photo previews
              Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 2 ? 12.0 : 0),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 130,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFF7e61ca), width: 2),
                                image: DecorationImage(
                                  image: FileImage(_captured[i]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF7e61ca).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              labels[i],
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF7e61ca),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

              const Spacer(),

              // ── Confirm button
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment(0.707, -0.707),
                    end: Alignment(-0.707, 0.707),
                    colors: [Color(0xFF7e61ca), Color(0xFFEC4899)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7e61ca).withOpacity(0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: _confirm,
                    child: const Center(
                      child: Text(
                        'Use These Photos',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ── Retake All button
              OutlinedButton.icon(
                onPressed: _retakeAll,
                icon: const Icon(Icons.refresh_rounded,
                    size: 18, color: Color(0xFF7e61ca)),
                label: const Text(
                  'Retake All',
                  style: TextStyle(
                    color: Color(0xFF7e61ca),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF7e61ca), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
