package com.opsifipunch.data.models

import com.google.gson.annotations.SerializedName

data class AttendanceUser(
    @SerializedName("userId")
    val userId: Int,
    
    @SerializedName("userName")
    val userName: String,
    
    @SerializedName("status")
    val status: String,
    
    @SerializedName("hasAttendance")
    val hasAttendance: Boolean,
    
    @SerializedName("identifierUrl")
    val identifierUrl: List<IdentifierUrlItem>?,
    
    @SerializedName("facePrint")
    val facePrint: String?
)

data class IdentifierUrlItem(
    @SerializedName("identifierUrl")
    val identifierUrl: String,
    
    @SerializedName("type")
    val type: String
)

data class CheckedInUser(
    @SerializedName("userId")
    val userId: Int,
    
    @SerializedName("userName")
    val userName: String,
    
    @SerializedName("date")
    val date: String,
    
    @SerializedName("latitude")
    val latitude: Double,
    
    @SerializedName("longitude")
    val longitude: Double
)

// Keep the old IdentifierUrl for backward compatibility if needed
data class IdentifierUrl(
    @SerializedName("rightProfileUrl")
    val rightProfileUrl: String?,
    
    @SerializedName("frontProfileUrl")
    val frontProfileUrl: String?,
    
    @SerializedName("backProfileUrl")
    val backProfileUrl: String?
)

data class RegisterUserRequest(
    @SerializedName("fullName")
    val fullName: String,
    
    @SerializedName("email")
    val email: String,
    
    @SerializedName("userName")
    val userName: String,
    
    @SerializedName("userId")
    val userId: Int
)

data class RegisterUserResponse(
    @SerializedName("success")
    val success: Boolean,
    
    @SerializedName("message")
    val message: String?,
    
    @SerializedName("data")
    val data: Any?
)
