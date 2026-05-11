package com.opsifipunch.data.models

data class AttendanceRequest(
    val latitude: Double,
    val longitude: Double,
    val type: String,
    val userId: Int
)