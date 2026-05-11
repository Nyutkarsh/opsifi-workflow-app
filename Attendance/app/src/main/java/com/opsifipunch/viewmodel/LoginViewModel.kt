package com.opsifipunch.viewmodel

import android.content.Context
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.opsifipunch.data.repository.ApiResult
import com.opsifipunch.data.repository.AuthRepository
import com.opsifipunch.data.repository.UserRepository
import com.opsifipunch.utils.PreferenceManager
import com.opsifipunch.utils.UserManager
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

data class LoginUiState(
    val isLoading: Boolean = false,
    val isSuccess: Boolean = false,
    val errorMessage: String? = null,
    val isAlreadyLoggedIn: Boolean = false
)

class LoginViewModel(private val context: Context) : ViewModel() {
    
    private val authRepository = AuthRepository()
    private val userRepository = UserRepository()
    private val preferenceManager = PreferenceManager.getInstance(context)
    
    private val _uiState = MutableStateFlow(LoginUiState())
    val uiState: StateFlow<LoginUiState> = _uiState
    
    init {
        checkExistingSession()
    }
    
    private fun checkExistingSession() {
        viewModelScope.launch {
            val token = preferenceManager.getToken()
            val isLoggedIn = preferenceManager.isLoggedIn()
            
            if (!token.isNullOrEmpty() && isLoggedIn) {
                _uiState.value = LoginUiState(isLoading = true)
                
                // Verify token is still valid by fetching user details
                when (val result = userRepository.getUserDetails(token)) {
                    is ApiResult.Success -> {
                        UserManager.setUserData(
                            userData = result.data,
                            authToken = token,
                            context = context
                        )
                        _uiState.value = LoginUiState(
                            isLoading = false,
                            isAlreadyLoggedIn = true,
                            isSuccess = true
                        )
                    }
                    is ApiResult.Error -> {
                        // Token is invalid, clear it
                        preferenceManager.clearAll()
                        UserManager.clearUserData()
                        _uiState.value = LoginUiState(isLoading = false)
                    }
                    is ApiResult.Loading -> {
                        // Continue loading
                    }
                }
            }
        }
    }
    
    fun login(username: String, password: String) {
        viewModelScope.launch {
            _uiState.value = LoginUiState(isLoading = true)
            
            when (val result = authRepository.login(username, password)) {
                is ApiResult.Success -> {
                    // Save token and username first
                    val token = result.data.token
                    preferenceManager.saveToken(token)
                    preferenceManager.saveUsername(result.data.username)
                    
                    // Fetch user details
                    when (val userDetailsResult = userRepository.getUserDetails(token)) {
                        is ApiResult.Success -> {
                            // Save user data globally
                            UserManager.setUserData(
                                userData = userDetailsResult.data,
                                authToken = token,
                                context = context
                            )
                            preferenceManager.setLoggedIn(true)
                            
                            _uiState.value = LoginUiState(
                                isLoading = false,
                                isSuccess = true
                            )
                        }
                        is ApiResult.Error -> {
                            _uiState.value = LoginUiState(
                                isLoading = false,
                                isSuccess = false,
                                errorMessage = userDetailsResult.message
                            )
                        }
                        is ApiResult.Loading -> {
                            // Continue loading
                        }
                    }
                }
                is ApiResult.Error -> {
                    _uiState.value = LoginUiState(
                        isLoading = false,
                        isSuccess = false,
                        errorMessage = result.message
                    )
                }
                is ApiResult.Loading -> {
                    _uiState.value = LoginUiState(isLoading = true)
                }
            }
        }
    }
    
    fun clearError() {
        _uiState.value = _uiState.value.copy(errorMessage = null)
    }
}
