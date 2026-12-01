import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/chatbot/presentation/pages/chatbot_page.dart';
import '../../../features/my_bookings/presentation/pages/my_bookings_page.dart';
import '../../../features/map/presentation/page/map_page.dart';
import '../../../features/profile/presentation/page/profile_page.dart';
import '../../../features/properties/home/presentation/pages/home_page.dart';
import '../../../generated/l10n.dart';
import '../../constants/app_icons.dart';
import '../../helpers/exit_from_the_app.dart';
import '../../helpers/navigateTo.dart';
import '../../theme/app_colors.dart';
import '../mazaji_robot/floating_split_bottom_bar.dart';
import '../mazaji_robot/mazaji_robot_controller.dart';
import '../mazaji_robot/mazaji_robot_signboard.dart';

var activeIndexProvider = StateProvider<int>((ref) => 0);

class BottomNavigationBarWidget extends ConsumerStatefulWidget {
  const BottomNavigationBarWidget({super.key});

  @override
  ConsumerState createState() => _BottomNavigationBarWidgetState();
}

class _BottomNavigationBarWidgetState
    extends ConsumerState<BottomNavigationBarWidget>
    with WidgetsBindingObserver {
  final List<Widget> _pages = [
    const ExitFromAppWidget(child: HomePage()),
    const ExitFromAppWidget(child: MapPage()),
    const ExitFromAppWidget(child: MyBookingsPage()),
    const ExitFromAppWidget(child: ProfilePage()),
  ];

  /// إظهار رسالة احترافية لتذكير المستخدم بتقييم الفندق باستخدام showGeneralDialog
  // void _showRateHotelDialog() {
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (!mounted) return;
  //
  //     showGeneralDialog(
  //       context: context,
  //       barrierDismissible: true,
  //       barrierColor: Colors.black54,
  //       barrierLabel: 'rate_hotel',
  //       transitionDuration: const Duration(milliseconds: 220),
  //       pageBuilder: (ctx, animation, secondaryAnimation) {
  //         return const SizedBox.shrink();
  //       },
  //       transitionBuilder: (ctx, animation, secondaryAnimation, child) {
  //         final curved = CurvedAnimation(
  //           parent: animation,
  //           curve: Curves.easeOutBack,
  //           reverseCurve: Curves.easeIn,
  //         );
  //
  //         return Center(
  //           child: AnimatedScale(
  //             scale: curved.value,
  //             duration: Duration.zero,
  //             child: AnimatedOpacity(
  //               opacity: animation.value,
  //               duration: Duration.zero,
  //               child: Container(
  //                 margin: EdgeInsets.symmetric(horizontal: 24.w),
  //                 padding:
  //                     EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
  //                 decoration: BoxDecoration(
  //                   color: Colors.white,
  //                   borderRadius: BorderRadius.circular(16.r),
  //                   boxShadow: [
  //                     BoxShadow(
  //                       color: Colors.black.withValues(alpha: .08),
  //                       blurRadius: 18,
  //                       offset: const Offset(0, 8),
  //                     ),
  //                   ],
  //                 ),
  //                 child: Column(
  //                   mainAxisSize: MainAxisSize.min,
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     AutoSizeTextWidget(
  //                       text:
  //                           'نتمنى أن إقامتك قد كانت مميزة! 🌟\nشارك تقييمك للفندق الآن وساعدنا على تقديم الأفضل.',
  //                       fontSize: 12.5.sp,
  //                       maxLines: 3,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     8.h.verticalSpace,
  //                     const AutoSizeTextWidget(
  //                       text:
  //                           'تقييمك يساعدنا على تحسين الخدمات وتقديم تجربة أفضل لك ولجميع ضيوفنا.',
  //                       fontSize: 11.5,
  //                       fontWeight: FontWeight.w400,
  //                       maxLines: 4,
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     14.h.verticalSpace,
  //                     Row(
  //                       children: [
  //                         Expanded(
  //                           child: DefaultButtonWidget(
  //                             text: 'قيم الآن',
  //                             textSize: 12.sp,
  //                             height: 35.h,
  //                             onPressed: () {
  //                               Navigator.of(ctx).pop();
  //                             },
  //                           ),
  //                         ),
  //                         10.w.horizontalSpace,
  //
  //                         Expanded(
  //                           child: DefaultButtonWidget(
  //                             text: 'لاحقاً',
  //                              textSize: 12.sp,
  //                             background: Colors.transparent,
  //                             textColor: Colors.black,
  //                             height: 35.h,
  //                             border: Border.all(
  //                               color: AppColors.greySwatch.shade400,
  //                               width: 0.5.w,
  //                             ),
  //                             onPressed: () {
  //                               Navigator.of(ctx).pop();
  //                             },
  //                           ),
  //                         ),
  //
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         );
  //       },
  //     );
  //   });
  // }

  late final MazajiRobotController _robotController;
  final LayerLink _robotLayerLink = LayerLink();
  final ValueNotifier<double> _dockHeightNotifier = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _robotController = MazajiRobotController();
    _robotController.setHomeTabActive(ref.read(activeIndexProvider) == 0);
    // عرض رسالة التقييم بعد الدخول إلى الشاشة الرئيسية (بعد صفحة البداية)
    // _showRateHotelDialog();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    _robotController.setRouteCurrent(isCurrent);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _robotController.setAppForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dockHeightNotifier.dispose();
    _robotController.dispose();
    super.dispose();
  }

  void _openChatbot() {
    navigateTo(context, const ChatbotPage());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(activeIndexProvider, (_, nextIndex) {
      _robotController.setHomeTabActive(nextIndex == 0);
    });
    var activeIndex = ref.watch(activeIndexProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            ref.read(activeIndexProvider.notifier).state == 0
                ? Brightness.light
                : Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarDividerColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: true,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldColor,
        body: DockClearanceScope(
          dockHeightNotifier: _dockHeightNotifier,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Non-positioned full-screen page so cards flow cleanly behind
              // the transparent glassy dock gradient without collapsing Stack.
              MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: RepaintBoundary(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _robotController.handleScrollNotification,
                    child: _pages[activeIndex],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FloatingSplitBottomBar(
                  activeIndex: activeIndex,
                  robotController: _robotController,
                  robotLayerLink: _robotLayerLink,
                  onDockHeightChanged: (height) {
                    if (_dockHeightNotifier.value != height) {
                      _dockHeightNotifier.value = height;
                    }
                  },
                items: [
                  FloatingNavTabItem(
                    icon: AppIcons.home,
                    activeIcon: AppIcons.homeActive,
                    label: S.of(context).home,
                  ),
                  FloatingNavTabItem(
                    icon: AppIcons.map,
                    activeIcon: AppIcons.mapActive,
                    label: S.of(context).map,
                  ),
                  FloatingNavTabItem(
                    icon: AppIcons.myReservations,
                    activeIcon: AppIcons.myReservationsActive,
                    label: S.of(context).myReservations,
                  ),
                  FloatingNavTabItem(
                    icon: AppIcons.profile,
                    activeIcon: AppIcons.profileActive,
                    label: S.of(context).profile,
                  ),
                ],
                onTabSelected: (index) {
                  if (mounted) {
                    _robotController.setHomeTabActive(index == 0);
                    ref.read(activeIndexProvider.notifier).state = index;
                  }
                },
                onRobotTap: _openChatbot,
              ),
            ),
            MazajiRobotSignboardFollower(
              robotLayerLink: _robotLayerLink,
              controller: _robotController,
              robotDiameter:
                  FloatingSplitBottomBar.resolveRobotDiameter(context),
              onSignboardTap: () {
                _robotController.hideSignboardOnTap();
                _openChatbot();
              },
            ),
            ],
          ),
        ),
      ),
    );
  }
}
