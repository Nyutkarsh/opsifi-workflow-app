package com.opsifipunch.utils

import android.content.Context
import android.content.SharedPreferences

class PreferenceManager(context: Context) {
    
    private val sharedPreferences: SharedPreferences = 
        context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
    
    companion object {
        private const val PREF_NAME = "OpsifiPunchPrefs"
        private const val KEY_TOKEN = "auth_token"
        private const val KEY_USERNAME = "username"
        private const val KEY_IS_LOGGED_IN = "is_logged_in"
        private const val KEY_USER_EMAIL = "user_email"
        private const val KEY_USER_MOBILE = "user_mobile"
        private const val KEY_USER_ROLE = "user_role"
        private const val KEY_TENANT_ID = "tenant_id"
        private const val KEY_ATTENDANCE_COOLDOWN_MINUTES = "attendance_cooldown_minutes"
        private const val KEY_LAST_ATTENDANCE_PREFIX = "last_attendance_"
        
        @Volatile
        private var instance: PreferenceManager? = null
        
        fun getInstance(context: Context): PreferenceManager {
            return instance ?: synchronized(this) {
                instance ?: PreferenceManager(context.applicationContext).also { 
                    instance = it 
                }
            }
        }
    }
    
    fun saveToken(token: String) {
        sharedPreferences.edit().putString(KEY_TOKEN, token).apply()
    }
    
    fun getToken(): String? {
        return sharedPreferences.getString(KEY_TOKEN, null)
    }
    
    fun saveUsername(username: String) {
        sharedPreferences.edit().putString(KEY_USERNAME, username).apply()
    }
    
    fun getUsername(): String? {
        return sharedPreferences.getString(KEY_USERNAME, null)
    }
    
    fun setLoggedIn(isLoggedIn: Boolean) {
        sharedPreferences.edit().putBoolean(KEY_IS_LOGGED_IN, isLoggedIn).apply()
    }

    fun isLoggedIn(): Boolean {
        return sharedPreferences.getBoolean(KEY_IS_LOGGED_IN, false)
    }
    
    fun saveUserEmail(email: String) {
        sharedPreferences.edit().putString(KEY_USER_EMAIL, email).apply()
    }
    
    fun getUserEmail(): String? {
        return sharedPreferences.getString(KEY_USER_EMAIL, null)
    }
    
    fun saveUserMobile(mobile: String) {
        sharedPreferences.edit().putString(KEY_USER_MOBILE, mobile).apply()
    }
    
    fun getUserMobile(): String? {
        return sharedPreferences.getString(KEY_USER_MOBILE, null)
    }
    
    fun saveUserRole(role: String) {
        sharedPreferences.edit().putString(KEY_USER_ROLE, role).apply()
    }
    
    fun getUserRole(): String? {
        return sharedPreferences.getString(KEY_USER_ROLE, null)
    }
    
    fun saveTenantId(tenantId: String) {
        sharedPreferences.edit().putString(KEY_TENANT_ID, tenantId).apply()
    }
    
    fun getTenantId(): String? {
        return sharedPreferences.getString(KEY_TENANT_ID, null)
    }
    
    fun clearAll() {
        sharedPreferences.edit().apply {
            clear()
            apply()
        }
    }
    
    fun logout() {
        sharedPreferences.edit().apply {
            remove(KEY_TOKEN)
            remove(KEY_USERNAME)
            remove(KEY_USER_EMAIL)
            remove(KEY_USER_MOBILE)
            remove(KEY_USER_ROLE)
            remove(KEY_TENANT_ID)
            putBoolean(KEY_IS_LOGGED_IN, false)
            apply()
        }
    }
    
    // Attendance cooldown settings
    fun setAttendanceCooldownMinutes(minutes: Int) {
        sharedPreferences.edit().putInt(KEY_ATTENDANCE_COOLDOWN_MINUTES, minutes).apply()
    }
    
    fun getAttendanceCooldownMinutes(): Int {
        return sharedPreferences.getInt(KEY_ATTENDANCE_COOLDOWN_MINUTES, 15) // Default 15 minutes
    }
    
    // Last attendance timestamp per user
    fun setLastAttendanceTime(userName: String, timestamp: Long) {
        sharedPreferences.edit().putLong("$KEY_LAST_ATTENDANCE_PREFIX$userName", timestamp).apply()
    }
    
    fun getLastAttendanceTime(userName: String): Long {
        return sharedPreferences.getLong("$KEY_LAST_ATTENDANCE_PREFIX$userName", 0L)
    }
}