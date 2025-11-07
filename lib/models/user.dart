import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String username;
  final String email;
  final String? profileImage;
  final String? bio;
  final List<String> favoriteGenres;
  final WatchingStats watchingStats;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.username,
    required this.email,
    this.profileImage,
    this.bio,
    required this.favoriteGenres,
    required this.watchingStats,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      profileImage: json['profile_image'] as String?,
      bio: json['bio'] as String?,
      favoriteGenres: List<String>.from(json['favorite_genres'] ?? []),
      watchingStats: WatchingStats.fromJson(json['watching_stats'] ?? {}),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'profile_image': profileImage,
      'bio': bio,
      'favorite_genres': favoriteGenres,
      'watching_stats': watchingStats.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? profileImage,
    String? bio,
    List<String>? favoriteGenres,
    WatchingStats? watchingStats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      favoriteGenres: favoriteGenres ?? this.favoriteGenres,
      watchingStats: watchingStats ?? this.watchingStats,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        profileImage,
        bio,
        favoriteGenres,
        watchingStats,
        createdAt,
        updatedAt,
      ];
}

class WatchingStats extends Equatable {
  final int totalWatched;
  final int totalEpisodes;
  final int watching;
  final int completed;
  final int onHold;
  final int dropped;
  final int planToWatch;
  final double averageScore;
  final int totalHours;

  const WatchingStats({
    required this.totalWatched,
    required this.totalEpisodes,
    required this.watching,
    required this.completed,
    required this.onHold,
    required this.dropped,
    required this.planToWatch,
    required this.averageScore,
    required this.totalHours,
  });

  factory WatchingStats.fromJson(Map<String, dynamic> json) {
    return WatchingStats(
      totalWatched: json['total_watched'] as int? ?? 0,
      totalEpisodes: json['total_episodes'] as int? ?? 0,
      watching: json['watching'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      onHold: json['on_hold'] as int? ?? 0,
      dropped: json['dropped'] as int? ?? 0,
      planToWatch: json['plan_to_watch'] as int? ?? 0,
      averageScore: (json['average_score'] as num?)?.toDouble() ?? 0.0,
      totalHours: json['total_hours'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_watched': totalWatched,
      'total_episodes': totalEpisodes,
      'watching': watching,
      'completed': completed,
      'on_hold': onHold,
      'dropped': dropped,
      'plan_to_watch': planToWatch,
      'average_score': averageScore,
      'total_hours': totalHours,
    };
  }

  WatchingStats copyWith({
    int? totalWatched,
    int? totalEpisodes,
    int? watching,
    int? completed,
    int? onHold,
    int? dropped,
    int? planToWatch,
    double? averageScore,
    int? totalHours,
  }) {
    return WatchingStats(
      totalWatched: totalWatched ?? this.totalWatched,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      watching: watching ?? this.watching,
      completed: completed ?? this.completed,
      onHold: onHold ?? this.onHold,
      dropped: dropped ?? this.dropped,
      planToWatch: planToWatch ?? this.planToWatch,
      averageScore: averageScore ?? this.averageScore,
      totalHours: totalHours ?? this.totalHours,
    );
  }

  @override
  List<Object?> get props => [
        totalWatched,
        totalEpisodes,
        watching,
        completed,
        onHold,
        dropped,
        planToWatch,
        averageScore,
        totalHours,
      ];
}