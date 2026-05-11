package com.opsifipunch.data.model

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "users")
data class User(
    @PrimaryKey(autoGenerate = true)
    val id: Int = 0,
    val name: String,
    val username: String = "",
    val user_id: String = "", // API user ID for synchronization (as String to match API)
    val photoPath: String,
    val faceEmbedding: String, // Store face features as JSON string
    val serverImagePaths: String = "", // JSON array of server image paths
    val timestamp: Long = System.currentTimeMillis()
)
