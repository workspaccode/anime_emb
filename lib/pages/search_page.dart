import 'package:anime_emb/pages/anime_detail_page.dart';
import 'package:anime_emb/services/aniwatch_api_service.dart';
import 'package:anime_emb/widgets/anime_card.dart';
import 'package:anime_emb/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> with TickerProviderStateMixin {
  final AniwatchApiService _aniwatchService = AniwatchApiService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<AniwatchAnime> _searchResults = [];
  List<AniwatchAnime> _trendingAnime = [];
  bool _isLoading = false;
  bool _isSearching = false;

  String? _selectedGenre;
  String? _selectedType;
  String? _selectedStatus;
  int? _selectedYear;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  final List<String> _animeTypes = [
    'tv',
    'movie',
    'ova',
    'special',
    'ona',
    'music',
  ];

  final List<String> _animeStatuses = ['airing', 'complete', 'upcoming'];

  final List<Map<String, dynamic>> _popularGenres = [
    {'id': '1', 'name': 'أكشن', 'emoji': '⚔️'},
    {'id': '2', 'name': 'مغامرة', 'emoji': '🗺️'},
    {'id': '4', 'name': 'كوميديا', 'emoji': '😂'},
    {'id': '8', 'name': 'دراما', 'emoji': '🎭'},
    {'id': '10', 'name': 'خيال', 'emoji': '🧙‍♂️'},
    {'id': '22', 'name': 'رومانسي', 'emoji': '💕'},
    {'id': '24', 'name': 'علوم', 'emoji': '🚀'},
    {'id': '27', 'name': 'شونين', 'emoji': '👊'},
  ];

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
    _scrollController.addListener(_onScroll);
    _loadTrendingAnime();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadTrendingAnime() async {
    try {
      setState(() => _isLoading = true);
      final homeData = await _aniwatchService.getHomePage();
      if (mounted) {
        setState(() {
          _trendingAnime = homeData.popularAnimes
              .map(
                (anime) => AniwatchAnime(
                  id: anime.id,
                  name: anime.name,
                  poster: anime.poster,
                  episodes: AniwatchEpisodes(sub: 0, dub: 0),
                ),
              )
              .toList();
          _isLoading = false;
        });
        _fadeController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _searchAnime({bool isNewSearch = true}) async {
    if (_searchController.text.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
      }
      return;
    }

    try {
      if (isNewSearch) {
        if (mounted) {
          setState(() {
            _isLoading = true;
            _isSearching = true;
          });
        }
      }

      final results = await _aniwatchService.searchAnime(
        _searchController.text.trim(),
      );

      if (mounted) {
        setState(() {
          if (isNewSearch) {
            _searchResults = results;
          } else {
            _searchResults.addAll(results);
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ في البحث: ${e.toString()}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoading && _isSearching) {
        _searchAnime(isNewSearch: false);
      }
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedGenre = null;
      _selectedType = null;
      _selectedStatus = null;
      _selectedYear = null;
    });
    if (_isSearching && mounted) {
      _searchAnime();
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: GlassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'فلاتر البحث',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      _clearFilters();
                      Navigator.pop(context);
                    },
                    child: Text('مسح الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // الأنواع الشائعة
                      _buildFilterSection(
                        'النوع',
                        Wrap(
                          spacing: 8,
                          children: _popularGenres
                              .map(
                                (genre) => FilterChip(
                                  label: Text(
                                    '${genre['emoji']} ${genre['name']}',
                                  ),
                                  selected: _selectedGenre == genre['id'],
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedGenre = selected
                                          ? genre['id']
                                          : null;
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // نوع الأنمي
                      _buildFilterSection(
                        'نوع الأنمي',
                        Wrap(
                          spacing: 8,
                          children: _animeTypes
                              .map(
                                (type) => FilterChip(
                                  label: Text(_getTypeArabicName(type)),
                                  selected: _selectedType == type,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedType = selected ? type : null;
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // حالة الأنمي
                      _buildFilterSection(
                        'الحالة',
                        Wrap(
                          spacing: 8,
                          children: _animeStatuses
                              .map(
                                (status) => FilterChip(
                                  label: Text(_getStatusArabicName(status)),
                                  selected: _selectedStatus == status,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedStatus = selected
                                          ? status
                                          : null;
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // السنة
                      _buildFilterSection(
                        'السنة',
                        Wrap(
                          spacing: 8,
                          children: List.generate(10, (index) {
                            final year = DateTime.now().year - index;
                            return FilterChip(
                              label: Text(year.toString()),
                              selected: _selectedYear == year,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedYear = selected ? year : null;
                                });
                              },
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (mounted) {
                      _searchAnime();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('تطبيق الفلاتر'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  String _getTypeArabicName(String type) {
    switch (type) {
      case 'tv':
        return 'مسلسل';
      case 'movie':
        return 'فيلم';
      case 'ova':
        return 'OVA';
      case 'special':
        return 'خاص';
      case 'ona':
        return 'ONA';
      case 'music':
        return 'موسيقي';
      default:
        return type;
    }
  }

  String _getStatusArabicName(String status) {
    switch (status) {
      case 'airing':
        return 'يتم عرضه';
      case 'complete':
        return 'مكتمل';
      case 'upcoming':
        return 'قادم';
      default:
        return status;
    }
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
              // شريط البحث
              Container(
                padding: const EdgeInsets.all(20),
                child: GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  setState(() {
                                    _searchResults = [];
                                    _isSearching = false;
                                  });
                                }
                              },
                              onSubmitted: (value) => _searchAnime(),
                              decoration: InputDecoration(
                                hintText: 'ابحث عن الأنمي المفضل لديك...',
                                prefixIcon: Icon(IconlyLight.search),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _searchResults = [];
                                            _isSearching = false;
                                          });
                                        },
                                      )
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: theme.colorScheme.surface.withValues(
                                  alpha: 0.5,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: _showFilterBottomSheet,
                              icon: Icon(
                                IconlyLight.filter,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // عرض الفلاتر المطبقة
                      if (_selectedGenre != null ||
                          _selectedType != null ||
                          _selectedStatus != null ||
                          _selectedYear != null) ...[
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (_selectedGenre != null)
                                _buildActiveFilterChip(
                                  _popularGenres.firstWhere(
                                    (g) => g['id'] == _selectedGenre,
                                  )['name'],
                                  () => setState(() => _selectedGenre = null),
                                ),
                              if (_selectedType != null)
                                _buildActiveFilterChip(
                                  _getTypeArabicName(_selectedType!),
                                  () => setState(() => _selectedType = null),
                                ),
                              if (_selectedStatus != null)
                                _buildActiveFilterChip(
                                  _getStatusArabicName(_selectedStatus!),
                                  () => setState(() => _selectedStatus = null),
                                ),
                              if (_selectedYear != null)
                                _buildActiveFilterChip(
                                  _selectedYear.toString(),
                                  () => setState(() => _selectedYear = null),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // المحتوى
              Expanded(
                child: _isSearching
                    ? _buildSearchResults()
                    : _buildTrendingAnime(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        deleteIcon: Icon(Icons.close, size: 18),
        onDeleted: onRemove,
        backgroundColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.2),
        deleteIconColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading && _searchResults.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchResults.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              IconlyLight.search,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد نتائج',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            Text(
              'جرب كلمات بحث مختلفة',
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

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _searchResults.length + (_isLoading ? 2 : 0),
      itemBuilder: (context, index) {
        if (index >= _searchResults.length) {
          return const Center(child: CircularProgressIndicator());
        }

        final anime = _searchResults[index];
        // Convert to Anime model for compatibility
        final convertedAnime = anime.toAnimeModel();
        return AnimeCard(
          anime: convertedAnime,
          width: null,
          height: null,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AnimeDetailPage(anime: convertedAnime),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingAnime() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '🔥 الأكثر شعبية',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          // قائمة الأنميات الشائعة
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _trendingAnime.length,
            itemBuilder: (context, index) {
              final anime = _trendingAnime[index];
              // Convert to Anime model for compatibility
              final convertedAnime = anime.toAnimeModel();
              return AnimeCard(
                anime: convertedAnime,
                width: null,
                height: null,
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
        ],
      ),
    );
  }
}
