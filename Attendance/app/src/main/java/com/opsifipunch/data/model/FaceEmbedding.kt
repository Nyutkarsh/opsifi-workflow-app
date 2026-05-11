package com.opsifipunch.data.model

import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey

/**
 * Stores individual face embeddings for a user
 * Each user can have multiple face embeddings (from different images)
 * This allows better recognition accuracy
 */
@Entity(
    tableName = "face_embeddings",
    foreignKeys = [
        ForeignKey(
            entity = User::class,
            parentColumns = ["id"],
            childColumns = ["userId"],
            onDelete = ForeignKey.NO_ACTION
        )
    ],
    indices = [Index("userId")]
)
data class FaceEmbedding(
    @PrimaryKey(autoGenerate = true)
    val id: Int = 0,
    val userId: Int,
    val userName: String,
    val embedding: String, // JSON array of 512 floats from FaceNet
    val timestamp: Long = System.currentTimeMillis()
)
