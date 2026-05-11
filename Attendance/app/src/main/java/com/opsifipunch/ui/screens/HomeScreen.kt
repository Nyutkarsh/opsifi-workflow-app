package com.opsifipunch.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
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
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.opsifipunch.data.models.UserData
import com.opsifipunch.data.models.AttendanceUser
import com.opsifipunch.data.repository.ApiResult
import com.opsifipunch.data.repository.UserRepository
import com.opsifipunch.ui.theme.*
import com.opsifipunch.utils.PreferenceManager
import com.opsifipunch.utils.UserManager
import kotlinx.coroutines.launch
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONArray
import java.net.URL

@Composable
fun DashboardScreen(
    onNavigateToAddUser: () -> Unit,
    onNavigateToFaceScanner: () -> Unit,
    onNavigateToUsersList: () -> Unit = {},
    onLogout: () -> Unit = {}
) {
    val context = androidx.compose.ui.platform.LocalContext.current
    val database = remember { com.opsifipunch.data.database.AppDatabase.getDatabase(context) }
    val preferenceManager = remember { PreferenceManager.getInstance(context) }
    val userRepository = remember { UserRepository() }
    val coroutineScope = rememberCoroutineScope()
    
    var totalUsers by remember { mutableStateOf(0) }
    var checkedInCount by remember { mutableStateOf(0) }
    var userData by remember { mutableStateOf<UserData?>(null) }
    var showUserDetailsDialog by remember { mutableStateOf(false) }
    var showLogoutDialog by remember { mutableStateOf(false) }
    var showConfigDialog by remember { mutableStateOf(false) }
    var isLoadingUserData by remember { mutableStateOf(true) }
    
    // Simple sync state
    var isSyncing by remember { mutableStateOf(false) }
    
    // Load user count and checked-in count from API
    LaunchedEffect(Unit) {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            coroutineScope.launch {
                // Get total users count
                when (val result = userRepository.getUsersCount(token)) {
                    is ApiResult.Success -> {
                        totalUsers = result.data
                    }
                    is ApiResult.Error -> {
                        totalUsers = 0
                    }
                    is ApiResult.Loading -> {}
                }
                
                // Get checked-in users count for today
                val today = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.getDefault()).format(java.util.Date())
                when (val result = userRepository.getCheckedInUsersCount(token, today, today)) {
                    is ApiResult.Success -> {
                        checkedInCount = result.data
                    }
                    is ApiResult.Error -> {
                        checkedInCount = 0
                    }
                    is ApiResult.Loading -> {}
                }
            }
        } else {
            totalUsers = 0
            checkedInCount = 0
        }
    }
    
    // Fetch user details from API
    LaunchedEffect(Unit) {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            coroutineScope.launch {
                when (val result = userRepository.getUserDetails(token)) {
                    is ApiResult.Success -> {
                        userData = result.data
                        // Save user data to preferences
                        preferenceManager.saveUserEmail(result.data.userEmail)
                        preferenceManager.saveUserMobile(result.data.userMobile)
                        preferenceManager.saveUserRole(result.data.role)
                        preferenceManager.saveTenantId(result.data.tenantId)
                        isLoadingUserData = false
                    }
                    is ApiResult.Error -> {
                        isLoadingUserData = false
                        // Check if it's a 401 error (session expired)
                        if (result.message.contains("Session expired", ignoreCase = true) ||
                            result.message.contains("401", ignoreCase = true)
                        ) {
                            // Logout and navigate to login
                            preferenceManager.logout()
                            UserManager.clearUserData()
                            onLogout()
                        }
                    }
                    is ApiResult.Loading -> {
                        // Keep loading state
                        isLoadingUserData = true
                    }
                }
            }
        } else {
            isLoadingUserData = false
        }
    }
    
    // Background sync of face data from attendance API to local database
    LaunchedEffect(Unit) {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            kotlinx.coroutines.GlobalScope.launch(Dispatchers.IO) {
                try {
                    android.util.Log.d("HomeScreen", "🔄 Starting background face data sync...")
                    kotlinx.coroutines.GlobalScope.launch(Dispatchers.Main) { isSyncing = true }
                    
                    when (val result = userRepository.getUsersAttendance(token)) {
                        is ApiResult.Success -> {
                            android.util.Log.d("HomeScreen", "📥 Retrieved ${result.data.size} attendance users from API")
                            syncFaceDataToLocal(context, result.data)
                            android.util.Log.d("HomeScreen", "✅ Face data sync completed successfully")
                        }
                        is ApiResult.Error -> {
                            android.util.Log.e("HomeScreen", "❌ Failed to sync face data: ${result.message}")
                        }
                        is ApiResult.Loading -> {}
                    }
                } catch (e: Exception) {
                    android.util.Log.e("HomeScreen", "💥 Error syncing face data: ${e.message}", e)
                } finally {
                    kotlinx.coroutines.GlobalScope.launch(Dispatchers.Main) { isSyncing = false }
                }
            }
        }
    }
    
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Color(0xFFF8F8F8))
    ) {
        // Header with White Background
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
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(
                    modifier = Modifier.weight(1f)
                ) {
                    // User Name
                    Text(
                        text = userData?.userName ?: "User",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                    Spacer(modifier = Modifier.height(2.dp))
                    // Today's Date
                    Text(
                        text = java.text.SimpleDateFormat("EEEE, dd MMMM yyyy", java.util.Locale.getDefault()).format(java.util.Date()),
                        fontSize = 13.sp,
                        color = TextSecondary
                    )
                }
                
                Row(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    // User Profile Icon
                    if (userData != null) {
                        IconButton(
                            onClick = { showUserDetailsDialog = true },
                            modifier = Modifier.size(40.dp)
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(40.dp)
                                    .background(
                                        color = Color(0xFFF0F0F0),
                                        shape = CircleShape
                                    ),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Person,
                                    contentDescription = "User Profile",
                                    tint = PrimaryPurple,
                                    modifier = Modifier.size(20.dp)
                                )
                            }
                        }
                    }
                    
                    // Menu (Config & Logout)
                    var showMenu by remember { mutableStateOf(false) }
                    Box {
                        IconButton(
                            onClick = { showMenu = true },
                            modifier = Modifier.size(40.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.MoreVert,
                                contentDescription = "Menu",
                                tint = PrimaryPurple,
                                modifier = Modifier.size(20.dp)
                            )
                        }
                        DropdownMenu(
                            expanded = showMenu,
                            onDismissRequest = { showMenu = false }
                        ) {
                            DropdownMenuItem(
                                text = { Text("Config") },
                                onClick = {
                                    showMenu = false
                                    showConfigDialog = true
                                },
                                leadingIcon = {
                                    Icon(Icons.Default.Settings, "Config", tint = PrimaryPurple)
                                }
                            )
                            DropdownMenuItem(
                                text = { Text("Logout") },
                                onClick = {
                                    showMenu = false
                                    showLogoutDialog = true
                                },
                                leadingIcon = {
                                    Icon(Icons.Default.Logout, "Logout", tint = AccentRed)
                                }
                            )
                        }
                    }
                }
            }
        }
        
        // Main Content
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp, vertical = 20.dp)
        ) {
            // Stats Cards Row
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                // Team Members Card
                Card(
                    modifier = Modifier.weight(1f),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(14.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(36.dp)
                                .background(
                                    color = PrimaryPurple.copy(alpha = 0.1f),
                                    shape = RoundedCornerShape(8.dp)
                                ),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.Person,
                                contentDescription = "Users",
                                tint = PrimaryPurple,
                                modifier = Modifier.size(20.dp)
                            )
                        }
                        Spacer(modifier = Modifier.height(10.dp))
                        Text(
                            text = "$totalUsers",
                            fontSize = 26.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                        Text(
                            text = "Team Members",
                            fontSize = 12.sp,
                            color = TextSecondary
                        )
                    }
                }
                
                // Scans Today Card
                Card(
                    modifier = Modifier.weight(1f),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(14.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(36.dp)
                                .background(
                                    color = AccentGreen.copy(alpha = 0.1f),
                                    shape = RoundedCornerShape(8.dp)
                                ),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.CheckCircle,
                                contentDescription = "Scans",
                                tint = AccentGreen,
                                modifier = Modifier.size(20.dp)
                            )
                        }
                        Spacer(modifier = Modifier.height(10.dp))
                        Text(
                            text = "$checkedInCount",
                            fontSize = 26.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                        Text(
                            text = "Members Checked-In",
                            fontSize = 12.sp,
                            color = TextSecondary
                        )
                    }
                }
            }
            
            Spacer(modifier = Modifier.height(20.dp))
            
            // Sync Progress Card (show only when syncing)
            if (isSyncing) {
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = PrimaryPurple.copy(alpha = 0.1f)),
                    elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        CircularProgressIndicator(
                            modifier = Modifier.size(24.dp),
                            color = PrimaryPurple,
                            strokeWidth = 3.dp
                        )
                        
                        Spacer(modifier = Modifier.width(12.dp))
                        
                        Text(
                            text = "Synchronization Member Face Id",
                            fontSize = 16.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = TextPrimary
                        )
                    }
                }
                
                Spacer(modifier = Modifier.height(16.dp))
            }
            
            Text(
                text = "Quick Actions",
                fontSize = 17.sp,
                fontWeight = FontWeight.Bold,
                color = TextPrimary
            )
            
            Spacer(modifier = Modifier.height(10.dp))
            
            // Add Team Member Card
            ModernActionCard(
                title = "Add new Team Member",
                description = "Add new members and enable face scan here.",
                icon = Icons.Default.PersonAdd,
                iconColor = PrimaryPurple,
                onClick = onNavigateToAddUser
            )
            
            Spacer(modifier = Modifier.height(10.dp))
            
            // Start Checkin Card
            ModernActionCard(
                title = "Start Checkin",
                description = "Start taking attendance using face scanning here.",
                icon = Icons.Default.FaceRetouchingNatural,
                iconColor = PrimaryPink,
                onClick = onNavigateToFaceScanner
            )
            
            Spacer(modifier = Modifier.height(10.dp))
            
            // View All Team Members Card
            ModernActionCard(
                title = "View All Team Members",
                description = "Manage added team members here",
                icon = Icons.Default.Group,
                iconColor = BlueGradientStart,
                onClick = onNavigateToUsersList
            )
            
            Spacer(modifier = Modifier.height(20.dp))
        }
    }
    
    // Show user details dialog
    userData?.let { user ->
        if (showUserDetailsDialog) {
            UserDetailsDialog(
                userData = user,
                onDismiss = { showUserDetailsDialog = false }
            )
        }
    }
    
    // Logout Confirmation Dialog
    if (showLogoutDialog) {
        AlertDialog(
            onDismissRequest = { showLogoutDialog = false },
            icon = {
                Box(
                    modifier = Modifier
                        .size(64.dp)
                        .background(
                            brush = Brush.linearGradient(
                                colors = listOf(
                                    AccentRed.copy(alpha = 0.1f),
                                    AccentRed.copy(alpha = 0.2f)
                                )
                            ),
                            shape = CircleShape
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Logout,
                        contentDescription = "Logout",
                        tint = AccentRed,
                        modifier = Modifier.size(32.dp)
                    )
                }
            },
            title = {
                Text(
                    text = "Logout",
                    fontSize = 22.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
            },
            text = {
                Text(
                    text = "Are you sure you want to logout?",
                    fontSize = 15.sp,
                    color = TextSecondary
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        showLogoutDialog = false
                        preferenceManager.logout()
                        UserManager.clearUserData()
                        onLogout()
                    },
                    colors = ButtonDefaults.buttonColors(
                        containerColor = AccentRed
                    ),
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.height(48.dp)
                ) {
                    Text(
                        "Yes, Logout",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                }
            },
            dismissButton = {
                OutlinedButton(
                    onClick = { showLogoutDialog = false },
                    colors = ButtonDefaults.outlinedButtonColors(
                        contentColor = TextSecondary
                    ),
                    border = ButtonDefaults.outlinedButtonBorder.copy(
                        brush = Brush.linearGradient(
                            colors = listOf(
                                TextSecondary.copy(alpha = 0.3f),
                                TextSecondary.copy(alpha = 0.3f)
                            )
                        )
                    ),
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.height(48.dp)
                ) {
                    Text(
                        "Cancel",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Medium
                    )
                }
            },
            shape = RoundedCornerShape(20.dp),
            containerColor = Color.White
        )
    }
    
    // Config Dialog
    if (showConfigDialog) {
        var cooldownMinutes by remember { mutableStateOf(preferenceManager.getAttendanceCooldownMinutes().toString()) }
        
        AlertDialog(
            onDismissRequest = { showConfigDialog = false },
            icon = {
                Box(
                    modifier = Modifier
                        .size(64.dp)
                        .background(
                            brush = Brush.linearGradient(
                                colors = listOf(
                                    PrimaryPurple.copy(alpha = 0.1f),
                                    PrimaryPurple.copy(alpha = 0.2f)
                                )
                            ),
                            shape = CircleShape
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Settings,
                        contentDescription = "Config",
                        tint = PrimaryPurple,
                        modifier = Modifier.size(32.dp)
                    )
                }
            },
            title = {
                Text(
                    text = "Configuration",
                    fontSize = 22.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
            },
            text = {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Text(
                        text = "Attendance Cooldown Period",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Medium,
                        color = TextPrimary
                    )
                    Text(
                        text = "Set the minimum time (in minutes) between attendance marks for the same user.",
                        fontSize = 13.sp,
                        color = TextSecondary
                    )
                    OutlinedTextField(
                        value = cooldownMinutes,
                        onValueChange = { cooldownMinutes = it },
                        label = { Text("Minutes") },
                        placeholder = { Text("15") },
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth(),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedBorderColor = PrimaryPurple,
                            focusedLabelColor = PrimaryPurple
                        )
                    )
                }
            },
            confirmButton = {
                Button(
                    onClick = {
                        val minutes = cooldownMinutes.toIntOrNull() ?: 15
                        preferenceManager.setAttendanceCooldownMinutes(minutes)
                        showConfigDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(
                        containerColor = PrimaryPurple
                    ),
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.height(48.dp)
                ) {
                    Text(
                        "Save",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                }
            },
            dismissButton = {
                OutlinedButton(
                    onClick = { showConfigDialog = false },
                    colors = ButtonDefaults.outlinedButtonColors(
                        contentColor = TextSecondary
                    ),
                    shape = RoundedCornerShape(10.dp),
                    modifier = Modifier.height(48.dp)
                ) {
                    Text(
                        "Cancel",
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Medium
                    )
                }
            },
            shape = RoundedCornerShape(20.dp),
            containerColor = Color.White
        )
    }
}

@Composable
fun StatItem(
    icon: ImageVector,
    value: String,
    label: String,
    color: Color
) {
    Column(
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Icon(
            imageVector = icon,
            contentDescription = label,
            tint = color,
            modifier = Modifier.size(32.dp)
        )
        Spacer(modifier = Modifier.height(8.dp))
        Text(
            text = value,
            fontSize = 24.sp,
            fontWeight = FontWeight.Bold,
            color = TextPrimary
        )
        Text(
            text = label,
            fontSize = 12.sp,
            color = TextSecondary
        )
    }
}

@Composable
fun ModernActionCard(
    title: String,
    description: String,
    icon: ImageVector,
    iconColor: Color,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .clickable(onClick = onClick),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
        shape = RoundedCornerShape(16.dp)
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
                        color = iconColor.copy(alpha = 0.1f),
                        shape = RoundedCornerShape(10.dp)
                    ),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = title,
                    tint = iconColor,
                    modifier = Modifier.size(24.dp)
                )
            }
            
            Spacer(modifier = Modifier.width(14.dp))
            
            Column(
                modifier = Modifier.weight(1f)
            ) {
                Text(
                    text = title,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = TextPrimary
                )
                Spacer(modifier = Modifier.height(2.dp))
                Text(
                    text = description,
                    fontSize = 13.sp,
                    color = TextSecondary
                )
            }
            
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = "Navigate",
                tint = TextSecondary.copy(alpha = 0.5f),
                modifier = Modifier.size(20.dp)
            )
        }
    }
}

// Legacy ActionCard for compatibility
@Composable
fun ActionCard(
    title: String,
    description: String,
    icon: ImageVector,
    gradientColors: List<Color>,
    onClick: () -> Unit
) {
    ModernActionCard(
        title = title,
        description = description,
        icon = icon,
        iconColor = gradientColors.first(),
        onClick = onClick
    )
}

// Keep old HomeScreen for compatibility
@Composable
fun HomeScreen() {
    DashboardScreen(
        onNavigateToAddUser = {},
        onNavigateToFaceScanner = {},
        onLogout = {}
    )
}

// Background sync function to sync face data from attendance API to local database
private suspend fun syncFaceDataToLocal(
    context: android.content.Context,
    attendanceUsers: List<AttendanceUser>
) = withContext(Dispatchers.IO) {
    try {
        val database = com.opsifipunch.data.database.AppDatabase.getDatabase(context)
        val baseUrl = com.opsifipunch.utils.Constants.CLOUDFRONT_BASE_URL
        
        attendanceUsers.forEach { attendanceUser ->
            // Check if user already exists in local database
            val existingUser = database.userDao().getUserByUserId(attendanceUser.userId.toString())
            
            if (existingUser == null) {
                // First check if facePrint exists and is valid
                var facePrintValid = false
                if (!attendanceUser.facePrint.isNullOrEmpty()) {
                    try {
                        val facePrintArray = JSONArray(attendanceUser.facePrint)
                        // Check if it has 3 embeddings
                        if (facePrintArray.length() == 3) {
                            // Check if each embedding has 512 values (FaceNet-512 requirement)
                            val firstEmbedding = facePrintArray.getJSONArray(0)
                            if (firstEmbedding.length() == 512) {
                                facePrintValid = true
                                android.util.Log.d("HomeScreen", "✓ Valid facePrint found for ${attendanceUser.userName} with ${facePrintArray.length()} embeddings")
                            } else {
                                android.util.Log.w("HomeScreen", "⚠️ Invalid facePrint for ${attendanceUser.userName}: embedding has ${firstEmbedding.length()} values instead of 512")
                            }
                        } else {
                            android.util.Log.w("HomeScreen", "⚠️ Invalid facePrint for ${attendanceUser.userName}: has ${facePrintArray.length()} embeddings instead of 3")
                        }
                    } catch (e: Exception) {
                        android.util.Log.e("HomeScreen", "❌ Error validating facePrint for ${attendanceUser.userName}: ${e.message}")
                    }
                }
                
                if (facePrintValid && !attendanceUser.facePrint.isNullOrEmpty()) {
                    // Valid facePrint exists - use it directly
                    android.util.Log.d("HomeScreen", "Using valid facePrint from server for ${attendanceUser.userName}")
                    
                    try {
                        val facePrintArray = JSONArray(attendanceUser.facePrint)
                        
                        // Create user entry
                        val newUser = com.opsifipunch.data.model.User(
                            name = attendanceUser.userName,
                            username = attendanceUser.userName,
                            user_id = attendanceUser.userId.toString(),
                            photoPath = "",
                            faceEmbedding = attendanceUser.facePrint ?: "",
                            serverImagePaths = ""
                        )
                        val localUserId = database.userDao().insertUser(newUser).toInt()
                        
                        // Create FaceEmbedding entries for each embedding
                        for (i in 0 until facePrintArray.length()) {
                            val embeddingArray = facePrintArray.getJSONArray(i)
                            val embeddingJson = embeddingArray.toString()
                            
                            val faceEmbedding = com.opsifipunch.data.model.FaceEmbedding(
                                userId = localUserId,
                                userName = attendanceUser.userName,
                                embedding = embeddingJson
                            )
                            
                            database.faceEmbeddingDao().insertEmbedding(faceEmbedding)
                            android.util.Log.d("HomeScreen", "✓ Created FaceEmbedding entry ${i+1} for ${attendanceUser.userName}")
                        }
                        
                        android.util.Log.d("HomeScreen", "✅ Successfully created ${facePrintArray.length()} face embeddings for user: ${attendanceUser.userName}")
                    } catch (e: Exception) {
                        android.util.Log.e("HomeScreen", "❌ Error storing facePrint for ${attendanceUser.userName}: ${e.message}")
                    }
                    
                } else if (!attendanceUser.identifierUrl.isNullOrEmpty() && attendanceUser.identifierUrl!!.size == 3) {
                    // No valid facePrint, but identifierUrl exists - generate embeddings from images
                    android.util.Log.d("HomeScreen", "Generating embeddings from images for ${attendanceUser.userName}")
                    
                    // Create server image paths JSON from identifierUrl
                    val serverPaths = attendanceUser.identifierUrl!!.map { it.identifierUrl }
                    val serverPathsJson = JSONArray(serverPaths).toString()
                    
                    // Create new user with face data
                    val newUser = com.opsifipunch.data.model.User(
                        name = attendanceUser.userName,
                        username = attendanceUser.userName,
                        user_id = attendanceUser.userId.toString(),
                        photoPath = "", // No local image initially
                        faceEmbedding = "", // Legacy field
                        serverImagePaths = serverPathsJson
                    )
                    
                    val localUserId = database.userDao().insertUser(newUser).toInt()
                    
                    // Download images and generate local embeddings
                    try {
                        val faceNetModel = com.opsifipunch.utils.FaceNetModel(context)
                        val mediaPipeDetector = com.opsifipunch.utils.MediaPipeFaceDetector(context)
                        var embeddingsGenerated = 0
                        
                        for (urlItem in attendanceUser.identifierUrl!!) {
                            try {
                                val fullImageUrl = baseUrl + urlItem.identifierUrl
                                android.util.Log.d("HomeScreen", "Downloading image: $fullImageUrl")
                                
                                // Download image bitmap
                                val bitmap = downloadImageFromUrl(fullImageUrl)
                                if (bitmap != null) {
                                    // Detect and crop face
                                    val croppedFace = mediaPipeDetector.getCroppedFace(bitmap)
                                    if (croppedFace != null) {
                                        // Generate embedding
                                        val embedding = faceNetModel.getFaceEmbedding(croppedFace)
                                        if (embedding != null) {
                                            val embeddingJson = JSONArray(embedding.toList()).toString()
                                            val faceEmbedding = com.opsifipunch.data.model.FaceEmbedding(
                                                userId = localUserId,
                                                userName = attendanceUser.userName,
                                                embedding = embeddingJson
                                            )
                                            
                                            database.faceEmbeddingDao().insertEmbedding(faceEmbedding)
                                            embeddingsGenerated++
                                            android.util.Log.d("HomeScreen", "Generated embedding for ${attendanceUser.userName} from ${urlItem.type}")
                                        }
                                    }
                                }
                            } catch (e: Exception) {
                                android.util.Log.e("HomeScreen", "Error processing image ${urlItem.identifierUrl}: ${e.message}")
                            }
                        }
                        
                        mediaPipeDetector.close()
                        faceNetModel.close()
                        android.util.Log.d("HomeScreen", "Successfully generated $embeddingsGenerated embeddings for user: ${attendanceUser.userName}")
                        
                    } catch (e: Exception) {
                        android.util.Log.e("HomeScreen", "Error generating embeddings for ${attendanceUser.userName}: ${e.message}")
                    }
                }
            } else {
                // User already exists, skip
                android.util.Log.d("HomeScreen", "User ${attendanceUser.userName} already exists in local database, skipping sync")
            }
        }
        
        android.util.Log.d("HomeScreen", "Face data sync completed")
        
    } catch (e: Exception) {
        android.util.Log.e("HomeScreen", "Error in syncFaceDataToLocal: ${e.message}", e)
    }
}

// Helper function to download image from URL
private suspend fun downloadImageFromUrl(imageUrl: String): android.graphics.Bitmap? = withContext(Dispatchers.IO) {
    try {
        val url = java.net.URL(imageUrl)
        val connection = url.openConnection()
        connection.doInput = true
        connection.connect()
        val inputStream = connection.getInputStream()
        android.graphics.BitmapFactory.decodeStream(inputStream)
    } catch (e: Exception) {
        android.util.Log.e("HomeScreen", "Error downloading image from $imageUrl: ${e.message}")
        null
    }
}
