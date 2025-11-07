import 'dart:convert';

import 'package:anime_emb/models/anime.dart';
import 'package:anime_emb/models/anime_list_entry.dart';
import 'package:anime_emb/models/discussion.dart';
import 'package:anime_emb/models/review.dart';
import 'package:anime_emb/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  // Preference keys (one map per logical "box")
  static const String _usersPrefKey = 'box_users';
  static const String _animeListsPrefKey = 'box_anime_lists';
  static const String _reviewsPrefKey = 'box_reviews';
  static const String _discussionsPrefKey = 'box_discussions';
  static const String _cachedAnimePrefKey = 'box_cached_anime';
  static const String _currentUserKey = 'current_user_id';

  static SharedPreferences? _prefs;

  // In-memory mirrors of persisted maps: id -> json string
  static Map<String, String> _users = {};
  static Map<String, String> _animeLists = {};
  static Map<String, String> _reviews = {};
  static Map<String, String> _discussions = {};
  static Map<String, String> _cachedAnime = {};

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    _users = _readBox(_usersPrefKey);
    _animeLists = _readBox(_animeListsPrefKey);
    _reviews = _readBox(_reviewsPrefKey);
    _discussions = _readBox(_discussionsPrefKey);
    _cachedAnime = _readBox(_cachedAnimePrefKey);

    // إنشاء بيانات تجريبية إذا لم تكن موجودة
    if (_users.isEmpty) {
      await _initSampleData();
    }
  }

  static Map<String, String> _readBox(String key) {
    final raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        // Sanitize: only keep string->string pairs
        final Map<String, String> result = {};
        decoded.forEach((k, v) {
          if (k is String && v is String) {
            result[k] = v;
          }
        });
        // If items were dropped during sanitize, write back
        if (result.length != decoded.length) {
          _prefs?.setString(key, jsonEncode(result));
        }
        return result;
      }
      return {};
    } catch (_) {
      // Corrupted content; clear and continue
      _prefs?.remove(key);
      return {};
    }
  }

  static Future<void> _writeBox(String key, Map<String, String> map) async {
    await _prefs?.setString(key, jsonEncode(map));
  }

  // إدارة المستخدمين
  static Future<void> saveUser(User user) async {
    final userJson = jsonEncode(user.toJson());
    _users[user.id] = userJson;
    await _writeBox(_usersPrefKey, _users);
  }

  static User? getCurrentUser() {
    try {
      final currentUserId = _prefs?.getString(_currentUserKey);
      if (currentUserId == null) return null;
      final userJson = _users[currentUserId];
      if (userJson == null) return null;
      return User.fromJson(jsonDecode(userJson));
    } catch (_) {
      return null;
    }
  }

  static Future<void> setCurrentUser(String userId) async {
    await _prefs?.setString(_currentUserKey, userId);
  }

  static Future<User?> getUserById(String userId) async {
    try {
      final userJson = _users[userId];
      if (userJson == null) return null;
      return User.fromJson(jsonDecode(userJson));
    } catch (_) {
      return null;
    }
  }

  // إدارة قوائم الأنمي
  static Future<void> saveAnimeListEntry(AnimeListEntry entry) async {
    final entryJson = jsonEncode(entry.toJson());
    _animeLists[entry.id] = entryJson;
    await _writeBox(_animeListsPrefKey, _animeLists);
  }

  static Future<List<AnimeListEntry>> getUserAnimeList(String userId) async {
    try {
      final entries = <AnimeListEntry>[];
      for (final entryJson in _animeLists.values) {
        final entry = AnimeListEntry.fromJson(jsonDecode(entryJson));
        if (entry.userId == userId) entries.add(entry);
      }
      return entries;
    } catch (_) {
      return [];
    }
  }

  static Future<AnimeListEntry?> getAnimeListEntry(
    String userId,
    int animeId,
  ) async {
    try {
      for (final entryJson in _animeLists.values) {
        final entry = AnimeListEntry.fromJson(jsonDecode(entryJson));
        if (entry.userId == userId && entry.animeId == animeId) {
          return entry;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> removeAnimeListEntry(String entryId) async {
    _animeLists.remove(entryId);
    await _writeBox(_animeListsPrefKey, _animeLists);
  }

  // إدارة المراجعات
  static Future<void> saveReview(Review review) async {
    final reviewJson = jsonEncode(review.toJson());
    _reviews[review.id] = reviewJson;
    await _writeBox(_reviewsPrefKey, _reviews);
  }

  static Future<List<Review>> getAnimeReviews(int animeId) async {
    try {
      final reviews = <Review>[];
      for (final reviewJson in _reviews.values) {
        final review = Review.fromJson(jsonDecode(reviewJson));
        if (review.animeId == animeId) reviews.add(review);
      }
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    } catch (_) {
      return [];
    }
  }

  static Future<List<Review>> getUserReviews(String userId) async {
    try {
      final reviews = <Review>[];
      for (final reviewJson in _reviews.values) {
        final review = Review.fromJson(jsonDecode(reviewJson));
        if (review.userId == userId) reviews.add(review);
      }
      reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reviews;
    } catch (_) {
      return [];
    }
  }

  // إدارة النقاشات
  static Future<void> saveDiscussion(Discussion discussion) async {
    final discussionJson = jsonEncode(discussion.toJson());
    _discussions[discussion.id] = discussionJson;
    await _writeBox(_discussionsPrefKey, _discussions);
  }

  static Future<List<Discussion>> getAllDiscussions() async {
    try {
      final discussions = <Discussion>[];
      for (final discussionJson in _discussions.values) {
        final discussion = Discussion.fromJson(jsonDecode(discussionJson));
        discussions.add(discussion);
      }
      discussions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return discussions;
    } catch (_) {
      return [];
    }
  }

  static Future<List<Discussion>> getAnimeDiscussions(int animeId) async {
    try {
      final discussions = <Discussion>[];
      for (final discussionJson in _discussions.values) {
        final discussion = Discussion.fromJson(jsonDecode(discussionJson));
        if (discussion.animeId == animeId) discussions.add(discussion);
      }
      discussions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return discussions;
    } catch (_) {
      return [];
    }
  }

  // تخزين الأنميات مؤقتاً
  static Future<void> cacheAnime(Anime anime) async {
    final animeJson = jsonEncode(anime.toJson());
    _cachedAnime[anime.malId.toString()] = animeJson;
    await _writeBox(_cachedAnimePrefKey, _cachedAnime);
  }

  static Future<Anime?> getCachedAnime(int malId) async {
    try {
      final animeJson = _cachedAnime[malId.toString()];
      if (animeJson == null) return null;
      return Anime.fromJson(jsonDecode(animeJson));
    } catch (_) {
      return null;
    }
  }

  // إنشاء بيانات تجريبية
  static Future<void> _initSampleData() async {
    // التحقق من وجود بيانات مسبقة
    if (_users.isNotEmpty) return;

    // إنشاء مستخدم تجريبي
    final sampleUser = User(
      id: 'user_1',
      username: 'أوتاكو_محترف',
      email: 'otaku@anime-haven.com',
      profileImage: null,
      bio: 'عاشق للأنمي منذ الصغر، أحب الأكشن والدراما 🎌',
      favoriteGenres: ['Action', 'Drama', 'Romance', 'Fantasy'],
      watchingStats: const WatchingStats(
        totalWatched: 47,
        totalEpisodes: 1248,
        watching: 5,
        completed: 42,
        onHold: 3,
        dropped: 2,
        planToWatch: 15,
        averageScore: 8.2,
        totalHours: 520,
      ),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now(),
    );

    await saveUser(sampleUser);
    await setCurrentUser(sampleUser.id);

    // إنشاء مراجعات تجريبية
    final sampleReviews = [
      Review(
        id: 'review_1',
        userId: sampleUser.id,
        userName: sampleUser.username,
        userProfileImage: sampleUser.profileImage,
        animeId: 16498, // Attack on Titan
        rating: 5,
        content:
            'أنمي رائع جداً! القصة مذهلة والشخصيات متطورة بشكل ممتاز. الأكشن والدراما متوازنين تماماً.',
        likes: 15,
        likedBy: [],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Review(
        id: 'review_2',
        userId: sampleUser.id,
        userName: sampleUser.username,
        userProfileImage: sampleUser.profileImage,
        animeId: 11061, // Hunter x Hunter
        rating: 5,
        content:
            'من أفضل أنميات الشونين على الإطلاق. نظام القوى مبتكر والشخصيات محبوبة جداً.',
        likes: 23,
        likedBy: [],
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];

    for (final review in sampleReviews) {
      await saveReview(review);
    }

    // إنشاء قائمة أنمي تجريبية
    final sampleEntries = [
      AnimeListEntry(
        id: 'entry_1',
        userId: sampleUser.id,
        animeId: 16498, // Attack on Titan
        status: WatchStatus.completed,
        progress: 25,
        score: 10,
        notes: 'من أفضل الأنميات التي شاهدتها',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        finishDate: DateTime.now().subtract(const Duration(days: 5)),
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      AnimeListEntry(
        id: 'entry_2',
        userId: sampleUser.id,
        animeId: 11061, // Hunter x Hunter
        status: WatchStatus.watching,
        progress: 89,
        score: null,
        notes: 'أحب الشخصيات كثيراً',
        startDate: DateTime.now().subtract(const Duration(days: 45)),
        finishDate: null,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AnimeListEntry(
        id: 'entry_3',
        userId: sampleUser.id,
        animeId: 9253, // Steins;Gate
        status: WatchStatus.planToWatch,
        progress: 0,
        score: null,
        notes: 'سمعت أنه ممتاز',
        startDate: null,
        finishDate: null,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ];

    for (final entry in sampleEntries) {
      await saveAnimeListEntry(entry);
    }

    // إنشاء نقاشات تجريبية
    final sampleDiscussions = [
      Discussion(
        id: 'discussion_1',
        userId: sampleUser.id,
        userName: sampleUser.username,
        userProfileImage: sampleUser.profileImage,
        animeId: null,
        title: 'ما هو أفضل أنمي شاهدتموه هذا العام؟',
        content:
            'أريد توصيات لأنميات جديدة. شاهدت Attack on Titan وأعجبني كثيراً. أبحث عن شيء مشابه.',
        replies: [
          Reply(
            id: 'reply_1',
            userId: 'user_2',
            userName: 'أنمي_حبيب',
            userProfileImage: null,
            content: 'أنصحك بـ Demon Slayer أو Jujutsu Kaisen',
            likes: 5,
            likedBy: [],
            createdAt: DateTime.now().subtract(const Duration(hours: 12)),
          ),
        ],
        likes: 8,
        likedBy: [],
        tags: ['توصيات', 'أكشن', 'شونين'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];

    for (final discussion in sampleDiscussions) {
      await saveDiscussion(discussion);
    }
  }

  static Future<void> clearAllData() async {
    _users.clear();
    _animeLists.clear();
    _reviews.clear();
    _discussions.clear();
    _cachedAnime.clear();
    await _prefs?.remove(_usersPrefKey);
    await _prefs?.remove(_animeListsPrefKey);
    await _prefs?.remove(_reviewsPrefKey);
    await _prefs?.remove(_discussionsPrefKey);
    await _prefs?.remove(_cachedAnimePrefKey);
    await _prefs?.remove(_currentUserKey);
  }
}
