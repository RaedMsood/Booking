import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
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

/// Shares the live rendered height of [FloatingSplitBottomBar] with all tab
/// pages so bottom scroll/map clearance stays pixel-accurate regardless of
/// device screen size, system navigation bar height, or MediaQuery overrides.
class DockClearanceScope extends InheritedNotifier<ValueNotifier<double>> {
  const DockClearanceScope({
    super.key,
    required ValueNotifier<double> dockHeightNotifier,
    required super.child,
  }) : super(notifier: dockHeightNotifier);

  static double? maybeDockHeightOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<DockClearanceScope>();
    final value = scope?.notifier?.value;
    return (value != null && value > 0) ? value : null;
  }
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
  final ValueChanged<double>? onDockHeightChanged;

  const FloatingSplitBottomBar({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onTabSelected,
    required this.robotController,
    required this.onRobotTap,
    this.robotLayerLink,
    this.onDockHeightChanged,
  });

  /// Resolves the circular robot orb diameter consistently across devices so
  /// follower overlays align to the exact rim.
  static double resolveRobotDiameter(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return shortestSide >= 600 ? 70.0 : 64.r;
  }

  /// Actual measured height of the floating dock from the bottom edge of the
  /// screen (falling back to a safe geometric estimate before first layout).
  static double resolveDockHeight(BuildContext context) {
    final measured = DockClearanceScope.maybeDockHeightOf(context);
    if (measured != null) return measured;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return 12.h + resolveRobotDiameter(context) + 10.h + bottomInset;
  }

  /// Recommended bottom scroll/overlay clearance so the final list card,
  /// pagination indicator, or map card clears the pill and robot orb cleanly.
  static double resolveContentBottomClearance(BuildContext context) {
    return resolveDockHeight(context) + 12.h;
  }

  @override
  Widget build(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final isTablet = shortestSide >= 600;
    final dockHeight = isTablet ? 64.0 : 58.r;
    final robotDiameter = resolveRobotDiameter(context);

    return RepaintBoundary(
      child: _DockSizeReporter(
        onHeightChanged: onDockHeightChanged,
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
              padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 10.h),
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
        ],
      ),
      ),
    );
  }
}

class _DockSizeReporter extends StatefulWidget {
  final ValueChanged<double>? onHeightChanged;
  final Widget child;

  const _DockSizeReporter({
    required this.onHeightChanged,
    required this.child,
  });

  @override
  State<_DockSizeReporter> createState() => _DockSizeReporterState();
}

class _DockSizeReporterState extends State<_DockSizeReporter> {
  double _lastReportedHeight = 0.0;

  void _handleLayoutSize(Size size) {
    final cb = widget.onHeightChanged;
    if (cb == null) return;
    if ((size.height - _lastReportedHeight).abs() <= 0.5) return;
    _lastReportedHeight = size.height;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onHeightChanged?.call(size.height);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _LayoutSizeProxy(
      onLayout: _handleLayoutSize,
      child: widget.child,
    );
  }
}

class _LayoutSizeProxy extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onLayout;

  const _LayoutSizeProxy({
    required this.onLayout,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLayoutSizeProxy(onLayout);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderLayoutSizeProxy renderObject,
  ) {
    renderObject.onLayout = onLayout;
  }
}

class _RenderLayoutSizeProxy extends RenderProxyBox {
  ValueChanged<Size> onLayout;

  _RenderLayoutSizeProxy(this.onLayout);

  @override
  void performLayout() {
    super.performLayout();
    onLayout(size);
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
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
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
                  Text(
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
