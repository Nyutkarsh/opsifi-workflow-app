package com.opsifipunch.utils

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.util.Log
import org.tensorflow.lite.Interpreter
import org.tensorflow.lite.support.common.FileUtil
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.sqrt

/**
 * FaceNet helper for generating 128-dimensional face embeddings
 * Uses MobileFaceNet model for accurate face recognition
 */
class FaceNetHelper(context: Context) {
    
    private var interpreter: Interpreter? = null
    private val inputSize = 112 // MobileFaceNet input size
    private val embeddingSize = 128 // Output embedding dimension
    
    init {
        try {
            // Try to load model from assets
            val model = FileUtil.loadMappedFile(context, "mobile_face_net.tflite")
            val options = Interpreter.Options()
            options.setNumThreads(4)
            interpreter = Interpreter(model, options)
            Log.d("FaceNet", "✓ FaceNet model loaded successfully")
        } catch (e: Exception) {
            Log.e("FaceNet", "❌ Failed to load FaceNet model: ${e.message}")
            // Model not found - we'll use fallback method
        }
    }
    
    /**
     * Generate face embedding from cropped face bitmap
     * Returns 128-dimensional vector that uniquely identifies the face
     */
    fun getFaceEmbedding(faceBitmap: Bitmap): FloatArray? {
        return if (interpreter != null) {
            // Use TensorFlow Lite model
            getTFLiteEmbedding(faceBitmap)
        } else {
            // Fallback: use advanced geometric features (better than current 13 features)
            getAdvancedGeometricEmbedding(faceBitmap)
        }
    }
    
    private fun getTFLiteEmbedding(faceBitmap: Bitmap): FloatArray? {
        try {
            // Preprocess image
            val resizedBitmap = Bitmap.createScaledBitmap(faceBitmap, inputSize, inputSize, true)
            val inputBuffer = bitmapToByteBuffer(resizedBitmap)
            
            // Run inference
            val outputArray = Array(1) { FloatArray(embeddingSize) }
            interpreter?.run(inputBuffer, outputArray)
            
            // Normalize embedding
            val embedding = outputArray[0]
            normalizeEmbedding(embedding)
            
            Log.d("FaceNet", "✓ Generated 128-D embedding using TFLite")
            return embedding
        } catch (e: Exception) {
            Log.e("FaceNet", "Error generating TFLite embedding: ${e.message}")
            return null
        }
    }
    
    /**
     * Advanced LBP (Local Binary Pattern) embedding - PROVEN face recognition technique
     * Captures micro-texture patterns that are unique to each person's face
     * Much better than variance - works even with lighting changes!
     */
    private fun getAdvancedGeometricEmbedding(faceBitmap: Bitmap): FloatArray {
        val embedding = FloatArray(128)
        
        try {
            // Resize to 64x64 for better detail
            val size = 64
            val resized = Bitmap.createScaledBitmap(faceBitmap, size, size, true)
            
            // Convert to grayscale array for faster processing
            val grayImage = Array(size) { y ->
                FloatArray(size) { x ->
                    getGray(resized, x, y)
                }
            }
            
            var idx = 0
            
            // Extract LBP (Local Binary Pattern) histograms from 16 regions (8 values each = 128 total)
            // LBP captures micro-texture patterns that are UNIQUE to each face
            val gridSize = 4 // 4x4 grid = 16 regions
            val cellWidth = size / gridSize
            val cellHeight = size / gridSize
            
            for (gridY in 0 until gridSize) {
                for (gridX in 0 until gridSize) {
                    // Calculate LBP histogram for this region (8 bins)
                    val histogram = IntArray(8) // 8-bit LBP simplified to 8 bins
                    
                    val startY = gridY * cellHeight
                    val startX = gridX * cellWidth
                    val endY = minOf((gridY + 1) * cellHeight, size - 1)
                    val endX = minOf((gridX + 1) * cellWidth, size - 1)
                    
                    // Calculate LBP for each pixel in this region
                    for (y in (startY + 1) until (endY - 1)) {
                        for (x in (startX + 1) until (endX - 1)) {
                            val center = grayImage[y][x]
                            
                            // Compare center pixel with 8 neighbors (3x3 window)
                            // Create binary pattern based on comparisons
                            var pattern = 0
                            if (grayImage[y-1][x-1] >= center) pattern += 1
                            if (grayImage[y-1][x] >= center) pattern += 2
                            if (grayImage[y-1][x+1] >= center) pattern += 4
                            if (grayImage[y][x+1] >= center) pattern += 8
                            if (grayImage[y+1][x+1] >= center) pattern += 16
                            if (grayImage[y+1][x] >= center) pattern += 32
                            if (grayImage[y+1][x-1] >= center) pattern += 64
                            if (grayImage[y][x-1] >= center) pattern += 128
                            
                            // Map 256 possible patterns to 8 bins (simplification)
                            val bin = pattern / 32 // 0-7
                            histogram[bin]++
                        }
                    }
                    
                    // Normalize histogram and add to embedding
                    val totalPixels = histogram.sum().toFloat()
                    for (bin in 0 until 8) {
                        if (idx < 128) {
                            embedding[idx++] = if (totalPixels > 0) histogram[bin] / totalPixels else 0f
                        }
                    }
                }
            }
            
            // Normalize the embedding with L2 norm
            normalizeEmbedding(embedding)
            
            Log.d("FaceNet", "✓ Generated 128-D LBP embedding (micro-texture patterns)")
            Log.d("FaceNet", "📊 LBP captures unique facial texture - different for each person!")
        } catch (e: Exception) {
            Log.e("FaceNet", "Error generating LBP embedding: ${e.message}")
        }
        
        return embedding
    }
    
    private fun getGray(bitmap: Bitmap, x: Int, y: Int): Float {
        val pixel = bitmap.getPixel(x, y)
        return (android.graphics.Color.red(pixel) * 0.299f +
                android.graphics.Color.green(pixel) * 0.587f +
                android.graphics.Color.blue(pixel) * 0.114f) / 255f
    }
    
    private fun bitmapToByteBuffer(bitmap: Bitmap): ByteBuffer {
        val byteBuffer = ByteBuffer.allocateDirect(4 * inputSize * inputSize * 3)
        byteBuffer.order(ByteOrder.nativeOrder())
        
        val intValues = IntArray(inputSize * inputSize)
        bitmap.getPixels(intValues, 0, bitmap.width, 0, 0, bitmap.width, bitmap.height)
        
        var pixel = 0
        for (i in 0 until inputSize) {
            for (j in 0 until inputSize) {
                val value = intValues[pixel++]
                
                // Normalize RGB values to [-1, 1]
                byteBuffer.putFloat(((value shr 16 and 0xFF) - 127.5f) / 127.5f)
                byteBuffer.putFloat(((value shr 8 and 0xFF) - 127.5f) / 127.5f)
                byteBuffer.putFloat(((value and 0xFF) - 127.5f) / 127.5f)
            }
        }
        
        return byteBuffer
    }
    
    private fun normalizeEmbedding(embedding: FloatArray) {
        // L2 normalization
        var sumSquares = 0f
        for (value in embedding) {
            sumSquares += value * value
        }
        val norm = sqrt(sumSquares)
        
        if (norm > 0) {
            for (i in embedding.indices) {
                embedding[i] /= norm
            }
        }
    }
    fun calculateSimilarity(embedding1: FloatArray, embedding2: FloatArray): Float {
    if (embedding1.size != embedding2.size) {
        Log.e("FaceNet", "Embedding size mismatch: ${embedding1.size} vs ${embedding2.size}")
        return 0f
    }

    var dotProduct = 0f
    var norm1 = 0f
    var norm2 = 0f

    for (i in embedding1.indices) {
        dotProduct += embedding1[i] * embedding2[i]
        norm1 += embedding1[i] * embedding1[i]
        norm2 += embedding2[i] * embedding2[i]
    }

    norm1 = sqrt(norm1)
    norm2 = sqrt(norm2)

    return if (norm1 > 0 && norm2 > 0) {
        dotProduct / (norm1 * norm2) // RAW cosine similarity (-1 to +1)
    } else 0f
}



    /**
     * Calculate similarity between two embeddings using cosine similarity
     * Returns value between 0 and 1, where 1 is identical
     */
    // fun calculateSimilarity(embedding1: FloatArray, embedding2: FloatArray): Float {
    //     if (embedding1.size != embedding2.size) {
    //         Log.e("FaceNet", "Embedding size mismatch: ${embedding1.size} vs ${embedding2.size}")
    //         return 0f
    //     }
        
    //     var dotProduct = 0f
    //     var norm1 = 0f
    //     var norm2 = 0f
        
    //     for (i in embedding1.indices) {
    //         dotProduct += embedding1[i] * embedding2[i]
    //         norm1 += embedding1[i] * embedding1[i]
    //         norm2 += embedding2[i] * embedding2[i]
    //     }
        
    //     norm1 = sqrt(norm1)
    //     norm2 = sqrt(norm2)
        
    //     return if (norm1 > 0 && norm2 > 0) {
    //         // Cosine similarity, convert to 0-1 range
    //         (dotProduct / (norm1 * norm2) + 1f) / 2f
    //     } else {
    //         0f
    //     }
    // }
    
    fun close() {
        interpreter?.close()
    }
}
