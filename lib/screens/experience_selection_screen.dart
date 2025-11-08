import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/progress_indicator_widget.dart';
import 'question_screen.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({super.key});

  @override
  ConsumerState<ExperienceSelectionScreen> createState() =>
      _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState
    extends ConsumerState<ExperienceSelectionScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _descriptionController = TextEditingController();
  final int maxCharacters = 250;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experiencesProvider);
    final selectedState = ref.watch(selectedExperiencesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Diagonal lines background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: DiagonalLinesPainter(),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(context),

                // Content
                Expanded(
                  child: experiencesAsync.when(
                    data: (experiences) => _buildContent(
                      context,
                      experiences,
                      selectedState,
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF9196FF),
                      ),
                    ),
                    error: (error, stack) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.white54,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Failed to load experiences',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              ref.invalidate(experiencesProvider);
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Flexible(
            child: ProgressIndicatorWidget(currentStep: 1, totalSteps: 6),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Experience> experiences,
    SelectedExperiencesState selectedState,
  ) {
    // Sort experiences: selected ones first, then unselected
    final sortedExperiences = List<Experience>.from(experiences);
    sortedExperiences.sort((a, b) {
      final aSelected = selectedState.selectedIds.contains(a.id);
      final bSelected = selectedState.selectedIds.contains(b.id);

      if (aSelected && !bSelected) return -1;
      if (!aSelected && bSelected) return 1;

      // Maintain original order for items in the same group
      return experiences.indexOf(a).compareTo(experiences.indexOf(b));
    });

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 180),

                // Question number
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '01',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.16),
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ),

                // Question title
                const SizedBox(height: 4),
                const Text(
                  'What kind of hotspots do you want to host?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.33,
                    letterSpacing: -0.48,
                  ),
                ),

                const SizedBox(height: 24),

                // Experience cards horizontal scroll with animation
                SizedBox(
                  height: 96,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: ListView.builder(
                      key: ValueKey(selectedState.selectedIds.toString()),
                      scrollDirection: Axis.horizontal,
                      itemCount: sortedExperiences.length,
                      itemBuilder: (context, index) {
                        final experience = sortedExperiences[index];
                        final isSelected =
                            selectedState.selectedIds.contains(experience.id);
                        final originalIndex = experiences.indexOf(experience);

                        return TweenAnimationBuilder<double>(
                          key: ValueKey(experience.id),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0.0, end: 1.0),
                          builder: (context, value, child) {
                            // Slide in from right for newly selected items
                            final slideOffset = isSelected
                                ? Offset(1 - value, 0) * 0.3
                                : Offset.zero;

                            return Transform.translate(
                              offset: slideOffset * 100,
                              child: Opacity(
                                opacity: value,
                                child: child,
                              ),
                            );
                          },
                          child: GestureDetector(
                            onTap: () {
                              ref
                                  .read(selectedExperiencesProvider.notifier)
                                  .toggleExperience(experience.id);
                            },
                            child: _buildExperienceCard(
                              experience: experience,
                              isSelected: isSelected,
                              rotation: _getCardRotation(originalIndex),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Description text field
                _buildDescriptionField(selectedState),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // Next button at the bottom
        _buildBottomButton(context, selectedState),
      ],
    );
  }

  double _getCardRotation(int index) {
    // Alternate between slight rotations for visual interest
    final rotations = [357.0, 3.0, 0.0, 357.0, 0.0];
    if (index < rotations.length) {
      return rotations[index] * (math.pi / 180);
    }
    return 0.0;
  }

  Widget _buildExperienceCard({
    required Experience experience,
    required bool isSelected,
    required double rotation,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Transform.rotate(
        angle: rotation,
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipPath(
            clipper: TornPaperClipper(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background image
                ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    isSelected ? Colors.transparent : Colors.grey,
                    isSelected ? BlendMode.dst : BlendMode.saturation,
                  ),
                  child: Image.network(
                    experience.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade800,
                        child: const Icon(
                          Icons.image_not_supported,
                          color: Colors.white54,
                        ),
                      );
                    },
                  ),
                ),

                // Paper texture overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.transparent,
                        Colors.black.withOpacity(0.1),
                      ],
                    ),
                  ),
                ),

                // Torn edge highlight
                CustomPaint(
                  painter: TornEdgePainter(),
                ),

                // Selection overlay with gradient
                if (isSelected)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF9196FF),
                        width: 3,
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF9196FF).withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDescriptionField(SelectedExperiencesState selectedState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A), // Dark grey instead of transparent
        borderRadius: BorderRadius.circular(8),
        border: _descriptionController.text.isNotEmpty
            ? Border.all(color: const Color(0xFF9196FF))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: _descriptionController,
            maxLength: maxCharacters,
            maxLines: 3,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              height: 1.5,
            ),
            decoration: InputDecoration(
              hintText: '/ Describe your perfect hotspot',
              hintStyle: TextStyle(
                fontSize: 20,
                color: Colors.white.withOpacity(0.16),
                fontWeight: FontWeight.w400,
                height: 1.4,
                letterSpacing: -0.2,
              ),
              border: InputBorder.none,
              counterText: '',
            ),
            onChanged: (text) {
              ref
                  .read(selectedExperiencesProvider.notifier)
                  .updateDescription(text);
              setState(() {});
            },
          ),
          if (_descriptionController.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${_descriptionController.text.length}/$maxCharacters',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.32),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomButton(
    BuildContext context,
    SelectedExperiencesState selectedState,
  ) {
    final isEnabled = selectedState.selectedIds.isNotEmpty &&
        selectedState.description.trim().isNotEmpty;

    // Control animation based on enabled state
    if (isEnabled) {
      _fadeController.forward();
    } else {
      _fadeController.reverse();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: InkWell(
        onTap: isEnabled
            ? () {
                // Log state
                print('Selected Experience IDs: ${selectedState.selectedIds}');
                print('Description: ${selectedState.description}');

                // Navigate to question screen with modern slide animation
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const QuestionScreen(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.easeInOutCubic;

                      var tween = Tween(begin: begin, end: end)
                          .chain(CurveTween(curve: curve));
                      var offsetAnimation = animation.drive(tween);

                      var fadeTween = Tween(begin: 0.0, end: 1.0)
                          .chain(CurveTween(curve: curve));
                      var fadeAnimation = animation.drive(fadeTween);

                      return SlideTransition(
                        position: offsetAnimation,
                        child: FadeTransition(
                          opacity: fadeAnimation,
                          child: child,
                        ),
                      );
                    },
                    transitionDuration: const Duration(milliseconds: 500),
                  ),
                );
              }
            : null,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isEnabled
                      ? Colors.transparent
                      : Colors.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
              foregroundDecoration: isEnabled
                  ? BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.grey.withOpacity(0.3 * _fadeAnimation.value),
                          Colors.grey.withOpacity(0.15 * _fadeAnimation.value),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: child,
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Next',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color:
                      isEnabled ? Colors.white : Colors.white.withOpacity(0.3),
                  height: 1.25,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward,
                color: isEnabled ? Colors.white : Colors.white.withOpacity(0.3),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for diagonal lines background
class DiagonalLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 40.0; // Space between diagonal lines
    const waveAmplitude = 3.0; // Wave height
    const waveFrequency = 0.02; // Wave frequency

    // Draw diagonal wavy lines from top-left to bottom-right with fade effect
    for (double i = -size.height; i < size.width; i += spacing) {
      final path = Path();

      // Start point
      path.moveTo(i, 0);

      // Draw wavy line along diagonal
      for (double y = 0; y <= size.height; y += 5) {
        final x = i + y;
        final wave = waveAmplitude * math.sin(y * waveFrequency);
        path.lineTo(x + wave, y);
      }

      // Create gradient from top to bottom (fade out as it goes down)
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.06), // More visible at top
          Colors.white.withOpacity(0.04), // Slightly visible in middle
          Colors.white.withOpacity(0.01), // Very faint at bottom
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      final paint = Paint()
        ..shader =
            gradient.createShader(Rect.fromLTWH(i, 0, size.height, size.height))
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom clipper for torn paper edge effect
class TornPaperClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final random = math.Random(42); // Fixed seed for consistent tears

    // Start from top-left
    path.moveTo(0, 0);

    // Top edge with tears
    double x = 0;
    while (x < size.width) {
      final tearDepth = random.nextDouble() * 3 + 1;
      final tearWidth = random.nextDouble() * 8 + 4;
      path.lineTo(x, tearDepth);
      x += tearWidth;
    }
    path.lineTo(size.width, 0);

    // Right edge with tears
    double y = 0;
    while (y < size.height) {
      final tearDepth = random.nextDouble() * 3 + 1;
      final tearWidth = random.nextDouble() * 8 + 4;
      path.lineTo(size.width - tearDepth, y);
      y += tearWidth;
    }
    path.lineTo(size.width, size.height);

    // Bottom edge with tears (reverse)
    x = size.width;
    while (x > 0) {
      final tearDepth = random.nextDouble() * 3 + 1;
      final tearWidth = random.nextDouble() * 8 + 4;
      path.lineTo(x, size.height - tearDepth);
      x -= tearWidth;
    }
    path.lineTo(0, size.height);

    // Left edge with tears (reverse)
    y = size.height;
    while (y > 0) {
      final tearDepth = random.nextDouble() * 3 + 1;
      final tearWidth = random.nextDouble() * 8 + 4;
      path.lineTo(tearDepth, y);
      y -= tearWidth;
    }
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// Custom painter for torn edge highlight effect
class TornEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final random = math.Random(42);
    final path = Path();

    // Draw rough edge highlights
    path.moveTo(0, 0);

    double x = 0;
    while (x < size.width) {
      final tearDepth = random.nextDouble() * 3 + 1;
      final tearWidth = random.nextDouble() * 8 + 4;
      path.lineTo(x, tearDepth);
      x += tearWidth;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Keep old classes for reference but not used
class PerforatedEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const holeSize = 4.0;
    const spacing = 8.0;

    // Top edge
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawCircle(Offset(x, 2), holeSize / 2, paint);
    }

    // Bottom edge
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawCircle(Offset(x, size.height - 2), holeSize / 2, paint);
    }

    // Left edge
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawCircle(Offset(2, y), holeSize / 2, paint);
    }

    // Right edge
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawCircle(Offset(size.width - 2, y), holeSize / 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom clipper for cutout corner design
class CutoutCornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    const cutoutSize = 12.0;

    // Start from top-left after cutout
    path.moveTo(cutoutSize, 0);

    // Top edge
    path.lineTo(size.width - cutoutSize, 0);

    // Top-right cutout (diagonal)
    path.lineTo(size.width, cutoutSize);

    // Right edge
    path.lineTo(size.width, size.height - cutoutSize);

    // Bottom-right cutout (diagonal)
    path.lineTo(size.width - cutoutSize, size.height);

    // Bottom edge
    path.lineTo(cutoutSize, size.height);

    // Bottom-left cutout (diagonal)
    path.lineTo(0, size.height - cutoutSize);

    // Left edge
    path.lineTo(0, cutoutSize);

    // Top-left cutout (diagonal)
    path.lineTo(cutoutSize, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
