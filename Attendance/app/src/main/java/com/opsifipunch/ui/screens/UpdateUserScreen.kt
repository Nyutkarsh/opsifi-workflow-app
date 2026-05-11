package com.opsifipunch.ui.screens

import android.Manifest
import android.content.Context
import android.graphics.Bitmap
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import coil.compose.AsyncImage
import com.google.accompanist.permissions.ExperimentalPermissionsApi
import com.google.accompanist.permissions.isGranted
import com.google.accompanist.permissions.rememberPermissionState
import com.opsifipunch.data.models.ApiUser
import com.opsifipunch.data.models.FaceUploadRequest
import com.opsifipunch.data.models.SaveFacePrintRequest
import com.opsifipunch.data.models.FaceIdentifierUrl
import com.opsifipunch.data.models.UploadProgress
import com.opsifipunch.data.api.RetrofitClient
import com.opsifipunch.utils.PreferenceManager
import com.opsifipunch.ui.theme.*
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import java.util.concurrent.Executors
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.RequestBody
import java.io.ByteArrayOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@OptIn(ExperimentalMaterial3Api::class, ExperimentalPermissionsApi::class)
@Composable
fun UpdateUserScreen(
    apiUser: ApiUser,
    onUserUpdated: () -> Unit,
    onBack: () -> Unit
) {
    val context = LocalContext.current
    val coroutineScope = rememberCoroutineScope()
    val cameraPermissionState = rememberPermissionState(Manifest.permission.CAMERA)
    
    var existingUser by remember { mutableStateOf<com.opsifipunch.data.model.User?>(null) }
    var existingEmbeddings by remember { mutableStateOf<List<com.opsifipunch.data.model.FaceEmbedding>>(emptyList()) }
    var existingUserPhoto by remember { mutableStateOf<String?>(null) }
    var capturedImages by remember { mutableStateOf<List<Bitmap>>(emptyList()) }
    var showCamera by remember { mutableStateOf(false) }
    var isProcessing by remember { mutableStateOf(false) }
    var processingStatus by remember { mutableStateOf("") }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(true) }
    var hasExistingFaceData by remember { mutableStateOf(false) }
    var uploadProgress by remember { mutableStateOf<UploadProgress?>(null) }
    var showBottomSheet by remember { mutableStateOf(false) }
//    var showBottomSheet by remember { mutableStateOf(false) }
    
    val requiredImages = 3
    val imageTypes = listOf("FRONT_PROFILE", "LEFT_PROFILE", "RIGHT_PROFILE")
    
    // Check if user already exists in local database with face scan data
    LaunchedEffect(apiUser.user_id) {
        android.util.Log.d("UpdateUser", "=== LOADING DATA FOR USER_ID: ${apiUser.user_id} ===")
        isLoading = true
        
        // Reset state first to ensure clean state
        existingUser = null
        existingEmbeddings = emptyList()
        hasExistingFaceData = false
        existingUserPhoto = null
        errorMessage = null
        
        try {
            val database = com.opsifipunch.data.database.AppDatabase.getDatabase(context)
            
            // Query user by API user_id to get local database record
            val user = database.userDao().getUserByUserId(apiUser.user_id)
            android.util.Log.d("UpdateUser", "=== Query by API user_id '${apiUser.user_id}' result: $user ===")
            
            if (user != null) {
                // Use the local database ID to get face embeddings
                val embeddings = database.faceEmbeddingDao().getEmbeddingsByUserId(user.id) // user.id is local DB primary key
                android.util.Log.d("UpdateUser", "=== FOUND USER: ${user.name} ===")
                android.util.Log.d("UpdateUser", "=== API USER_ID: '${user.user_id}' (matches '${apiUser.user_id}') ===")
                android.util.Log.d("UpdateUser", "=== LOCAL DB ID: ${user.id} (used for embeddings query) ===")
                android.util.Log.d("UpdateUser", "=== EMBEDDINGS COUNT: ${embeddings.size} ===")
                android.util.Log.d("UpdateUser", "=== PHOTO PATH: '${user.photoPath}' ===")
                
                // Update UI state
                existingUser = user
                existingEmbeddings = embeddings
                hasExistingFaceData = embeddings.isNotEmpty()
                existingUserPhoto = if (user.photoPath.isNotEmpty()) user.photoPath else null
                
                android.util.Log.d("UpdateUser", "=== UI STATE UPDATED: hasExistingFaceData = $hasExistingFaceData ===")
            } else {
                android.util.Log.d("UpdateUser", "=== NO USER FOUND FOR API USER_ID: '${apiUser.user_id}' ===")
                
                // Let's check all users in database for debugging
                val allUsers = database.userDao().getAllUsersList()
                android.util.Log.d("UpdateUser", "=== ALL USERS IN DATABASE (${allUsers.size}): ===")
                
                if (allUsers.isEmpty()) {
                    android.util.Log.d("UpdateUser", "❌ NO USERS FOUND IN DATABASE")
                } else {
                    allUsers.forEachIndexed { index, dbUser ->
                        // Get embeddings for each user
                        val userEmbeddings = database.faceEmbeddingDao().getEmbeddingsByUserId(dbUser.id)
                        android.util.Log.d("UpdateUser", "[$index] User: name='${dbUser.name}', api_user_id='${dbUser.user_id}', local_id=${dbUser.id}, embeddings=${userEmbeddings.size}")
                        android.util.Log.d("UpdateUser", "    - username='${dbUser.username}', photoPath='${dbUser.photoPath}'")
                        android.util.Log.d("UpdateUser", "    - timestamp=${dbUser.timestamp}")
                        
                        // Show embedding details
                        if (userEmbeddings.isNotEmpty()) {
                            android.util.Log.d("UpdateUser", "    - EMBEDDINGS:")
                            userEmbeddings.forEachIndexed { embIndex, embedding ->
                                android.util.Log.d("UpdateUser", "      [$embIndex] id=${embedding.id}, userName='${embedding.userName}', size=${embedding.embedding.length}")
                            }
                        } else {
                            android.util.Log.d("UpdateUser", "    - ❌ NO EMBEDDINGS FOUND")
                        }
                        android.util.Log.d("UpdateUser", "    ---")
                    }
                }
                
                // Also check all embeddings in database
                val allEmbeddings = database.faceEmbeddingDao().getAllEmbeddingsList()
                android.util.Log.d("UpdateUser", "=== ALL EMBEDDINGS IN DATABASE (${allEmbeddings.size}): ===")
                if (allEmbeddings.isEmpty()) {
                    android.util.Log.d("UpdateUser", "❌ NO EMBEDDINGS FOUND IN DATABASE AT ALL")
                } else {
                    allEmbeddings.forEach { embedding ->
                        android.util.Log.d("UpdateUser", "Embedding: id=${embedding.id}, userId=${embedding.userId}, userName='${embedding.userName}', timestamp=${embedding.timestamp}")
                    }
                }
                
                existingUser = null
                existingEmbeddings = emptyList()
                hasExistingFaceData = false
                existingUserPhoto = null
            }
        } catch (e: Exception) {
            android.util.Log.e("UpdateUser", "=== ERROR: ${e.message} ===", e)
            errorMessage = "Failed to load existing user data: ${e.message}"
            
            // Reset state on error
            existingUser = null
            existingEmbeddings = emptyList()
            hasExistingFaceData = false
            existingUserPhoto = null
        } finally {
            isLoading = false
            android.util.Log.d("UpdateUser", "=== LOADING COMPLETE: hasExistingFaceData = $hasExistingFaceData ===")
        }
    }
    
    val pickImagesLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickMultipleVisualMedia(maxItems = 3)
    ) { uris ->
        coroutineScope.launch {
            val bitmaps = uris.mapNotNull { uri ->
                try {
                    val inputStream = context.contentResolver.openInputStream(uri)
                    val bitmap = android.graphics.BitmapFactory.decodeStream(inputStream)
                    inputStream?.close()
                    bitmap
                } catch (e: Exception) {
                    null
                }
            }
            capturedImages = bitmaps
        }
    }
    
    if (showCamera && cameraPermissionState.status.isGranted) {
        CameraCaptureScreenUpdate(
            onImageCaptured = { bitmap ->
                capturedImages = capturedImages + bitmap
                showCamera = false // Close camera after capturing one image
            },
            onClose = { showCamera = false },
            capturedCount = capturedImages.size,
            requiredCount = requiredImages
        )
    } else if (isLoading) {
        // Loading state
        Box(
            modifier = Modifier.fillMaxSize(),
            contentAlignment = Alignment.Center
        ) {
            CircularProgressIndicator(color = PrimaryPurple)
        }
    } else {
        Column(modifier = Modifier.fillMaxSize()) {
            // Header with White Background (matching UsersListScreen)
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = Color.White,
                shadowElevation = 0.dp
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .statusBarsPadding()
                        .padding(horizontal = 20.dp, vertical = 16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    IconButton(
                        onClick = onBack,
                        modifier = Modifier.size(40.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Back",
                            tint = TextPrimary,
                            modifier = Modifier.size(24.dp)
                        )
                    }
                    Spacer(modifier = Modifier.width(12.dp))
                    Text(
                        text = if (existingUser != null) "Update Face Scan" else "Add Face Scan",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                }
            }
            
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .background(Color(0xFFF8F8F8))
                    .verticalScroll(rememberScrollState())
                    .padding(24.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                // User Information Card (Non-editable) - No shadow
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        Text(
                            text = "User Information",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                        Spacer(modifier = Modifier.height(16.dp))
                        
                        // User Photo
                        Row(
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            // User Photo with Gradient Border
                            Box(
                                modifier = Modifier.size(60.dp)
                            ) {
                                Box(
                                    modifier = Modifier
                                        .size(60.dp)
                                        .clip(CircleShape)
                                        .background(
                                            brush = Brush.linearGradient(
                                                colors = listOf(GradientStart, GradientEnd)
                                            )
                                        )
                                        .padding(3.dp)
                                ) {
                                    Box(
                                        modifier = Modifier
                                            .fillMaxSize()
                                            .clip(CircleShape)
                                            .background(Color.White),
                                        contentAlignment = Alignment.Center
                                    ) {
                                        if (!apiUser.profileImage.isNullOrEmpty() || !apiUser.image.isNullOrEmpty()) {
                                            AsyncImage(
                                                model = apiUser.profileImage ?: apiUser.image,
                                                contentDescription = "User Photo",
                                                modifier = Modifier
                                                    .fillMaxSize()
                                                    .clip(CircleShape)
                                            )
                                        } else {
                                            Text(
                                                text = apiUser.name.firstOrNull()?.uppercase() ?: "?",
                                                fontSize = 20.sp,
                                                fontWeight = FontWeight.Bold,
                                                color = PrimaryPurple
                                            )
                                        }
                                    }
                                }
                            }
                            
                            Spacer(modifier = Modifier.width(16.dp))
                            
                            Column {
                                Text(
                                    text = apiUser.name,
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                                Spacer(modifier = Modifier.height(4.dp))
                                Text(
                                    text = "(${apiUser.username})",
                                    fontSize = 14.sp,
                                    color = TextSecondary
                                )
                            }
                        }
                    }
                }
                
                // Existing Face Scans Status
                if (hasExistingFaceData && existingEmbeddings.isNotEmpty()) {
                    Card(
                        modifier = Modifier.fillMaxWidth(),
                        colors = CardDefaults.cardColors(containerColor = AccentGreen.copy(alpha = 0.1f)),
                        shape = RoundedCornerShape(16.dp)
                    ) {
                        Column(modifier = Modifier.padding(20.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(
                                    imageVector = Icons.Default.CheckCircle,
                                    contentDescription = null,
                                    tint = AccentGreen
                                )
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    "Face Scan Already Added",
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            }
                            Spacer(modifier = Modifier.height(12.dp))
                            
                            // Show stored photos if available (all 3 images)
                            if (hasExistingFaceData) {
                                // Get server image URLs from database
                                var displayImageUrls by remember { mutableStateOf<List<String>>(emptyList()) }
                                val baseUrl = com.opsifipunch.utils.Constants.CLOUDFRONT_BASE_URL
                                
                                LaunchedEffect(existingUser?.id) {
                                    existingUser?.let { user ->
                                        android.util.Log.d("UpdateUser", "Loading images for user: ${user.name}")
                                        android.util.Log.d("UpdateUser", "Server image paths: '${user.serverImagePaths}'")
                                        android.util.Log.d("UpdateUser", "Local photo path: '${user.photoPath}'")
                                        
                                        val imageUrls = mutableListOf<String>()
                                        
                                        // First try to load server images
                                        if (user.serverImagePaths.isNotEmpty()) {
                                            try {
                                                val serverPaths = JSONArray(user.serverImagePaths)
                                                android.util.Log.d("UpdateUser", "Parsing ${serverPaths.length()} server paths")
                                                
                                                for (i in 0 until serverPaths.length()) {
                                                    val serverPath = serverPaths.getString(i)
                                                    val fullUrl = if (serverPath.startsWith("http")) {
                                                        serverPath // Already a full URL
                                                    } else {
                                                        "$baseUrl$serverPath" // Add base URL
                                                    }
                                                    imageUrls.add(fullUrl)
                                                    android.util.Log.d("UpdateUser", "Added server image URL: $fullUrl")
                                                }
                                            } catch (e: Exception) {
                                                android.util.Log.e("UpdateUser", "Error parsing server image paths: ${e.message}")
                                            }
                                        }
                                        
                                        // If no server images, try to show local image
                                        if (imageUrls.isEmpty() && user.photoPath.isNotEmpty()) {
                                            android.util.Log.d("UpdateUser", "Using local photo path: ${user.photoPath}")
                                            // Check if local file exists
                                            val localFile = java.io.File(user.photoPath)
                                            if (localFile.exists()) {
                                                imageUrls.add("file://${user.photoPath}")
                                                android.util.Log.d("UpdateUser", "Added local image URL: file://${user.photoPath}")
                                            } else {
                                                android.util.Log.w("UpdateUser", "Local image file not found: ${user.photoPath}")
                                            }
                                        }
                                        
                                        displayImageUrls = imageUrls
                                        android.util.Log.d("UpdateUser", "Final display URLs: $imageUrls")
                                    }
                                }
                                
                                if (displayImageUrls.isNotEmpty()) {
                                    Column {
                                        Text(
                                            "Current Face Scan Images (${displayImageUrls.size})",
                                            fontSize = 16.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = AccentGreen
                                        )
                                        Spacer(modifier = Modifier.height(12.dp))
                                        
                                        // Show all stored images in a row
                                        LazyRow(
                                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                                        ) {
                                            items(displayImageUrls) { imageUrl ->
                                                Box(
                                                    modifier = Modifier
                                                        .size(80.dp)
                                                        .clip(RoundedCornerShape(12.dp))
                                                        .border(2.dp, AccentGreen, RoundedCornerShape(12.dp))
                                                ) {
                                                    AsyncImage(
                                                        model = imageUrl, // Always server URL now
                                                        contentDescription = "Stored Face Photo",
                                                        modifier = Modifier.fillMaxSize(),
                                                        onError = { error ->
                                                            android.util.Log.e("UpdateUser", "Error loading image: $imageUrl - ${error.result.throwable.message}")
                                                        }
                                                    )
                                                }
                                            }
                                        }
                                        Spacer(modifier = Modifier.height(12.dp))
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Collapsible Instructions Card
                var showInstructions by remember { mutableStateOf(false) }
                
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PrimaryPurple.copy(alpha = 0.1f)),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        // Header - Always visible
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { showInstructions = !showInstructions },
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(
                                imageVector = Icons.Default.Info,
                                contentDescription = null,
                                tint = PrimaryPurple
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                "How to add face scan?",
                                fontSize = 16.sp,
                                fontWeight = FontWeight.Bold,
                                color = TextPrimary,
                                modifier = Modifier.weight(1f)
                            )
                            Icon(
                                imageVector = if (showInstructions) Icons.Default.ExpandLess else Icons.Default.ExpandMore,
                                contentDescription = if (showInstructions) "Hide instructions" else "Show instructions",
                                tint = PrimaryPurple
                            )
                        }
                        
                        // Collapsible content
                        if (showInstructions) {
                            Spacer(modifier = Modifier.height(12.dp))
                            Text(
                                if (hasExistingFaceData) "Update ${requiredImages} Photos" else "Capture ${requiredImages} Photos",
                                fontSize = 14.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = PrimaryPurple
                            )
                            Spacer(modifier = Modifier.height(8.dp))
                            Text(
                                "• Look straight at the camera\n" +
                                "• Ensure good lighting\n" +
                                "• Try different angles (front, slight left, slight right)\n" +
                                "• Keep your face clearly visible",
                                fontSize = 14.sp,
                                color = TextSecondary,
                                lineHeight = 20.sp
                            )
                        }
                    }
                }
                
                // Three Image Boxes Layout
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        Text(
                            text = "Face Images (${capturedImages.size}/3)",
                            fontSize = 16.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                        Spacer(modifier = Modifier.height(16.dp))
                        
                        // Three boxes in a row
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            repeat(3) { index ->
                                Box(
                                    modifier = Modifier
                                        .weight(1f)
                                        .aspectRatio(1f)
                                        .clip(RoundedCornerShape(12.dp))
                                        .background(
                                            if (index < capturedImages.size) Color.Transparent
                                            else Color(0xFFF5F5F5)
                                        )
                                        .border(
                                            1.dp,
                                            if (index < capturedImages.size) Color.Transparent
                                            else Color(0xFFE0E0E0),
                                            RoundedCornerShape(12.dp)
                                        )
                                        .clickable {
                                            if (index >= capturedImages.size && !isProcessing) {
                                                showBottomSheet = true
                                            }
                                        },
                                    contentAlignment = Alignment.Center
                                ) {
                                    if (index < capturedImages.size) {
                                        // Show captured image
                                        Image(
                                            bitmap = capturedImages[index].asImageBitmap(),
                                            contentDescription = "Captured Image ${index + 1}",
                                            modifier = Modifier
                                                .fillMaxSize()
                                                .clip(RoundedCornerShape(12.dp))
                                        )
                                    } else {
                                        // Show + icon for empty slots
                                        Column(
                                            horizontalAlignment = Alignment.CenterHorizontally
                                        ) {
                                            Icon(
                                                imageVector = Icons.Default.Add,
                                                contentDescription = "Add Image",
                                                tint = PrimaryPurple,
                                                modifier = Modifier.size(32.dp)
                                            )
                                            Spacer(modifier = Modifier.height(4.dp))
                                            Text(
                                                text = "Photo ${index + 1}",
                                                fontSize = 12.sp,
                                                color = TextSecondary
                                            )
                                        }
                                    }
                                }
                            }
                        }
                        
                        // Reset button for existing users or when images are captured
                        if ((hasExistingFaceData || capturedImages.isNotEmpty()) && !isProcessing) {
                            Spacer(modifier = Modifier.height(12.dp))
                            TextButton(
                                onClick = { capturedImages = emptyList() },
                                enabled = !isProcessing
                            ) {
                                Icon(Icons.Default.Refresh, contentDescription = null)
                                Spacer(modifier = Modifier.width(4.dp))
                                Text(if (hasExistingFaceData) "Reset Images" else "Clear Images")
                            }
                        }
                    }
                }
                
                // Save/Update Button - Always visible
                Button(
                    onClick = {
                        coroutineScope.launch {
                            isProcessing = true
                            try {
                                processingStatus = "Validating images..."
                                updateUserWithServerUpload(
                                    context = context,
                                    apiUser = apiUser,
                                    images = capturedImages,
                                    existingUser = existingUser,
                                    onProgress = { status -> processingStatus = status },
                                    onUploadProgress = { progress -> uploadProgress = progress }
                                )
                                
                                val successMessage = if (hasExistingFaceData) {
                                    "✓ Face scan updated successfully! Images uploaded to server."
                                } else {
                                    "✓ Face scan added successfully! Images uploaded to server."
                                }
                                
                                android.widget.Toast.makeText(
                                    context,
                                    successMessage,
                                    android.widget.Toast.LENGTH_LONG
                                ).show()
                                
                                onUserUpdated()
                            } catch (e: Exception) {
                                errorMessage = e.message
                                android.util.Log.e("UpdateUser", "Error: ${e.message}", e)
                            } finally {
                                isProcessing = false
                                uploadProgress = null
                            }
                        }
                    },
                    enabled = !isProcessing && capturedImages.size >= requiredImages,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(56.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = if (isProcessing) Color.Gray else if (capturedImages.size >= requiredImages) AccentGreen else Color.Gray,
                        disabledContainerColor = Color.Gray
                    ),
                    shape = RoundedCornerShape(16.dp)
                    ) {
                        if (isProcessing) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    CircularProgressIndicator(
                                        modifier = Modifier.size(20.dp),
                                        color = Color.White,
                                        strokeWidth = 2.dp
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        processingStatus.ifEmpty { "Processing..." },
                                        color = Color.White,
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp
                                    )
                                }
                                uploadProgress?.let { progress ->
                                    Spacer(modifier = Modifier.height(4.dp))
                                    Text(
                                        "${progress.imageType} (${progress.currentIndex}/${progress.totalCount})",
                                        color = Color.White.copy(alpha = 0.8f),
                                        fontSize = 12.sp
                                    )
                                }
                            }
                        } else {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(Icons.Default.CheckCircle, contentDescription = null, tint = Color.White)
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    if (hasExistingFaceData) "Update Face Scan" else "Add Face Scan",
                                    color = Color.White,
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 16.sp
                                )
                            }
                        }
                    }
                
                // Error Message - Show as Alert Dialog for better UX
                errorMessage?.let { error ->
                    var showErrorDialog by remember { mutableStateOf(true) }
                    
                    if (showErrorDialog) {
                        androidx.compose.material3.AlertDialog(
                            onDismissRequest = { 
                                showErrorDialog = false
                                errorMessage = null
                            },
                            title = {
                                Text(
                                    "Face Scan Error",
                                    fontWeight = FontWeight.Bold,
                                    color = AccentRed
                                )
                            },
                            text = {
                                Text(
                                    when {
                                        error.contains("No face detected") -> 
                                            "No face was detected in the image. Please ensure your face is clearly visible and try again."
                                        error.contains("Failed to generate embedding") || error.contains("Failed to generate face embedding") -> 
                                            "Unable to process the face image. Please try with a clearer photo."
                                        error.contains("Face recognition model") -> 
                                            "Face recognition system is not available. Please try again later."
                                        error.contains("Authentication token not found") ->
                                            "Your session has expired. Please logout and login again."
                                        error.contains("Failed to get upload URLs") ->
                                            "Unable to connect to server for image upload. Please check your internet connection."
                                        error.contains("Failed to upload image") ->
                                            "Image upload failed. Please check your internet connection and try again."
                                        error.contains("Failed to save face print data") ->
                                            "Face data could not be saved to server. Please try again."
                                        error.contains("Tenant ID not found") ->
                                            "Account configuration issue. Please contact support."
                                        error.contains("Invalid user ID") ->
                                            "User account issue. Please contact support."
                                        else -> error
                                    },
                                    fontSize = 14.sp,
                                    color = TextPrimary
                                )
                            },
                            confirmButton = {
                                TextButton(
                                    onClick = { 
                                        showErrorDialog = false
                                        errorMessage = null
                                    }
                                ) {
                                    Text("OK", color = PrimaryPurple)
                                }
                            },
                            containerColor = Color.White,
                            shape = RoundedCornerShape(16.dp)
                        )
                    }
                }
                
                // Bottom margin for better scrolling
                Spacer(modifier = Modifier.height(40.dp))
            }
        }
        
        // Bottom Sheet for Image Selection
        if (showBottomSheet) {
            androidx.compose.material3.ModalBottomSheet(
                onDismissRequest = { showBottomSheet = false },
                containerColor = Color.White,
                shape = RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(20.dp)
                ) {
                    Text(
                        text = "Add Face Image",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary,
                        modifier = Modifier.align(Alignment.CenterHorizontally)
                    )
                    Spacer(modifier = Modifier.height(20.dp))
                    
                    // Camera Option
                    Card(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                showBottomSheet = false
                                if (cameraPermissionState.status.isGranted) {
                                    showCamera = true
                                } else {
                                    cameraPermissionState.launchPermissionRequest()
                                }
                            },
                        colors = CardDefaults.cardColors(containerColor = Color(0xFFF8F9FA)),
                        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                        shape = RoundedCornerShape(12.dp)
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(48.dp)
                                    .background(
                                        brush = Brush.linearGradient(
                                            colors = listOf(GradientStart, GradientEnd)
                                        ),
                                        shape = RoundedCornerShape(10.dp)
                                    ),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.CameraAlt,
                                    contentDescription = "Camera",
                                    tint = Color.White,
                                    modifier = Modifier.size(24.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(16.dp))
                            Column {
                                Text(
                                    text = "Take Photo",
                                    fontSize = 16.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = TextPrimary
                                )
                                Text(
                                    text = "Use camera to capture image",
                                    fontSize = 14.sp,
                                    color = TextSecondary
                                )
                            }
                        }
                    }
                    
                    Spacer(modifier = Modifier.height(12.dp))
                    
                    // Gallery Option
                    Card(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                showBottomSheet = false
                                pickImagesLauncher.launch(
                                    PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
                                )
                            },
                        colors = CardDefaults.cardColors(containerColor = Color(0xFFF8F9FA)),
                        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                        shape = RoundedCornerShape(12.dp)
                    ) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(48.dp)
                                    .background(
                                        brush = Brush.linearGradient(
                                            colors = listOf(GradientStart, GradientEnd)
                                        ),
                                        shape = RoundedCornerShape(10.dp)
                                    ),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Photo,
                                    contentDescription = "Gallery",
                                    tint = Color.White,
                                    modifier = Modifier.size(24.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(16.dp))
                            Column {
                                Text(
                                    text = "Choose from Gallery",
                                    fontSize = 16.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = TextPrimary
                                )
                                Text(
                                    text = "Select image from gallery",
                                    fontSize = 14.sp,
                                    color = TextSecondary
                                )
                            }
                        }
                    }
                    
                    Spacer(modifier = Modifier.height(20.dp))
                }
            }
        }
    }
}

@androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
@Composable
fun CameraCaptureScreenUpdate(
    onImageCaptured: (Bitmap) -> Unit,
    onClose: () -> Unit,
    capturedCount: Int,
    requiredCount: Int
) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    val cameraProviderFuture = remember { ProcessCameraProvider.getInstance(context) }
    val previewView = remember { PreviewView(context) }
    var imageCapture by remember { mutableStateOf<ImageCapture?>(null) }
    var isCapturing by remember { mutableStateOf(false) }
    var isBackCamera by remember { mutableStateOf(false) } // Default to front camera
    
    Box(modifier = Modifier.fillMaxSize()) {
        AndroidView(
            factory = { previewView },
            modifier = Modifier.fillMaxSize()
        )
        
        LaunchedEffect(cameraProviderFuture, isBackCamera) {
            val cameraProvider = cameraProviderFuture.get()
            val preview = Preview.Builder().build().also {
                it.setSurfaceProvider(previewView.surfaceProvider)
            }
            
            imageCapture = ImageCapture.Builder()
                .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
                .build()
            
            val cameraSelector = if (isBackCamera) {
                CameraSelector.DEFAULT_BACK_CAMERA
            } else {
                CameraSelector.DEFAULT_FRONT_CAMERA
            }
            
            try {
                cameraProvider.unbindAll()
                cameraProvider.bindToLifecycle(
                    lifecycleOwner,
                    cameraSelector,
                    preview,
                    imageCapture
                )
            } catch (e: Exception) {
                android.util.Log.e("Camera", "Binding failed", e)
            }
        }
        
        // Overlay
        Column(
            modifier = Modifier
                .fillMaxSize()
                .background(Color.Black.copy(alpha = 0.3f))
        ) {
            // Top Bar
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .statusBarsPadding()
                    .padding(16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                IconButton(onClick = onClose) {
                    Icon(Icons.Default.Close, contentDescription = "Close", tint = Color.White)
                }
                Text(
                    "Photo $capturedCount of $requiredCount",
                    color = Color.White,
                    fontWeight = FontWeight.Bold,
                    fontSize = 18.sp
                )
                // Camera Switch Button
                IconButton(
                    onClick = { isBackCamera = !isBackCamera }
                ) {
                    Icon(
                        imageVector = Icons.Default.FlipCameraAndroid,
                        contentDescription = if (isBackCamera) "Switch to Front" else "Switch to Back",
                        tint = Color.White
                    )
                }
            }
            
            Spacer(modifier = Modifier.weight(1f))
            
            // Camera Type Indicator
            Box(
                modifier = Modifier
                    .align(Alignment.CenterHorizontally)
                    .background(Color.Black.copy(alpha = 0.7f), RoundedCornerShape(20.dp))
                    .padding(horizontal = 16.dp, vertical = 8.dp)
            ) {
                Text(
                    text = if (isBackCamera) "📷 Back Camera" else "🤳 Front Camera",
                    color = Color.White,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Medium
                )
            }
            
            Spacer(modifier = Modifier.height(16.dp))
            
            // Instructions
            Text(
                "Position your face in the frame",
                modifier = Modifier
                    .align(Alignment.CenterHorizontally)
                    .background(Color.Black.copy(alpha = 0.7f), RoundedCornerShape(8.dp))
                    .padding(16.dp),
                color = Color.White,
                fontSize = 16.sp,
                textAlign = TextAlign.Center
            )
            
            Spacer(modifier = Modifier.height(32.dp))
            
            // Capture Button
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(bottom = 48.dp),
                contentAlignment = Alignment.Center
            ) {
                IconButton(
                    onClick = {
                        if (!isCapturing) {
                            isCapturing = true
                            imageCapture?.takePicture(
                                Executors.newSingleThreadExecutor(),
                                object : ImageCapture.OnImageCapturedCallback() {
                                    override fun onCaptureSuccess(imageProxy: ImageProxy) {
                                        val bitmap = imageProxyToBitmapSimpleUpdate(imageProxy, isBackCamera)
                                        imageProxy.close()
                                        if (bitmap != null) {
                                            onImageCaptured(bitmap)
                                        }
                                        isCapturing = false
                                    }
                                    
                                    override fun onError(exception: ImageCaptureException) {
                                        android.util.Log.e("Camera", "Capture failed", exception)
                                        isCapturing = false
                                        isCapturing = false
                                    }
                                }
                            )
                        }
                    },
                    modifier = Modifier
                        .size(80.dp)
                        .background(Color.White, CircleShape)
                        .border(4.dp, PrimaryPurple, CircleShape),
                    enabled = !isCapturing
                ) {
                    if (isCapturing) {
                        CircularProgressIndicator(
                            modifier = Modifier.size(40.dp),
                            color = PrimaryPurple
                        )
                    }
                }
            }
        }
    }
}

@androidx.annotation.OptIn(androidx.camera.core.ExperimentalGetImage::class)
private fun imageProxyToBitmapSimpleUpdate(imageProxy: ImageProxy, isBackCamera: Boolean = false): Bitmap? {
    return try {
        val buffer = imageProxy.planes[0].buffer
        val bytes = ByteArray(buffer.remaining())
        buffer.get(bytes)
        val bitmap = android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        
        val matrix = android.graphics.Matrix()
        matrix.postRotate(imageProxy.imageInfo.rotationDegrees.toFloat())
        
        // Only flip horizontally for front camera
        if (!isBackCamera) {
            matrix.postScale(-1f, 1f)
        }
        
        Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
    } catch (e: Exception) {
        null
    }
}

private suspend fun updateUserWithServerUpload(
    context: Context,
    apiUser: ApiUser,
    images: List<Bitmap>,
    existingUser: com.opsifipunch.data.model.User?,
    onProgress: (String) -> Unit,
    onUploadProgress: (UploadProgress) -> Unit
) = withContext(Dispatchers.IO) {
    val database = com.opsifipunch.data.database.AppDatabase.getDatabase(context)
    val preferenceManager = PreferenceManager(context)
    val token = preferenceManager.getToken()
    val tenantId = preferenceManager.getTenantId()
    
    if (token.isNullOrEmpty()) {
        throw Exception("Authentication token not found. Please login again.")
    }
    
    if (tenantId.isNullOrEmpty()) {
        throw Exception("Tenant ID not found. Please contact support.")
    }
    
    var faceNetModel: com.opsifipunch.utils.FaceNetModel? = null
    var mediaPipeDetector: com.opsifipunch.utils.MediaPipeFaceDetector? = null
    val allEmbeddings = mutableListOf<FloatArray>()
    val imageTypes = listOf("FRONT_PROFILE", "LEFT_PROFILE", "RIGHT_PROFILE")
    
    try {
        // Initialize face recognition utilities
        faceNetModel = com.opsifipunch.utils.FaceNetModel(context)
        mediaPipeDetector = com.opsifipunch.utils.MediaPipeFaceDetector(context)
        
        // First, validate all images and generate embeddings
        onProgress("Validating face images...")
        images.forEachIndexed { index, bitmap ->
            val croppedFace = mediaPipeDetector?.getCroppedFace(bitmap)
            if (croppedFace == null) {
                throw Exception("No face detected in image ${index + 1}. Please ensure your face is clearly visible.")
            }
            
            val embedding = faceNetModel?.getFaceEmbedding(croppedFace)
            if (embedding == null) {
                throw Exception("Failed to generate face embedding for image ${index + 1}. Please try with a clearer photo.")
            }
            
            allEmbeddings.add(embedding)
        }
        
        // Create signed URLs for upload
        onProgress("Creating upload URLs...")
        val userId = apiUser.user_id.toIntOrNull() ?: throw Exception("Invalid user ID: ${apiUser.user_id}")
        val dateFormat = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
        val currentDate = dateFormat.format(Date())
        val timestamp = System.currentTimeMillis()
        
        val uploadRequests = images.mapIndexed { index, _ ->
            val fileName = "${currentDate}_${userId}_${timestamp}_${index + 1}.jpg"
            val folderName = "${tenantId?.lowercase()}/user/checkin/"
            val imageType = imageTypes[index]
            
            FaceUploadRequest(
                userId = userId,
                fileName = fileName,
                folderName = folderName,
                type = imageType
            )
        }
        
        val signedUrlResponse = RetrofitClient.apiService.getSignedUrls(
            token = "Bearer $token",
            request = uploadRequests
        )
        
        if (!signedUrlResponse.isSuccessful) {
            val errorBody = signedUrlResponse.errorBody()?.string()
            throw Exception("Failed to get upload URLs: $errorBody")
        }
        
        val signedUrls = signedUrlResponse.body() ?: throw Exception("Empty response from server")
        if (signedUrls.size != images.size) {
            throw Exception("Mismatch in number of signed URLs received")
        }
        
        // Upload images to server
        val uploadedUrls = mutableListOf<FaceIdentifierUrl>()
        
        images.forEachIndexed { index, bitmap ->
            val imageType = imageTypes[index]
            val signedUrl = signedUrls[index]
            
            onUploadProgress(UploadProgress(
                currentIndex = index + 1,
                totalCount = images.size,
                imageType = imageType,
                status = "Uploading"
            ))
            
            onProgress("Uploading image ${index + 1} of ${images.size} ($imageType)...")
            
            // Convert bitmap to byte array
            val outputStream = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.JPEG, 90, outputStream)
            val imageBytes = outputStream.toByteArray()
            
            // Create request body
            val requestBody = RequestBody.create(
                "image/jpeg".toMediaTypeOrNull(),
                imageBytes
            )
            
            // Upload to signed URL
            val uploadResponse = RetrofitClient.apiService.uploadImage(
                url = signedUrl.identifierUrl,
                imageData = requestBody
            )
            
            if (!uploadResponse.isSuccessful) {
                throw Exception("Failed to upload image ${index + 1}: ${uploadResponse.message()}")
            }
            
            // Store the uploaded URL info - extract path only
            val signedUrlString = signedUrl.identifierUrl
            // Extract path from signed URL (between domain and query parameters)
            val serverPath = try {
                val url = java.net.URL(signedUrlString)
                url.path // This gives us "/biacxtgf/user/checkin2026-01-24_24_1769259966799_1.jpg_FRONT_PROFILE_1769259967002"
            } catch (e: Exception) {
                android.util.Log.e("UpdateUser", "Error extracting path from URL: $signedUrlString", e)
                signedUrlString // Fallback to full URL if parsing fails
            }
            
            android.util.Log.d("UpdateUser", "Signed URL: $signedUrlString")
            android.util.Log.d("UpdateUser", "Extracted path: $serverPath")
            
            uploadedUrls.add(FaceIdentifierUrl(
                identifierUrl = serverPath,
                type = imageType
            ))
        }
        
        // Prepare face print (combined embeddings)
        onProgress("Processing face embeddings...")
        val combinedEmbeddings = JSONArray().apply {
            allEmbeddings.forEach { embedding ->
                val embeddingArray = JSONArray(embedding.toList())
                put(embeddingArray)
            }
        }
        
        // Save URLs and face print to server
        onProgress("Saving face print data...")
        val saveFacePrintRequest = SaveFacePrintRequest(
            userId = userId,
            identifierUrl = uploadedUrls,
            facePrint= ""
            // facePrint = combinedEmbeddings.toString() // Send embeddings to server
        )
        
        val saveFacePrintResponse = RetrofitClient.apiService.saveFacePrintUrls(
            token = "Bearer $token",
            request = saveFacePrintRequest
        )
        
        if (!saveFacePrintResponse.isSuccessful) {
            val errorBody = saveFacePrintResponse.errorBody()?.string()
            android.util.Log.e("UpdateUser", "Save face print failed: ${saveFacePrintResponse.code()} - $errorBody")
            throw Exception("Failed to save face print data: HTTP ${saveFacePrintResponse.code()}")
        }
        
        // Log successful response
        val responseBody = saveFacePrintResponse.body()
        android.util.Log.d("UpdateUser", "Face print saved successfully: $responseBody")
        
        // Update local database
        onProgress("Updating local database...")
        
        val localUserId = if (existingUser != null) {
            // Update existing user - delete old embeddings
            android.util.Log.d("UpdateUser", "Updating existing user with ID: ${existingUser.id}")
            // First verify old embeddings exist
            val oldEmbeddings = database.faceEmbeddingDao().getEmbeddingsByUserId(existingUser.id)
            android.util.Log.d("UpdateUser", "Found ${oldEmbeddings.size} old embeddings to delete")
            
            // Delete old embeddings
            database.faceEmbeddingDao().deleteEmbeddingsByUserId(existingUser.id)
            android.util.Log.d("UpdateUser", "Deleted old embeddings for user ID: ${existingUser.id}")
            
            // Verify deletion
            val remainingEmbeddings = database.faceEmbeddingDao().getEmbeddingsByUserId(existingUser.id)
            android.util.Log.d("UpdateUser", "Remaining embeddings after deletion: ${remainingEmbeddings.size}")
            
            existingUser.id
        } else {
            // Create new user with API data first
            val newUser = com.opsifipunch.data.model.User(
                name = apiUser.name,
                username = apiUser.username,
                user_id = apiUser.user_id,
                photoPath = "",
                faceEmbedding = "",
                serverImagePaths = ""
            )
            val insertedId = database.userDao().insertUser(newUser).toInt()
            android.util.Log.d("UpdateUser", "Created new user with ID: $insertedId")
            insertedId
        }
        
        // Save local images and reuse already generated embeddings (NO REGENERATION)
        val localImagePaths = mutableListOf<String>()
        android.util.Log.d("UpdateUser", "Starting to save ${images.size} images using ${allEmbeddings.size} PRE-GENERATED embeddings")
        android.util.Log.d("UpdateUser", "✅ NO EMBEDDING REGENERATION - Using cached embeddings from validation")
        
        images.forEachIndexed { index, bitmap ->
            // Save local image
            val localPhotoPath = saveImageUpdate(context, bitmap, "${apiUser.username}_${index + 1}")
            localImagePaths.add(localPhotoPath)
            android.util.Log.d("UpdateUser", "Saved local image [$index]: $localPhotoPath")
            
            // Use PRE-GENERATED embedding directly (no regeneration)
            val preGeneratedEmbedding = allEmbeddings[index]
            android.util.Log.d("UpdateUser", "Using pre-generated embedding [$index] - size: ${preGeneratedEmbedding.size} floats")
            
            val embeddingJson = JSONArray(preGeneratedEmbedding.toList()).toString()
            val faceEmbedding = com.opsifipunch.data.model.FaceEmbedding(
                userId = localUserId,
                userName = apiUser.username,
                embedding = embeddingJson
            )
            
            android.util.Log.d("UpdateUser", "About to save embedding [$index] for userId: $localUserId, userName: ${apiUser.username}")
            android.util.Log.d("UpdateUser", "Embedding JSON length: ${embeddingJson.length} characters")
            
            try {
                val embeddingId = database.faceEmbeddingDao().insertEmbedding(faceEmbedding)
                android.util.Log.d("UpdateUser", "✅ Saved embedding [$index] with database ID: $embeddingId for userId: $localUserId")
                
                // Immediately verify this specific embedding was saved
                val currentEmbeddingsForUser = database.faceEmbeddingDao().getEmbeddingsByUserId(localUserId)
                android.util.Log.d("UpdateUser", "Current embeddings count for userId $localUserId: ${currentEmbeddingsForUser.size}")
                
                // Log details of ALL embeddings for this user
                currentEmbeddingsForUser.forEach { embedding ->
                    android.util.Log.d("UpdateUser", "  - Embedding ID: ${embedding.id}, userId: ${embedding.userId}, userName: '${embedding.userName}', embeddingSize: ${embedding.embedding.length}")
                }
                
                if (currentEmbeddingsForUser.size >= index + 1) {
                    android.util.Log.d("UpdateUser", "✅ Embedding [$index] verification successful")
                } else {
                    android.util.Log.e("UpdateUser", "❌ Embedding [$index] verification failed! Expected at least ${index + 1}, got ${currentEmbeddingsForUser.size}")
                }
            } catch (e: Exception) {
                android.util.Log.e("UpdateUser", "❌ Failed to save embedding [$index]: ${e.message}", e)
                throw e
            }
        }
        
        // Final verification of all embeddings before proceeding
        val finalEmbeddingsCheck = database.faceEmbeddingDao().getEmbeddingsByUserId(localUserId)
        android.util.Log.d("UpdateUser", "Final embeddings check for userId $localUserId: ${finalEmbeddingsCheck.size} total embeddings")
        
        if (finalEmbeddingsCheck.size != images.size) {
            android.util.Log.e("UpdateUser", "❌ CRITICAL: Expected ${images.size} embeddings, but found ${finalEmbeddingsCheck.size}")
            throw Exception("Failed to save all embeddings to database. Expected ${images.size}, saved ${finalEmbeddingsCheck.size}")
        } else {
            android.util.Log.d("UpdateUser", "✅ All ${images.size} embeddings successfully saved and verified")
        }
        
        // Update user with paths and ensure data is persisted
        val serverPaths = uploadedUrls.map { it.identifierUrl } // Use the extracted paths
        val serverPathsJson = JSONArray(serverPaths).toString()
        
        // Always update the user record with the new data
        val userToUpdate = if (existingUser != null) {
            // Update existing user with new paths and timestamp
            existingUser.copy(
                photoPath = if (localImagePaths.isNotEmpty()) localImagePaths[0] else existingUser.photoPath,
                serverImagePaths = serverPathsJson,
                timestamp = System.currentTimeMillis() // Update timestamp
            )
        } else {
            // For new users, get the inserted user and update it with paths
            val insertedUser = database.userDao().getUserById(localUserId)
            insertedUser?.copy(
                photoPath = if (localImagePaths.isNotEmpty()) localImagePaths[0] else "",
                serverImagePaths = serverPathsJson,
                timestamp = System.currentTimeMillis()
            ) ?: throw Exception("Failed to retrieve inserted user with ID: $localUserId")
        }
        
        android.util.Log.d("UpdateUser", "About to save user to database:")
        android.util.Log.d("UpdateUser", "  - User ID (local): ${userToUpdate.id}")
        android.util.Log.d("UpdateUser", "  - User name: ${userToUpdate.name}")
        android.util.Log.d("UpdateUser", "  - API user_id: ${userToUpdate.user_id}")
        android.util.Log.d("UpdateUser", "  - Photo path: ${userToUpdate.photoPath}")
        android.util.Log.d("UpdateUser", "  - Server paths: ${userToUpdate.serverImagePaths}")
        android.util.Log.d("UpdateUser", "  - Timestamp: ${userToUpdate.timestamp}")
        
        // ✅ FIXED: No more CASCADE constraints - embeddings will persist
        // Simple user save without CASCADE concerns
        val finalUserId = if (existingUser != null) {
            // For existing users: UPDATE the record
            android.util.Log.d("UpdateUser", "🛡️ Using UPDATE for existing user")
            val updatedUser = userToUpdate.copy(id = existingUser.id)
            database.userDao().updateUser(updatedUser)
            android.util.Log.d("UpdateUser", "✅ UPDATED existing user record")
            existingUser.id
        } else {
            // For new users: INSERT new record
            android.util.Log.d("UpdateUser", "➕ Using INSERT for new user")
            val newUserId = database.userDao().insertUser(userToUpdate)
            android.util.Log.d("UpdateUser", "✅ INSERTED new user record with ID: $newUserId")
            newUserId.toInt()
        }
        
        android.util.Log.d("UpdateUser", "✅ User data saved successfully with final ID: $finalUserId")
        android.util.Log.d("UpdateUser", "✅ No CASCADE constraint - embeddings are safe!")
        
        // Verify data was actually saved by re-querying
        android.util.Log.d("UpdateUser", "=== POST-SAVE VERIFICATION ===")
        android.util.Log.d("UpdateUser", "Searching for user with API user_id: '${apiUser.user_id}'")
        
        val verificationUser = database.userDao().getUserByUserId(apiUser.user_id)
        android.util.Log.d("UpdateUser", "Retrieved user: $verificationUser")
        
        if (verificationUser != null) {
            android.util.Log.d("UpdateUser", "✅ User found - Local ID: ${verificationUser.id}, API ID: '${verificationUser.user_id}'")
            
            val verificationEmbeddings = database.faceEmbeddingDao().getEmbeddingsByUserId(verificationUser.id)
            android.util.Log.d("UpdateUser", "Searching for embeddings with userId: ${verificationUser.id}")
            android.util.Log.d("UpdateUser", "Retrieved embeddings count: ${verificationEmbeddings.size}")
            
            if (verificationEmbeddings.isEmpty()) {
                android.util.Log.e("UpdateUser", "❌ CRITICAL: No embeddings found for user!")
                android.util.Log.d("UpdateUser", "🔍 DEBUGGING: Let's check the entire database state...")
                
                // Check all embeddings in the database
                val allEmbeddings = database.faceEmbeddingDao().getAllEmbeddingsList()
                android.util.Log.d("UpdateUser", "📊 Total embeddings in database: ${allEmbeddings.size}")
                
                if (allEmbeddings.isEmpty()) {
                    android.util.Log.e("UpdateUser", "🚨 DATABASE IS EMPTY - No embeddings found at all!")
                } else {
                    android.util.Log.d("UpdateUser", "📋 All embeddings in database:")
                    allEmbeddings.forEachIndexed { idx, emb ->
                        android.util.Log.d("UpdateUser", "  [$idx] ID: ${emb.id}, userId: ${emb.userId}, userName: '${emb.userName}', timestamp: ${emb.timestamp}")
                    }
                    
                    // Check if there are embeddings with different userIds
                    val embeddingsForOurUser = allEmbeddings.filter { it.userId == verificationUser.id }
                    android.util.Log.d("UpdateUser", "🎯 Embeddings specifically for userId ${verificationUser.id}: ${embeddingsForOurUser.size}")
                    
                    if (embeddingsForOurUser.isEmpty()) {
                        android.util.Log.e("UpdateUser", "❌ No embeddings found for our userId: ${verificationUser.id}")
                        // Check if embeddings exist for other userIds
                        val userIdsInDb = allEmbeddings.map { it.userId }.distinct()
                        android.util.Log.d("UpdateUser", "👥 UserIds that have embeddings: $userIdsInDb")
                    } else {
                        android.util.Log.d("UpdateUser", "✅ Found embeddings for our user but query failed - possible database issue")
                    }
                }
                
                // Also check all users in the database
                val allUsers = database.userDao().getAllUsersList()
                android.util.Log.d("UpdateUser", "👤 Total users in database: ${allUsers.size}")
                allUsers.forEachIndexed { idx, user ->
                    android.util.Log.d("UpdateUser", "  [$idx] User ID: ${user.id}, API ID: '${user.user_id}', name: '${user.name}'")
                }
            } else {
                android.util.Log.d("UpdateUser", "✅ Found ${verificationEmbeddings.size} embeddings:")
                verificationEmbeddings.forEach { embedding ->
                    android.util.Log.d("UpdateUser", "  - Embedding ID: ${embedding.id}, userId: ${embedding.userId}, userName: '${embedding.userName}'")
                }
            }
        } else {
            android.util.Log.e("UpdateUser", "❌ CRITICAL: User not found after save!")
        }
        android.util.Log.d("UpdateUser", "=== END VERIFICATION ===")
        
    } catch (e: Exception) {
        android.util.Log.e("UpdateUser", "Error in updateUserWithServerUpload: ${e.message}", e)
        throw e
    } finally {
        try {
            faceNetModel?.close()
            mediaPipeDetector?.close()
        } catch (e: Exception) {
            android.util.Log.e("UpdateUser", "Error closing face recognition utilities: ${e.message}")
        }
    }
}

// Keep the old function for backward compatibility (local-only storage)
private suspend fun updateUserWithImages(
    context: Context,
    apiUser: ApiUser,
    images: List<Bitmap>,
    existingUser: com.opsifipunch.data.model.User?,
    onProgress: (String) -> Unit
) = withContext(Dispatchers.IO) {
    val database = com.opsifipunch.data.database.AppDatabase.getDatabase(context)
    
    var faceNetModel: com.opsifipunch.utils.FaceNetModel? = null
    var mediaPipeDetector: com.opsifipunch.utils.MediaPipeFaceDetector? = null
    
    try {
        // Initialize face recognition utilities
        faceNetModel = com.opsifipunch.utils.FaceNetModel(context)
        mediaPipeDetector = com.opsifipunch.utils.MediaPipeFaceDetector(context)
        
        val userId = if (existingUser != null) {
            // Update existing user
            onProgress("Updating existing user...")
            // Delete old embeddings
            database.faceEmbeddingDao().deleteEmbeddingsByUserId(existingUser.id)
            existingUser.id
        } else {
            // Create new user with API data
            val user = com.opsifipunch.data.model.User(
                name = apiUser.name,
                username = apiUser.username,
                user_id = apiUser.user_id,
                photoPath = "",
                faceEmbedding = "",
                serverImagePaths = ""
            )
            database.userDao().insertUser(user).toInt()
        }
        
        images.forEachIndexed { index, bitmap ->
            onProgress("Processing image ${index + 1} of ${images.size}...")
            
            // Save each image individually
            val photoPath = saveImageUpdate(context, bitmap, "${apiUser.username}_${index + 1}")
            
            if (index == 0) {
                // Update user with first image path (for backward compatibility)
                val userToUpdate = existingUser?.copy(photoPath = photoPath) 
                    ?: com.opsifipunch.data.model.User(
                        id = userId,
                        name = apiUser.name,
                        username = apiUser.username,
                        user_id = apiUser.user_id,
                        photoPath = photoPath,
                        faceEmbedding = "",
                        serverImagePaths = ""
                    )
                database.userDao().insertUser(userToUpdate)
            }
            
            val croppedFace = mediaPipeDetector?.getCroppedFace(bitmap)
            
            if (croppedFace == null) {
                throw Exception("No face detected in image ${index + 1}")
            }
            
            val embedding = faceNetModel?.getFaceEmbedding(croppedFace)
            
            if (embedding == null) {
                throw Exception("Failed to generate embedding for image ${index + 1}")
            }
            
            val embeddingJson = JSONArray(embedding.toList()).toString()
            val faceEmbedding = com.opsifipunch.data.model.FaceEmbedding(
                userId = userId, // Local database ID
                userName = apiUser.username,
                embedding = embeddingJson
            )
            
            database.faceEmbeddingDao().insertEmbedding(faceEmbedding)
        }
        
    } catch (e: Exception) {
        android.util.Log.e("UpdateUser", "Error in updateUserWithImages: ${e.message}", e)
        throw e
    } finally {
        try {
            faceNetModel?.close()
            mediaPipeDetector?.close()
        } catch (e: Exception) {
            android.util.Log.e("UpdateUser", "Error closing face recognition utilities: ${e.message}")
        }
    }
}

private fun saveImageUpdate(context: Context, bitmap: Bitmap, userName: String): String {
    val facesDir = java.io.File(context.filesDir, "faces")
    if (!facesDir.exists()) {
        val created = facesDir.mkdirs()
        android.util.Log.d("UpdateUser", "Created faces directory: $created at ${facesDir.absolutePath}")
    }
    
    val timestamp = System.currentTimeMillis()
    val sanitized = userName.replace(Regex("[^a-zA-Z0-9]"), "_")
    val file = java.io.File(facesDir, "user_${sanitized}_$timestamp.jpg")
    
    android.util.Log.d("UpdateUser", "Saving image to: ${file.absolutePath}")
    
    try {
        java.io.FileOutputStream(file).use { out ->
            bitmap.compress(Bitmap.CompressFormat.JPEG, 90, out)
        }
        
        // Verify file was saved
        if (file.exists()) {
            android.util.Log.d("UpdateUser", "✅ Image saved successfully: ${file.absolutePath} (${file.length()} bytes)")
        } else {
            android.util.Log.e("UpdateUser", "❌ Image file not found after save: ${file.absolutePath}")
        }
    } catch (e: Exception) {
        android.util.Log.e("UpdateUser", "❌ Error saving image: ${e.message}", e)
        throw e
    }
    
    return file.absolutePath
}