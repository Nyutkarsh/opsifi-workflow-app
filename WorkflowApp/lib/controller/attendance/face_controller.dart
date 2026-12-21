import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:opsifi_flutter/db_handler/face_embedding_db.dart';
import 'package:opsifi_flutter/model/local_db/face_embedding/face_embedding.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/service/face_detector_service.dart';
import 'package:opsifi_flutter/service/face_net_model.dart';
import 'package:opsifi_flutter/utils/global.dart';

class FaceController extends GetxController {
  // ── State ────────────────────────────────────────────────────────────────────
  final hasEmbedding = false.obs;
  final isLoading = false.obs;
  final isProcessing = false.obs;
  final processingStatus = ''.obs;
  final capturedImages = <File>[].obs;
  final errorMessage = RxnString();
  final uploadProgressIndex = 0.obs;
  final attendanceResult = RxnString(); // null | 'success' | error message
  final isSyncing = false.obs;
  final syncStatus = ''.obs;
  final serverImageUrls = <String>[].obs;

  // Image capture loading states
  final isCapturingImage = <bool>[false, false, false].obs;

  // Today's attendance status (same as Android HomeScreen)
  final isTodayAttendanceMarked = false.obs;
  final isCheckingAttendance = false.obs;

  static const int requiredImages = 3;
  static const double _matchThreshold = 0.65;
  static const String _cloudfrontBase = 'https://media.opsifi.in';
  static const int _attendanceCooldownMinutes = 15;

  final FaceNetModel _faceNetModel = FaceNetModel();
  final FaceDetectorService _faceDetector = FaceDetectorService();
  final FaceEmbeddingDb _db = FaceEmbeddingDb();
  final _imagePicker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    _initAsync();
  }

  Future<void> _initAsync() async {
    await _faceNetModel.loadModel();
    await checkEmbeddingStatus();
    await checkTodayAttendanceStatus(); // Check today's attendance like Android
  }

  // ── Public API ───────────────────────────────────────────────────────────────

  Future<void> checkEmbeddingStatus() async {
    isLoading.value = true;
    try {
      final hasLocal = await _db.hasEmbedding(Globals.userId);
      if (!hasLocal) {
        // No local embeddings — try to sync from server (exact Android logic)
        hasEmbedding.value = await _syncAllUsersFromServer();
      } else {
        hasEmbedding.value = true;
        // Fetch server image URLs in background for the Edit sheet preview
        unawaited(_fetchServerImageUrls());
      }
    } catch (e) {
      print('❌ Error checking embedding: $e');
      hasEmbedding.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Check if current user has marked attendance today (same as Android logic)
  Future<void> checkTodayAttendanceStatus() async {
    isCheckingAttendance.value = true;
    try {
      final token = Globals.token;
      if (token.isEmpty) {
        print('⚠️ No token available for attendance check');
        isTodayAttendanceMarked.value = false;
        return;
      }

      // Get today's date in same format as Android
      final today = DateTime.now();
      final dateStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // Use exact same API endpoint as Android: /api/checkIn/attendance/users-between
      final apiUrl =
          '${EndPoints.attendanceUsersBetween}?startDate=$dateStr&endDate=$dateStr';
      print('🔍 Checking attendance status: $apiUrl');
      print('🔑 Using token: Bearer ${token.substring(0, 10)}...');

      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      print('📡 Attendance API Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        print(
            '✅ Attendance API success - Body length: ${response.body.length}');

        final decoded = jsonDecode(response.body);
        final List<dynamic> checkedInUsers;

        if (decoded is List) {
          checkedInUsers = decoded;
        } else if (decoded is Map && decoded['data'] is List) {
          checkedInUsers = decoded['data'] as List;
        } else {
          checkedInUsers = [];
        }

        print(
            '📊 Found ${checkedInUsers.length} checked-in users for $dateStr');

        // Debug current user info
        print('🔍 Current user info:');
        print('   - Globals.userId: "${Globals.userId}"');
        print('   - Globals.userName: "${Globals.userName}"');
        final currentUserId = int.tryParse(Globals.userId);
        print('   - Parsed userId: $currentUserId');

        // Check if current user is in today's checked-in list (exact Android logic)
        bool isMarked = false;
        String? matchedUserName;

        print('🔍 Checking each user in list:');
        for (int i = 0; i < checkedInUsers.length; i++) {
          final user = checkedInUsers[i];
          if (user is Map) {
            final userId = user['userId'];
            final userName = user['userName']?.toString() ??
                user['name']?.toString() ??
                'Unknown';

            print('   [$i] UserId: $userId, UserName: "$userName"');
            print(
                '       - userId == currentUserId: ${userId == currentUserId}');
            print(
                '       - userId.toString() == Globals.userId: ${userId?.toString() == Globals.userId}');

            if (userId == currentUserId ||
                userId?.toString() == Globals.userId) {
              isMarked = true;
              matchedUserName = userName;
              print('   🎯 MATCH FOUND!');
              break;
            }
          }
        }

        print('🔍 Final matching result:');
        print('   - isMarked: $isMarked');
        print('   - matchedUserName: $matchedUserName');

        // Update states
        isTodayAttendanceMarked.value = isMarked;

        print('🔍 Updated observable values:');
        print(
            '   - isTodayAttendanceMarked.value: ${isTodayAttendanceMarked.value}');
        print('   - isCheckingAttendance.value: ${isCheckingAttendance.value}');
        print(isMarked
            ? '✅ Attendance marked today for ${matchedUserName ?? Globals.userName} (ID: $currentUserId)'
            : '❌ No attendance marked today for ${Globals.userName} (ID: $currentUserId)');
      } else {
        final errorBody = response.body;
        print('❌ Attendance API failed: ${response.statusCode}');
        print('📄 Error response: $errorBody');

        // Handle specific error codes like Android
        final errorMessage = switch (response.statusCode) {
          401 => 'Session expired. Please login again',
          403 => 'Access denied',
          404 => 'No check-in data found',
          500 => 'Server error. Please try again later',
          _ => 'Failed to fetch check-in data'
        };

        print('⚠️ $errorMessage');
        isTodayAttendanceMarked.value = false;

        // Don't break the app, just log and continue
      }
    } catch (e) {
      print('❌ Exception checking attendance status: $e');
      print('📍 Stack trace: ${StackTrace.current}');
      isTodayAttendanceMarked.value = false;

      // Don't break the app on network errors
    } finally {
      print('🏁 Finally block - setting isCheckingAttendance to false');
      isCheckingAttendance.value = false;
      print('🔍 Final state check:');
      print(
          '   - isTodayAttendanceMarked.value: ${isTodayAttendanceMarked.value}');
      print('   - isCheckingAttendance.value: ${isCheckingAttendance.value}');
    }
  }

  /// Position-specific image picking for professional UI
  Future<void> pickImageForPosition(int position, ImageSource source) async {
    if (position < 0 || position >= requiredImages) return;

    // Set loading state for this position
    isCapturingImage[position] = true;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        preferredCameraDevice: CameraDevice.front,
      );

      if (picked != null) {
        File imageFile = File(picked.path);

        // Fix mirrored selfie for camera captures
        if (source == ImageSource.camera) {
          final bytes = await imageFile.readAsBytes();
          final bitmap = img.decodeImage(bytes);
          if (bitmap != null) {
            final fixed = img.flipHorizontal(bitmap);
            final fixedBytes = img.encodeJpg(fixed, quality: 90);
            await imageFile.writeAsBytes(fixedBytes);
          }
        }

        // Extend the list if needed to fit the position
        while (capturedImages.length <= position) {
          capturedImages.add(File(''));
        }

        // Set image at specific position
        capturedImages[position] = imageFile;

        // Clear server URL for this position since we have a new local image
        if (position < serverImageUrls.length) {
          final newUrls = List<String>.from(serverImageUrls);
          while (newUrls.length <= position) newUrls.add('');
          newUrls[position] = '';
          serverImageUrls.value = newUrls;
        }

        // Trigger UI update
        capturedImages.refresh();

        print('📸 Image set at position $position: ${imageFile.path}');
      }
    } catch (e) {
      errorMessage.value =
          'Failed to ${source == ImageSource.camera ? 'capture' : 'pick'} image: $e';
    } finally {
      // Clear loading state for this position
      isCapturingImage[position] = false;
    }
  }

  // Legacy methods for backward compatibility
  Future<void> pickImageFromGallery() async {
    final nextPosition = capturedImages.length;
    if (nextPosition >= requiredImages) return;
    await pickImageForPosition(nextPosition, ImageSource.gallery);
  }

  Future<void> pickImageFromCamera() async {
    final nextPosition = capturedImages.length;
    if (nextPosition >= requiredImages) return;
    await pickImageForPosition(nextPosition, ImageSource.camera);
  }

  void removeImage(int index) {
    // Always clear the server URL for this position first
    if (index < serverImageUrls.length) {
      final newUrls = List<String>.from(serverImageUrls);
      newUrls[index] = '';
      serverImageUrls.value = newUrls;
    }

    // Clear local captured image if it exists at this position
    if (index >= 0 && index < capturedImages.length) {
      capturedImages[index] = File('');
      // Remove empty trailing positions from capturedImages
      while (capturedImages.isNotEmpty && capturedImages.last.path.isEmpty) {
        capturedImages.removeLast();
      }
    }
  }

  /// Clears all local captured images and server URLs so the user can
  /// start fresh (used by the "Remove All" action in the face-setup sheet).
  void removeAllImages() {
    capturedImages.clear();
    serverImageUrls.clear();
  }

  /// Replaces all captured images at once (used after sequential camera capture).
  /// Also clears server URLs because the new local images supersede them.
  void setAllCapturedImages(List<File> images) {
    capturedImages.value = List<File>.from(images);
    serverImageUrls.clear();
  }

  Future<bool> processAndSaveEmbeddings() async {
    // Filter out empty positions and check if we have required images
    final validImages =
        capturedImages.where((img) => img.path.isNotEmpty).toList();

    if (validImages.length < requiredImages) {
      errorMessage.value =
          'Please capture all $requiredImages images (Front, Left, Right profiles).';
      return false;
    }

    isProcessing.value = true;
    errorMessage.value = null;

    try {
      final embeddings = <List<double>>[];
      final imageTypes = ['FRONT_PROFILE', 'LEFT_PROFILE', 'RIGHT_PROFILE'];
      final validImageTypes = <String>[];

      // Step 1: validate and generate embeddings for non-empty positions
      for (int i = 0; i < capturedImages.length && i < requiredImages; i++) {
        if (capturedImages[i].path.isEmpty) continue;

        processingStatus.value =
            'Validating ${['front', 'left', 'right'][i]} profile image…';

        final bytes = await capturedImages[i].readAsBytes();
        final bitmap = img.decodeImage(bytes);
        if (bitmap == null)
          throw Exception('Failed to decode ${[
            'front',
            'left',
            'right'
          ][i]} profile image');

        final croppedFace = await _faceDetector.getCroppedFace(bitmap);
        if (croppedFace == null) {
          throw Exception('No face detected in ${[
            'front',
            'left',
            'right'
          ][i]} profile image. Please ensure your face is clearly visible.');
        }

        final embedding = _faceNetModel.getFaceEmbedding(croppedFace);
        if (embedding == null) {
          throw Exception('Failed to generate face data for ${[
            'front',
            'left',
            'right'
          ][i]} profile image. Try a clearer photo.');
        }
        embeddings.add(embedding);
        validImageTypes.add(imageTypes[i]);
      }

      // Step 2: save to local DB
      processingStatus.value = 'Saving face data locally…';
      await _db.deleteEmbeddingsByUserId(Globals.userId);
      for (int i = 0; i < embeddings.length; i++) {
        await _db.insertEmbedding(FaceEmbedding(
          userId: Globals.userId,
          userName: Globals.userName,
          embeddingJson: jsonEncode(embeddings[i]),
        ));
      }

      // Step 3: upload to server (mirrors Kotlin updateUserWithServerUpload)
      processingStatus.value = 'Uploading to server…';
      await _uploadToServer(validImages, embeddings, validImageTypes);

      hasEmbedding.value = true;
      capturedImages.clear(); // Clear all positions
      processingStatus.value = '';
      isProcessing.value = false;
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      processingStatus.value = '';
      isProcessing.value = false;
      return false;
    }
  }

  // ── Scanner helpers ──────────────────────────────────────────────────────────

  /// Returns cosine similarity (0–1) of [faceImage] against ALL stored embeddings.
  /// Returns -1 if no stored embeddings or model not loaded.
  /// Now matches against ALL users like Android (not just current user)
  Future<double> matchFace(img.Image faceImage) async {
    final embedding = _faceNetModel.getFaceEmbedding(faceImage);
    if (embedding == null) {
      print('❌ Failed to generate embedding from face image');
      return -1;
    }

    // Get ALL embeddings from database (same as Android behavior)
    final stored = await _db.getAllEmbeddings();
    if (stored.isEmpty) {
      print('❌ No face embeddings found in database');
      return -1;
    }

    print('🔍 Matching against ${stored.length} stored embeddings (all users)');

    double best = 0.0;
    FaceEmbedding? bestMatch;

    for (int i = 0; i < stored.length; i++) {
      final s = stored[i];
      try {
        final storedVec = (jsonDecode(s.embeddingJson) as List).cast<double>();
        final sim = FaceNetModel.cosineSimilarity(embedding, storedVec);

        print(
            '🔍 User: ${s.userName} (${s.userId}) → ${(sim * 100).toStringAsFixed(1)}%');

        if (sim > best) {
          best = sim;
          bestMatch = s;
        }
      } catch (e) {
        print('❌ Error processing embedding for ${s.userName}: $e');
      }
    }

    if (bestMatch != null) {
      final isMatch = best >= _matchThreshold;
      print(isMatch
          ? '✅ MATCH: ${bestMatch.userName} (${(best * 100).toStringAsFixed(1)}%)'
          : '❌ NO MATCH: Best was ${bestMatch.userName} (${(best * 100).toStringAsFixed(1)}%) < ${(_matchThreshold * 100).toStringAsFixed(1)}%');
    }

    return best;
  }

  bool isMatch(double similarity) => similarity >= _matchThreshold;

  /// Mark attendance for the logged-in user.
  Future<void> markAttendance() async {
    attendanceResult.value = null;
    try {
      // Cooldown check
      final prefs = await SharedPreferences.getInstance();
      final lastTime =
          prefs.getInt('face_attendance_last_${Globals.userId}') ?? 0;
      final elapsed = DateTime.now().millisecondsSinceEpoch - lastTime;
      if (elapsed < _attendanceCooldownMinutes * 60 * 1000) {
        final remaining =
            (_attendanceCooldownMinutes * 60 * 1000 - elapsed) ~/ 60000;
        attendanceResult.value =
            'Attendance already marked. Wait $remaining min.';
        return;
      }

      // Get location
      double lat = 0.0, lng = 0.0;
      try {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          final pos = await Geolocator.getCurrentPosition(
                  desiredAccuracy: LocationAccuracy.medium)
              .timeout(const Duration(seconds: 5));
          lat = pos.latitude;
          lng = pos.longitude;
        }
      } catch (_) {}

      final userId = int.tryParse(Globals.userId) ?? 0;
      final body = jsonEncode({
        'latitude': lat,
        'longitude': lng,
        'type': 'FACIAL_RECOGNITION', // Exact same as Android
        'userId': userId,
      });

      final response = await http.post(
        Uri.parse(EndPoints.markAttendance),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${Globals.token}',
        },
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await prefs.setInt(
          'face_attendance_last_${Globals.userId}',
          DateTime.now().millisecondsSinceEpoch,
        );
        attendanceResult.value = 'success';
        // Update today's attendance status immediately
        isTodayAttendanceMarked.value = true;
        print('✅ Attendance marked for ${Globals.userName}');
      } else {
        attendanceResult.value =
            'Failed to mark attendance (${response.statusCode})';
        print('❌ Attendance error: ${response.body}');
      }
    } catch (e) {
      attendanceResult.value = 'Error: $e';
      print('❌ markAttendance exception: $e');
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────────

  Future<void> _uploadToServer(
    List<File> images,
    List<List<double>> embeddings,
    List<String> imageTypes,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? Globals.token;
    final tenantId = prefs.getString('tenant_id') ?? Globals.tenantId;
    final userId = int.tryParse(Globals.userId) ?? 0;

    if (token.isEmpty) {
      print('⚠️ No token — skipping server upload');
      return;
    }

    final date = DateTime.now().toIso8601String().split('T').first;
    final ts = DateTime.now().millisecondsSinceEpoch;
    final folder = '${tenantId.toLowerCase()}/user/checkin/';

    // Build upload request list
    final uploadRequests = List.generate(
        images.length,
        (i) => {
              'userId': userId,
              'fileName': '${date}_${userId}_${ts}_${i + 1}.jpg',
              'folderName': folder,
              'type': imageTypes[i],
            });

    // Get signed URLs
    final signedUrlResp = await http.post(
      Uri.parse(EndPoints.uploadFacePrint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(uploadRequests),
    );

    if (signedUrlResp.statusCode != 200) {
      print(
          '⚠️ Signed URL fetch failed: ${signedUrlResp.statusCode} — local embeddings only');
      return;
    }

    final signedUrls =
        (jsonDecode(signedUrlResp.body) as List).cast<Map<String, dynamic>>();
    if (signedUrls.length != images.length) {
      print('⚠️ URL count mismatch — skipping upload');
      return;
    }

    // Upload each image to its signed URL
    final uploadedPaths = <Map<String, String>>[];
    for (int i = 0; i < images.length; i++) {
      final signedUrl = signedUrls[i]['identifierUrl'] as String;
      uploadProgressIndex.value = i + 1;

      final bytes = await images[i].readAsBytes();
      final uploadResp = await http.put(
        Uri.parse(signedUrl),
        headers: {'Content-Type': 'image/jpeg'},
        body: bytes,
      );

      if (uploadResp.statusCode != 200 && uploadResp.statusCode != 204) {
        print('⚠️ Upload failed for image ${i + 1}: ${uploadResp.statusCode}');
        continue;
      }

      // Extract path only from signed URL
      final path = Uri.parse(signedUrl).path;
      uploadedPaths.add({'identifierUrl': path, 'type': imageTypes[i]});
    }

    // Save URLs to server
    if (uploadedPaths.isEmpty) return;
    final saveBody = jsonEncode({
      'userId': userId,
      'identifierUrl': uploadedPaths,
      'facePrint': '',
    });

    final saveResp = await http.post(
      Uri.parse(EndPoints.saveFacePrintUrls),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: saveBody,
    );
    if (saveResp.statusCode == 200 || saveResp.statusCode == 201) {
      print('✅ Face print saved to server');
    } else {
      print('⚠️ Save face print failed: ${saveResp.statusCode}');
    }
  }

  // ── Server sync ──────────────────────────────────────────────────────────────

  /// Sync all users from server (only for background sync, not needed for matching)
  /// User clarified Flutter only needs current user embeddings for recognition
  Future<bool> _syncAllUsersFromServer() async {
    // User clarified: Flutter only needs current logged-in user
    // This method is just for consistency with Android background sync structure
    return await _syncCurrentUserFromServer();
  }

  /// Download and generate local embeddings - EXACT Android logic implementation
  /// This mirrors Android HomeScreen syncFaceDataToLocal logic exactly
  Future<bool> _syncCurrentUserFromServer() async {
    isSyncing.value = true;
    syncStatus.value = 'Syncing face data from server (Android logic)...';
    try {
      final token = Globals.token;
      if (token.isEmpty) return false;

      final response = await http.get(
        Uri.parse(EndPoints.attendanceUsers),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return false;

      final decoded = jsonDecode(response.body);
      final List<dynamic> users;
      if (decoded is List) {
        users = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        users = decoded['data'] as List;
      } else {
        return false;
      }

      // Find the logged-in user by userId
      final currentUserId = int.tryParse(Globals.userId);
      Map<String, dynamic>? userEntry;
      for (final u in users) {
        if (u is Map &&
            (u['userId'] == currentUserId ||
                u['userId']?.toString() == Globals.userId)) {
          userEntry = Map<String, dynamic>.from(u as Map);
          break;
        }
      }
      if (userEntry == null) return false;

      final userName = userEntry['userName']?.toString() ?? Globals.userName;
      print(
          '🔄 Syncing embeddings for user: $userName (ID: ${Globals.userId})');

      // Cache server image URLs for display in the Edit sheet
      final rawUrls = userEntry['identifierUrl'];
      if (rawUrls is List && rawUrls.isNotEmpty) {
        serverImageUrls.value = rawUrls.map<String>((item) {
          final path =
              (item is Map ? item['identifierUrl'] as String? : null) ?? '';
          return path.startsWith('http') ? path : '$_cloudfrontBase$path';
        }).toList();
      }

      // EXACT Android logic: First check if facePrint exists and is valid
      var facePrintValid = false;
      final facePrint = userEntry['facePrint'] as String?;
      if (facePrint != null && facePrint.isNotEmpty) {
        try {
          final facePrintArray = jsonDecode(facePrint) as List;
          // Check if it has 3 embeddings
          if (facePrintArray.length == 3) {
            // Check if each embedding has 512 values (FaceNet-512 requirement)
            final firstEmbedding = facePrintArray[0] as List;
            if (firstEmbedding.length == 512) {
              facePrintValid = true;
              print(
                  '✓ Valid facePrint found for $userName with ${facePrintArray.length} embeddings');
            } else {
              print(
                  '⚠️ Invalid facePrint for $userName: embedding has ${firstEmbedding.length} values instead of 512');
            }
          } else {
            print(
                '⚠️ Invalid facePrint for $userName: has ${facePrintArray.length} embeddings instead of 3');
          }
        } catch (e) {
          print('❌ Error validating facePrint for $userName: $e');
        }
      }

      if (facePrintValid && facePrint!.isNotEmpty) {
        // Valid facePrint exists - use it directly (same as Android)
        print('Using valid facePrint from server for $userName');

        try {
          final facePrintArray = jsonDecode(facePrint) as List;

          // Create FaceEmbedding entries for each embedding (exact Android logic)
          syncStatus.value = 'Restoring face data from server facePrint...';
          await _db.deleteEmbeddingsByUserId(Globals.userId);
          for (int i = 0; i < facePrintArray.length; i++) {
            final embeddingArray = facePrintArray[i] as List;
            final embeddingJson = jsonEncode(embeddingArray);

            await _db.insertEmbedding(FaceEmbedding(
              userId: Globals.userId,
              userName: userName,
              embeddingJson: embeddingJson,
            ));
            print('✓ Created FaceEmbedding entry ${i + 1} for $userName');
          }

          print(
              '✅ Successfully created ${facePrintArray.length} face embeddings for user: $userName');
          return true;
        } catch (e) {
          print('❌ Error storing facePrint for $userName: $e');
        }
      } else {
        // No valid facePrint, generate embeddings from images (exact Android logic)
        final identifierUrls = userEntry['identifierUrl'];
        if (identifierUrls is! List || identifierUrls.length != 3) {
          print(
              '⚠️ Invalid identifierUrl count: ${identifierUrls?.length ?? 0}, expected 3');
          return false;
        }

        print('Generating embeddings from images for $userName');

        try {
          var embeddingsGenerated = 0;
          await _db.deleteEmbeddingsByUserId(Globals.userId);

          for (int i = 0; i < identifierUrls.length; i++) {
            final urlItem = identifierUrls[i];
            if (urlItem is! Map<String, dynamic>) continue;

            try {
              final path = urlItem['identifierUrl'] as String?;
              if (path == null) continue;

              final fullImageUrl = '$_cloudfrontBase$path';
              syncStatus.value = 'Downloading image ${i + 1}/3: $fullImageUrl';
              print('Downloading image: $fullImageUrl');

              // Download image bitmap (same as Android downloadImageFromUrl)
              final response = await http.get(Uri.parse(fullImageUrl));
              if (response.statusCode != 200) {
                print('❌ Failed to download image: ${response.statusCode}');
                continue;
              }

              final image = img.decodeImage(response.bodyBytes);
              if (image == null) {
                print('❌ Failed to decode image');
                continue;
              }

              syncStatus.value = 'Processing face ${i + 1}/3...';

              // Detect and crop face (same as Android mediaPipeDetector.getCroppedFace)
              final croppedFace = await _faceDetector.getCroppedFace(image);
              if (croppedFace == null) {
                print('❌ Face not detected in image');
                continue;
              }

              // Generate embedding (same as Android faceNetModel.getFaceEmbedding)
              final embedding = _faceNetModel.getFaceEmbedding(croppedFace);
              if (embedding != null) {
                final embeddingJson = jsonEncode(embedding);
                await _db.insertEmbedding(FaceEmbedding(
                  userId: Globals.userId,
                  userName: userName,
                  embeddingJson: embeddingJson,
                ));
                embeddingsGenerated++;

                final imageType = urlItem['type'] ?? 'IMAGE_${i + 1}';
                print('Generated embedding for $userName from $imageType');
              } else {
                print('❌ Failed to generate embedding from cropped face');
              }
            } catch (e) {
              print('Error processing image ${urlItem['identifierUrl']}: $e');
            }
          }

          print(
              'Successfully generated $embeddingsGenerated embeddings for user: $userName');
          return embeddingsGenerated > 0;
        } catch (e) {
          print('Error generating embeddings for $userName: $e');
          return false;
        }
      }

      return false;
    } catch (e) {
      print('❌ Server sync error: $e');
      return false;
    } finally {
      isSyncing.value = false;
      syncStatus.value = '';
    }
  }

  /// Keep old method for backward compatibility
  Future<bool> _syncFromServer() async {
    return await _syncCurrentUserFromServer();
  }

  /// Fetches only the server image URLs for the current user (background call
  /// when local embeddings already exist, to populate Edit sheet previews).
  Future<void> _fetchServerImageUrls() async {
    try {
      final token = Globals.token;
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse(EndPoints.attendanceUsers),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return;

      final decoded = jsonDecode(response.body);
      final List<dynamic> users;
      if (decoded is List) {
        users = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        users = decoded['data'] as List;
      } else {
        return;
      }

      final currentUserId = int.tryParse(Globals.userId);
      for (final u in users) {
        if (u is Map &&
            (u['userId'] == currentUserId ||
                u['userId']?.toString() == Globals.userId)) {
          final rawUrls = u['identifierUrl'];
          if (rawUrls is List && rawUrls.isNotEmpty) {
            serverImageUrls.value = rawUrls.map<String>((item) {
              final path =
                  (item is Map ? item['identifierUrl'] as String? : null) ?? '';
              return path.startsWith('http') ? path : '$_cloudfrontBase$path';
            }).toList();
          }
          break;
        }
      }
    } catch (_) {}
  }

  @override
  void onClose() {
    _faceNetModel.close();
    _faceDetector.close();
    super.onClose();
  }
}
