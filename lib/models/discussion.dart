import 'package:equatable/equatable.dart';

class Discussion extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? userProfileImage;
  final int? animeId;
  final String title;
  final String content;
  final List<Reply> replies;
  final int likes;
  final List<String> likedBy;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Discussion({
    required this.id,
    required this.userId,
    required this.userName,
    this.userProfileImage,
    this.animeId,
    required this.title,
    required this.content,
    required this.replies,
    required this.likes,
    required this.likedBy,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Discussion.fromJson(Map<String, dynamic> json) {
    return Discussion(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      userProfileImage: json['user_profile_image'] as String?,
      animeId: json['anime_id'] as int?,
      title: json['title'] as String,
      content: json['content'] as String,
      replies: (json['replies'] as List<dynamic>?)
              ?.map((r) => Reply.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
      likes: json['likes'] as int? ?? 0,
      likedBy: List<String>.from(json['liked_by'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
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
      'title': title,
      'content': content,
      'replies': replies.map((r) => r.toJson()).toList(),
      'likes': likes,
      'liked_by': likedBy,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Discussion copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userProfileImage,
    int? animeId,
    String? title,
    String? content,
    List<Reply>? replies,
    int? likes,
    List<String>? likedBy,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Discussion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      animeId: animeId ?? this.animeId,
      title: title ?? this.title,
      content: content ?? this.content,
      replies: replies ?? this.replies,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userProfileImage,
        animeId,
        title,
        content,
        replies,
        likes,
        likedBy,
        tags,
        createdAt,
        updatedAt,
      ];
}

class Reply extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? userProfileImage;
  final String content;
  final int likes;
  final List<String> likedBy;
  final DateTime createdAt;

  const Reply({
    required this.id,
    required this.userId,
    required this.userName,
    this.userProfileImage,
    required this.content,
    required this.likes,
    required this.likedBy,
    required this.createdAt,
  });

  factory Reply.fromJson(Map<String, dynamic> json) {
    return Reply(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userName: json['user_name'] as String,
      userProfileImage: json['user_profile_image'] as String?,
      content: json['content'] as String,
      likes: json['likes'] as int? ?? 0,
      likedBy: List<String>.from(json['liked_by'] ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'user_profile_image': userProfileImage,
      'content': content,
      'likes': likes,
      'liked_by': likedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Reply copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userProfileImage,
    String? content,
    int? likes,
    List<String>? likedBy,
    DateTime? createdAt,
  }) {
    return Reply(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      content: content ?? this.content,
      likes: likes ?? this.likes,
      likedBy: likedBy ?? this.likedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userProfileImage,
        content,
        likes,
        likedBy,
        createdAt,
      ];
}