import 'package:anime_emb/models/anime.dart';
import 'package:dio/dio.dart';

class AniwatchApiService {
  static const String _baseUrl = 'https://hianime.p.rapidapi.com';
  final Dio _dio = Dio();

  AniwatchApiService() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    _dio.options.headers = {
      'x-rapidapi-host': 'hianime.p.rapidapi.com',
      'x-rapidapi-key': '7fa5e14292msha7709bc390ce4c2p180511jsn5576ed04af69',
    };
  }

  // Get anime home page data
  Future<AniwatchHomeData> getHomePage() async {
    try {
      print('DEBUG: Calling home page API at /anime/home');
      final response = await _dio.get('/anime/home');
      print('DEBUG: Home page API response status: ${response.statusCode}');
      print('DEBUG: Home page API response data keys: ${response.data?.keys}');
      print('DEBUG: Home page API full response data: $response.data');

      if (response.statusCode == 200) {
        print('DEBUG: Parsing home page data');
        final result = AniwatchHomeData.fromJson(response.data);
        print(
          'DEBUG: Parsed data - trending: ${result.trendingAnimes.length}, popular: ${result.popularAnimes.length}, spotlight: ${result.spotlightAnimes.length}',
        );
        return result;
      } else {
        print('DEBUG: Home page API error status: ${response.statusCode}');
        throw Exception(
          'Failed to load home page data with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DEBUG: Home page API DioException: $e');
      print(
        'DEBUG: Home page API DioException request: ${e.requestOptions.path}',
      );
      print(
        'DEBUG: Home page API DioException response: ${e.response?.statusCode}',
      );
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      print('DEBUG: Home page API General Exception: $e');
      print('DEBUG: Home page API Stack trace: $stackTrace');
      throw Exception('Error parsing home page data: $e');
    }
  }

  // Search for anime
  Future<List<AniwatchAnime>> searchAnime(String query) async {
    try {
      print('DEBUG: Calling search API with query: $query');
      final response = await _dio.get(
        '/anime/search',
        queryParameters: {'q': query},
      );
      print('DEBUG: Search API response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> animeList = response.data['animes'];
        print('DEBUG: Search API returned ${animeList.length} results');
        return animeList.map((anime) => AniwatchAnime.fromJson(anime)).toList();
      } else {
        print('DEBUG: Search API error status: ${response.statusCode}');
        throw Exception(
          'Failed to search anime with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DEBUG: Search API DioException: $e');
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      print('DEBUG: Search API General Exception: $e');
      print('DEBUG: Search API Stack trace: $stackTrace');
      throw Exception('Error parsing search results: $e');
    }
  }

  // Get anime details
  Future<AniwatchAnimeDetails> getAnimeDetails(String animeId) async {
    try {
      print('DEBUG: Calling anime details API for ID: $animeId');
      final response = await _dio.get('/anime/info/$animeId');
      print('DEBUG: Anime details API response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('DEBUG: Anime details API returned data');
        return AniwatchAnimeDetails.fromJson(response.data['anime']);
      } else {
        print('DEBUG: Anime details API error status: ${response.statusCode}');
        throw Exception(
          'Failed to load anime details with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DEBUG: Anime details API DioException: $e');
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      print('DEBUG: Anime details API General Exception: $e');
      print('DEBUG: Anime details API Stack trace: $stackTrace');
      throw Exception('Error parsing anime details: $e');
    }
  }

  // Get anime episodes
  Future<List<AniwatchEpisode>> getAnimeEpisodes(String animeId) async {
    try {
      print('DEBUG: Calling anime episodes API for ID: $animeId');
      final response = await _dio.get('/anime/episodes/$animeId');
      print(
        'DEBUG: Anime episodes API response status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        final List<dynamic> episodeList = response.data['episodes'];
        print(
          'DEBUG: Anime episodes API returned ${episodeList.length} episodes',
        );
        return episodeList
            .map((episode) => AniwatchEpisode.fromJson(episode))
            .toList();
      } else {
        print('DEBUG: Anime episodes API error status: ${response.statusCode}');
        throw Exception(
          'Failed to load anime episodes with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DEBUG: Anime episodes API DioException: $e');
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      print('DEBUG: Anime episodes API General Exception: $e');
      print('DEBUG: Anime episodes API Stack trace: $stackTrace');
      throw Exception('Error parsing episodes: $e');
    }
  }

  // Get episode streaming links
  Future<AniwatchStreamLinks> getEpisodeStreamLinks(
    String episodeId, {
    String server = 'vidstreaming',
  }) async {
    try {
      print('DEBUG: Calling episode streaming links API for ID: $episodeId');
      final response = await _dio.get('/anime/episode-src/$episodeId');
      print(
        'DEBUG: Episode streaming links API response status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        print('DEBUG: Episode streaming links API returned data');
        return AniwatchStreamLinks.fromJson(response.data);
      } else {
        print(
          'DEBUG: Episode streaming links API error status: ${response.statusCode}',
        );
        throw Exception(
          'Failed to load streaming links with status: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('DEBUG: Episode streaming links API DioException: $e');
      throw Exception('Network error: ${e.message}');
    } catch (e, stackTrace) {
      print('DEBUG: Episode streaming links API General Exception: $e');
      print('DEBUG: Episode streaming links API Stack trace: $stackTrace');
      throw Exception('Error parsing streaming links: $e');
    }
  }
}

// Data models for Aniwatch API
class AniwatchHomeData {
  final List<AniwatchSimpleAnime> trendingAnimes;
  final List<AniwatchSimpleAnime> popularAnimes;
  final List<AniwatchSpotlightAnime> spotlightAnimes;

  AniwatchHomeData({
    required this.trendingAnimes,
    required this.popularAnimes,
    required this.spotlightAnimes,
  });

  factory AniwatchHomeData.fromJson(Map<String, dynamic> json) {
    print('DEBUG: AniwatchHomeData.fromJson called with keys: ${json.keys}');
    print('DEBUG: AniwatchHomeData.fromJson full data: $json');

    // Handle the case where data is wrapped in a 'data' key
    final data = json['data'] as Map<String, dynamic>? ?? json;

    print('DEBUG: Processing data with keys: ${data.keys}');

    // Try to get the actual lists from the data
    final trendingData = data['trendingAnimes'] ?? data['trending'] ?? [];
    final popularData = data['popularAnimes'] ?? data['popular'] ?? [];
    final spotlightData = data['spotlightAnimes'] ?? data['spotlight'] ?? [];

    print(
      'DEBUG: trendingData type: ${trendingData.runtimeType}, length: ${trendingData is List ? trendingData.length : 'N/A'}',
    );
    print(
      'DEBUG: popularData type: ${popularData.runtimeType}, length: ${popularData is List ? popularData.length : 'N/A'}',
    );
    print(
      'DEBUG: spotlightData type: ${spotlightData.runtimeType}, length: ${spotlightData is List ? spotlightData.length : 'N/A'}',
    );

    return AniwatchHomeData(
      trendingAnimes:
          (trendingData as List?)
              ?.map(
                (anime) =>
                    AniwatchSimpleAnime.fromJson(anime as Map<String, dynamic>),
              )
              .toList() ??
          [],
      popularAnimes:
          (popularData as List?)
              ?.map(
                (anime) =>
                    AniwatchSimpleAnime.fromJson(anime as Map<String, dynamic>),
              )
              .toList() ??
          [],
      spotlightAnimes:
          (spotlightData as List?)
              ?.map(
                (anime) => AniwatchSpotlightAnime.fromJson(
                  anime as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }
}

class AniwatchAnime {
  final String id;
  final String name;
  final String? poster;
  final String? duration;
  final String? type;
  final String? rating;
  final AniwatchEpisodes? episodes;

  AniwatchAnime({
    required this.id,
    required this.name,
    this.poster,
    this.duration,
    this.type,
    this.rating,
    this.episodes,
  });

  factory AniwatchAnime.fromJson(Map<String, dynamic> json) {
    return AniwatchAnime(
      id: json['id'] as String,
      name: json['name'] as String,
      poster: json['poster'] as String?,
      duration: json['duration'] as String?,
      type: json['type'] as String?,
      rating: json['rating'] as String?,
      episodes: json['episodes'] != null
          ? AniwatchEpisodes.fromJson(json['episodes'])
          : null,
    );
  }

  // Convert to the existing Anime model
  Anime toAnimeModel() {
    return Anime(
      malId: id,
      title: name,
      imageUrl: poster,
      score: 0.0,
      status: type ?? 'Unknown',
      genres: [],
      studios: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      episodes: episodes?.sub ?? episodes?.dub ?? 0,
    );
  }
}

class AniwatchSpotlightAnime {
  final String id;
  final String name;
  final String jname;
  final String poster;
  final String description;
  final int rank;
  final List<String> otherInfo;
  final AniwatchEpisodes episodes;

  AniwatchSpotlightAnime({
    required this.id,
    required this.name,
    required this.jname,
    required this.poster,
    required this.description,
    required this.rank,
    required this.otherInfo,
    required this.episodes,
  });

  factory AniwatchSpotlightAnime.fromJson(Map<String, dynamic> json) {
    return AniwatchSpotlightAnime(
      id: json['id'] as String,
      name: json['name'] as String,
      jname: json['jname'] as String,
      poster: json['poster'] as String,
      description: json['description'] as String,
      rank: json['rank'] as int,
      otherInfo: List<String>.from(json['otherInfo'] as List),
      episodes: AniwatchEpisodes.fromJson(json['episodes']),
    );
  }
}

class AniwatchSimpleAnime {
  final String id;
  final String name;
  final String? jname;
  final String poster;

  AniwatchSimpleAnime({
    required this.id,
    required this.name,
    this.jname,
    required this.poster,
  });

  factory AniwatchSimpleAnime.fromJson(Map<String, dynamic> json) {
    print('DEBUG: AniwatchSimpleAnime.fromJson called with data: $json');
    return AniwatchSimpleAnime(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      jname: json['jname']?.toString(),
      poster: json['poster']?.toString() ?? '',
    );
  }
}

class AniwatchTop10 {
  final List<AniwatchTopAnime> today;
  final List<AniwatchTopAnime> week;
  final List<AniwatchTopAnime> month;

  AniwatchTop10({required this.today, required this.week, required this.month});

  factory AniwatchTop10.fromJson(Map<String, dynamic> json) {
    return AniwatchTop10(
      today: (json['today'] as List)
          .map((anime) => AniwatchTopAnime.fromJson(anime))
          .toList(),
      week: (json['week'] as List)
          .map((anime) => AniwatchTopAnime.fromJson(anime))
          .toList(),
      month: (json['month'] as List)
          .map((anime) => AniwatchTopAnime.fromJson(anime))
          .toList(),
    );
  }
}

class AniwatchTopAnime {
  final int rank;
  final String id;
  final String name;
  final String poster;
  final AniwatchEpisodes episodes;

  AniwatchTopAnime({
    required this.rank,
    required this.id,
    required this.name,
    required this.poster,
    required this.episodes,
  });

  factory AniwatchTopAnime.fromJson(Map<String, dynamic> json) {
    return AniwatchTopAnime(
      rank: json['rank'] as int,
      id: json['id'] as String,
      name: json['name'] as String,
      poster: json['poster'] as String,
      episodes: AniwatchEpisodes.fromJson(json['episodes']),
    );
  }
}

class AniwatchEpisodes {
  final int sub;
  final int dub;

  AniwatchEpisodes({required this.sub, required this.dub});

  factory AniwatchEpisodes.fromJson(Map<String, dynamic> json) {
    return AniwatchEpisodes(
      sub: (json['sub'] as int?) ?? 0,
      dub: (json['dub'] as int?) ?? 0,
    );
  }
}

class AniwatchAnimeDetails {
  final String id;
  final String name;
  final String poster;
  final String description;
  final List<String> genres;
  final AniwatchEpisodes episodes;

  AniwatchAnimeDetails({
    required this.id,
    required this.name,
    required this.poster,
    required this.description,
    required this.genres,
    required this.episodes,
  });

  factory AniwatchAnimeDetails.fromJson(Map<String, dynamic> json) {
    return AniwatchAnimeDetails(
      id: json['id'] as String,
      name: json['name'] as String,
      poster: json['poster'] as String,
      description: json['description'] as String,
      genres: List<String>.from(json['genres'] as List),
      episodes: AniwatchEpisodes.fromJson(json['episodes']),
    );
  }
}

class AniwatchEpisode {
  final String id;
  final int number;
  final String title;
  final bool isFiller;

  AniwatchEpisode({
    required this.id,
    required this.number,
    required this.title,
    required this.isFiller,
  });

  factory AniwatchEpisode.fromJson(Map<String, dynamic> json) {
    return AniwatchEpisode(
      id: json['id'] as String,
      number: json['number'] as int,
      title: json['title'] as String,
      isFiller: json['isFiller'] as bool,
    );
  }
}

class AniwatchStreamLinks {
  final String sourceUrl;
  final String referer;
  final List<AniwatchSubtitle> subtitles;

  AniwatchStreamLinks({
    required this.sourceUrl,
    required this.referer,
    required this.subtitles,
  });

  factory AniwatchStreamLinks.fromJson(Map<String, dynamic> json) {
    return AniwatchStreamLinks(
      sourceUrl: json['sources'][0]['url'] as String,
      referer: json['headers']['Referer'] as String,
      subtitles: (json['subtitles'] as List)
          .map((subtitle) => AniwatchSubtitle.fromJson(subtitle))
          .toList(),
    );
  }
}

class AniwatchSubtitle {
  final String lang;
  final String url;

  AniwatchSubtitle({required this.lang, required this.url});

  factory AniwatchSubtitle.fromJson(Map<String, dynamic> json) {
    return AniwatchSubtitle(
      lang: json['lang'] as String,
      url: json['url'] as String,
    );
  }
}
