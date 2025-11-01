// lib/models/review_model.dart

class Review {
  final String id;
  final String userId;
  final String username; // Hoặc có thể lấy từ User Profile sau này
  final double rating;
  final String comment;
  final DateTime dateTime;

  Review({
    required this.id,
    required this.userId,
    required this.username,
    required this.rating,
    required this.comment,
    required this.dateTime,
  });

  // Factory để tạo Review từ dữ liệu Firebase
  factory Review.fromMap(String id, Map<String, dynamic> data) {
    return Review(
      id: id,
      userId: data['userId'] ?? '',
      username: data['username'] ?? 'Người dùng ẩn danh',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      comment: data['comment'] ?? '',
      dateTime: DateTime.parse(data['dateTime']),
    );
  }

  // Hàm để chuyển đổi Review thành Map để gửi lên Firebase
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'rating': rating,
      'comment': comment,
      'dateTime': dateTime.toIso8601String(),
    };
  }
}