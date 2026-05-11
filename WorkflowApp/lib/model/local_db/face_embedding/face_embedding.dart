class FaceEmbedding {
  final int? id;
  final String userId;
  final String userName;
  final String embeddingJson; // JSON array of 512 doubles
  final int timestamp;

  FaceEmbedding({
    this.id,
    required this.userId,
    required this.userName,
    required this.embeddingJson,
    int? timestamp,
  }) : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'embeddingJson': embeddingJson,
        'timestamp': timestamp,
      };

  factory FaceEmbedding.fromMap(Map<String, dynamic> map) => FaceEmbedding(
        id: map['id'] as int?,
        userId: map['userId'] as String,
        userName: map['userName'] as String,
        embeddingJson: map['embeddingJson'] as String,
        timestamp: map['timestamp'] as int,
      );
}
