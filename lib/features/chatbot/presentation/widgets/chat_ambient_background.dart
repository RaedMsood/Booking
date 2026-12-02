import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// خلفية ضوئية ناعمة بتدرّج سماوي خفيف في الأعلى تمنح شاشة الشات عمقاً وهدوءاً بصرياً.
class ChatAmbientBackground extends StatelessWidget {
  const ChatAmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          const Positioned.fill(
            child: ColoredBox(color: Color(0xFFF6F9FF)),
          ),
          Positioned(
            top: -90,
            left: -60,
            right: -60,
            height: 360,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.35),
                  radius: 1.05,
                  colors: [
                    const Color(0xFF4CF2FF).withValues(alpha: 0.16),
                    AppColors.primaryColor.withValues(alpha: 0.08),
                    const Color(0xFFF6F9FF).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
