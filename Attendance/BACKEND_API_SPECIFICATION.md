# Backend API Specification for Face Recognition

## Database Schema for Backend

### Users Table Structure

```sql
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    photo_url VARCHAR(500),
    face_embedding_json TEXT NOT NULL,
    timestamp BIGINT NOT NULL,
    registered_by VARCHAR(100),
    device_id VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE INDEX idx_name ON users(name);
CREATE INDEX idx_timestamp ON users(timestamp);
CREATE INDEX idx_active ON users(is_active);
```

---

## API Endpoints

### 1. Register New User (Add User)

**Endpoint:** `POST /api/v1/users/register`

**Request Body:**

```json
{
  "name": "John Doe",
  "photo": "base64_encoded_image_string_here",
  "faceEmbedding": {
    "version": "1.0",
    "model": "FaceNet",
    "embedding": [
      -0.0234,
      0.1234,
      -0.0456,
      0.0789,
      0.1123,
      -0.0567,
      "... (128 dimensions total)"
    ],
    "dimensions": 128,
    "faceFeatures": {
      "leftEye": { "x": 145, "y": 180 },
      "rightEye": { "x": 210, "y": 178 },
      "nose": { "x": 178, "y": 215 },
      "leftMouth": { "x": 155, "y": 250 },
      "rightMouth": { "x": 200, "y": 248 }
    },
    "faceBounds": {
      "left": 100,
      "top": 150,
      "width": 150,
      "height": 180
    }
  },
  "timestamp": 1730419200000,
  "registeredBy": "admin",
  "deviceId": "device_123456"
}
```

**Response:**

```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "userId": 1,
    "name": "John Doe",
    "photoUrl": "https://your-cdn.com/faces/user_1.jpg",
    "timestamp": 1730419200000
  }
}
```

---

### 2. Verify Face (Match Face)

**Endpoint:** `POST /api/v1/face/verify`

**Request Body:**

```json
{
  "faceEmbedding": {
    "version": "1.0",
    "model": "FaceNet",
    "embedding": [
      -0.0234,
      0.1234,
      -0.0456,
      0.0789,
      0.1123,
      -0.0567,
      "... (128 dimensions total)"
    ],
    "dimensions": 128
  },
  "timestamp": 1730419300000,
  "deviceId": "device_123456"
}
```

**Response (Match Found):**

```json
{
  "success": true,
  "matched": true,
  "data": {
    "userId": 1,
    "name": "John Doe",
    "confidence": 0.85,
    "photoUrl": "https://your-cdn.com/faces/user_1.jpg",
    "similarity": 0.92,
    "threshold": 0.75
  }
}
```

**Response (No Match):**

```json
{
  "success": true,
  "matched": false,
  "data": {
    "confidence": 0.45,
    "threshold": 0.75,
    "message": "No matching user found"
  }
}
```

---

### 3. Get All Users

**Endpoint:** `GET /api/v1/users`

**Query Parameters:**

- `page` (int, default: 1)
- `limit` (int, default: 20)
- `search` (string, optional)

**Response:**

```json
{
  "success": true,
  "data": {
    "users": [
      {
        "id": 1,
        "name": "John Doe",
        "photoUrl": "https://your-cdn.com/faces/user_1.jpg",
        "timestamp": 1730419200000,
        "isActive": true
      },
      {
        "id": 2,
        "name": "Jane Smith",
        "photoUrl": "https://your-cdn.com/faces/user_2.jpg",
        "timestamp": 1730419260000,
        "isActive": true
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 5,
      "totalUsers": 100,
      "limit": 20
    }
  }
}
```

---

### 4. Get User by ID

**Endpoint:** `GET /api/v1/users/{userId}`

**Response:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "John Doe",
    "photoUrl": "https://your-cdn.com/faces/user_1.jpg",
    "faceEmbedding": {
      "version": "1.0",
      "model": "FaceNet",
      "dimensions": 128,
      "embedding": [
        /* 128 float values */
      ]
    },
    "timestamp": 1730419200000,
    "registeredBy": "admin",
    "deviceId": "device_123456",
    "isActive": true
  }
}
```

---

### 5. Update User

**Endpoint:** `PUT /api/v1/users/{userId}`

**Request Body:**

```json
{
  "name": "John Updated Doe",
  "photo": "base64_encoded_image_string_here",
  "faceEmbedding": {
    "version": "1.0",
    "model": "FaceNet",
    "embedding": [
      /* 128 float values */
    ],
    "dimensions": 128
  }
}
```

**Response:**

```json
{
  "success": true,
  "message": "User updated successfully",
  "data": {
    "userId": 1,
    "name": "John Updated Doe",
    "photoUrl": "https://your-cdn.com/faces/user_1_updated.jpg"
  }
}
```

---

### 6. Delete User

**Endpoint:** `DELETE /api/v1/users/{userId}`

**Response:**

```json
{
  "success": true,
  "message": "User deleted successfully"
}
```

---

### 7. Log Scan Attempt

**Endpoint:** `POST /api/v1/scans/log`

**Request Body:**

```json
{
  "userId": 1,
  "matched": true,
  "confidence": 0.85,
  "timestamp": 1730419400000,
  "deviceId": "device_123456",
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194
  }
}
```

**Response:**

```json
{
  "success": true,
  "message": "Scan logged successfully",
  "scanId": 1001
}
```

---

### 8. Get Scan History

**Endpoint:** `GET /api/v1/scans/history`

**Query Parameters:**

- `userId` (int, optional)
- `startDate` (timestamp, optional)
- `endDate` (timestamp, optional)
- `page` (int, default: 1)
- `limit` (int, default: 50)

**Response:**

```json
{
  "success": true,
  "data": {
    "scans": [
      {
        "scanId": 1001,
        "userId": 1,
        "userName": "John Doe",
        "matched": true,
        "confidence": 0.85,
        "timestamp": 1730419400000,
        "deviceId": "device_123456"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 10,
      "totalScans": 500
    }
  }
}
```

---

## Face Embedding Data Structure (Detailed)

### Face Embedding JSON Format

```json
{
  "version": "1.0",
  "model": "FaceNet",
  "embedding": [
    /* Array of 128 float values between -1.0 and 1.0 
       These are the facial feature vectors extracted by FaceNet model
       Example: */
    -0.0234, 0.1234, -0.0456, 0.0789, 0.1123, -0.0567, 0.0891, 0.1456, -0.0234, 0.0678,
    0.1234, -0.0456, 0.0789, -0.0123, 0.0456, 0.0789
    /* ... continues for 128 dimensions total */
  ],
  "dimensions": 128,
  "faceFeatures": {
    "leftEye": { "x": 145, "y": 180 },
    "rightEye": { "x": 210, "y": 178 },
    "nose": { "x": 178, "y": 215 },
    "leftMouth": { "x": 155, "y": 250 },
    "rightMouth": { "x": 200, "y": 248 }
  },
  "faceBounds": {
    "left": 100,
    "top": 150,
    "width": 150,
    "height": 180
  },
  "quality": {
    "sharpness": 0.85,
    "brightness": 0.7,
    "facingFront": true,
    "score": 0.82
  }
}
```

---

## Face Matching Algorithm (Backend Implementation)

### Python Example using NumPy:

```python
import numpy as np
from typing import Tuple, Optional

def cosine_similarity(embedding1: list, embedding2: list) -> float:
    """
    Calculate cosine similarity between two face embeddings
    Returns value between -1 and 1 (1 = identical, 0 = orthogonal, -1 = opposite)
    """
    vec1 = np.array(embedding1)
    vec2 = np.array(embedding2)

    dot_product = np.dot(vec1, vec2)
    norm1 = np.linalg.norm(vec1)
    norm2 = np.linalg.norm(vec2)

    return dot_product / (norm1 * norm2)

def euclidean_distance(embedding1: list, embedding2: list) -> float:
    """
    Calculate Euclidean distance between two face embeddings
    Lower distance = more similar faces
    """
    vec1 = np.array(embedding1)
    vec2 = np.array(embedding2)

    return np.linalg.norm(vec1 - vec2)

def match_face(
    input_embedding: list,
    stored_embeddings: list,
    threshold: float = 0.75
) -> Tuple[bool, Optional[dict], float]:
    """
    Match input face embedding against stored user embeddings

    Args:
        input_embedding: Face embedding from scanned face
        stored_embeddings: List of stored user embeddings from database
        threshold: Similarity threshold (default 0.75)

    Returns:
        Tuple of (is_match, matched_user, confidence)
    """
    best_match = None
    best_similarity = 0.0

    for user_data in stored_embeddings:
        stored_embedding = user_data['embedding']
        similarity = cosine_similarity(input_embedding, stored_embedding)

        if similarity > best_similarity:
            best_similarity = similarity
            best_match = user_data

    is_match = best_similarity >= threshold

    return is_match, best_match if is_match else None, best_similarity

# Usage Example:
input_face = [0.123, -0.456, 0.789, ...]  # 128 dimensions
users_from_db = [
    {
        'userId': 1,
        'name': 'John Doe',
        'embedding': [-0.234, 0.123, -0.456, ...]  # 128 dimensions
    },
    # ... more users
]

is_match, matched_user, confidence = match_face(input_face, users_from_db)

if is_match:
    print(f"Matched: {matched_user['name']} with {confidence*100:.1f}% confidence")
else:
    print("No match found")
```

---

## Backend Implementation Requirements

### 1. Storage Requirements:

- **Photo Storage**: AWS S3, Google Cloud Storage, or local file system
- **Database**: PostgreSQL, MySQL, or MongoDB
- **Face Embeddings**: Store as JSON/JSONB in database

### 2. Performance Optimization:

- **Indexing**: Create indexes on frequently queried fields
- **Caching**: Cache frequently accessed user embeddings
- **Vector Database**: Consider using specialized vector databases like:
  - Pinecone
  - Weaviate
  - Milvus
  - FAISS (Facebook AI Similarity Search)

### 3. Security:

- **Authentication**: JWT tokens for API access
- **Encryption**: Encrypt face embeddings at rest
- **HTTPS**: Use SSL/TLS for all API communications
- **Rate Limiting**: Prevent API abuse

### 4. Scalability:

- **Async Processing**: Use message queues for heavy operations
- **Microservices**: Separate face matching from user management
- **Load Balancing**: Distribute requests across multiple servers

---

## Important Notes for Backend Team:

### Face Embedding Details:

1. **Dimension**: 128 float values (standard FaceNet output)
2. **Range**: Each value typically between -1.0 and 1.0
3. **Model**: FaceNet, ArcFace, or similar face recognition model
4. **Similarity Threshold**:
   - 0.75-0.80 = Good balance (recommended)
   - 0.85-0.90 = Very strict (fewer false positives)
   - 0.65-0.70 = Lenient (more false positives)

### Matching Strategy:

1. **Cosine Similarity** (recommended):

   - Measures angle between vectors
   - Range: -1 to 1 (higher = more similar)
   - Works well for normalized embeddings

2. **Euclidean Distance**:
   - Measures distance between vectors
   - Range: 0 to infinity (lower = more similar)
   - Convert to similarity: 1 / (1 + distance)

### Real-time Matching Optimization:

- Pre-compute and cache embeddings
- Use approximate nearest neighbor search for large datasets
- Implement early stopping when confidence threshold is reached
- Consider GPU acceleration for batch processing

---

## Error Handling

### Common Error Responses:

```json
{
  "success": false,
  "error": {
    "code": "INVALID_FACE_DATA",
    "message": "Face embedding dimensions mismatch",
    "details": "Expected 128 dimensions, got 64"
  }
}
```

**Error Codes:**

- `INVALID_FACE_DATA` - Face embedding format invalid
- `USER_NOT_FOUND` - User ID doesn't exist
- `DUPLICATE_USER` - User with same face already exists
- `LOW_QUALITY_IMAGE` - Face image quality too low
- `NO_FACE_DETECTED` - No face found in image
- `MULTIPLE_FACES` - Multiple faces detected (should be one)
- `AUTHENTICATION_FAILED` - Invalid API credentials
- `RATE_LIMIT_EXCEEDED` - Too many requests

---

## Testing Recommendations:

1. **Unit Tests**: Test matching algorithm with known embeddings
2. **Integration Tests**: Test full API workflow
3. **Performance Tests**: Test with 1000+ users
4. **Accuracy Tests**: Validate matching threshold
5. **Security Tests**: Test authentication and authorization

---

This specification provides everything your backend team needs to implement a robust face recognition system that matches the mobile app functionality!
