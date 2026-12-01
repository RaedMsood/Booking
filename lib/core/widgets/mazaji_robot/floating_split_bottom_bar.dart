import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_colors.dart';
import 'mazaji_robot_controller.dart';
import 'mazaji_robot_widget.dart';

/// Descriptor for a navigation tab inside [FloatingSplitBottomBar].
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

/// Sleek split floating bottom dock: a frosted white pill holding the 4 main
/// navigation tabs (with labels preserved) beside a separated circular AI button
/// hosting the living Mazaji robot.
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

  /// Resolves the circular robot orb diameter consistently across devices so
  /// follower overlays align to the exact rim.
  static double resolveRobotDiameter(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return shortestSide >= 600 ? 70.0 : 64.r;
  }

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final isTablet = shortestSide >= 600;
    final dockHeight = isTablet ? 64.0 : 58.r;
    final robotDiameter = resolveRobotDiameter(context);

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.scaffoldColor,
              Color(0xFFFAFAFC),
              Colors.white,
            ],
            stops: [0.0, 0.38, 1.0],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 10.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Main 4-tab floating pill
                Expanded(
                  child: Container(
                    height: dockHeight,
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.r),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(34.r),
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
                          color: AppColors.primaryColor.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: List.generate(items.length, (index) {
                        final item = items[index];
                        final isActive = index == activeIndex;
                        return _FloatingPillTab(
                          item: item,
                          isActive: isActive,
                          isTablet: isTablet,
                          onTap: () => onTabSelected(index),
                        );
                      }),
                    ),
                  ),
                ),
                10.w.horizontalSpace,
                // Standalone living Mazaji robot AI orb button isolated in its
                // own layer so its hover animation never repaints the pill/page.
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
      ),
    );
  }
}

class _FloatingPillTab extends StatelessWidget {
  final FloatingNavTabItem item;
  final bool isActive;
  final bool isTablet;
  final VoidCallback onTap;

  const _FloatingPillTab({
    required this.item,
    required this.isActive,
    required this.isTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconSize = isTablet ? 24.0 : 19.5.r;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: 1.5.w),
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26.r),
            gradient: isActive
                ? LinearGradient(
                    colors: [
                      AppColors.primaryColor.withValues(alpha: 0.13),
                      const Color(0xFF39B8FF).withValues(alpha: 0.09),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  )
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: SvgPicture.asset(
                  isActive ? item.activeIcon : item.icon,
                  key: ValueKey<String>(
                    '${item.label}-${isActive ? 'active' : 'idle'}',
                  ),
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                ),
              ),
              2.h.verticalSpace,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: isActive
                        ? AppColors.primaryColor
                        : const Color(0xFF605A65),
                    fontSize: isTablet ? 11.0 : 8.8.sp,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    fontFamily: 'ReadexPro',
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
