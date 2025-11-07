import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? userProfileImage;
  final int animeId;
  final int rating;
  final String content;
  final int likes;
  final List<String> likedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Review({
    required this.id,
    required this.userId,
    required this.userName,
    this.userProfileImage,
    required this.animeId,
    required this.rating,
    required this.content,
    required this.likes,
    required this.likedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      userProfileImage: json['user_profile_image'] as String?,
      animeId: json['anime_id'] as int,
      rating: json['rating'] as int,
      content: json['content'] as String,
      likes: json['likes'] as int? ?? 0,
      likedBy: List<String>.from(json['liked_by'] ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'user_profile_image': userProfileImage,
      'anime_id': animeId,
      'rating': rating,
      'content': content,
      'likes': likes,
      'liked_by': likedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Review copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userProfileImage,
    int? animeId,
    int? rating,
    String? content,
    int? likes,
    List<String>? likedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Review(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      animeId: animeId ?? this.animeId,
      rating: rating ?? this.rating,
      content: content ?? this.content,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get ratingEmoji {
    switch (rating) {
      case 1:
        return '😡';
      case 2:
        return '😞';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😍';
      default:
        return '😐';
    }
  }

  String get ratingText {
    switch (rating) {
      case 1:
        return 'سيء جداً';
      case 2:
        return 'سيء';
      case 3:
        return 'متوسط';
      case 4:
        return 'جيد';
      case 5:
        return 'ممتاز';
      default:
        return 'غير محدد';
    }
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userProfileImage,
        animeId,
        rating,
        content,
        likes,
        likedBy,
        createdAt,
        updatedAt,
      ];
}