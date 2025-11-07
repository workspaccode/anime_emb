import 'dart:async';

import 'package:anime_emb/models/anime.dart';
import 'package:anime_emb/models/anime_list_entry.dart';
import 'package:anime_emb/models/review.dart';
import 'package:anime_emb/pages/video_player_page.dart';
import 'package:anime_emb/services/aniwatch_api_service.dart';
import 'package:anime_emb/services/local_storage_service.dart';
import 'package:anime_emb/widgets/glass_container.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AnimeDetailPage extends StatefulWidget {
  final Anime anime;

  const AnimeDetailPage({super.key, required this.anime});

  @override
  State<AnimeDetailPage> createState() => _AnimeDetailPageState();
}

class _AnimeDetailPageState extends State<AnimeDetailPage>
    with TickerProviderStateMixin {
  AnimeListEntry? _userEntry;
  List<Review> _reviews = [];
  bool _isLoading = true;
  bool _isFavorite = false;

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final currentUser = LocalStorageService.getCurrentUser();
      if (currentUser != null) {
        _userEntry = await LocalStorageService.getAnimeListEntry(
          currentUser.id,
          int.parse(widget.anime.malId),
        );
      }

      _reviews = await LocalStorageService.getAnimeReviews(
        int.parse(widget.anime.malId),
      );

      setState(() => _isLoading = false);
      _fadeController.forward();
      _scaleController.forward();
    } catch (e) {
      print("Erorr+>3:$e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addToList(WatchStatus status) async {
    final currentUser = LocalStorageService.getCurrentUser();
    if (currentUser == null) return;

    final entry = AnimeListEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: currentUser.id,
      animeId: int.parse(widget.anime.malId),
      status: status,
      progress: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await LocalStorageService.saveAnimeListEntry(entry);
    setState(() => _userEntry = entry);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم إضافة "${widget.anime.title}" إلى ${status.arabicName}',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  Future<void> _updateStatus(WatchStatus newStatus) async {
    if (_userEntry == null) return;

    final updatedEntry = _userEntry!.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    await LocalStorageService.saveAnimeListEntry(updatedEntry);
    setState(() => _userEntry = updatedEntry);
  }

  Future<void> _launchTrailer() async {
    if (widget.anime.trailerUrl != null) {
      final uri = Uri.parse(widget.anime.trailerUrl!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }

  Future<void> _watchEpisodes() async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Search for the anime on Aniwatch
      final aniwatchService = AniwatchApiService();
      final searchResults = await aniwatchService.searchAnime(
        widget.anime.title,
      );

      // Close loading dialog
      Navigator.pop(context);

      if (searchResults.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'لم يتم العثور على هذا الأنمي في قاعدة بيانات المشاهدة',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // For now, use the first result
      final aniwatchAnime = searchResults.first;

      // Get episodes
      final episodes = await aniwatchService.getAnimeEpisodes(aniwatchAnime.id);

      if (episodes.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا توجد حلقات متاحة لهذا الأنمي'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Show episode selection dialog
      if (mounted) {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => Container(
            padding: const EdgeInsets.all(20),
            child: GlassContainer(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'اختر الحلقة',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: episodes.length,
                      itemBuilder: (context, index) {
                        final episode =
                            episodes[episodes.length -
                                index -
                                1]; // Reverse order
                        return ListTile(
                          title: Text('الحلقة ${episode.number}'),
                          subtitle: Text(episode.title),
                          onTap: () {
                            Navigator.pop(context); // Close episode selector
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VideoPlayerPage(
                                  anime: widget.anime,
                                  episodeId: episode.id,
                                  episodeNumber: episode.number,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } on DioException catch (e) {
      // Close loading dialog if still open
      PrintHandler.toString();
      print("Erorr1:$e");
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      String errorMessage = 'حدث خطأ في الاتصال بالخادم';
      if (e.response?.statusCode == 404) {
        errorMessage = 'خدمة البث غير متوفرة حالياً (404)';
      } else if (e.response?.statusCode != null) {
        errorMessage = 'خطأ في الخادم: ${e.response?.statusCode}';
      } else if (e.error != null) {
        errorMessage = 'خطأ في الشبكة: ${e.error}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("Erorr2:$e");
      // Close loading dialog if still open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ غير متوقع: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareAnime() {
    Share.share(
      'تحقق من هذا الأنمي الرائع: ${widget.anime.title}\\nhttps://myanimelist.net/anime/${widget.anime.malId}',
      subject: 'توصية أنمي',
    );
  }

  void _showStatusSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'اختر حالة المشاهدة',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...WatchStatus.values.map(
                (status) => ListTile(
                  leading: Text(
                    status.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(status.arabicName),
                  onTap: () {
                    Navigator.pop(context);
                    if (_userEntry == null) {
                      _addToList(status);
                    } else {
                      _updateStatus(status);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          slivers: [
            // صورة الخلفية والمعلومات الأساسية
            SliverAppBar(
              expandedHeight: 400,
              pinned: true,
              backgroundColor: theme.colorScheme.surface,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (widget.anime.imageUrl != null)
                      CachedNetworkImage(
                        imageUrl: widget.anime.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            Container(color: theme.colorScheme.surface),
                      ),
                    // تدرج للتأكد من وضوح النص
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              leading: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isFavorite ? IconlyBold.heart : IconlyLight.heart,
                    ),
                    color: _isFavorite ? Colors.red : null,
                    onPressed: () => setState(() => _isFavorite = !_isFavorite),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    icon: Icon(IconlyLight.upload),
                    onPressed: _shareAnime,
                  ),
                ),
              ],
            ),

            // تفاصيل الأنمي
            SliverToBoxAdapter(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // العنوان والمعلومات الأساسية
                      GlassContainer(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.anime.title,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // معلومات سريعة
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _buildInfoChip(
                                  '⭐ ${widget.anime.score.toStringAsFixed(1)}',
                                ),
                                if (widget.anime.episodes != null)
                                  _buildInfoChip(
                                    '📺 ${widget.anime.episodes} حلقة',
                                  ),
                                _buildInfoChip(
                                  '📅 ${widget.anime.year ?? 'غير محدد'}',
                                ),
                                _buildInfoChip('📊 ${widget.anime.status}'),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // الأنواع
                            if (widget.anime.genres.isNotEmpty) ...[
                              Text(
                                'الأنواع',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: widget.anime.genres
                                    .map(
                                      (genre) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: theme.colorScheme.primary
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Text(
                                          genre.name,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // أزرار العمل
                      GlassContainer(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _showStatusSelector,
                                icon: Icon(
                                  _userEntry != null
                                      ? IconlyBold.edit
                                      : IconlyBold.plus,
                                ),
                                label: Text(
                                  _userEntry != null
                                      ? _userEntry!.status.arabicName
                                      : 'إضافة للقائمة',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _watchEpisodes,
                              icon: Icon(IconlyBold.play),
                              label: Text('مشاهد الحلقات'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.secondary,
                                foregroundColor: theme.colorScheme.onSecondary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            if (widget.anime.trailerUrl != null) ...[
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                onPressed: _launchTrailer,
                                icon: Icon(IconlyBold.play),
                                label: Text('العرض التشويقي'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.tertiary,
                                  foregroundColor: theme.colorScheme.onTertiary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // الملخص
                      if (widget.anime.synopsis != null) ...[
                        GlassContainer(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'القصة',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.anime.synopsis!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // الاستوديوهات
                      if (widget.anime.studios.isNotEmpty) ...[
                        GlassContainer(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الاستوديو',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.anime.studios
                                    .map((s) => s.name)
                                    .join(', '),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // المراجعات
                      GlassContainer(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'المراجعات',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    // إضافة مراجعة جديدة
                                  },
                                  child: Text('إضافة مراجعة'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (_reviews.isEmpty)
                              Text(
                                'لا توجد مراجعات بعد',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              )
                            else
                              ..._reviews
                                  .take(3)
                                  .map((review) => _buildReviewItem(review)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildReviewItem(Review review) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  review.userName[0],
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${review.ratingEmoji} ${review.ratingText}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text('${review.likes} 👍', style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.content,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
