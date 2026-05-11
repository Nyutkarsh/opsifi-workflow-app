package com.opsifipunch.ui.screens

import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.opsifipunch.ui.theme.*
import com.opsifipunch.data.api.RetrofitClient
import com.opsifipunch.utils.PreferenceManager
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AddUserScreenNew(
    onUserAdded: () -> Unit,
    onBack: () -> Unit,
    onNavigateToUpdateUser: (userId: String, userName: String, fullName: String, email: String) -> Unit
) {
    val context = LocalContext.current
    val coroutineScope = rememberCoroutineScope()
    
    var fullName by remember { mutableStateOf("") }
    var userName by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var isCreatingUser by remember { mutableStateOf(false) }
    
    val requiredImages = 3
    
    Column(modifier = Modifier.fillMaxSize()) {
        // Header
        Surface(
            modifier = Modifier.fillMaxWidth(),
            color = Color.White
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
                        tint = TextPrimary
                    )
                }
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = "Add New Team Member",
                    fontSize = 22.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
            }
        }
            
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .background(BackgroundLight)
                    .verticalScroll(rememberScrollState())
                    .padding(24.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                // User Information Card
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Column(modifier = Modifier.padding(20.dp)) {
                        Text(
                            text = "Team Member Information",
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                        Spacer(modifier = Modifier.height(16.dp))
                        
                        OutlinedTextField(
                            value = fullName,
                            onValueChange = { fullName = it },
                            label = { Text("Full Name") },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth(),
                            enabled = !isCreatingUser,
                            shape = RoundedCornerShape(12.dp)
                        )
                        
                        Spacer(modifier = Modifier.height(12.dp))
                        
                        OutlinedTextField(
                            value = userName,
                            onValueChange = { userName = it },
                            label = { Text("Username") },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth(),
                            enabled = !isCreatingUser,
                            shape = RoundedCornerShape(12.dp)
                        )
                        
                        Spacer(modifier = Modifier.height(12.dp))
                        
                        OutlinedTextField(
                            value = email,
                            onValueChange = { email = it },
                            label = { Text("Email") },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth(),
                            enabled = !isCreatingUser,
                            shape = RoundedCornerShape(12.dp)
                        )
                    }
                }
                
                // Create User Button
                Button(
                    onClick = {
                        coroutineScope.launch {
                            // Validate fields and show toast messages
                            if (fullName.isBlank()) {
                                android.widget.Toast.makeText(
                                    context,
                                    "⚠️ Please enter full name",
                                    android.widget.Toast.LENGTH_SHORT
                                ).show()
                                return@launch
                            }
                            
                            if (userName.isBlank()) {
                                android.widget.Toast.makeText(
                                    context,
                                    "⚠️ Please enter username",
                                    android.widget.Toast.LENGTH_SHORT
                                ).show()
                                return@launch
                            }
                            
                            if (email.isBlank()) {
                                android.widget.Toast.makeText(
                                    context,
                                    "⚠️ Please enter email address",
                                    android.widget.Toast.LENGTH_SHORT
                                ).show()
                                return@launch
                            }
                            
                            // Email validation
                            if (!android.util.Patterns.EMAIL_ADDRESS.matcher(email).matches()) {
                                android.widget.Toast.makeText(
                                    context,
                                    "⚠️ Please enter a valid email address",
                                    android.widget.Toast.LENGTH_SHORT
                                ).show()
                                return@launch
                            }
                            
                            isCreatingUser = true
                            try {
                                android.widget.Toast.makeText(
                                    context,
                                    "🔄 Creating team member...",
                                    android.widget.Toast.LENGTH_SHORT
                                ).show()
                                
                                val response = createUserViaApi(
                                    context = context,
                                    fullName = fullName,
                                    userName = userName,
                                    email = email
                                )
                                
                                if (response != null) {
                                    android.widget.Toast.makeText(
                                        context,
                                        "✓ Team member created successfully!",
                                        android.widget.Toast.LENGTH_SHORT
                                    ).show()
                                    
                                    // Navigate to UpdateUserScreen to handle face capture
                                    onNavigateToUpdateUser(
                                        response.toString(),
                                        userName,
                                        fullName,
                                        email
                                    )
                                }
                            } catch (e: Exception) {
                                android.widget.Toast.makeText(
                                    context,
                                    "❌ ${e.message ?: "Failed to create team member"}",
                                    android.widget.Toast.LENGTH_LONG
                                ).show()
                            } finally {
                                isCreatingUser = false
                            }
                        }
                    },
                    enabled = !isCreatingUser,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(56.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = Color.Transparent),
                    contentPadding = PaddingValues(),
                    shape = RoundedCornerShape(16.dp),
                    elevation = ButtonDefaults.buttonElevation(defaultElevation = 2.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .fillMaxSize()
                            .background(
                                brush = Brush.horizontalGradient(
                                    colors = listOf(GradientStart, GradientEnd)
                                )
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        if (isCreatingUser) {
                            CircularProgressIndicator(color = Color.White, modifier = Modifier.size(24.dp))
                        } else {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(Icons.Default.PersonAdd, contentDescription = null, tint = Color.White)
                                Spacer(modifier = Modifier.width(8.dp))
                                Text(
                                    "Add Member",
                                    color = Color.White,
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 16.sp
                                )
                            }
                        }
                    }
                }
                
            }
    }
}

private suspend fun createUserViaApi(
    context: Context,
    fullName: String,
    userName: String,
    email: String
): Int? = withContext(Dispatchers.IO) {
    try {
        val sharedPrefs = PreferenceManager(context)
        val token = sharedPrefs.getToken() ?: throw Exception("No authentication token found")
        
        val requestBody = mapOf(
            "fullName" to fullName,
            "userName" to userName,
            "email" to email
        )
        
        val response = RetrofitClient.apiService.createCheckinUser(
            token = "Bearer $token",
            request = requestBody
        )
        
        if (response.isSuccessful) {
            val responseBody = response.body()
            val responseCode = (responseBody?.get("responseCode") as? Number)?.toInt()
            val success = responseBody?.get("success") as? Boolean
            
            if (responseCode == 1 || success == true) {
                val data = responseBody?.get("data") as? Map<*, *>
                val userIdStr = data?.get("user_id") as? String
                val userId = userIdStr?.toIntOrNull()
                    ?: throw Exception("Invalid user_id in response")
                return@withContext userId
            } else {
                val message = responseBody?.get("message") as? String ?: "Unknown error"
                throw Exception(message)
            }
        } else {
            val errorBody = response.errorBody()?.string()
            val errorMessage = try {
                val errorJson = JSONObject(errorBody ?: "{}")
                errorJson.optString("message", "Server error occurred")
            } catch (e: Exception) {
                "Failed to create user account"
            }
            throw Exception(errorMessage)
        }
    } catch (e: Exception) {
        android.util.Log.e("CreateUser", "API Error: ${e.message}", e)
        throw e
    }
}
