import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/mazaji_robot/mazaji_robot_controller.dart';
import '../../../../core/widgets/mazaji_robot/mazaji_robot_painter.dart';

/// نسخة مصغّرة وحيّة من روبوت مزاجي للاستخدام داخل شاشة المحادثة
/// (الهيدر، زاوية بطاقة الرد، ومؤشر التفكير).
class ChatMazajiAvatar extends StatefulWidget {
  final double size;
  final bool isThinking;
  final bool hasError;
  final bool showBorderRing;

  const ChatMazajiAvatar({
    super.key,
    this.size = 38,
    this.isThinking = false,
    this.hasError = false,
    this.showBorderRing = true,
  });

  @override
  State<ChatMazajiAvatar> createState() => _ChatMazajiAvatarState();
}

class _ChatMazajiAvatarState extends State<ChatMazajiAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _blinkController;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );

    _scheduleBlink();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    final delay = 2600 + math.Random().nextInt(2200);
    _blinkTimer = Timer(Duration(milliseconds: delay), () async {
      if (!mounted) return;
      if (!widget.hasError) {
        await _blinkController.forward();
        if (mounted) {
          await _blinkController.reverse();
        }
      }
      if (mounted) {
        _scheduleBlink();
      }
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _floatController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    if (widget.hasError) {
      return Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [AppColors.dangerColor, const Color(0xFFFF7A59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: widget.showBorderRing
              ? Border.all(color: Colors.white, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: AppColors.dangerColor.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          Icons.error_outline_rounded,
          size: s * 0.52,
          color: Colors.white,
        ),
      );
    }

    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.98,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFE6F1FF),
            Color(0xFFC4DEFF),
          ],
          stops: [0.0, 0.58, 1.0],
        ),
        border: widget.showBorderRing
            ? Border.all(color: Colors.white, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: AnimatedBuilder(
          animation: Listenable.merge([_floatController, _blinkController]),
          builder: (context, _) {
            final sine = math.sin(_floatController.value * math.pi - math.pi / 2);
            final dy = MazajiRobotPainter.computeFloatDy(s, sine * 0.5);
            return Transform.translate(
              offset: Offset(0, dy),
              child: CustomPaint(
                size: Size(s, s),
                painter: MazajiRobotPainter(
                  mood: widget.isThinking
                      ? MazajiRobotMood.curious
                      : MazajiRobotMood.idleHappy,
                  eyeOffset: widget.isThinking
                      ? const Offset(0.32, -0.15)
                      : Offset.zero,
                  headTilt: widget.isThinking ? 0.06 : 0.0,
                  waveRaise: 0.0,
                  waveAngle: 0.0,
                  signProgress: 0.0,
                  blinkFactor: _blinkController.value,
                  glowPulse: 0.6 + (_floatController.value * 0.35),
                  drawGroundShadow: false,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
