import 'package:equatable/equatable.dart';

class Anime extends Equatable {
  final String malId;
  final String title;
  final String? titleArabic;
  final String? synopsis;
  final String? imageUrl;
  final String? trailerUrl;
  final double score;
  final int? episodes;
  final String status;
  final List<Genre> genres;
  final List<Studio> studios;
  final AiredInfo? aired;
  final String? rating;
  final int? year;
  final String? season;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Anime({
    required this.malId,
    required this.title,
    this.titleArabic,
    this.synopsis,
    this.imageUrl,
    this.trailerUrl,
    required this.score,
    this.episodes,
    required this.status,
    required this.genres,
    required this.studios,
    this.aired,
    this.rating,
    this.year,
    this.season,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      malId: json['mal_id'].toString(),
      title: json['title'] as String,
      titleArabic: json['title_arabic'] as String?,
      synopsis: json['synopsis'] as String?,
      imageUrl: json['images']?['jpg']?['large_image_url'] as String? ??
          json['images']?['jpg']?['image_url'] as String?,
      trailerUrl: json['trailer']?['url'] as String?,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      episodes: json['episodes'] as int?,
      status: json['status'] as String? ?? 'Unknown',
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => Genre.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
      studios: (json['studios'] as List<dynamic>?)
              ?.map((s) => Studio.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      aired: json['aired'] != null 
          ? AiredInfo.fromJson(json['aired'] as Map<String, dynamic>)
          : null,
      rating: json['rating'] as String?,
      year: json['year'] as int?,
      season: json['season'] as String?,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mal_id': malId,
      'title': title,
      'title_arabic': titleArabic,
      'synopsis': synopsis,
      'image_url': imageUrl,
      'trailer_url': trailerUrl,
      'score': score,
      'episodes': episodes,
      'status': status,
      'genres': genres.map((g) => g.toJson()).toList(),
      'studios': studios.map((s) => s.toJson()).toList(),
      'aired': aired?.toJson(),
      'rating': rating,
      'year': year,
      'season': season,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Anime copyWith({
    String? malId,
    String? title,
    String? titleArabic,
    String? synopsis,
    String? imageUrl,
    String? trailerUrl,
    double? score,
    int? episodes,
    String? status,
    List<Genre>? genres,
    List<Studio>? studios,
    AiredInfo? aired,
    String? rating,
    int? year,
    String? season,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Anime(
      malId: malId ?? this.malId,
      title: title ?? this.title,
      titleArabic: titleArabic ?? this.titleArabic,
      synopsis: synopsis ?? this.synopsis,
      imageUrl: imageUrl ?? this.imageUrl,
      trailerUrl: trailerUrl ?? this.trailerUrl,
      score: score ?? this.score,
      episodes: episodes ?? this.episodes,
      status: status ?? this.status,
      genres: genres ?? this.genres,
      studios: studios ?? this.studios,
      aired: aired ?? this.aired,
      rating: rating ?? this.rating,
      year: year ?? this.year,
      season: season ?? this.season,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        malId,
        title,
        titleArabic,
        synopsis,
        imageUrl,
        trailerUrl,
        score,
        episodes,
        status,
        genres,
        studios,
        aired,
        rating,
        year,
        season,
        createdAt,
        updatedAt,
      ];
}



class Genre extends Equatable {
  final String malId;
  final String name;
  final String type;

  const Genre({
    required this.malId,
    required this.name,
    required this.type,
  });

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      malId: json['mal_id'].toString(),
      name: json['name'] as String,
      type: json['type'] as String? ?? 'anime',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mal_id': malId,
      'name': name,
      'type': type,
    };
  }

  @override
  List<Object?> get props => [malId, name, type];
}


class Studio extends Equatable {
  final String malId;
  final String name;

  const Studio({
    required this.malId,
    required this.name,
  });

  factory Studio.fromJson(Map<String, dynamic> json) {
    return Studio(
      malId: json['mal_id'].toString(),
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mal_id': malId,
      'name': name,
    };
  }

  @override
  List<Object?> get props => [malId, name];
}

class AiredInfo extends Equatable {
  final DateTime? from;
  final DateTime? to;
  final String string;

  const AiredInfo({
    this.from,
    this.to,
    required this.string,
  });

  factory AiredInfo.fromJson(Map<String, dynamic> json) {
    return AiredInfo(
      from: json['from'] != null ? DateTime.parse(json['from'] as String) : null,
      to: json['to'] != null ? DateTime.parse(json['to'] as String) : null,
      string: json['string'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'from': from?.toIso8601String(),
      'to': to?.toIso8601String(),
      'string': string,
    };
  }

  @override
  List<Object?> get props => [from, to, string];
}