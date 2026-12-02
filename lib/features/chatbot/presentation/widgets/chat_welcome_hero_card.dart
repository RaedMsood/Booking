import 'dart:math' as math;
import 'package:booking/core/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import 'chat_mazaj_wordmark.dart';

/// بطاقة الترحيب الزجاجية بأسلوب Guru AI:
/// تضع شعار «مزاج» ووصفه مباشرة بجانب الروبوت ثلاثي الأبعاد بحقيبته
/// وفوق البطاقة دون فراغ علوي زائد.
class ChatWelcomeHeroCard extends StatefulWidget {
  const ChatWelcomeHeroCard({super.key});

  @override
  State<ChatWelcomeHeroCard> createState() => _ChatWelcomeHeroCardState();
}

class _ChatWelcomeHeroCardState extends State<ChatWelcomeHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  String _resolveTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'صباح الخير، أهلاً بك';
    }
    if (hour >= 12 && hour < 17) {
      return 'طاب يومك، أهلاً بك';
    }
    return 'مساء النور، أهلاً بك';
  }

  @override
  Widget build(BuildContext context) {
    final robotWidth = 102.w;
    final robotHeight = 126.h;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // شعار «مزاج» ووصفه مباشرة بجانب الروبوت في نفس النطاق البصري
              Padding(
                padding: EdgeInsets.only(right: 4.w, left: robotWidth + 10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ChatMazajWordmark(isCompact: false),
                    SizedBox(height: 5.h),
                    AutoSizeTextWidget(
                      text: 'رفيقك الذكي لاختيار إقامتك',
                      maxLines: 1,
                      fontSize: 11.2.sp,
                      fontWeight: FontWeight.w500,
                      colorText: const Color(0xFF64748B),
                      minFontSize: 9.5,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // البطاقة الزجاجية للترحيب مباشرة تحت شعار مزاج
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24.r),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFF0F7FF),
                      Color(0xFFE3F0FF),
                    ],
                    stops: [0.0, 0.58, 1.0],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.92),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: robotWidth * 0.96),
                      child: AutoSizeTextWidget(
                        text: _resolveTimeGreeting(),
                        maxLines: 1,
                        fontSize: 11.8.sp,
                        fontWeight: FontWeight.w600,
                        colorText: AppColors.primaryColor,
                        minFontSize: 9.5,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    AutoSizeTextWidget(
                      text: 'وين مزاجك اليوم؟',
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      colorText: const Color(0xFF17223B),
                      maxLines: 1,
                    ),
                    SizedBox(height: 7.h),
                    AutoSizeTextWidget(
                      text:
                          'أنا هنا لمساعدتك في اختيار أفضل الفنادق والشاليهات في اليمن بما يتناسب مع ميزانيتك ومزاجك وعائلتك.',
                      fontSize: 11.8.sp,
                      colorText: const Color(0xFF53617A),
                      fontWeight: FontWeight.w400,
                      maxLines: 4,
                      minFontSize: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ظل تلامس خفيف أسفل عجلات الحقيبة يثبت الروبوت بصرياً على سطح البطاقة
          Positioned(
            top: robotHeight - 6.h,
            left: 10.w,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _floatController,
                builder: (context, _) {
                  final lift = math.sin(_floatController.value * math.pi);
                  final scale = 1.0 - (lift * 0.12);
                  final alpha = 0.16 - (lift * 0.05);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: robotWidth * 0.48,
                      height: 9.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF0033A8).withValues(alpha: alpha),
                            const Color(0xFF0033A8).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // الروبوت ثلاثي الأبعاد بحقيبته بمحاذاة شعار «مزاج» ومتداخلاً مع البطاقة
          Positioned(
            top: 0,
            left: 6.w,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _floatController,
                child: Image.asset(
                  AppImages.mazajiRobotTravel,
                  width: robotWidth,
                  height: robotHeight,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                builder: (context, child) {
                  final dy = math.sin(_floatController.value * math.pi) * -4.5;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: child,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
