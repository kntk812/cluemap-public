import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Success feedback after onboarding finalize: pulse rings, check icon, then message.
/// Calls [onFinished] after the animation (plus a short hold) so the host can pop the route.
class CreateUserCompleteCelebration extends StatefulWidget {
  const CreateUserCompleteCelebration({
    super.key,
    required this.message,
    required this.onFinished,
  });

  final String message;
  final VoidCallback onFinished;

  @override
  State<CreateUserCompleteCelebration> createState() =>
      _CreateUserCompleteCelebrationState();
}

class _CreateUserCompleteCelebrationState extends State<CreateUserCompleteCelebration>
    with SingleTickerProviderStateMixin {
  static const Duration _holdAfterAnimation = Duration(milliseconds: 420);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 980),
  );

  late final Animation<double> _ring1 = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.58, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _ring2 = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 0.68, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _iconScale = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.44, curve: Curves.easeOutBack),
    ),
  );

  late final Animation<double> _iconOpacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    ),
  );

  late final Animation<double> _textOpacity = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.78, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<Offset> _textSlide = Tween<Offset>(
    begin: const Offset(0, 0.14),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.82, curve: Curves.easeOutCubic),
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    Future<void>.delayed(_holdAfterAnimation, () {
      if (!mounted) return;
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return SizedBox(
              height: 112,
              width: 112,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  _PulseRing(progress: _ring1.value, color: primary),
                  _PulseRing(progress: _ring2.value, color: primary),
                  Opacity(
                    opacity: _iconOpacity.value.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: _iconScale.value.clamp(0.0, 1.0),
                      child: ExcludeSemantics(
                        child: Icon(
                          Symbols.check_circle_rounded,
                          size: 76,
                          color: primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        SlideTransition(
          position: _textSlide,
          child: FadeTransition(
            opacity: _textOpacity,
            child: Text(
              widget.message,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();
    final scale = 0.42 + progress * 1.02;
    final opacity = ((1 - progress) * 0.5).clamp(0.0, 1.0);
    final borderColor = color.withValues(alpha: (0.35 + (1 - progress) * 0.35).clamp(0.0, 1.0));
    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity,
        child: SizedBox(
          width: 80,
          height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
