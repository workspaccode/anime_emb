import 'package:anime_emb/models/anime.dart';
import 'package:anime_emb/services/aniwatch_api_service.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerPage extends StatefulWidget {
  final Anime anime;
  final String episodeId;
  final int episodeNumber;

  const VideoPlayerPage({
    super.key,
    required this.anime,
    required this.episodeId,
    required this.episodeNumber,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late VideoPlayerController _videoPlayerController;
  late ChewieController _chewieController;
  AniwatchStreamLinks? _streamLinks;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      setState(() => _isLoading = true);
      
      // Get streaming links from Aniwatch API
      final aniwatchService = AniwatchApiService();
      final streamLinks = await aniwatchService.getEpisodeStreamLinks(widget.episodeId);
      
      setState(() {
        _streamLinks = streamLinks;
        _isLoading = false;
      });
      
      // Initialize video player
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(streamLinks.sourceUrl),
      );
      
      await _videoPlayerController.initialize();
      
      // Initialize chewie controller
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        showControlsOnInitialize: true,
        showControls: true,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              'حدث خطأ أثناء تحميل الفيديو: $errorMessage',
              style: const TextStyle(color: Colors.white),
            ),
          );
        });
      
      
      setState(() {});
    } catch (e) {
      setState(() {
        _error = 'فشل في تحميل الفيديو: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${widget.anime.title} - الحلقة ${widget.episodeNumber}',
          style: const TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'جاري تحميل الفيديو...',
                    style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            )
          : _error.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error,
                        style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _initializePlayer,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                )
              : _streamLinks != null
                  ? Center(
                      child: Chewie(
                        controller: _chewieController,
                      ),
                    )
                  : const Center(
                      child: Text(
                        'لا توجد روابط متاحة للفيديو',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
    );
  }
}