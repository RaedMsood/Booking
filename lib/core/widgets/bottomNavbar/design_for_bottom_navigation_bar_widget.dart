import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../theme/app_colors.dart';

/// عنصر التبويب الواحد داخل الشريط السفلي العائم مع حركة التبديل والتكيف مع الشاشات.
class DesignForBottomNavigationBarWidget extends StatelessWidget {
  final String icon;
  final bool active;

  final String? activeIcon;
  final String label;
  final Function()? onTap;
  final double? pillHeight;

  const DesignForBottomNavigationBarWidget({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.label,
    this.active = false,
    required this.onTap,
    this.pillHeight,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final effectiveHeight = pillHeight ?? (isTablet ? 56.0 : 50.0);
    final iconSize =
        isTablet ? 23.0 : (effectiveHeight * 0.39).clamp(16.5, 22.0);
    final labelSize = isTablet ? 11.0 : (8.8.sp).clamp(8.0, 10.8);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.symmetric(horizontal: isTablet ? 2.0 : 1.5),
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 4.0 : 3.0,
            vertical: isTablet ? 3.0 : 2.5,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(effectiveHeight * 0.5),
            gradient: active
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
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: child,
                  );
                },
                child: SvgPicture.asset(
                  active ? activeIcon ?? icon : icon,
                  key: ValueKey<String>(
                    '$label-${active ? 'active' : 'idle'}',
                  ),
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 2.0),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: active
                          ? AppColors.primaryColor
                          : const Color(0xFF605A65),
                      fontSize: labelSize,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      fontFamily: 'ReadexPro',
                      height: 1.15,
                    ),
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
