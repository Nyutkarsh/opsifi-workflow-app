package com.opsifipunch.data.dao

import androidx.room.*
import com.opsifipunch.data.model.FaceEmbedding
import kotlinx.coroutines.flow.Flow

@Dao
interface FaceEmbeddingDao {
    @Query("SELECT * FROM face_embeddings ORDER BY timestamp DESC")
    fun getAllEmbeddings(): Flow<List<FaceEmbedding>>
    
    @Query("SELECT * FROM face_embeddings WHERE userId = :userId")
    suspend fun getEmbeddingsByUserId(userId: Int): List<FaceEmbedding>
    
    @Query("SELECT * FROM face_embeddings")
    suspend fun getAllEmbeddingsList(): List<FaceEmbedding>
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertEmbedding(embedding: FaceEmbedding): Long
    
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertEmbeddings(embeddings: List<FaceEmbedding>)
    
    @Query("DELETE FROM face_embeddings WHERE userId = :userId")
    suspend fun deleteEmbeddingsByUserId(userId: Int)
    
    @Delete
    suspend fun deleteEmbedding(embedding: FaceEmbedding)
}
