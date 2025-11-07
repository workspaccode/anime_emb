import 'package:equatable/equatable.dart';

enum WatchStatus {
  watching('watching', 'يتم المشاهدة', '📺'),
  completed('completed', 'مكتمل', '✅'),
  onHold('on_hold', 'معلق', '⏸️'),
  dropped('dropped', 'متروك', '❌'),
  planToWatch('plan_to_watch', 'خطة للمشاهدة', '📝');

  const WatchStatus(this.value, this.arabicName, this.emoji);

  final String value;
  final String arabicName;
  final String emoji;

  static WatchStatus fromString(String value) {
    return WatchStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => WatchStatus.planToWatch,
    );
  }
}

class AnimeListEntry extends Equatable {
  final String id;
  final String userId;
  final int animeId;
  final WatchStatus status;
  final int progress;
  final int? score;
  final String? notes;
  final DateTime? startDate;
  final DateTime? finishDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnimeListEntry({
    required this.id,
    required this.userId,
    required this.animeId,
    required this.status,
    required this.progress,
    this.score,
    this.notes,
    this.startDate,
    this.finishDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnimeListEntry.fromJson(Map<String, dynamic> json) {
    return AnimeListEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      animeId: json['anime_id'] as int,
      status: WatchStatus.fromString(json['status'] as String),
      progress: json['progress'] as int? ?? 0,
      score: json['score'] as int?,
      notes: json['notes'] as String?,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : null,
      finishDate: json['finish_date'] != null
          ? DateTime.parse(json['finish_date'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'anime_id': animeId,
      'status': status.value,
      'progress': progress,
      'score': score,
      'notes': notes,
      'start_date': startDate?.toIso8601String(),
      'finish_date': finishDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  AnimeListEntry copyWith({
    String? id,
    String? userId,
    int? animeId,
    WatchStatus? status,
    int? progress,
    int? score,
    String? notes,
    DateTime? startDate,
    DateTime? finishDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnimeListEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      animeId: animeId ?? this.animeId,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      score: score ?? this.score,
      notes: notes ?? this.notes,
      startDate: startDate ?? this.startDate,
      finishDate: finishDate ?? this.finishDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get progressPercentage {
    if (progress == 0) return 0.0;
    // This would require anime episode count, which we'd get from the anime model
    return progress / 12.0; // Default assumption of 12 episodes
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        animeId,
        status,
        progress,
        score,
        notes,
        startDate,
        finishDate,
        createdAt,
        updatedAt,
      ];
}