import 'package:anime_emb/models/anime_list_entry.dart';
import 'package:anime_emb/models/user.dart';
import 'package:anime_emb/services/local_storage_service.dart';
import 'package:anime_emb/widgets/glass_container.dart';
import 'package:anime_emb/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  User? _currentUser;
  List<AnimeListEntry> _userEntries = [];
  bool _isLoading = true;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _loadUserData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() => _isLoading = true);

      _currentUser = LocalStorageService.getCurrentUser();
      if (_currentUser != null) {
        _userEntries = await LocalStorageService.getUserAnimeList(
          _currentUser!.id,
        );

        // تحديث إحصائيات المستخدم
        final updatedStats = _calculateStats(_userEntries);
        _currentUser = _currentUser!.copyWith(
          watchingStats: updatedStats,
          updatedAt: DateTime.now(),
        );
        await LocalStorageService.saveUser(_currentUser!);
      }

      setState(() => _isLoading = false);
      _fadeController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  WatchingStats _calculateStats(List<AnimeListEntry> entries) {
    final watching = entries
        .where((e) => e.status == WatchStatus.watching)
        .length;
    final completed = entries
        .where((e) => e.status == WatchStatus.completed)
        .length;
    final onHold = entries.where((e) => e.status == WatchStatus.onHold).length;
    final dropped = entries
        .where((e) => e.status == WatchStatus.dropped)
        .length;
    final planToWatch = entries
        .where((e) => e.status == WatchStatus.planToWatch)
        .length;

    final totalEpisodes = entries.fold<int>(
      0,
      (sum, entry) => sum + entry.progress,
    );
    final scoredEntries = entries.where((e) => e.score != null);
    final averageScore = scoredEntries.isEmpty
        ? 0.0
        : scoredEntries.fold<double>(0, (sum, entry) => sum + entry.score!) /
              scoredEntries.length;

    // تقدير الساعات (متوسط 24 دقيقة للحلقة)
    final totalHours = (totalEpisodes * 24 / 60).round();

    return WatchingStats(
      totalWatched: entries.length,
      totalEpisodes: totalEpisodes,
      watching: watching,
      completed: completed,
      onHold: onHold,
      dropped: dropped,
      planToWatch: planToWatch,
      averageScore: averageScore,
      totalHours: totalHours,
    );
  }

  void _showEditProfileDialog() {
    if (_currentUser == null) return;

    final usernameController = TextEditingController(
      text: _currentUser!.username,
    );
    final bioController = TextEditingController(text: _currentUser!.bio ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تعديل الملف الشخصي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                labelText: 'اسم المستخدم',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: bioController,
              decoration: InputDecoration(
                labelText: 'النبذة الشخصية',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (usernameController.text.trim().isEmpty) return;

              final updatedUser = _currentUser!.copyWith(
                username: usernameController.text.trim(),
                bio: bioController.text.trim().isEmpty
                    ? null
                    : bioController.text.trim(),
                updatedAt: DateTime.now(),
              );

              await LocalStorageService.saveUser(updatedUser);
              setState(() => _currentUser = updatedUser);

              Navigator.pop(context);
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showGenrePreferencesDialog() {
    if (_currentUser == null) return;

    final availableGenres = [
      'Action',
      'Adventure',
      'Comedy',
      'Drama',
      'Fantasy',
      'Horror',
      'Romance',
      'Sci-Fi',
      'Slice of Life',
      'Sports',
      'Supernatural',
      'Thriller',
      'Mystery',
      'Music',
      'School',
      'Military',
    ];

    List<String> selectedGenres = List.from(_currentUser!.favoriteGenres);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('الأنواع المفضلة'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: StatefulBuilder(
            builder: (context, setDialogState) => ListView(
              children: availableGenres
                  .map(
                    (genre) => CheckboxListTile(
                      title: Text(genre),
                      value: selectedGenres.contains(genre),
                      onChanged: (value) {
                        setDialogState(() {
                          if (value == true) {
                            selectedGenres.add(genre);
                          } else {
                            selectedGenres.remove(genre);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedUser = _currentUser!.copyWith(
                favoriteGenres: selectedGenres,
                updatedAt: DateTime.now(),
              );

              await LocalStorageService.saveUser(updatedUser);
              setState(() => _currentUser = updatedUser);

              Navigator.pop(context);
            },
            child: Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentUser == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                IconlyLight.profile,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text('لم يتم تسجيل الدخول', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            slivers: [
              // معلومات المستخدم الأساسية
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // صورة المستخدم
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                theme.colorScheme.primary,
                                theme.colorScheme.secondary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Icon(
                            IconlyBold.profile,
                            size: 50,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // اسم المستخدم
                        Text(
                          _currentUser!.username,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // البريد الإلكتروني
                        Text(
                          _currentUser!.email,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),

                        if (_currentUser!.bio != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _currentUser!.bio!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],

                        const SizedBox(height: 20),

                        // زر التعديل
                        ElevatedButton.icon(
                          onPressed: _showEditProfileDialog,
                          icon: Icon(IconlyLight.edit),
                          label: Text('تعديل الملف الشخصي'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // الإحصائيات
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إحصائيات المشاهدة',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // الصف الأول من الإحصائيات
                      Row(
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
                        ],
                      ),

                      const SizedBox(height: 12),

                      // الصف الثاني من الإحصائيات
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'معلق',
                              value: _currentUser!.watchingStats.onHold
                                  .toString(),
                              icon: IconlyBold.time_circle,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              title: 'متروك',
                              value: _currentUser!.watchingStats.dropped
                                  .toString(),
                              icon: IconlyBold.close_square,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // الصف الثالث من الإحصائيات
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'إجمالي الحلقات',
                              value: _currentUser!.watchingStats.totalEpisodes
                                  .toString(),
                              icon: IconlyBold.video,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              title: 'ساعات المشاهدة',
                              value: _currentUser!.watchingStats.totalHours
                                  .toString(),
                              icon: IconlyBold.time_circle,
                              color: Colors.purple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // متوسط التقييم والأنواع المفضلة
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              IconlyBold.star,
                              color: Colors.amber,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'متوسط التقييم',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                _currentUser!.watchingStats.averageScore
                                    .toStringAsFixed(1),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: Colors.amber.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Icon(
                              IconlyBold.category,
                              color: theme.colorScheme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'الأنواع المفضلة',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _showGenrePreferencesDialog,
                              child: Text('تعديل'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        if (_currentUser!.favoriteGenres.isEmpty)
                          Text(
                            'لم تحدد أنواعاً مفضلة بعد',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _currentUser!.favoriteGenres
                                .map(
                                  (genre) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: theme.colorScheme.primary
                                            .withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      genre,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // معلومات إضافية
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'معلومات الحساب',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildInfoRow(
                          IconlyLight.calendar,
                          'تاريخ الانضمام',
                          '${_currentUser!.createdAt.day}/${_currentUser!.createdAt.month}/${_currentUser!.createdAt.year}',
                        ),

                        const SizedBox(height: 12),

                        _buildInfoRow(
                          IconlyLight.time_circle,
                          'آخر نشاط',
                          _formatDate(_currentUser!.updatedAt),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 20),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return '${date.day}/${date.month}/${date.year}';
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }
}
