import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/exercise_model.dart';
import '../theme/app_colors.dart';
import 'difficulty_badge.dart';
import 'category_badge.dart';

class ExerciseDetailView extends StatefulWidget {
  final Exercise exercise;
  final Widget? bottomAction;
  final bool showAppBar;
  final VoidCallback? onBack;

  const ExerciseDetailView({
    super.key,
    required this.exercise,
    this.bottomAction,
    this.showAppBar = true,
    this.onBack,
  });

  @override
  State<ExerciseDetailView> createState() => _ExerciseDetailViewState();
}

class _ExerciseDetailViewState extends State<ExerciseDetailView> {
  YoutubePlayerController? _youtubeController;
  bool _isPlayingVideo = false;

  @override
  void initState() {
    super.initState();
    _initYoutube();
  }

  void _initYoutube() {
    final videoUrl = widget.exercise.videoUrl;
    if (videoUrl != null && videoUrl.trim().isNotEmpty) {
      final videoId = YoutubePlayer.convertUrlToId(videoUrl);
      if (videoId != null) {
        _youtubeController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(
            autoPlay: false,
            mute: false,
            disableDragSeek: false,
            loop: false,
            isLive: false,
            forceHD: false,
            enableCaption: true,
          ),
        );
      }
    }
  }

  @override
  void didUpdateWidget(covariant ExerciseDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.videoUrl != widget.exercise.videoUrl) {
      _youtubeController?.dispose();
      _youtubeController = null;
      _initYoutube();
    }
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.showAppBar
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back), // Android-style back arrow
                onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
              ),
              title: const Text('Exercise Detail'),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth > 600 ? 32 : 16,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Media Area (YouTube Video or Image)
                    _buildMediaArea(context),
                    const SizedBox(height: 20),

                    // Badges row
                    Row(
                      children: [
                        CategoryBadge(category: exercise.category),
                        const SizedBox(width: 8),
                        DifficultyBadge(difficulty: exercise.difficulty),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Title
                    Text(
                      exercise.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                    ),
                    const SizedBox(height: 10),

                    // Description
                    if (exercise.description.isNotEmpty) ...[
                      Text(
                        exercise.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Step-by-Step Instructions
                    Text(
                      'Step-by-Step Instructions',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 12),

                    if (exercise.steps.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'No instructions added yet.',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        ),
                      )
                    else
                      ...List.generate(
                        exercise.steps.length,
                        (index) => _buildStepCard(index + 1, exercise.steps[index]),
                      ),

                    const SizedBox(height: 20),

                    // Safety Tips expandable card
                    _buildSafetyTipsCard(context, exercise.safetyTips),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Action Button if provided
            if (widget.bottomAction != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: widget.bottomAction,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaArea(BuildContext context) {
    if (_isPlayingVideo && _youtubeController != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: YoutubePlayer(
            controller: _youtubeController!,
            showVideoProgressIndicator: true,
            progressIndicatorColor: AppColors.neonLime,
            progressColors: const ProgressBarColors(
              playedColor: AppColors.neonLime,
              handleColor: AppColors.neonLime,
            ),
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: widget.exercise.imageUrl.isNotEmpty
                ? Image.network(
                    widget.exercise.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                  )
                : _buildPlaceholder(),
          ),
        ),
        if (_youtubeController != null)
          Positioned(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isPlayingVideo = true;
                });
                _youtubeController?.play();
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.neonLime,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.neonLime.withValues(alpha: 0.4),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.onNeonLime,
                  size: 36,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceElevated,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.fitness_center_rounded, color: AppColors.textMuted, size: 48),
            SizedBox(height: 8),
            Text(
              'GymLearn Guide',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(int stepNumber, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.neonLime,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: AppColors.onNeonLime,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyTipsCard(BuildContext context, List<String> tips) {
    final effectiveTips = tips.isNotEmpty
        ? tips
        : [
            'Maintain a neutral spine throughout the entire range of motion.',
            'Breathe rhythmically; exhale on exertion and avoid holding your breath.',
            'Never sacrifice proper form to lift heavier weight.',
          ];

    return Card(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.warning.withValues(alpha: 0.4), width: 1.0),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false,
          leading: const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 24),
          title: const Text(
            'Safety & Form Tips',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: effectiveTips
              .map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(color: AppColors.warning, fontSize: 16),
                      ),
                      Expanded(
                        child: Text(
                          tip,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
