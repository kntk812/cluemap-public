import 'package:flutter/material.dart';

double _stepSectionGap(double viewportHeight) =>
    (viewportHeight * 0.085).clamp(24.0, 72.0);

/// Onboarding step shell: chat-style title bubble, then [child], with staggered
/// fade + slide-in (title first, then content).
class CreateStepWidget extends StatefulWidget {
  const CreateStepWidget({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    required this.isActive,
    required this.animateEntrance,
  });

  final String title;
  final Widget child;

  /// Placed below [child] inside the step scroll view (e.g. primary / secondary actions).
  final Widget? footer;

  /// True only while this step is the current [PageView] page **and** the page
  /// transition has finished — avoids running the entrance animation while the
  /// page is off-screen or pre-built.
  final bool isActive;

  /// When [isActive] becomes true: if true, play fade/slide; if false (e.g. user
  /// navigated back), show content immediately at end state.
  final bool animateEntrance;

  @override
  State<CreateStepWidget> createState() => _CreateStepWidgetState();
}

class _CreateStepWidgetState extends State<CreateStepWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _childOpacity;
  late final Animation<Offset> _childSlide;

  static const Duration _totalDuration = Duration(milliseconds: 880);

  /// Title completes; brief gap; then child runs (see intervals below).
  static const double _titleEnd = 0.38;
  static const double _childStart = 0.44;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _totalDuration);

    const curve = Curves.easeOutCubic;

    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, _titleEnd, curve: curve),
      ),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, _titleEnd, curve: curve),
      ),
    );

    _childOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(_childStart, 1.0, curve: curve),
      ),
    );
    _childSlide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(_childStart, 1.0, curve: curve),
      ),
    );

    if (widget.isActive) {
      if (widget.animateEntrance) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.isActive && widget.animateEntrance) {
            _controller.forward(from: 0);
          }
        });
      } else {
        _controller.value = 1.0;
      }
    }
  }

  @override
  void didUpdateWidget(covariant CreateStepWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      if (widget.animateEntrance) {
        _controller.forward(from: 0);
      } else {
        _controller.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final viewSize = MediaQuery.sizeOf(context);
    final maxBubbleWidth = viewSize.width * 0.88;
    final sectionGap = _stepSectionGap(viewSize.height);

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeTransition(
            opacity: _titleOpacity,
            child: SlideTransition(
              position: _titleSlide,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHigh,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                      bottomLeft: Radius.circular(4),
                    ),
                  ),
                  child: Text(widget.title, style: theme.textTheme.bodyLarge),
                ),
              ),
            ),
          ),
          SizedBox(height: sectionGap),
          Expanded(
            child: FadeTransition(
              opacity: _childOpacity,
              child: SlideTransition(
                position: _childSlide,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.child,
                      if (widget.footer != null) ...[
                        SizedBox(height: sectionGap),
                        widget.footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
