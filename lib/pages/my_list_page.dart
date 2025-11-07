import 'package:anime_emb/models/anime.dart';
import 'package:anime_emb/models/anime_list_entry.dart';
import 'package:anime_emb/pages/anime_detail_page.dart';
import 'package:anime_emb/services/aniwatch_api_service.dart';
import 'package:anime_emb/services/local_storage_service.dart';
import 'package:anime_emb/widgets/glass_container.dart';
import 'package:anime_emb/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

class MyListPage extends StatefulWidget {
  const MyListPage({super.key});

  @override
  State<MyListPage> createState() => _MyListPageState();
}

class _MyListPageState extends State<MyListPage> with TickerProviderStateMixin {
  final AniwatchApiService _aniwatchService = AniwatchApiService();

  List<AnimeListEntry> _allEntries = [];
  final Map<int, Anime> _animeCache = {};
  WatchStatus _selectedStatus = WatchStatus.watching;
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
    _loadUserList();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserList() async {
    try {
      setState(() => _isLoading = true);

      final currentUser = LocalStorageService.getCurrentUser();
      if (currentUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      _allEntries = await LocalStorageService.getUserAnimeList(currentUser.id);

      // تحميل بيانات الأنمي من الكاش أو API
      for (final entry in _allEntries) {
        if (!_animeCache.containsKey(entry.animeId)) {
          try {
            final cachedAnime = await LocalStorageService.getCachedAnime(
              entry.animeId,
            );
            if (cachedAnime != null) {
              _animeCache[entry.animeId] = cachedAnime;
            } else {
              // Note: We can't get anime details from Aniwatch by ID alone
              // So we'll create a placeholder anime
              _animeCache[entry.animeId] = Anime(
                malId: entry.animeId.toString(),
                title: 'أنمي رقم ${entry.animeId}',
                score: 0.0,
                status: 'Unknown',
                genres: [],
                studios: [],
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
            }
          } catch (e) {
            // في حالة فشل جلب البيانات، استخدم بيانات مؤقتة
            _animeCache[entry.animeId] = Anime(
              malId: entry.animeId.toString(),
              title: 'أنمي رقم ${entry.animeId}',
              score: 0.0,
              status: 'Unknown',
              genres: [],
              studios: [],
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
          }
        }
      }

      setState(() => _isLoading = false);
      _fadeController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  List<AnimeListEntry> get _filteredEntries {
    return _allEntries
        .where((entry) => entry.status == _selectedStatus)
        .toList();
  }

  Map<WatchStatus, int> get _statusCounts {
    final counts = <WatchStatus, int>{};
    for (final status in WatchStatus.values) {
      counts[status] = _allEntries
          .where((entry) => entry.status == status)
          .length;
    }
    return counts;
  }

  Future<void> _updateEntryProgress(
    AnimeListEntry entry,
    int newProgress,
  ) async {
    final updatedEntry = entry.copyWith(
      progress: newProgress,
      updatedAt: DateTime.now(),
    );

    await LocalStorageService.saveAnimeListEntry(updatedEntry);

    final index = _allEntries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      setState(() => _allEntries[index] = updatedEntry);
    }
  }

  Future<void> _removeFromList(AnimeListEntry entry) async {
    await LocalStorageService.removeAnimeListEntry(entry.id);
    setState(() => _allEntries.removeWhere((e) => e.id == entry.id));

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف الأنمي من القائمة')));
    }
  }

  void _showProgressDialog(AnimeListEntry entry) {
    final anime = _animeCache[entry.animeId];
    final maxEpisodes = anime?.episodes ?? 12;
    int newProgress = entry.progress;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تحديث التقدم'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(anime?.title ?? 'أنمي غير معروف'),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setDialogState) => Column(
                children: [
                  Text('الحلقة: $newProgress من $maxEpisodes'),
                  Slider(
                    value: newProgress.toDouble(),
                    min: 0,
                    max: maxEpisodes.toDouble(),
                    divisions: maxEpisodes,
                    onChanged: (value) {
                      setDialogState(() => newProgress = value.toInt());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateEntryProgress(entry, newProgress);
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

    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // العنوان
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      IconlyBold.bookmark,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'قائمة الأنمي',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // إحصائيات سريعة
              if (!_isLoading) ...[
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'مكتمل',
                          value:
                              _statusCounts[WatchStatus.completed]
                                  ?.toString() ??
                              '0',
                          icon: IconlyBold.tick_square,
                          color: theme.colorScheme.secondary,
                          onTap: () => setState(
                            () => _selectedStatus = WatchStatus.completed,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'يتم المشاهدة',
                          value:
                              _statusCounts[WatchStatus.watching]?.toString() ??
                              '0',
                          icon: IconlyBold.play,
                          color: theme.colorScheme.tertiary,
                          onTap: () => setState(
                            () => _selectedStatus = WatchStatus.watching,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          title: 'المجموع',
                          value: _allEntries.length.toString(),
                          icon: IconlyBold.chart,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // تبويبات الحالة
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassContainer(
                  padding: const EdgeInsets.all(8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: WatchStatus.values.map((status) {
                        final isSelected = _selectedStatus == status;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedStatus = status),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  status.emoji,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  status.arabicName,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: isSelected
                                        ? theme.colorScheme.onPrimary
                                        : theme.colorScheme.onSurface,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? theme.colorScheme.onPrimary
                                              .withValues(alpha: 0.2)
                                        : theme.colorScheme.primary.withValues(
                                            alpha: 0.2,
                                          ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    (_statusCounts[status] ?? 0).toString(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: isSelected
                                          ? theme.colorScheme.onPrimary
                                          : theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // قائمة الأنمي
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildAnimeList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimeList() {
    final filteredEntries = _filteredEntries;

    if (filteredEntries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_selectedStatus.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'لا توجد أنميات في ${_selectedStatus.arabicName}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بإضافة الأنميات المفضلة لديك!',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: filteredEntries.length,
      itemBuilder: (context, index) {
        final entry = filteredEntries[index];
        final anime = _animeCache[entry.animeId];
        return _buildAnimeListItem(entry, anime);
      },
    );
  }

  Widget _buildAnimeListItem(AnimeListEntry entry, Anime? anime) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // صورة الأنمي
            Container(
              width: 80,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: theme.colorScheme.surface,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: anime?.imageUrl != null
                    ? Image.network(
                        anime!.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.image_not_supported),
                      )
                    : Icon(Icons.movie, size: 40),
              ),
            ),

            const SizedBox(width: 16),

            // معلومات الأنمي
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anime?.title ?? 'أنمي غير معروف',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // التقييم والسنة
                  Row(
                    children: [
                      if (anime != null && anime.score > 0) ...[
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          anime.score.toStringAsFixed(1),
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(width: 12),
                      ],
                      if (anime?.year != null)
                        Text(
                          anime!.year.toString(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // التقدم
                  if (_selectedStatus == WatchStatus.watching ||
                      _selectedStatus == WatchStatus.completed) ...[
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: anime?.episodes != null
                                ? entry.progress / anime!.episodes!
                                : entry.progress / 12.0,
                            backgroundColor: theme.colorScheme.surface,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${entry.progress}/${anime?.episodes ?? '?'}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // تاريخ الإضافة/التحديث
                  Text(
                    'آخر تحديث: ${_formatDate(entry.updatedAt)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),

            // أزرار العمل
            Column(
              children: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'progress':
                        _showProgressDialog(entry);
                        break;
                      case 'details':
                        if (anime != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AnimeDetailPage(anime: anime),
                            ),
                          );
                        }
                        break;
                      case 'remove':
                        _removeFromList(entry);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'progress',
                      child: Row(
                        children: [
                          Icon(IconlyLight.edit),
                          const SizedBox(width: 8),
                          Text('تحديث التقدم'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(IconlyLight.info_circle),
                          const SizedBox(width: 8),
                          Text('عرض التفاصيل'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(IconlyLight.delete, color: Colors.red),
                          const SizedBox(width: 8),
                          Text('حذف', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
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
