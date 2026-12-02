import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import 'chat_mazaji_avatar.dart';

/// مؤشر انتظار الرد مع أفاتار روبوت مزاجي الحي في وضعية التفكير.
class ChatTypingIndicatorWidget extends StatelessWidget {
  const ChatTypingIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ChatMazajiAvatar(
            size: 36.r,
            isThinking: true,
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFEFF6FF),
                ],
              ),
              borderRadius: BorderRadius.circular(18.r).copyWith(
                bottomRight: Radius.circular(6.r),
              ),
              border: Border.all(
                color: const Color(0xFFDCEAFF),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SpinKitThreeBounce(
                  color: AppColors.primaryColor,
                  size: 13.sp,
                ),
                SizedBox(width: 10.w),
                AutoSizeTextWidget(
                  text: 'مزاج يبحث لك...',
                  fontSize: 11.2.sp,
                  fontWeight: FontWeight.w500,
                  colorText: const Color(0xFF475569),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
