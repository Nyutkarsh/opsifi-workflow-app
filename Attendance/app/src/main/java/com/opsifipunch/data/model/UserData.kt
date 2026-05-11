package com.opsifipunch.data.model

data class UserData(
    val id: String,
    val name: String,
    val email: String,
    val phone: String? = null,
    val role: String? = null,
    val department: String? = null
)
