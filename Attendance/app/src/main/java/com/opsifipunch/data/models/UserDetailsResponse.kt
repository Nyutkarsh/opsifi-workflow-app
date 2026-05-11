package com.opsifipunch.data.models

data class UserDetailsResponse(
    val status: Int,
    val responseCode: Int,
    val success: Boolean,
    val message: String,
    val data: UserData?,
    val err: String?
)

data class UserData(
    val id: String,
    val userName: String,
    val userType: String,
    val role: String,
    val userEmail: String,
    val userMobile: String,
    val createdDate: String,
    val updatedDate: String,
    val businessUserCategory: BusinessUserCategory,
    val tenantId: String
)

data class BusinessUserCategory(
    val id: String,
    val type_name: String,
    val is_active: Boolean,
    val is_headoffice: Boolean
)
