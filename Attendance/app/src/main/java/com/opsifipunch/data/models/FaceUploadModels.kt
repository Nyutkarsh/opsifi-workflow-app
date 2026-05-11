package com.opsifipunch.data.models

// Request model for getting signed URLs
data class FaceUploadRequest(
    val userId: Int,
    val fileName: String,
    val folderName: String,
    val type: String
)

// Response model for signed URLs
data class FaceUploadResponse(
    val identifierUrl: String,
    val type: String
)

// Request model for saving uploaded face print URLs
data class SaveFacePrintRequest(
    val userId: Int,
    val identifierUrl: List<FaceIdentifierUrl>,
    val facePrint: String
)

data class FaceIdentifierUrl(
    val identifierUrl: String,
    val type: String
)

// Progress update model for UI
data class UploadProgress(
    val currentIndex: Int,
    val totalCount: Int,
    val imageType: String,
    val status: String
)