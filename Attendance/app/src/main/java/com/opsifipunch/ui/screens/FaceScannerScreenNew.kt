package com.opsifipunch.ui.screens

import android.Manifest
import android.content.Context
import android.graphics.Bitmap
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import com.google.accompanist.permissions.ExperimentalPermissionsApi
import com.google.accompanist.permissions.isGranted
import com.google.accompanist.permissions.rememberPermissionState
import com.opsifipunch.ui.theme.*
import com.opsifipunch.data.api.RetrofitClient
import com.opsifipunch.data.models.AttendanceRequest
import com.opsifipunch.utils.PreferenceManager
import kotlinx.coroutines.delay
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import java.util.concurrent.Executors

data class ScanResultNew(
    val isMatch: Boolean,
    val userName: String? = null,
    val confidence: Float = 0f
)

@OptIn(ExperimentalPermissionsApi::class, ExperimentalMaterial3Api::class)
@Composable
fun FaceScannerScreenNew(
    onBack: () -> Unit
) {
    val context = LocalContext.current
    val cameraPermissionState = rememberPermissionState(Manifest.permission.CAMERA)
    val fineLocationPermissionState = rememberPermissionState(Manifest.permission.ACCESS_FINE_LOCATION)
    val coarseLocationPermissionState = rememberPermissionState(Manifest.permission.ACCESS_COARSE_LOCATION)
    val database = remember { com.opsifipunch.data.database.AppDatabase.getDatabase(context) }
    val scope = rememberCoroutineScope()
    
    var scanResult by remember { mutableStateOf<ScanResultNew?>(null) }
    var faceDetected by remember { mutableStateOf(false) }
    var faceBounds by remember { mutableStateOf<android.graphics.Rect?>(null) }
    var allEmbeddings by remember { mutableStateOf<List<com.opsifipunch.data.model.FaceEmbedding>>(emptyList()) }
    
    // Check location permissions on launch
    LaunchedEffect(Unit) {
        if (!fineLocationPermissionState.status.isGranted && !coarseLocationPermissionState.status.isGranted) {
            fineLocationPermissionState.launchPermissionRequest()
        }
    }
    
    // Load all face embeddings
    LaunchedEffect(Unit) {
        database.faceEmbeddingDao().getAllEmbeddingsList().also { embeddings ->
            allEmbeddings = embeddings
            android.util.Log.d("FaceScanner", "✓ Loaded ${embeddings.size} face embeddings from database")
        }
    }
    
    val borderColor = when {
        !faceDetected -> Color.White
        scanResult?.isMatch == true -> AccentGreen
        scanResult?.isMatch == false -> AccentRed
        else -> Color.White
    }
    
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Color.Black)
    ) {
        if (cameraPermissionState.status.isGranted) {
            FaceScannerCamera(
                allEmbeddings = allEmbeddings,
                onFaceDetected = { detected, bounds -> 
                    faceDetected = detected
                    faceBounds = bounds
                },
                onFaceMatched = { result -> 
                    scanResult = result
                    
                    // If face matched, mark attendance
                    if (result.isMatch && result.userName != null) {
                        scope.launch {
                            markAttendanceForUser(
                                context = context,
                                userName = result.userName,
                                database = database,
                                hasLocationPermission = fineLocationPermissionState.status.isGranted || coarseLocationPermissionState.status.isGranted
                            )
                        }
                    }
                }
            )
                
                // Face border overlay
                faceBounds?.let { bounds ->
                    Canvas(modifier = Modifier.fillMaxSize()) {
                        val scaleX = size.width / 480f  // Approximate camera width
                        val scaleY = size.height / 640f // Approximate camera height
                        
                        val left = bounds.left * scaleX
                        val top = bounds.top * scaleY
                        val right = bounds.right * scaleX
                        val bottom = bounds.bottom * scaleY
                        
                        val color = when {
                            scanResult?.isMatch == true -> androidx.compose.ui.graphics.Color.Green
                            scanResult?.isMatch == false -> androidx.compose.ui.graphics.Color.Red
                            else -> androidx.compose.ui.graphics.Color.White
                        }
                        
                        drawRect(
                            color = color,
                            topLeft = androidx.compose.ui.geometry.Offset(left, top),
                            size = androidx.compose.ui.geometry.Size(right - left, bottom - top),
                            style = Stroke(width = 8f)
                        )
                    }
                }
                
                // Scan result overlay
                scanResult?.let { result ->
                    Column(
                        modifier = Modifier
                            .align(Alignment.BottomCenter)
                            .padding(bottom = 80.dp, start = 32.dp, end = 32.dp)
                            .background(
                                color = if (result.isMatch) AccentGreen.copy(alpha = 0.9f) 
                                else AccentRed.copy(alpha = 0.9f),
                                shape = RoundedCornerShape(12.dp)
                            )
                            .padding(horizontal = 20.dp, vertical = 16.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        if (result.isMatch && result.userName != null) {
                            Text(
                                text = result.userName,
                                fontSize = 22.sp,
                                fontWeight = FontWeight.Bold,
                                color = Color.White
                            )
                            Spacer(modifier = Modifier.height(4.dp))
                            Text(
                                text = "Attendance Marked",
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Medium,
                                color = Color.White
                            )
                        } else {
                            Text(
                                text = "✗ NO MATCH",
                                fontSize = 18.sp,
                                fontWeight = FontWeight.Bold,
                                color = Color.White
                            )
                        }
                    }
                }
                
                // Instructions
                if (!faceDetected && scanResult == null) {
                    Text(
                        text = "Position your face in front of camera",
                        color = Color.White,
                        fontSize = 18.sp,
                        modifier = Modifier
                            .align(Alignment.TopCenter)
                            .padding(top = 32.dp)
                            .background(Color.Black.copy(alpha = 0.7f), RoundedCornerShape(8.dp))
                            .padding(16.dp),
                        textAlign = TextAlign.Center
                    )
                }
            } else {
                // Permission UI
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(32.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center
                ) {
                    Text(
 

                       "Camera Permission Required",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = Color.White,
                        textAlign = TextAlign.Center
                    )
                    Spacer(modifier = Modifier.height(16.dp))
                    Button(onClick = { cameraPermissionState.launchPermissionRequest() }) {
                        Text("Grant Permission")
                    }
                }
            }
        
        // Back button overlay (rendered last to be on top)
        IconButton(
            onClick = onBack,
            modifier = Modifier
                .align(Alignment.TopStart)
                .padding(16.dp)
                .statusBarsPadding()
        ) {
            Icon(
                Icons.Default.ArrowBack,
                contentDescription = "Back",
                tint = Color.White,
                modifier = Modifier.size(24.dp)
            )
        }
        }
    }

@androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
@Composable
fun FaceScannerCamera(
    allEmbeddings: List<com.opsifipunch.data.model.FaceEmbedding>,
    onFaceDetected: (Boolean, android.graphics.Rect?) -> Unit,
    onFaceMatched: (ScanResultNew) -> Unit
) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    val cameraProviderFuture = remember { ProcessCameraProvider.getInstance(context) }
    val previewView = remember { PreviewView(context) }
    
    var lastScanTime by remember { mutableStateOf(0L) }
    
    AndroidView(
        factory = { previewView },
        modifier = Modifier.fillMaxSize()
    )
    
    LaunchedEffect(cameraProviderFuture, allEmbeddings.size) {
        val cameraProvider = cameraProviderFuture.get()
        val preview = Preview.Builder().build().also {
            it.setSurfaceProvider(previewView.surfaceProvider)
        }
        
        val imageAnalyzer = ImageAnalysis.Builder()
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
            .also { analysis ->
                analysis.setAnalyzer(Executors.newSingleThreadExecutor()) { imageProxy ->
                    val currentTime = System.currentTimeMillis()
                    if (currentTime - lastScanTime >= 1000) { // Scan every 1 second
                        lastScanTime = currentTime
                        
                        processImageForFaceRecognition(
                            imageProxy = imageProxy,
                            allEmbeddings = allEmbeddings,
                            context = context,
                            onFaceDetected = onFaceDetected,
                            onFaceMatched = onFaceMatched
                        )
                    }
                    imageProxy.close()
                }
            }
        
        val cameraSelector = CameraSelector.DEFAULT_FRONT_CAMERA
        
        try {
            cameraProvider.unbindAll()
            cameraProvider.bindToLifecycle(
                lifecycleOwner,
                cameraSelector,
                preview,
                imageAnalyzer
            )
        } catch (e: Exception) {
            android.util.Log.e("FaceScanner", "Camera binding failed", e)
        }
    }
}

@androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
private fun processImageForFaceRecognition(
    imageProxy: ImageProxy,
    allEmbeddings: List<com.opsifipunch.data.model.FaceEmbedding>,
    context: android.content.Context,
    onFaceDetected: (Boolean, android.graphics.Rect?) -> Unit,
    onFaceMatched: (ScanResultNew) -> Unit
) {
    val mediaImage = imageProxy.image ?: return
    
    val bitmap = imageProxyToBitmap(imageProxy) ?: return
    
    val mediaPipeDetector = com.opsifipunch.utils.MediaPipeFaceDetector(context)
    val faceNetModel = com.opsifipunch.utils.FaceNetModel(context)
    
    try {
        val faces = mediaPipeDetector.getAllCroppedFaces(bitmap)
        
        if (faces.isNotEmpty()) {
            val (croppedFace, bounds) = faces[0]
            onFaceDetected(true, bounds)
            
            // Continue with existing logic
            
            // Generate embedding for detected face
            val queryEmbedding = faceNetModel.getFaceEmbedding(croppedFace)
            
            if (queryEmbedding != null && allEmbeddings.isNotEmpty()) {
                // Find best match
                var bestMatch: com.opsifipunch.data.model.FaceEmbedding? = null
                var bestSimilarity = 0f
                
                allEmbeddings.forEach { storedEmbedding ->
                    try {
                        val storedArray = JSONArray(storedEmbedding.embedding)
                        val storedFloatArray = FloatArray(storedArray.length()) { i ->
                            storedArray.getDouble(i).toFloat()
                        }
                        
                        val similarity = com.opsifipunch.utils.FaceNetModel.cosineSimilarity(
                            queryEmbedding,
                            storedFloatArray
                        )
                        
                        if (similarity > bestSimilarity) {
                            bestSimilarity = similarity
                            bestMatch = storedEmbedding
                        }
                    } catch (e: Exception) {
                        android.util.Log.e("FaceScanner", "Error comparing embedding: ${e.message}")
                    }
                }
                // Threshold set to 0.60 (60%) to avoid false matches
                val threshold = 0.65f
                
                val matchResult = bestMatch
                if (bestSimilarity > threshold && matchResult != null) {
                    onFaceMatched(
                        ScanResultNew(
                            isMatch = true,
                            userName = matchResult.userName,
                            confidence = bestSimilarity
                        )
                    )
                    android.util.Log.d("FaceScanner", "✓ MATCH: ${matchResult.userName} (${bestSimilarity * 100}%)")
                } else {
                    onFaceMatched(ScanResultNew(isMatch = false))
                    android.util.Log.d("FaceScanner", "✗ No match (best: ${bestSimilarity * 100}%)")
                }
            }
        } else {
            onFaceDetected(false, null)
        }
    } catch (e: Exception) {
        android.util.Log.e("FaceScanner", "Error processing image: ${e.message}", e)
    } finally {
        mediaPipeDetector.close()
        faceNetModel.close()
    }
}

@androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
private fun imageProxyToBitmap(imageProxy: ImageProxy): Bitmap? {
    return try {
        val mediaImage = imageProxy.image ?: return null
        
        // Convert YUV to Bitmap
        val yBuffer = mediaImage.planes[0].buffer
        val uBuffer = mediaImage.planes[1].buffer
        val vBuffer = mediaImage.planes[2].buffer

        val ySize = yBuffer.remaining()
        val uSize = uBuffer.remaining()
        val vSize = vBuffer.remaining()

        val nv21 = ByteArray(ySize + uSize + vSize)
        yBuffer.get(nv21, 0, ySize)
        vBuffer.get(nv21, ySize, vSize)
        uBuffer.get(nv21, ySize + vSize, uSize)

        val yuvImage = android.graphics.YuvImage(nv21, android.graphics.ImageFormat.NV21, 
            mediaImage.width, mediaImage.height, null)
        val out = java.io.ByteArrayOutputStream()
        yuvImage.compressToJpeg(android.graphics.Rect(0, 0, mediaImage.width, mediaImage.height), 100, out)
        val imageBytes = out.toByteArray()
        val bitmap = android.graphics.BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
        
        // Rotate and mirror for front camera
        val matrix = android.graphics.Matrix()
        matrix.postRotate(imageProxy.imageInfo.rotationDegrees.toFloat())
        matrix.postScale(-1f, 1f)
        
        Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
    } catch (e: Exception) {
        android.util.Log.e("FaceScanner", "Error converting ImageProxy to Bitmap: ${e.message}", e)
        null
    }
}

private suspend fun markAttendanceForUser(
    context: Context,
    userName: String,
    database: com.opsifipunch.data.database.AppDatabase,
    hasLocationPermission: Boolean
) = withContext(Dispatchers.IO) {
    try {
        val preferenceManager = PreferenceManager.getInstance(context)
        
        // Check cooldown period
        val cooldownMinutes = preferenceManager.getAttendanceCooldownMinutes()
        val lastAttendanceTime = preferenceManager.getLastAttendanceTime(userName)
        val currentTime = System.currentTimeMillis()
        val timeDifferenceMillis = currentTime - lastAttendanceTime
        val timeDifferenceMinutes = timeDifferenceMillis / (1000 * 60)
        
        if (lastAttendanceTime > 0 && timeDifferenceMinutes < cooldownMinutes) {
            // Cooldown period not elapsed
            val remainingMinutes = cooldownMinutes - timeDifferenceMinutes
            val remainingSeconds = ((cooldownMinutes * 60 * 1000) - timeDifferenceMillis) / 1000
            android.util.Log.w(
                "AttendanceMarker", 
                "⏱️ Cooldown active for $userName. Last marked: ${timeDifferenceMinutes}m ago. " +
                "Wait $remainingMinutes more minutes ($remainingSeconds seconds) before next attendance mark."
            )
            return@withContext
        }
        
        // Get user_id from database using userName
        val user = database.userDao().getUserByName(userName)
        if (user?.user_id == null) {
            android.util.Log.e("AttendanceMarker", "❌ User not found in database: $userName")
            return@withContext
        }
        
        val userId = user.user_id.toIntOrNull()
        if (userId == null) {
            android.util.Log.e("AttendanceMarker", "❌ Invalid user_id: ${user.user_id}")
            return@withContext
        }
        
        // Get location if permission granted
        var latitude = 0.0
        var longitude = 0.0
        
        if (hasLocationPermission) {
            val location = getCurrentLocation(context)
            if (location != null) {
                latitude = location.first
                longitude = location.second
                android.util.Log.d("AttendanceMarker", "📍 Got Location: $latitude, $longitude")
            } else {
                android.util.Log.w("AttendanceMarker", "⚠️ Could not get location coordinates")
            }
        } else {
            android.util.Log.w("AttendanceMarker", "⚠️ Location permission not granted")
        }
        
        // Call attendance API
        val token = preferenceManager.getToken()
        
        if (token.isNullOrEmpty()) {
            android.util.Log.e("AttendanceMarker", "❌ No authentication token found")
            return@withContext
        }
        
        val requestBody = AttendanceRequest(
            latitude = latitude,
            longitude = longitude,
            type = "FACIAL_RECOGNITION",
            userId = userId
        )
        
        val response = RetrofitClient.apiService.markAttendance(
            token = "Bearer $token",
            request = requestBody
        )
        
        if (response.isSuccessful) {
            val responseBody = response.body()
            // Save the current time as last attendance time
            preferenceManager.setLastAttendanceTime(userName, currentTime)
            android.util.Log.d("AttendanceMarker", "✅ Attendance marked successfully for $userName (ID: $userId)")
            android.util.Log.d("AttendanceMarker", "📊 Response: $responseBody")
            android.util.Log.d("AttendanceMarker", "⏰ Next attendance allowed after: ${cooldownMinutes} minutes")
        } else {
            val errorBody = response.errorBody()?.string()
            android.util.Log.e("AttendanceMarker", "❌ Failed to mark attendance: $errorBody")
        }
        
    } catch (e: Exception) {
        android.util.Log.e("AttendanceMarker", "❌ Error marking attendance: ${e.message}", e)
    }
}

@Suppress("DEPRECATION")
private suspend fun getCurrentLocation(context: Context): Pair<Double, Double>? {
    return withContext(Dispatchers.IO) {
        try {
            val locationManager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            
            // Check if location services are enabled
            if (!locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER) && 
                !locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                android.util.Log.w("AttendanceMarker", "⚠️ Location services disabled")
                return@withContext null
            }
            
            // First try to get last known location
            var location: Location? = null
            
            // Try GPS first (more accurate)
            try {
                location = locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
                if (location != null) {
                    android.util.Log.d("AttendanceMarker", "📍 Got GPS location: ${location.latitude}, ${location.longitude}")
                    return@withContext Pair(location.latitude, location.longitude)
                }
            } catch (e: SecurityException) {
                android.util.Log.w("AttendanceMarker", "⚠️ GPS location access denied")
            }
            
            // Try Network provider if GPS failed
            try {
                location = locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
                if (location != null) {
                    android.util.Log.d("AttendanceMarker", "📍 Got Network location: ${location.latitude}, ${location.longitude}")
                    return@withContext Pair(location.latitude, location.longitude)
                }
            } catch (e: SecurityException) {
                android.util.Log.w("AttendanceMarker", "⚠️ Network location access denied")
            }
            
            // If no last known location, try to request fresh location (with timeout)
            try {
                var freshLocation: Location? = null
                val locationListener = object : LocationListener {
                    override fun onLocationChanged(loc: Location) {
                        freshLocation = loc
                        android.util.Log.d("AttendanceMarker", "🆕 Fresh location: ${loc.latitude}, ${loc.longitude}")
                    }
                    override fun onStatusChanged(provider: String?, status: Int, extras: android.os.Bundle?) {}
                    override fun onProviderEnabled(provider: String) {}
                    override fun onProviderDisabled(provider: String) {}
                }
                
                // Request location updates
                if (locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                    locationManager.requestLocationUpdates(
                        LocationManager.GPS_PROVIDER, 
                        0L, 
                        0f, 
                        locationListener
                    )
                } else if (locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                    locationManager.requestLocationUpdates(
                        LocationManager.NETWORK_PROVIDER, 
                        0L, 
                        0f, 
                        locationListener
                    )
                }
                
                // Wait up to 5 seconds for location
                var attempts = 0
                while (freshLocation == null && attempts < 10) {
                    delay(500)
                    attempts++
                }
                
                // Remove listener
                try {
                    locationManager.removeUpdates(locationListener)
                } catch (e: Exception) {
                    // Ignore cleanup errors
                }
                
                if (freshLocation != null) {
                    return@withContext Pair(freshLocation!!.latitude, freshLocation!!.longitude)
                }
            } catch (e: SecurityException) {
                android.util.Log.w("AttendanceMarker", "⚠️ Failed to request fresh location: ${e.message}")
            }
            
            android.util.Log.w("AttendanceMarker", "⚠️ No location available")
            null
            
        } catch (e: Exception) {
            android.util.Log.e("AttendanceMarker", "❌ Error getting location: ${e.message}")
            null
        }
    }
}
