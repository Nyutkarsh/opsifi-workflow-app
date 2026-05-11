package com.opsifipunch.data.models

data class UserListResponse(
    val status: Int,
    val responseCode: Int,
    val success: Boolean,
    val message: String,
    val data: UserListData?,
    val err: String?
)

data class UserListData(
    val data: List<ApiUser>,
    val meta: UserListMeta?
)

data class UserListMeta(
    val page: Int,
    val pageSize: Int,
    val total: Int,
    val totalPages: Int
)

data class ApiUser(
    val image: String?,
    val user_id: String,
    val unique_id: Int,
    val email: String,
    val username: String,
    val name: String,
    val phone_code: Int,
    val mobile: String,
    val store_id: Int,
    val head_office_id: Int,
    val manager_id: Int,
    val supervisor_id: Int,
    val department_id: Int,
    val login_type: Int,
    val multi_zone: Int,
    val user_type: String,
    val otp: String?,
    val otp_verify: Int,
    val gender: Int,
    val address: String?,
    val latitude: String?,
    val longitude: String?,
    val zipcode: String?,
    val profile_complete: Int,
    val active_flag: Int,
    val approve_flag: Int,
    val language_id: Int,
    val notification_status: Int,
    val password_temp: String?,
    val password_temp_time: String?,
    val landmark: String?,
    val created_by: Int,
    val primary_status: Int,
    val delete_flag: Int,
    val delete_reason: String?,
    val createtime: String?,
    val updatetime: String?,
    val mysqltime: String,
    val isSuper: Int,
    val userRolePermission: UserRolePermission?,
    val businessUserCategory: BusinessUserCategoryInfo?,
    val profileImage: String?,
    val role: String
)

data class UserRolePermission(
    val access_type: String?,
    val access_module: String?,
    val permissions: String?
)

data class BusinessUserCategoryInfo(
    val id: String,
    val type_name: String,
    val is_active: Boolean,
    val is_headoffice: Boolean
)
