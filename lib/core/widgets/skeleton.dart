import 'package:material_ui/material_ui.dart';

/// Grey outlines of a page's layout, shown while it loads, so content
/// arrives without the page jumping. Pulses gently unless the system asks
/// for reduced motion.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child, this.label});

  final Widget child;

  /// Announced to screen readers instead of the grey boxes.
  final String? label;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    upperBound: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 0.7;
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    excludeSemantics: true,
    child: FadeTransition(opacity: _pulse, child: widget.child),
  );
}

/// One grey block of a skeleton.
class Bone extends StatelessWidget {
  const Bone({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 6,
    this.aspectRatio,
  });

  final double? width;
  final double height;
  final double radius;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (aspectRatio != null) {
      return AspectRatio(aspectRatio: aspectRatio!, child: box);
    }
    return SizedBox(width: width, height: height, child: box);
  }
}

/// Skeleton matching the article page: category, title, meta, summary,
/// picture and the first section.
class ArticleSkeleton extends StatelessWidget {
  const ArticleSkeleton({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) => Skeleton(
    label: label,
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Bone(width: 90, height: 12),
          SizedBox(height: 12),
          Bone(width: 260, height: 30, radius: 8),
          SizedBox(height: 16),
          Bone(width: 120, height: 12),
          SizedBox(height: 24),
          Bone(height: 18),
          SizedBox(height: 8),
          Bone(height: 18),
          SizedBox(height: 8),
          Bone(width: 200, height: 18),
          SizedBox(height: 24),
          Bone(aspectRatio: 4 / 3, radius: 20),
          SizedBox(height: 28),
          Bone(width: 180, height: 22),
          SizedBox(height: 12),
          Bone(height: 15),
          SizedBox(height: 8),
          Bone(height: 15),
          SizedBox(height: 8),
          Bone(width: 240, height: 15),
        ],
      ),
    ),
  );
}

/// Skeleton for a list of article rows.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 6, this.label});
  final int rows;
  final String? label;

  @override
  Widget build(BuildContext context) => Skeleton(
    label: label,
    child: ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const Row(
        children: [
          Bone(width: 56, height: 56, radius: 14),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Bone(width: 160, height: 16),
                SizedBox(height: 8),
                Bone(height: 12),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
