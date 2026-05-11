package com.opsifipunch.utils

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Rect
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.facedetector.FaceDetector

/**
 * MediaPipe Face Detector wrapper
 * More accurate and faster than ML Kit
 */
class MediaPipeFaceDetector(context: Context) {
    
    private val modelName = "blaze_face_short_range.tflite"
    private val faceDetector: FaceDetector
    
    init {
        val baseOptions = BaseOptions.builder()
            .setModelAssetPath(modelName)
            .build()
            
        val options = FaceDetector.FaceDetectorOptions.builder()
            .setBaseOptions(baseOptions)
            .setRunningMode(RunningMode.IMAGE)
            .setMinDetectionConfidence(0.5f)
            .build()
            
        faceDetector = FaceDetector.createFromOptions(context, options)
    }
    
    /**
     * Detect a single face from image and return cropped face
     * Returns null if no face or multiple faces detected
     */
    fun getCroppedFace(bitmap: Bitmap): Bitmap? {
        val mpImage = BitmapImageBuilder(bitmap).build()
        val detectionResult = faceDetector.detect(mpImage)
        
        if (detectionResult.detections().size != 1) {
            return null
        }
        
        val detection = detectionResult.detections()[0]
        val boundingBox = detection.boundingBox()
        
        // Validate bounds
        val rect = Rect(
            boundingBox.left.toInt(),
            boundingBox.top.toInt(),
            boundingBox.right.toInt(),
            boundingBox.bottom.toInt()
        )
        
        if (!isValidRect(bitmap, rect)) {
            return null
        }
        
        return Bitmap.createBitmap(
            bitmap,
            rect.left,
            rect.top,
            rect.width(),
            rect.height()
        )
    }
    
    /**
     * Detect all faces from camera frame and return pairs of (croppedFace, boundingBox)
     */
    fun getAllCroppedFaces(frameBitmap: Bitmap): List<Pair<Bitmap, Rect>> {
        val mpImage = BitmapImageBuilder(frameBitmap).build()
        val detectionResult = faceDetector.detect(mpImage)
        
        return detectionResult.detections()
            .mapNotNull { detection ->
                val boundingBox = detection.boundingBox()
                val rect = Rect(
                    boundingBox.left.toInt(),
                    boundingBox.top.toInt(),
                    boundingBox.right.toInt(),
                    boundingBox.bottom.toInt()
                )
                
                if (!isValidRect(frameBitmap, rect)) {
                    return@mapNotNull null
                }
                
                val croppedBitmap = Bitmap.createBitmap(
                    frameBitmap,
                    rect.left,
                    rect.top,
                    rect.width(),
                    rect.height()
                )
                
                Pair(croppedBitmap, rect)
            }
    }
    
    /**
     * Check if bounding box is within image bounds
     */
    private fun isValidRect(bitmap: Bitmap, rect: Rect): Boolean {
        return rect.left >= 0 &&
                rect.top >= 0 &&
                rect.right <= bitmap.width &&
                rect.bottom <= bitmap.height &&
                rect.width() > 0 &&
                rect.height() > 0
    }
    
    fun close() {
        faceDetector.close()
    }
}
