import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class BreathingGradient extends StatefulWidget {
  final bool isPlaying;
  final Widget child;

  const BreathingGradient({
    super.key,
    required this.isPlaying,
    required this.child,
  });

  @override
  State<BreathingGradient> createState() => _BreathingGradientState();
}

class _BreathingGradientState extends State<BreathingGradient>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4500),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.isPlaying) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(BreathingGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final t = _animation.value;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.8 + (t * 0.4),
              colors: [
                Color.lerp(
                  const Color(0xFF1A2035),
                  const Color(0xFF0D1528),
                  t,
                )!,
                Color.lerp(
                  AppColors.background,
                  const Color(0xFF080D18),
                  t,
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              // Soft glow ring
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 240 + (t * 60),
                  height: 240 + (t * 60),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.06 + (t * 0.04)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Inner glow
              Center(
                child: Container(
                  width: 120 + (t * 40),
                  height: 120 + (t * 40),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.08 + (t * 0.06)),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              widget.child,
            ],
          ),
        );
      },
    );
  }
}
