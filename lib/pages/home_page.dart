import 'package:anime_emb/models/anime.dart';
import 'package:anime_emb/models/user.dart';
import 'package:anime_emb/pages/anime_detail_page.dart';
import 'package:anime_emb/pages/community_page.dart';
import 'package:anime_emb/pages/my_list_page.dart';
import 'package:anime_emb/pages/profile_page.dart';
import 'package:anime_emb/pages/search_page.dart';
import 'package:anime_emb/services/aniwatch_api_service.dart';
import 'package:anime_emb/services/local_storage_service.dart';
import 'package:anime_emb/widgets/anime_card.dart';
import 'package:anime_emb/widgets/glass_container.dart';
import 'package:anime_emb/widgets/stat_card.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final AniwatchApiService _aniwatchService = AniwatchApiService();
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  List<AniwatchAnime> _topAnime = [];
  List<AniwatchAnime> _currentSeasonAnime = [];
  List<AniwatchSimpleAnime> _trendingAnimes = [];
  List<AniwatchSpotlightAnime> _spotlightAnimes = [];
  User? _currentUser;
  bool _isLoading = true;
  int _selectedIndex = 0;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      // جلب بيانات المستخدم
      _currentUser = LocalStorageService.getCurrentUser();

      // جلب بيانات من Aniwatch API
      final aniwatchHomeData = await _aniwatchService.getHomePage();

      print("DEBUG: Received home data");
      print(
        "DEBUG: popularAnimes count: ${aniwatchHomeData.popularAnimes.length}",
      );
      print(
        "DEBUG: trendingAnimes count: ${aniwatchHomeData.trendingAnimes.length}",
      );
      print(
        "DEBUG: spotlightAnimes count: ${aniwatchHomeData.spotlightAnimes.length}",
      );

      setState(() {
        _topAnime = aniwatchHomeData.popularAnimes
            .map(
              (anime) => AniwatchAnime(
                id: anime.id,
                name: anime.name,
                poster: anime.poster,
                episodes: AniwatchEpisodes(sub: 0, dub: 0),
              ),
            )
            .toList();
        _currentSeasonAnime = aniwatchHomeData.popularAnimes
            .map(
              (anime) => AniwatchAnime(
                id: anime.id,
                name: anime.name,
                poster: anime.poster,
                episodes: AniwatchEpisodes(sub: 0, dub: 0),
              ),
            )
            .toList();
        _trendingAnimes = aniwatchHomeData.trendingAnimes.take(10).toList();
        _spotlightAnimes = aniwatchHomeData.spotlightAnimes.take(5).toList();
        _isLoading = false;
      });

      print("DEBUG: _topAnime count: ${_topAnime.length}");
      print("DEBUG: _currentSeasonAnime count: ${_currentSeasonAnime.length}");
      print("DEBUG: _trendingAnimes count: ${_trendingAnimes.length}");
      print("DEBUG: _spotlightAnimes count: ${_spotlightAnimes.length}");

      _fadeController.forward();
      _refreshController.refreshCompleted();
    } on DioException catch (e) {
      print("ERROR-HomePage DioException: $e");
      print("ERROR-HomePage DioException request: ${e.requestOptions.path}");
      print("ERROR-HomePage DioException response: ${e.response?.statusCode}");
      setState(() => _isLoading = false);
      _refreshController.refreshFailed();

      String errorMessage = 'حدث خطأ في الاتصال بالخادم';
      if (e.response?.statusCode == 404) {
        errorMessage = 'خدمة البيانات غير متوفرة حالياً (404)';
      } else if (e.response?.statusCode != null) {
        errorMessage = 'خطأ في الخادم: ${e.response?.statusCode}';
      } else if (e.error != null) {
        errorMessage = 'خطأ في الشبكة: ${e.error}';
      }
      print("ERROR-HomePage message: $errorMessage");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e, stackTrace) {
      print("ERROR-HomePage General Exception: $e");
      print("ERROR-HomePage Stack trace: $stackTrace");
      setState(() => _isLoading = false);
      _refreshController.refreshFailed();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في جلب البيانات: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _onRefresh() async {
    await _loadData();
  }

  Widget _buildHome() {
    final theme = Theme.of(context);

    return SmartRefresher(
      controller: _refreshController,
      onRefresh: _onRefresh,
      header: WaterDropMaterialHeader(
        backgroundColor: theme.colorScheme.primary,
        color: theme.colorScheme.onPrimary,
      ),
      child: CustomScrollView(
        slivers: [
          // ترحيب المستخدم
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                child: GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Icon(
                              IconlyBold.profile,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مرحباً، ${_currentUser?.username ?? 'عاشق الأنمي'}! 👋',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'اكتشف أنميات جديدة اليوم',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // إحصائيات المستخدم
          if (_currentUser != null)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: 180,
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'مكتمل',
                          value: _currentUser!.watchingStats.completed
                              .toString(),
                          icon: IconlyBold.tick_square,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'يتم المشاهدة',
                          value: _currentUser!.watchingStats.watching
                              .toString(),
                          icon: IconlyBold.play,
                          color: theme.colorScheme.tertiary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'المجموع',
                          value: _currentUser!.watchingStats.totalWatched
                              .toString(),
                          icon: IconlyBold.chart,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // أفضل الأنميات
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      IconlyBold.star,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'أفضل الأنميات',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // Navigate to full list
                      },
                      child: Text('عرض الكل'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SizedBox(
                height: 240,
                child: _isLoading
                    ? _buildAnimeListSkeleton()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: _topAnime.length,
                        itemBuilder: (context, index) {
                          final anime = _topAnime[index];
                          // Convert AniwatchAnime to Anime model for compatibility
                          final convertedAnime = anime.toAnimeModel();
                          return AnimeCard(
                            anime: convertedAnime,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AnimeDetailPage(anime: convertedAnime),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),

          // أنميات الموسم الحالي
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      IconlyBold.calendar,
                      color: theme.colorScheme.secondary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'الموسم الحالي',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // Navigate to current season
                      },
                      child: Text('عرض الكل'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SizedBox(
                height: 240,
                child: _isLoading
                    ? _buildAnimeListSkeleton()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: _currentSeasonAnime.length,
                        itemBuilder: (context, index) {
                          final anime = _currentSeasonAnime[index];
                          // Convert AniwatchAnime to Anime model for compatibility
                          final convertedAnime = anime.toAnimeModel();
                          return AnimeCard(
                            anime: convertedAnime,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AnimeDetailPage(anime: convertedAnime),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),

          // أنميات ترند الآن من Aniwatch
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      IconlyBold.graph, // Using graph instead of trend_up
                      color: Theme.of(context).colorScheme.tertiary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ترند الآن',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // يمكن إضافة التنقل لقائمة كاملة لاحقاً
                      },
                      child: Text('عرض الكل'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Spotlight Animes
          if (_spotlightAnimes.isNotEmpty)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        IconlyBold.star,
                        color: Theme.of(context).colorScheme.error,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Spotlight',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          // يمكن إضافة التنقل لقائمة كاملة لاحقاً
                        },
                        child: Text('عرض الكل'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (_spotlightAnimes.isNotEmpty)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SizedBox(
                  height: 240,
                  child: _isLoading
                      ? _buildAnimeListSkeleton()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: _spotlightAnimes.length,
                          itemBuilder: (context, index) {
                            final anime = _spotlightAnimes[index];
                            // Convert AniwatchSpotlightAnime to Anime model for compatibility
                            final convertedAnime = Anime(
                              malId: anime.id,
                              title: anime.name,
                              imageUrl: anime.poster,
                              score: 0.0,
                              status: 'Unknown',
                              genres: [],
                              studios: [],
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            );
                            return AnimeCard(
                              anime: convertedAnime,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AnimeDetailPage(anime: convertedAnime),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),

          // أنميات ترند الآن من Aniwatch
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Icon(
                      IconlyBold.graph, // Using graph instead of trend_up
                      color: Theme.of(context).colorScheme.tertiary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ترند الآن',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // يمكن إضافة التنقل لقائمة كاملة لاحقاً
                      },
                      child: Text('عرض الكل'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SizedBox(
                height: 240,
                child: _isLoading
                    ? _buildAnimeListSkeleton()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: _trendingAnimes.length,
                        itemBuilder: (context, index) {
                          final anime = _trendingAnimes[index];
                          // Convert AniwatchSimpleAnime to Anime model for compatibility
                          final convertedAnime = Anime(
                            malId:
                                (int.tryParse(
                                          anime.id.replaceAll(
                                            RegExp(r'[^0-9]'),
                                            '',
                                          ),
                                        ) ??
                                        index)
                                    .toString(),
                            title: anime.name,
                            imageUrl: anime.poster,
                            score: 0.0,
                            status: 'Unknown',
                            genres: [],
                            studios: [],
                            createdAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                          );
                          return AnimeCard(
                            anime: convertedAnime,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AnimeDetailPage(anime: convertedAnime),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),

          // مسافة إضافية في النهاية
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAnimeListSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      scrollDirection: Axis.horizontal,
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          width: 160,
          height: 240,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }

  Widget _getCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return const SearchPage();
      case 2:
        return const MyListPage();
      case 3:
        return const CommunityPage();
      case 4:
        return const ProfilePage();
      default:
        return _buildHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: _getCurrentPage(),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(0, IconlyBold.home, IconlyLight.home, 'الرئيسية'),
              _buildNavItem(1, IconlyBold.search, IconlyLight.search, 'البحث'),
              _buildNavItem(
                2,
                IconlyBold.bookmark,
                IconlyLight.bookmark,
                'قائمتي',
              ),
              _buildNavItem(3, IconlyBold.chat, IconlyLight.chat, 'المجتمع'),
              _buildNavItem(
                4,
                IconlyBold.profile,
                IconlyLight.profile,
                'الملف الشخصي',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
  ) {
    final theme = Theme.of(context);
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
