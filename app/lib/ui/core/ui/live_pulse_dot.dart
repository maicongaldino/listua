import 'package:flutter/material.dart';
import '../themes/atlantic_colors.dart';
import '../themes/atlantic_motion.dart';

/// Ponto pulsante de presença colaborativa ao vivo (respeita movimento reduzido).
class LivePulseDot extends StatefulWidget {
  const LivePulseDot({
    super.key,
    this.size = 9,
    this.reducedMotion = false,
  });

  final double size;
  final bool reducedMotion;

  @override
  State<LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<LivePulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = AtlanticMotion.isReduced(context, userPrefersReduced: widget.reducedMotion);
    if (reduced) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LivePulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduced = AtlanticMotion.isReduced(context, userPrefersReduced: widget.reducedMotion);
    if (reduced) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.atlantic.progress;
    return SizedBox(
      width: widget.size * 2,
      height: widget.size * 2,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          final scale = 1.0 + (_controller.value * 1.1);
          final opacity = (1.0 - _controller.value).clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              if (_controller.isAnimating)
                Transform.scale(
                  scale: scale,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: opacity * 0.45),
                    ),
                  ),
                ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              ),
            ],
          );
        },
      ),
    );
  }
}
