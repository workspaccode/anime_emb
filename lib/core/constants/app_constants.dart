class AppConstants {
  // معلومات التطبيق
  static const String appName = 'Anime Haven';
  static const String appNameArabic = 'عالم الأنمي';
  static const String appVersion = '1.0.0';
  
  // URLs
  static const String jikanBaseUrl = 'https://api.jikan.moe/v4';
  static const String malBaseUrl = 'https://myanimelist.net';
  
  // Hive box names
  static const String userBoxName = 'users';
  static const String animeListBoxName = 'anime_lists';
  static const String reviewsBoxName = 'reviews';
  static const String discussionsBoxName = 'discussions';
  static const String cachedAnimeBoxName = 'cached_anime';
  
  // Keys
  static const String currentUserKey = 'current_user_id';
  
  // UI Constants
  static const double defaultBorderRadius = 16.0;
  static const double defaultPadding = 20.0;
  static const double cardPadding = 16.0;
  
  // Animation durations
  static const int defaultAnimationDuration = 300;
  static const int fadeAnimationDuration = 600;
  
  // API limits
  static const int defaultPageSize = 25;
  static const int maxRetryAttempts = 3;
  
  // Supported anime types
  static const List<String> animeTypes = [
    'tv', 'movie', 'ova', 'special', 'ona', 'music'
  ];
  
  // Supported anime statuses
  static const List<String> animeStatuses = [
    'airing', 'complete', 'upcoming'
  ];
  
  // Popular genres with their Arabic names
  static const Map<String, String> genreTranslations = {
    'Action': 'أكشن',
    'Adventure': 'مغامرة',
    'Comedy': 'كوميديا',
    'Drama': 'دراما',
    'Fantasy': 'خيال',
    'Horror': 'رعب',
    'Romance': 'رومانسي',
    'Sci-Fi': 'خيال علمي',
    'Slice of Life': 'شريحة من الحياة',
    'Sports': 'رياضة',
    'Supernatural': 'خارق للطبيعة',
    'Thriller': 'إثارة',
    'Mystery': 'غموض',
    'Music': 'موسيقى',
    'School': 'مدرسة',
    'Military': 'عسكري',
  };
}