import 'package:flutter/material.dart';

/// Minimal capsule progress for onboarding: track + animated [ColorScheme.primary] fill.
class CreateUserStepIndicator extends StatefulWidget {
  const CreateUserStepIndicator({
    super.key,
    required this.stepIndex,
    required this.stepCount,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 0),
  });

  final int stepIndex;
  final int stepCount;

  /// Outer padding (e.g. zero when placed in an [AppBar] row next to a leading control).
  final EdgeInsetsGeometry padding;

  @override
  State<CreateUserStepIndicator> createState() =>
      _CreateUserStepIndicatorState();
}

class _CreateUserStepIndicatorState extends State<CreateUserStepIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _fillController;
  late Animation<double> _fillCurve;

  double _fillBegin = 0;
  double _fillEnd = 0;

  @override
  void initState() {
    super.initState();
    _fillEnd = _targetFraction;
    _fillBegin = _fillEnd;

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fillCurve = CurvedAnimation(
      parent: _fillController,
      curve: Curves.easeOutCubic,
    );
    _fillController.addListener(() {
      if (mounted) setState(() {});
    });

    _fillController.value = 1;
  }

  double get _targetFraction {
    final n = widget.stepCount;
    if (n <= 0) return 0;
    return (widget.stepIndex + 1).clamp(1, n) / n;
  }

  @override
  void didUpdateWidget(covariant CreateUserStepIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepIndex != widget.stepIndex ||
        oldWidget.stepCount != widget.stepCount) {
      final t = _fillCurve.value.clamp(0.0, 1.0);
      _fillBegin = _fillBegin + (_fillEnd - _fillBegin) * t;
      _fillEnd = _targetFraction;
      _fillController.forward(from: 0);
    }
  }

  double get _animatedFill {
    final t = _fillCurve.value.clamp(0.0, 1.0);
    return _fillBegin + (_fillEnd - _fillBegin) * t;
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  static const double _barHeight = 6;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: widget.padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final fillW = (w * _animatedFill).clamp(0.0, w);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: cs.surfaceContainerHigh,
                ),
                child: const SizedBox(height: _barHeight, width: double.infinity),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: fillW,
                    height: _barHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
