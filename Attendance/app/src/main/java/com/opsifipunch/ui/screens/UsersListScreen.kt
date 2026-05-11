package com.opsifipunch.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import coil.compose.AsyncImage
import com.opsifipunch.data.database.AppDatabase
import com.opsifipunch.data.model.User
import com.opsifipunch.data.models.ApiUser
import com.opsifipunch.data.models.AttendanceUser
import com.opsifipunch.data.repository.ApiResult
import com.opsifipunch.data.repository.UserRepository
import com.opsifipunch.ui.theme.*
import com.opsifipunch.utils.PreferenceManager
import com.opsifipunch.utils.UserManager
import kotlinx.coroutines.launch

@Composable
fun UsersListScreen(
    onBack: () -> Unit,
    onLogout: () -> Unit = {},
    onNavigateToUpdateUser: (ApiUser) -> Unit = {}
) {
    val context = LocalContext.current
    val database = remember { AppDatabase.getDatabase(context) }
    val preferenceManager = remember { PreferenceManager.getInstance(context) }
    val userRepository = remember { UserRepository() }
    val scope = rememberCoroutineScope()
    
    var localUsers by remember { mutableStateOf<List<User>>(emptyList()) }
    var apiUsers by remember { mutableStateOf<List<ApiUser>>(emptyList()) }
    var attendanceUsers by remember { mutableStateOf<List<AttendanceUser>>(emptyList()) }
    var isLoading by remember { mutableStateOf(true) }
    var isLoadingAttendance by remember { mutableStateOf(false) }
    var registeringUserId by remember { mutableStateOf<Int?>(null) }
    var isSyncingAll by remember { mutableStateOf(false) }
    var syncProgress by remember { mutableStateOf(0) }
    var totalToSync by remember { mutableStateOf(0) }
    var showDeleteDialog by remember { mutableStateOf(false) }
    var userToDelete by remember { mutableStateOf<User?>(null) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var currentPage by remember { mutableStateOf(1) }
    var searchQuery by remember { mutableStateOf("") }
    var searchJob by remember { mutableStateOf<Job?>(null) }
    var snackbarMessage by remember { mutableStateOf<String?>(null) }
    var showSearchBox by remember { mutableStateOf(false) }
    var showDropdownMenu by remember { mutableStateOf(false) }
    val snackbarHostState = remember { SnackbarHostState() }
    val searchFocusRequester = remember { FocusRequester() }
    
    // Load users from API with debounce
    LaunchedEffect(currentPage, searchQuery) {
        searchJob?.cancel()
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            searchJob = scope.launch {
                // Debounce for search
                if (searchQuery.isNotEmpty()) {
                    delay(500) // Wait 500ms before searching
                }
                isLoading = true
                errorMessage = null
                try {
                    when (val result = userRepository.getUsersList(
                        token = token,
                        page = currentPage,
                        pageSize = 50,
                        search = searchQuery,
                        userType = ""
                    )) {
                        is ApiResult.Success -> {
                            apiUsers = result.data
                            errorMessage = null
                            isLoading = false
                            android.util.Log.d("UsersListScreen", "Successfully loaded ${result.data.size} users")
                            // Debug: Log first user data to see what fields we're getting
                            if (result.data.isNotEmpty()) {
                                val firstUser = result.data[0]
                                android.util.Log.d("UsersListScreen", "First user data: name='${firstUser.name}', username='${firstUser.username}', email='${firstUser.email}', role='${firstUser.role}', user_id='${firstUser.user_id}'")
                                android.util.Log.d("UsersListScreen", "First user full object: $firstUser")
                            }
                        }
                        is ApiResult.Error -> {
                            errorMessage = result.message
                            isLoading = false
                            android.util.Log.e("UsersListScreen", "Error: ${result.message}")
                            // Check if it's a 401 error (session expired)
                            if (result.message.contains("Session expired", ignoreCase = true) ||
                                result.message.contains("401", ignoreCase = true)
                            ) {
                                preferenceManager.logout()
                                UserManager.clearUserData()
                                onLogout()
                            }
                        }
                        is ApiResult.Loading -> {
                            isLoading = true
                        }
                    }
                } catch (e: Exception) {
                    errorMessage = "Error loading users: ${e.message}"
                    isLoading = false
                    android.util.Log.e("UsersListScreen", "Exception: ${e.message}", e)
                }
            }
        } else {
            isLoading = false
            errorMessage = "Not authenticated"
            android.util.Log.e("UsersListScreen", "No token found")
        }
    }
    
    // Load attendance users from API
    LaunchedEffect(Unit) {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            scope.launch {
                isLoadingAttendance = true
                when (val result = userRepository.getUsersAttendance(token)) {
                    is ApiResult.Success -> {
                        attendanceUsers = result.data
                        android.util.Log.d("UsersListScreen", "Loaded ${result.data.size} attendance users")
                    }
                    is ApiResult.Error -> {
                        android.util.Log.e("UsersListScreen", "Attendance Error: ${result.message}")
                    }
                    is ApiResult.Loading -> {}
                }
                isLoadingAttendance = false
            }
        }
    }
    
    // Load local users (for backward compatibility)
    LaunchedEffect(Unit) {
        scope.launch {
            database.userDao().getAllUsers().collect { userList ->
                localUsers = userList
            }
        }
    }
    
    // Show snackbar when message changes
    LaunchedEffect(snackbarMessage) {
        snackbarMessage?.let { message ->
            snackbarHostState.showSnackbar(message)
            snackbarMessage = null
        }
    }
    
    // Auto focus search box when it becomes visible
    LaunchedEffect(showSearchBox) {
        if (showSearchBox) {
            searchFocusRequester.requestFocus()
        }
    }
    
    // Function to refresh attendance list
    fun refreshAttendanceList() {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            scope.launch {
                when (val result = userRepository.getUsersAttendance(token)) {
                    is ApiResult.Success -> {
                        attendanceUsers = result.data
                    }
                    is ApiResult.Error -> {
                        android.util.Log.e("UsersListScreen", "Attendance Error: ${result.message}")
                    }
                    is ApiResult.Loading -> {}
                }
            }
        }
    }
    
    // Function to handle add to attendance
    fun handleAddToAttendance(user: ApiUser) {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            scope.launch {
                registeringUserId = user.user_id.toIntOrNull() ?: 0
                when (val result = userRepository.registerUserToAttendance(
                    token = token,
                    fullName = user.name,
                    email = user.email,
                    userName = user.username,
                    userId = user.user_id.toIntOrNull() ?: 0
                )) {
                    is ApiResult.Success -> {
                        snackbarMessage = result.data
                        // Refresh attendance list
                        refreshAttendanceList()
                        registeringUserId = null
                    }
                    is ApiResult.Error -> {
                        snackbarMessage = result.message
                        registeringUserId = null
                    }
                    is ApiResult.Loading -> {}
                }
            }
        }
    }
    
    // Function to sync all unsynced users
    fun syncAllUsers() {
        val token = preferenceManager.getToken()
        if (!token.isNullOrEmpty()) {
            scope.launch {
                // Find all unsynced users
                val unsyncedUsers = apiUsers.filter { user ->
                    attendanceUsers.none { it.userName == user.username }
                }
                
                if (unsyncedUsers.isEmpty()) {
                    snackbarMessage = "All users are already synced"
                    return@launch
                }
                
                isSyncingAll = true
                totalToSync = unsyncedUsers.size
                syncProgress = 0
                
                // Register each user one by one
                for (user in unsyncedUsers) {
                    when (val result = userRepository.registerUserToAttendance(
                        token = token,
                        fullName = user.name,
                        email = user.email,
                        userName = user.username,
                        userId = user.user_id.toIntOrNull() ?: 0
                    )) {
                        is ApiResult.Success -> {
                            syncProgress++
                            android.util.Log.d("UsersListScreen", "Synced ${user.username}: ${result.data}")
                        }
                        is ApiResult.Error -> {
                            android.util.Log.e("UsersListScreen", "Failed to sync ${user.username}: ${result.message}")
                        }
                        is ApiResult.Loading -> {}
                    }
                    // Small delay between requests to avoid overwhelming the server
                    kotlinx.coroutines.delay(300)
                }
                
                // Refresh attendance list after all syncs
                refreshAttendanceList()
                
                isSyncingAll = false
                snackbarMessage = "Synced $syncProgress of $totalToSync users"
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
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "Team Members",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                    Spacer(modifier = Modifier.height(2.dp))
                    if (isSyncingAll) {
                        Text(
                            text = "Syncing $syncProgress of $totalToSync...",
                            fontSize = 13.sp,
                            color = PrimaryPurple,
                            fontWeight = FontWeight.Medium
                        )
                    } else {
                        Text(
                            text = "${apiUsers.size} members",
                            fontSize = 13.sp,
                            color = TextSecondary
                        )
                    }
                }
                
                // Search Button
                IconButton(
                    onClick = { 
                        showSearchBox = !showSearchBox
                        if (!showSearchBox) {
                            searchQuery = ""
                        }
                    },
                    modifier = Modifier.size(40.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Search,
                        contentDescription = "Search",
                        tint = if (showSearchBox) PrimaryPurple else TextSecondary,
                        modifier = Modifier.size(22.dp)
                    )
                }
                
                // 3-Dot Menu Button
                Box {
                    IconButton(
                        onClick = { showDropdownMenu = true },
                        modifier = Modifier.size(40.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.MoreVert,
                            contentDescription = "More Options",
                            tint = TextSecondary,
                            modifier = Modifier.size(22.dp)
                        )
                    }
                    
                    // Dropdown Menu
                    DropdownMenu(
                        expanded = showDropdownMenu,
                        onDismissRequest = { showDropdownMenu = false },
                        modifier = Modifier.background(Color.White)
                    ) {
                        DropdownMenuItem(
                            text = {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    if (isSyncingAll) {
                                        CircularProgressIndicator(
                                            modifier = Modifier.size(16.dp),
                                            color = PrimaryPurple,
                                            strokeWidth = 2.dp
                                        )
                                    } else {
                                        Icon(
                                            imageVector = Icons.Default.Sync,
                                            contentDescription = "Sync",
                                            tint = if (!isLoading) PrimaryPurple else TextSecondary.copy(alpha = 0.3f),
                                            modifier = Modifier.size(18.dp)
                                        )
                                    }
                                    Spacer(modifier = Modifier.width(12.dp))
                                    Text(
                                        text = if (isSyncingAll) "Syncing..." else "Sync Users",
                                        fontSize = 14.sp,
                                        color = if (!isLoading && !isSyncingAll) TextPrimary else TextSecondary.copy(alpha = 0.6f)
                                    )
                                }
                            },
                            onClick = {
                                showDropdownMenu = false
                                if (!isSyncingAll && !isLoading) {
                                    syncAllUsers()
                                }
                            },
                            enabled = !isSyncingAll && !isLoading
                        )
                    }
                }
            }
        }
        
        // Search Field - Conditional
        if (showSearchBox) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp, vertical = 16.dp)
            ) {
                OutlinedTextField(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    modifier = Modifier
                        .fillMaxWidth()
                        .focusRequester(searchFocusRequester),
                    placeholder = {
                        Text(
                            text = "Search",
                            color = TextSecondary.copy(alpha = 0.5f),
                            fontSize = 15.sp
                        )
                    },
                    leadingIcon = {
                        Icon(
                            imageVector = Icons.Default.Search,
                            contentDescription = "Search",
                            tint = PrimaryPurple,
                            modifier = Modifier.size(22.dp)
                        )
                    },
                    trailingIcon = {
                        if (searchQuery.isNotEmpty()) {
                            IconButton(
                                onClick = { searchQuery = "" },
                                modifier = Modifier.size(36.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Clear,
                                    contentDescription = "Clear",
                                    tint = TextSecondary,
                                    modifier = Modifier.size(20.dp)
                                )
                            }
                        }
                    },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
                    keyboardActions = KeyboardActions(
                        onSearch = {
                            // Search is triggered automatically by LaunchedEffect
                        }
                    ),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = PrimaryPurple,
                        unfocusedBorderColor = Color(0xFFE0E0E0),
                        focusedTextColor = TextPrimary,
                        unfocusedTextColor = TextPrimary,
                        cursorColor = PrimaryPurple,
                        focusedContainerColor = Color.White,
                        unfocusedContainerColor = Color.White
                    ),
                    shape = RoundedCornerShape(10.dp)
                )
            }
        }
        
        // Content
        if (isLoading) {
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = PrimaryPurple)
            }
        } else if (errorMessage != null) {
            // Error State
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.padding(32.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(80.dp)
                            .background(
                                color = AccentRed.copy(alpha = 0.1f),
                                shape = CircleShape
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.ErrorOutline,
                            contentDescription = "Error",
                            modifier = Modifier.size(40.dp),
                            tint = AccentRed
                        )
                    }
                    Spacer(modifier = Modifier.height(16.dp))
                    Text(
                        text = "Error Loading Users",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = errorMessage ?: "Unknown error",
                        fontSize = 14.sp,
                        color = TextSecondary
                    )
                    Spacer(modifier = Modifier.height(16.dp))
                    Button(
                        onClick = {
                            currentPage = 1
                            errorMessage = null
                        },
                        colors = ButtonDefaults.buttonColors(
                            containerColor = PrimaryPurple
                        )
                    ) {
                        Text("Retry")
                    }
                }
            }
        } else if (apiUsers.isEmpty()) {
            // Empty State
            Box(
                modifier = Modifier.fillMaxSize(),
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.padding(32.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(80.dp)
                            .background(
                                color = TextSecondary.copy(alpha = 0.1f),
                                shape = CircleShape
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.PersonOff,
                            contentDescription = "No Users",
                            modifier = Modifier.size(40.dp),
                            tint = TextSecondary
                        )
                    }
                    Spacer(modifier = Modifier.height(16.dp))
                    Text(
                        text = "No Users Yet",
                        fontSize = 20.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = "Add your first user to get started",
                        fontSize = 14.sp,
                        color = TextSecondary
                    )
                }
            }
        } else {
            // Users List
            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(horizontal = 20.dp, vertical = 8.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                items(apiUsers) { user ->
                    val attendanceUser = attendanceUsers.find { it.userName == user.username }
                    val isRegistering = registeringUserId == (user.user_id.toIntOrNull() ?: 0)
                    ImprovedUserCard(
                        user = user,
                        attendanceUser = attendanceUser,
                        isRegistering = isRegistering,
                        onAddToAttendance = { selectedUser ->
                            handleAddToAttendance(selectedUser)
                        },
                        onNavigateToUpdateUser = onNavigateToUpdateUser
                    )
                }
                
                // Bottom spacing
                item {
                    Spacer(modifier = Modifier.height(16.dp))
                }
            }
        }
        
        // Snackbar Host
        SnackbarHost(
            hostState = snackbarHostState,
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp)
        )
    }
    
    // Delete Confirmation Dialog (for local users)
    if (showDeleteDialog && userToDelete != null) {
        AlertDialog(
            onDismissRequest = { showDeleteDialog = false },
            icon = {
                Icon(
                    imageVector = Icons.Default.DeleteForever,
                    contentDescription = "Delete",
                    tint = AccentRed,
                    modifier = Modifier.size(32.dp)
                )
            },
            title = {
                Text(
                    text = "Delete User?",
                    fontWeight = FontWeight.Bold
                )
            },
            text = {
                Text("Are you sure you want to delete ${userToDelete?.name}? This action cannot be undone.")
            },
            confirmButton = {
                Button(
                    onClick = {
                        scope.launch {
                            userToDelete?.let { database.userDao().deleteUser(it) }
                            showDeleteDialog = false
                            userToDelete = null
                        }
                    },
                    colors = ButtonDefaults.buttonColors(
                        containerColor = AccentRed
                    )
                ) {
                    Text("Delete")
                }
            },
            dismissButton = {
                TextButton(onClick = { showDeleteDialog = false }) {
                    Text("Cancel", color = TextSecondary)
                }
            }
        )
    }
}

@Composable
fun ImprovedUserCard(
    user: ApiUser,
    attendanceUser: AttendanceUser?,
    isRegistering: Boolean = false,
    onAddToAttendance: (ApiUser) -> Unit,
    onNavigateToUpdateUser: (ApiUser) -> Unit = {}
) {
    Card(
        modifier = Modifier
            .fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp),
        shape = RoundedCornerShape(16.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // User Photo with Gradient Border
                Box(
                    modifier = Modifier.size(48.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(48.dp)
                            .clip(CircleShape)
                            .background(
                                brush = Brush.linearGradient(
                                    colors = listOf(GradientStart, GradientEnd)
                                )
                            )
                            .padding(2.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .clip(CircleShape)
                                .background(Color.White),
                            contentAlignment = Alignment.Center
                        ) {
                            if (!user.profileImage.isNullOrEmpty() || !user.image.isNullOrEmpty()) {
                                AsyncImage(
                                    model = user.profileImage ?: user.image,
                                    contentDescription = "User Photo",
                                    modifier = Modifier
                                        .fillMaxSize()
                                        .clip(CircleShape)
                                )
                            } else {
                                Box(
                                    modifier = Modifier
                                        .fillMaxSize()
                                        .background(
                                            brush = Brush.linearGradient(
                                                colors = listOf(
                                                    GradientStart.copy(alpha = 0.1f),
                                                    GradientEnd.copy(alpha = 0.1f)
                                                )
                                            )
                                        ),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Text(
                                        text = user.name.firstOrNull()?.uppercase() ?: "?",
                                        fontSize = 18.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = PrimaryPurple
                                    )
                                }
                            }
                        }
                    }
                }
                
                Spacer(modifier = Modifier.width(14.dp))
                
                // User Info
                Column(
                    modifier = Modifier.weight(1f)
                ) {
                    Text(
                        text = "${user.name} (${user.username})",
                        fontSize = 14.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = TextPrimary
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                    // Role Text
                    Text(
                        text = user.role,
                        fontSize = 12.sp,
                        fontWeight = FontWeight.Medium,
                        color = PrimaryPurple
                    )
                }
            }
            
            // Attendance Status and Action Button - Show for ALL users
            Spacer(modifier = Modifier.height(12.dp))
            Divider(color = Color(0xFFF0F0F0), thickness = 1.dp)
            Spacer(modifier = Modifier.height(12.dp))
            
            if (attendanceUser != null) {
                // Check if face scan exists
                if (attendanceUser.identifierUrl.isNullOrEmpty()) {
                    // No face scan added
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(32.dp)
                                    .clip(CircleShape)
                                    .background(AccentRed.copy(alpha = 0.1f)),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.FaceRetouchingOff,
                                    contentDescription = "No Face Scan",
                                    tint = AccentRed,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Text(
                                text = "Face scan not added.",
                                fontSize = 13.sp,
                                fontWeight = FontWeight.Medium,
                                color = TextSecondary
                            )
                        }
                        
                        Spacer(modifier = Modifier.width(8.dp))
                        
                        // Add Face Button
                        Button(
                            onClick = { onNavigateToUpdateUser(user) },
                            modifier = Modifier.height(32.dp),
                            colors = ButtonDefaults.buttonColors(
                                containerColor = PrimaryPurple
                            ),
                            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 4.dp),
                            shape = RoundedCornerShape(6.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.FaceRetouchingNatural,
                                contentDescription = "Add Face",
                                tint = Color.White,
                                modifier = Modifier.size(14.dp)
                            )
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(
                                text = "Add Face",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = Color.White
                            )
                        }
                    }
                } else {
                    // Face scan exists
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(32.dp)
                                    .clip(CircleShape)
                                    .background(AccentGreen.copy(alpha = 0.1f)),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.CheckCircle,
                                    contentDescription = "Synced",
                                    tint = AccentGreen,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Column {
                                Text(
                                    text = "Face scan added",
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.SemiBold,
                                    color = AccentGreen
                                )
                            }
                        }
                        
                        Spacer(modifier = Modifier.width(8.dp))
                        
                        // Update Face Button
                        Button(
                            onClick = { onNavigateToUpdateUser(user) },
                            modifier = Modifier.height(32.dp),
                            colors = ButtonDefaults.buttonColors(
                                containerColor = AccentGreen
                            ),
                            contentPadding = PaddingValues(horizontal = 12.dp, vertical = 4.dp),
                            shape = RoundedCornerShape(6.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.Edit,
                                contentDescription = "Update Face",
                                tint = Color.White,
                                modifier = Modifier.size(14.dp)
                            )
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(
                                text = "Update Face",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = Color.White
                            )
                        }
                    }
                }
            } else {
                // User not in attendance system yet - show button to add face scan
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(32.dp)
                                .clip(CircleShape)
                                .background(TextSecondary.copy(alpha = 0.1f)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.PersonAdd,
                                contentDescription = "Not Synced",
                                tint = TextSecondary,
                                modifier = Modifier.size(18.dp)
                            )
                        }
                        Spacer(modifier = Modifier.width(10.dp))
                        Text(
                            text = "Not synced to attendance.",
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Medium,
                            color = TextSecondary
                        )
                    }
                    
                    Spacer(modifier = Modifier.width(8.dp))
                    
                    // Add Face Button
                    Button(
                        onClick = { onNavigateToUpdateUser(user) },
                        modifier = Modifier.height(32.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = PrimaryPurple
                        ),
                        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 4.dp),
                        shape = RoundedCornerShape(6.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.FaceRetouchingNatural,
                            contentDescription = "Add Face",
                            tint = Color.White,
                            modifier = Modifier.size(14.dp)
                        )
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(
                            text = "Add Face",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = Color.White
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ApiUserCard(user: ApiUser) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .background(Color.White)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // User Photo with Gradient Border
            Box(
                modifier = Modifier.size(64.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(64.dp)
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
                        if (!user.profileImage.isNullOrEmpty() || !user.image.isNullOrEmpty()) {
                            AsyncImage(
                                model = user.profileImage ?: user.image,
                                contentDescription = "User Photo",
                                modifier = Modifier
                                    .fillMaxSize()
                                    .clip(CircleShape)
                            )
                        } else {
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .background(
                                        brush = Brush.linearGradient(
                                            colors = listOf(
                                                GradientStart.copy(alpha = 0.1f),
                                                GradientEnd.copy(alpha = 0.1f)
                                            )
                                        )
                                    ),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = user.name.firstOrNull()?.uppercase() ?: "?",
                                    fontSize = 24.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = PrimaryPurple
                                )
                            }
                        }
                    }
                }
            }
            
            Spacer(modifier = Modifier.width(16.dp))
            
            // User Info
            Column(
                modifier = Modifier.weight(1f)
            ) {
                Text(
                    text = user.name,
                    fontSize = 17.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
                Spacer(modifier = Modifier.height(6.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "${user.name} (@${user.username})",
                        fontSize = 13.sp,
                        color = TextSecondary,
                        fontWeight = FontWeight.Medium
                    )
                }
            }
            
            Spacer(modifier = Modifier.width(8.dp))
            
            // Role Badge with Gradient
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(6.dp))
                    .background(
                        brush = Brush.horizontalGradient(
                            colors = listOf(GradientStart, GradientMiddle, GradientEnd)
                        )
                    )
            ) {
                Text(
                    text = user.role,
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Bold,
                    color = Color.White,
                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp)
                )
            }
        }
    }
}

@Composable
fun UserCard(
    user: User,
    onDelete: () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        shape = RoundedCornerShape(12.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(14.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // User Photo
            Box(
                modifier = Modifier
                    .size(56.dp)
                    .clip(CircleShape)
                    .background(PrimaryPurple.copy(alpha = 0.1f)),
                contentAlignment = Alignment.Center
            ) {
                if (user.photoPath.isNotEmpty()) {
                    AsyncImage(
                        model = user.photoPath,
                        contentDescription = "User Photo",
                        modifier = Modifier
                            .fillMaxSize()
                            .clip(CircleShape)
                    )
                } else {
                    Icon(
                        imageVector = Icons.Default.Person,
                        contentDescription = "User",
                        tint = PrimaryPurple,
                        modifier = Modifier.size(28.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.width(14.dp))

            // User Info
            Column(
                modifier = Modifier.weight(1f)
            ) {
                Text(
                    text = user.name,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = TextPrimary
                )
                Spacer(modifier = Modifier.height(4.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Schedule,
                        contentDescription = "Time",
                        modifier = Modifier.size(14.dp),
                        tint = TextSecondary
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = formatTimestamp(user.timestamp),
                        fontSize = 12.sp,
                        color = TextSecondary
                    )
                }
            }

            // Delete Button
            IconButton(
                onClick = onDelete,
                modifier = Modifier.size(40.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Delete,
                    contentDescription = "Delete",
                    tint = AccentRed,
                    modifier = Modifier.size(20.dp)
                )
            }
        }
    }
}

private fun formatTimestamp(timestamp: Long): String {
    val sdf = java.text.SimpleDateFormat("MMM dd, yyyy", java.util.Locale.getDefault())
    return sdf.format(java.util.Date(timestamp))
}