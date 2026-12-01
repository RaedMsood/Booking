import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_colors.dart';
import 'mazaji_robot_controller.dart';
import 'mazaji_robot_painter.dart';

/// بطاقة لافتة عائمة وعصا معدنية مستقيمة متصلة يمسكها روبوت مزاجي
/// بيده اليمنى مباشرة دون انقصاص عند حافة الدائرة.
class MazajiRobotSignboardFollower extends StatefulWidget {
  final LayerLink robotLayerLink;
  final MazajiRobotController controller;
  final double robotDiameter;
  final VoidCallback onSignboardTap;

  const MazajiRobotSignboardFollower({
    super.key,
    required this.robotLayerLink,
    required this.controller,
    required this.robotDiameter,
    required this.onSignboardTap,
  });

  @override
  State<MazajiRobotSignboardFollower> createState() =>
      _MazajiRobotSignboardFollowerState();
}

class _MazajiRobotSignboardFollowerState
    extends State<MazajiRobotSignboardFollower> {
  late bool _isVisible;

  @override
  void initState() {
    super.initState();
    _isVisible = widget.controller.signProgressNotifier.value > 0.05;
    widget.controller.signProgressNotifier.addListener(_onProgressChanged);
  }

  @override
  void didUpdateWidget(covariant MazajiRobotSignboardFollower oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.signProgressNotifier
          .removeListener(_onProgressChanged);
      _isVisible = widget.controller.signProgressNotifier.value > 0.05;
      widget.controller.signProgressNotifier.addListener(_onProgressChanged);
    }
  }

  void _onProgressChanged() {
    final nextVisible = widget.controller.signProgressNotifier.value > 0.05;
    if (nextVisible != _isVisible && mounted) {
      setState(() {
        _isVisible = nextVisible;
      });
    }
  }

  @override
  void dispose() {
    widget.controller.signProgressNotifier.removeListener(_onProgressChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) {
      return const SizedBox.shrink();
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final robotDiameter = widget.robotDiameter;
    final handX = robotDiameter * MazajiRobotPainter.handXNorm;
    final handCenterFromBottom =
        (1.0 - MazajiRobotPainter.handYNorm) * robotDiameter;
    const poleWidth = 3.0;
    final cardWidth =
        math.min((196.w).clamp(150.0, 236.0), screenWidth * 0.72).toDouble();
    final gapAboveOrb = robotDiameter * 0.22;
    final cardHeadroom = math.max(76.0, robotDiameter * 1.25);

    return MediaQuery.withClampedTextScaling(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.18,
      child: CompositedTransformFollower(
        link: widget.robotLayerLink,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomLeft,
        followerAnchor: Alignment.bottomLeft,
        offset: Offset.zero,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: widget.controller,
            builder: (context, _) {
              final staticCard = _SignboardCard(
                width: cardWidth,
                message: widget.controller.currentSignboardMessage,
                onTap: widget.onSignboardTap,
                onDismiss: widget.controller.dismissSignboard,
              );

              return AnimatedBuilder(
                animation: Listenable.merge([
                  widget.controller.signProgressNotifier,
                  widget.controller.floatSineNotifier,
                ]),
                child: staticCard,
                builder: (context, cardChild) {
                  final rawT = widget.controller.signProgressNotifier.value
                      .clamp(0.0, 1.0);
                  if (rawT <= 0.05) {
                    return const SizedBox.shrink();
                  }

                  final bobLift = -MazajiRobotPainter.computeFloatDy(
                    robotDiameter,
                    widget.controller.floatSineNotifier.value,
                    isSleepy: widget.controller.mood == MazajiRobotMood.sleepy,
                  );

                  final fistY = handCenterFromBottom + bobLift;
                  final poleBottom =
                      (fistY - (robotDiameter * 0.048)).clamp(0.0, robotDiameter);
                  final targetCardBottom =
                      robotDiameter + gapAboveOrb + bobLift;
                  final fullPoleHeight = (targetCardBottom - poleBottom + 3.0)
                      .clamp(0.0, robotDiameter * 2.2);

                  // تأخير خروج العصا قليلاً حتى تقترب الذراع من زاوية الإمساك.
                  final poleGrowT = ((rawT - 0.14) / 0.86).clamp(0.0, 1.0);
                  final currentPoleHeight = fullPoleHeight * poleGrowT;
                  final currentCardBottom =
                      poleBottom + currentPoleHeight - 3.0;

                  final cardScale = poleGrowT;
                  final cardOpacity = (poleGrowT * 1.4).clamp(0.0, 1.0);
                  final gripOpacity = ((rawT - 0.22) / 0.35).clamp(0.0, 1.0);

                  return SizedBox(
                    width: cardWidth,
                    height: currentCardBottom + cardHeadroom,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // عصا عمودية واحدة متصلة من قبضة الروبوت مباشرة إلى
                        // اللافتة فوق الدائرة.
                        if (currentPoleHeight > 1.0)
                          Positioned(
                            left: handX - poleWidth * 0.5,
                            bottom: poleBottom,
                            child: Opacity(
                              opacity: cardOpacity,
                              child: Container(
                                width: poleWidth,
                                height: currentPoleHeight,
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(poleWidth),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1D74FF),
                                      Color(0xFF8BE0FF),
                                      Color(0xFF0E5AE8),
                                      Color(0xFF002E9A),
                                    ],
                                    stops: [0.0, 0.32, 0.68, 1.0],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryColor
                                          .withValues(alpha: 0.24),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // قبضة أصابع ثلاثية الأبعاد فوق العصا لتظهر يد الروبوت
                        // وهي تمسك بالعصا فعلياً.
                        if (gripOpacity > 0.02)
                          Positioned(
                            left: handX - (robotDiameter * 0.024),
                            bottom: fistY - (robotDiameter * 0.024),
                            child: Opacity(
                              opacity: gripOpacity,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(3, (i) {
                                  return Container(
                                    width: robotDiameter * 0.048,
                                    height: robotDiameter * 0.013,
                                    margin: EdgeInsets.only(
                                      bottom: i < 2 ? robotDiameter * 0.003 : 0,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          robotDiameter * 0.01),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF69C6FF),
                                          Color(0xFF0E63FF),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),

                        // بطاقة اللافتة المثبتة فوق الدائرة (يعاد استخدامها كـ child ثابت)
                        Positioned(
                          left: 0,
                          bottom: currentCardBottom.clamp(
                            0.0,
                            robotDiameter * 2.4,
                          ),
                          child: Opacity(
                            opacity: cardOpacity,
                            child: Transform.scale(
                              scale: 0.72 + (0.28 * cardScale),
                              alignment: const Alignment(-0.35, 1.0),
                              child: cardChild,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SignboardCard extends StatelessWidget {
  final double width;
  final String message;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _SignboardCard({
    required this.width,
    required this.message,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final badgeSize = (width * 0.122).clamp(22.0, 28.0);
    final fontSize = (width * 0.050).clamp(9.2, 11.4);
    final closeSize = (width * 0.068).clamp(12.5, 15.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: const Color(0xFF63C4FF).withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // أيقونة شرارة الذكاء الاصطناعي المضيئة
                Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF39B8FF), AppColors.primaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.25),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    size: badgeSize * 0.54,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8.0),
                // نص الرسالة
                Expanded(
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'ReadexPro',
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mainColorFont,
                      height: 1.32,
                    ),
                  ),
                ),
                const SizedBox(width: 4.0),
                // زر الإغلاق السريع
                GestureDetector(
                  onTap: onDismiss,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(3.0),
                    child: Icon(
                      Icons.close_rounded,
                      size: closeSize,
                      color: AppColors.fontColor2,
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
}
