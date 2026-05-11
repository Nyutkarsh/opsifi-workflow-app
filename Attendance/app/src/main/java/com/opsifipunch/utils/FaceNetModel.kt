package com.opsifipunch.utils

import android.content.Context
import android.graphics.Bitmap
import android.util.Log
import org.tensorflow.lite.DataType
import org.tensorflow.lite.Interpreter
import org.tensorflow.lite.support.common.FileUtil
import org.tensorflow.lite.support.common.TensorOperator
import org.tensorflow.lite.support.image.ImageProcessor
import org.tensorflow.lite.support.image.TensorImage
import org.tensorflow.lite.support.image.ops.ResizeOp
import org.tensorflow.lite.support.tensorbuffer.TensorBuffer
import org.tensorflow.lite.support.tensorbuffer.TensorBufferFloat
import java.nio.ByteBuffer
import kotlin.math.max
import kotlin.math.pow
import kotlin.math.sqrt

/**
 * FaceNet model wrapper for generating 512-dimensional face embeddings
 * Based on the working implementation from OnDevice-Face-Recognition-Android
 */
class FaceNetModel(private val context: Context) {
    
    // Input image size for FaceNet model
    private val imgSize = 160
    
    // Output embedding size - using 512D model for better accuracy
    private val embeddingDim = 512
    
    private var interpreter: Interpreter? = null
    private val imageTensorProcessor = ImageProcessor.Builder()
        .add(ResizeOp(imgSize, imgSize, ResizeOp.ResizeMethod.BILINEAR))
        .add(StandardizeOp())
        .build()
    
    init {
        try {
            // Initialize TFLite Interpreter
            val interpreterOptions = Interpreter.Options().apply {
                numThreads = 4
                useNNAPI = true
                useXNNPACK = true
            }
            
            interpreter = Interpreter(
                FileUtil.loadMappedFile(context, "facenet_512.tflite"),
                interpreterOptions
            )
            
            Log.d("FaceNet", "✓ FaceNet-512 model loaded successfully")
        } catch (e: Exception) {
            Log.e("FaceNet", "❌ Failed to load FaceNet model: ${e.message}")
            interpreter = null
        }
    }
    
    /**
     * Generate face embedding from cropped face bitmap
     * Returns 512-dimensional vector that uniquely identifies the face
     */
    fun getFaceEmbedding(faceBitmap: Bitmap): FloatArray? {
        if (interpreter == null) {
            Log.e("FaceNet", "❌ Interpreter not initialized")
            return null
        }
        
        return try {
            val buffer = convertBitmapToBuffer(faceBitmap)
            runFaceNet(buffer)[0]
        } catch (e: Exception) {
            Log.e("FaceNet", "❌ Error generating embedding: ${e.message}")
            null
        }
    }
    
    /**
     * Run the FaceNet model
     */
    private fun runFaceNet(inputs: Any): Array<FloatArray> {
        val outputs = Array(1) { FloatArray(embeddingDim) }
        interpreter?.run(inputs, outputs)
        return outputs
    }
    
    /**
     * Resize the given bitmap and convert it to a ByteBuffer
     */
    private fun convertBitmapToBuffer(image: Bitmap): ByteBuffer {
        return imageTensorProcessor.process(TensorImage.fromBitmap(image)).buffer
    }
    
    /**
     * Close the interpreter
     */
    fun close() {
        interpreter?.close()
        interpreter = null
    }
    
    /**
     * Op to perform standardization
     * x' = (x - mean) / std_dev
     */
    class StandardizeOp : TensorOperator {
        override fun apply(p0: TensorBuffer?): TensorBuffer {
            val pixels = p0!!.floatArray
            val mean = pixels.average().toFloat()
            var std = sqrt(pixels.map { pi -> (pi - mean).pow(2) }.sum() / pixels.size.toFloat())
            std = max(std, 1f / sqrt(pixels.size.toFloat()))
            
            for (i in pixels.indices) {
                pixels[i] = (pixels[i] - mean) / std
            }
            
            val output = TensorBufferFloat.createFixedSize(p0.shape, DataType.FLOAT32)
            output.loadArray(pixels)
            return output
        }
    }
    
    companion object {
        /**
         * Calculate cosine similarity between two embeddings
         * Returns value between 0 and 1, where 1 is identical
         */
        fun cosineSimilarity(embedding1: FloatArray, embedding2: FloatArray): Float {
            if (embedding1.size != embedding2.size) {
                Log.e("FaceNet", "Embedding size mismatch")
                return 0f
            }
            
            var mag1 = 0.0f
            var mag2 = 0.0f
            var product = 0.0f
            
            for (i in embedding1.indices) {
                mag1 += embedding1[i].pow(2)
                mag2 += embedding2[i].pow(2)
                product += embedding1[i] * embedding2[i]
            }
            
            mag1 = sqrt(mag1)
            mag2 = sqrt(mag2)
            
            return if (mag1 == 0f || mag2 == 0f) 0f else product / (mag1 * mag2)
        }
    }
}
