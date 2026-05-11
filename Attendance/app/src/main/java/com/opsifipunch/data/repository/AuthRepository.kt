package com.opsifipunch.data.repository

import com.opsifipunch.data.api.RetrofitClient
import com.opsifipunch.data.models.LoginRequest
import com.opsifipunch.data.models.LoginResponse

sealed class ApiResult<out T> {
    data class Success<T>(val data: T) : ApiResult<T>()
    data class Error(val message: String) : ApiResult<Nothing>()
    object Loading : ApiResult<Nothing>()
}

class AuthRepository {
    
    private val apiService = RetrofitClient.apiService
    
    suspend fun login(loginInput: String, password: String): ApiResult<LoginResponse> {
        return try {
            val request = LoginRequest(loginInput = loginInput, password = password)
            val response = apiService.login(request)
            
            if (response.isSuccessful) {
                response.body()?.let {
                    ApiResult.Success(it)
                } ?: ApiResult.Error("Login failed")
            } else {
                val errorMessage = when (response.code()) {
                    400 -> "Login failed"
                    401 -> "Login failed"
                    404 -> "Login failed"
                    500 -> "Server error. Please try again later"
                    else -> "Login failed"
                }
                ApiResult.Error(errorMessage)
            }
        } catch (e: Exception) {
            ApiResult.Error("Network error. Please check your connection")
        }
    }
}
