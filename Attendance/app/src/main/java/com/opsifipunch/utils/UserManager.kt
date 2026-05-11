package com.opsifipunch.utils

import android.content.Context
import com.opsifipunch.data.models.UserData

object UserManager {
    
    private var userData: UserData? = null
    private var authToken: String? = null
    
    fun setUserData(userData: UserData, authToken: String, context: Context) {
        this.userData = userData
        this.authToken = authToken
        
        // Save to preferences for persistence
        val prefs = PreferenceManager.getInstance(context)
        prefs.saveToken(authToken)
        prefs.setLoggedIn(true)
    }
    
    fun getUserData(): UserData? {
        return userData
    }
    
    fun getAuthToken(): String? {
        return authToken
    }
    
    fun isLoggedIn(): Boolean {
        return userData != null && authToken != null
    }
    
    fun clearUserData() {
        userData = null
        authToken = null
    }
    
    fun restoreSession(context: Context): Boolean {
        val prefs = PreferenceManager.getInstance(context)
        val token = prefs.getToken()
        val isLoggedIn = prefs.isLoggedIn()
        
        if (!token.isNullOrEmpty() && isLoggedIn) {
            authToken = token
            return true
        }
        return false
    }
    
    fun logout(context: Context) {
        // Clear in-memory data
        userData = null
        authToken = null
        
        // Clear preferences
        PreferenceManager.getInstance(context).clearAll()
    }
}
