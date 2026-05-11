package com.opsifipunch.data.repository

import com.opsifipunch.data.api.RetrofitClient
import com.opsifipunch.data.models.ApiUser
import com.opsifipunch.data.models.AttendanceUser
import com.opsifipunch.data.models.RegisterUserRequest
import com.opsifipunch.data.models.UserData

class UserRepository {
    
    private val apiService = RetrofitClient.apiService
    
    suspend fun getUserDetails(token: String): ApiResult<UserData> {
        return try {
            val response = apiService.getUserDetails("Bearer $token")
            
            if (response.isSuccessful) {
                response.body()?.let { userDetailsResponse ->
                    if (userDetailsResponse.success && userDetailsResponse.data != null) {
                        ApiResult.Success(userDetailsResponse.data)
                    } else {
                        ApiResult.Error(userDetailsResponse.message ?: "Failed to fetch user details")
                    }
                } ?: ApiResult.Error("Empty response from server")
            } else {
                val errorMessage = when (response.code()) {
                    401 -> "Session expired. Please login again"
                    404 -> "User not found"
                    500 -> "Server error. Please try again later"
                    else -> "Failed to fetch user details"
                }
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            ApiResult.Error("Network error. Please check your connection")
        }
    }
    
    suspend fun getUsersList(
        token: String,
        page: Int = 1,
        pageSize: Int = 10,
        search: String = "",
        userType: String = ""
    ): ApiResult<List<ApiUser>> {
        return try {
            val response = apiService.getUsersList("Bearer $token", page, pageSize, search, userType)
            
            android.util.Log.d("UserRepository", "Response code: ${response.code()}")
            android.util.Log.d("UserRepository", "Response successful: ${response.isSuccessful}")
            
            if (response.isSuccessful) {
                response.body()?.let { userListResponse ->
                    android.util.Log.d("UserRepository", "Full response: $userListResponse")
                    android.util.Log.d("UserRepository", "Response body success: ${userListResponse.success}")
                    android.util.Log.d("UserRepository", "Response data null: ${userListResponse.data == null}")
                    
                    if (userListResponse.success && userListResponse.data != null) {
                        android.util.Log.d("UserRepository", "Users count: ${userListResponse.data.data.size}")
                        if (userListResponse.data.data.isNotEmpty()) {
                            val firstUser = userListResponse.data.data[0]
                            android.util.Log.d("UserRepository", "First user raw: $firstUser")
                            android.util.Log.d("UserRepository", "First user name field: '${firstUser.name}'")
                            android.util.Log.d("UserRepository", "First user username field: '${firstUser.username}'")
                        }
                        ApiResult.Success(userListResponse.data.data)
                    } else {
                        val errorMsg = userListResponse.message ?: "Failed to fetch users list"
                        android.util.Log.e("UserRepository", "API Error: $errorMsg")
                        ApiResult.Error(errorMsg)
                    }
                } ?: run {
                    android.util.Log.e("UserRepository", "Response body is null")
                    ApiResult.Error("Empty response from server")
                }
            } else {
                val errorMessage = when (response.code()) {
                    401 -> "Session expired. Please login again"
                    403 -> "Access denied"
                    404 -> "Users not found"
                    500 -> "Server error. Please try again later"
                    else -> "Failed to fetch users list"
                }
                android.util.Log.e("UserRepository", "Response error: ${response.code()} - $errorMessage")
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            android.util.Log.e("UserRepository", "Exception in getUsersList", e)
            ApiResult.Error("Network error. Please check your connection: ${e.message}")
        }
    }
    
    suspend fun getUsersCount(
        token: String
    ): ApiResult<Int> {
        return try {
            val response = apiService.getUsersList("Bearer $token", 1, 1, "", "")
            
            if (response.isSuccessful) {
                response.body()?.let { userListResponse ->
                    if (userListResponse.success && userListResponse.data != null) {
                        val total = userListResponse.data.meta?.total ?: 0
                        ApiResult.Success(total)
                    } else {
                        ApiResult.Error(userListResponse.message ?: "Failed to fetch users count")
                    }
                } ?: ApiResult.Error("Empty response from server")
            } else {
                ApiResult.Error("Failed to fetch users count")
            }
        } catch (e: Exception) {
            ApiResult.Error("Network error: ${e.message}")
        }
    }
    
    suspend fun getUsersAttendance(
        token: String
    ): ApiResult<List<AttendanceUser>> {
        return try {
            val response = apiService.getUsersAttendance("Bearer $token")
            
            android.util.Log.d("UserRepository", "Attendance Response code: ${response.code()}")
            
            if (response.isSuccessful) {
                response.body()?.let { attendanceUsers ->
                    android.util.Log.d("UserRepository", "Attendance users count: ${attendanceUsers.size}")
                    ApiResult.Success(attendanceUsers)
                } ?: run {
                    android.util.Log.e("UserRepository", "Attendance response body is null")
                    ApiResult.Error("Empty response from server")
                }
            } else {
                val errorMessage = when (response.code()) {
                    401 -> "Session expired. Please login again"
                    403 -> "Access denied"
                    404 -> "Attendance data not found"
                    500 -> "Server error. Please try again later"
                    else -> "Failed to fetch attendance data"
                }
                android.util.Log.e("UserRepository", "Attendance error: ${response.code()} - $errorMessage")
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            android.util.Log.e("UserRepository", "Exception in getUsersAttendance", e)
            ApiResult.Error("Network error. Please check your connection: ${e.message}")
        }
    }
    
    suspend fun registerUserToAttendance(
        token: String,
        fullName: String,
        email: String,
        userName: String,
        userId: Int
    ): ApiResult<String> {
        return try {
            val request = RegisterUserRequest(
                fullName = fullName,
                email = email,
                userName = userName,
                userId = userId
            )
            
            val response = apiService.registerUserToAttendance("Bearer $token", request)
            
            android.util.Log.d("UserRepository", "Register User Response code: ${response.code()}")
            
            if (response.isSuccessful) {
                val message = response.body() ?: "User registered successfully"
                android.util.Log.d("UserRepository", "User registered: $message")
                ApiResult.Success(message)
            } else {
                val errorMessage = when (response.code()) {
                    401 -> "Session expired. Please login again"
                    403 -> "Access denied"
                    409 -> "User already registered to attendance"
                    500 -> "Server error. Please try again later"
                    else -> "Failed to register user"
                }
                android.util.Log.e("UserRepository", "Register error: ${response.code()} - $errorMessage")
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            android.util.Log.e("UserRepository", "Exception in registerUserToAttendance", e)
            ApiResult.Error("Network error. Please check your connection: ${e.message}")
        }
    }
    
    suspend fun getCheckedInUsersCount(
        token: String,
        startDate: String,
        endDate: String
    ): ApiResult<Int> {
        return try {
            val response = apiService.getCheckedInUsersBetween("Bearer $token", startDate, endDate)
            
            android.util.Log.d("UserRepository", "CheckedIn Users Response code: ${response.code()}")
            
            if (response.isSuccessful) {
                response.body()?.let { checkedInUsers ->
                    val count = checkedInUsers.size
                    android.util.Log.d("UserRepository", "Checked-in users count: $count")
                    ApiResult.Success(count)
                } ?: run {
                    android.util.Log.e("UserRepository", "CheckedIn response body is null")
                    ApiResult.Error("Empty response from server")
                }
            } else {
                val errorMessage = when (response.code()) {
                    401 -> "Session expired. Please login again"
                    403 -> "Access denied"
                    404 -> "No check-in data found"
                    500 -> "Server error. Please try again later"
                    else -> "Failed to fetch check-in data"
                }
                android.util.Log.e("UserRepository", "CheckedIn error: ${response.code()} - $errorMessage")
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            android.util.Log.e("UserRepository", "Exception in getCheckedInUsersCount", e)
            ApiResult.Error("Network error. Please check your connection: ${e.message}")
        }
    }
}
