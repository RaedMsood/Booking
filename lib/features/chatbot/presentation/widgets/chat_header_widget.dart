import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import 'chat_mazaj_wordmark.dart';
import 'chat_mazaji_avatar.dart';

/// الهيدر العلوي الأنيق لشاشة «مزاج».
/// يعرض أزراراً دائرية ناعمة وشعار اسم «مزاج» مع حالة الاتصال الحية،
/// ويتحول بسلاسة إلى شريط مضغوط أثناء المحادثة النشطة.
class ChatHeaderWidget extends StatelessWidget {
  final bool hasMessages;
  final bool isSending;
  final VoidCallback onBack;
  final VoidCallback onNewChat;

  const ChatHeaderWidget({
    super.key,
    required this.hasMessages,
    required this.isSending,
    required this.onBack,
    required this.onNewChat,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, hasMessages ? 6.h : 2.h),
        child: Row(
          children: [
            _CircleHeaderAction(
              onTap: onBack,
              tooltip: 'رجوع',
              child: SvgPicture.asset(
                AppIcons.arrowBack,
                width: 18.r,
                height: 18.r,
                colorFilter: const ColorFilter.mode(
                  AppColors.mainColorFont,
                  BlendMode.srcIn,
                ),
              ),
            ),
            if (hasMessages) ...[
              SizedBox(width: 10.w),
              ChatMazajiAvatar(
                size: 36.r,
                isThinking: isSending,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ChatMazajWordmark(isCompact: true),
                    SizedBox(height: 2.h),
                    _HeaderSubtitle(isSending: isSending),
                  ],
                ),
              ),
              _NewChatPillButton(onTap: onNewChat),
            ] else
              const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _HeaderSubtitle extends StatelessWidget {
  final bool isSending;

  const _HeaderSubtitle({required this.isSending});

  @override
  Widget build(BuildContext context) {
    final label =
        isSending ? 'مزاج يبحث عن أفضل الخيارات...' : 'رفيقك الذكي للإقامة';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSending) ...[
          Container(
            width: 6.5.r,
            height: 6.5.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.45),
                  blurRadius: 5,
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
        ],
        Flexible(
          child: AutoSizeTextWidget(
            text: label,
            maxLines: 1,
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            colorText:
                isSending ? AppColors.primaryColor : const Color(0xFF64748B),
            minFontSize: 9,
          ),
        ),
      ],
    );
  }
}

class _CircleHeaderAction extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String tooltip;

  const _CircleHeaderAction({
    required this.child,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 40.r,
            height: 40.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE4ECF8),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E63FF).withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _NewChatPillButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NewChatPillButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 7.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: const Color(0xFFE0EAFA),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.refresh_rounded,
                size: 14.sp,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 4.w),
              AutoSizeTextWidget(
                text: 'محادثة جديدة',
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w600,
                colorText: AppColors.mainColorFont,
                maxLines: 1,
                minFontSize: 9,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
