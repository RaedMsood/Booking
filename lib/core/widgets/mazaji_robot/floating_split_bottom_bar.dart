import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_colors.dart';
import '../bottomNavbar/design_for_bottom_navigation_bar_widget.dart';
import 'mazaji_robot_controller.dart';
import 'mazaji_robot_widget.dart';

/// بيانات عنصر التبويب داخل شريط التنقل العائم [FloatingSplitBottomBar].
class FloatingNavTabItem {
  final String icon;
  final String activeIcon;
  final String label;

  const FloatingNavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// شريط تنقل سفلي عائم ومقسوم: كبسولة بيضاء تضم التبويبات الأربع مع نصوصها
/// وبجانبها زر دائري مستقل يحتضن روبوت مزاجي الحي.
class FloatingSplitBottomBar extends StatelessWidget {
  final List<FloatingNavTabItem> items;
  final int activeIndex;
  final ValueChanged<int> onTabSelected;
  final MazajiRobotController robotController;
  final VoidCallback onRobotTap;
  final LayerLink? robotLayerLink;

  const FloatingSplitBottomBar({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onTabSelected,
    required this.robotController,
    required this.onRobotTap,
    this.robotLayerLink,
  });

  /// يحدّد قطر دائرة الروبوت بشكل متسق عبر أحجام الشاشات لضمان تطابق تموضع اللافتة.
  static double resolveRobotDiameter(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return isTablet ? 70.0 : (64.r).clamp(54.0, 72.0);
  }

  /// إجمالي ارتفاع الشريط السفلي من أسفل الشاشة
  /// (12 أعلى + قطر الدائرة + 10 أسفل + هامش النظام السفلي).
  static double resolveDockHeight(BuildContext context) {
    return 22.0 +
        resolveRobotDiameter(context) +
        MediaQuery.paddingOf(context).bottom;
  }

  /// الهامش السفلي الموصى به للمحتوى حتى تظهر آخر بطاقة أو مؤشر التحميل
  /// أو بطاقة الخريطة بالكامل فوق الشريط والروبوت على جميع المقاسات.
  static double resolveContentBottomClearance(BuildContext context) {
    return resolveDockHeight(context) + 12.0;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final dockHeight = isTablet ? 64.0 : (58.r).clamp(50.0, 66.0);
    final robotDiameter = resolveRobotDiameter(context);

    return MediaQuery.withClampedTextScaling(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.15,
      child: RepaintBoundary(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: 0.42),
                        Colors.white.withValues(alpha: 0.78),
                        Colors.white.withValues(alpha: 0.95),
                      ],
                      stops: const [0.0, 0.36, 0.74, 1.0],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(14.w, 12, 14.w, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // الكبسولة الرئيسية للتبويبات الأربع
                    Expanded(
                      child: Container(
                        height: dockHeight,
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius:
                              BorderRadius.circular(dockHeight * 0.56),
                          border: Border.all(
                            color: const Color(0xFFE9EDF5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                            BoxShadow(
                              color: AppColors.primaryColor
                                  .withValues(alpha: 0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: List.generate(items.length, (index) {
                            final item = items[index];
                            return DesignForBottomNavigationBarWidget(
                              icon: item.icon,
                              activeIcon: item.activeIcon,
                              label: item.label,
                              active: index == activeIndex,
                              pillHeight: dockHeight - 8,
                              onTap: () => onTabSelected(index),
                            );
                          }),
                        ),
                      ),
                    ),
                    8.w.horizontalSpace,
                    // زر روبوت مزاجي المستقل داخل طبقة معزولة كي لا تعيد حركته رسم الشريط
                    RepaintBoundary(
                      child: MazajiRobotButton(
                        controller: robotController,
                        diameter: robotDiameter,
                        layerLink: robotLayerLink,
                        onTap: onRobotTap,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
