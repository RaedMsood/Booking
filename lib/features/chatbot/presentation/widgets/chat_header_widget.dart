import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import 'chat_mazaj_wordmark.dart';

/// الهيدر العلوي لشاشة «مزاج».
/// يعرض زر الرجوع الدائري فقط في شاشة البداية، وأثناء المحادثة يتوسّط
/// شعار «مزاج» عبر [NavigationToolbar] بين زر الرجوع وزر «محادثة جديدة».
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
    final backButton = _CircleHeaderAction(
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
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16.w,
          8.h,
          16.w,
          hasMessages ? 6.h : 2.h,
        ),
        child: hasMessages
            ? SizedBox(
                height: 40.r,
                child: NavigationToolbar(
                  leading: backButton,
                  middle: const ChatMazajWordmark(isCompact: true),
                  trailing: _NewChatActionButton(onTap: onNewChat),
                  centerMiddle: true,
                  middleSpacing: 10.w,
                ),
              )
            : Row(
                children: [
                  backButton,
                  const Spacer(),
                ],
              ),
      ),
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
        color: Colors.white.withValues(alpha: 0.94),
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 38.r,
            height: 38.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE4ECF8),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0E63FF).withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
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

/// زر «محادثة جديدة» بتصميم كبسولة زجاجية أنيقة بارتفاع متطابق مع زر الرجوع،
/// يجمع بين أيقونة محادثة جديدة بلون الهوية وعنوان واضح ومقروء.
class _NewChatActionButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NewChatActionButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(19.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19.r),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            AutoSizeTextWidget(
              text: 'محادثة جديدة',
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              colorText: const Color(0xFF142B5C),
              maxLines: 1,
              minFontSize: 9,
            ),
            Icon(
              Icons.add_comment_outlined,
              size: 14.sp,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
