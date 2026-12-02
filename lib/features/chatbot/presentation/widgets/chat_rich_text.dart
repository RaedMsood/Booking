import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';

/// عارض نصوص منسّق لردود الذكاء الاصطناعي يعالج تنسيق Markdown البسيط
/// (العناوين العريضة `**...**` والقوائم المرقمة والنقطية) دون إظهار النجوم الخام.
class ChatRichText extends StatelessWidget {
  final String text;
  final bool isError;

  const ChatRichText({
    super.key,
    required this.text,
    this.isError = false,
  });

  static final RegExp _numberedLineRegex = RegExp(r'^(\d+)[\.\)]\s+(.+)$');
  static final RegExp _bulletLineRegex = RegExp(r'^[-•*]\s+(.+)$');
  static final RegExp _boldTokenRegex = RegExp(r'\*\*(.+?)\*\*');

  @override
  Widget build(BuildContext context) {
    final lines = text.trimRight().split('\n');
    final widgets = <Widget>[];

    for (var i = 0; i < lines.length; i++) {
      final rawLine = lines[i].trimRight();
      final trimmed = rawLine.trim();

      if (trimmed.isEmpty) {
        if (widgets.isNotEmpty) {
          widgets.add(SizedBox(height: 6.h));
        }
        continue;
      }

      final numberedMatch = _numberedLineRegex.firstMatch(trimmed);
      if (numberedMatch != null) {
        final number = numberedMatch.group(1)!;
        final content = numberedMatch.group(2)!;
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: widgets.isEmpty ? 0 : 8.h, bottom: 3.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 2.h),
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: AutoSizeTextWidget(
                    text: number,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                    colorText: AppColors.primaryColor,
                    maxLines: 1,
                    minFontSize: 9,
                  ),
                ),
                SizedBox(width: 7.w),
                Expanded(
                  child: _buildInlineRichText(
                    context,
                    content,
                    baseWeight: FontWeight.w700,
                    baseColor: const Color(0xFF17223B),
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      final bulletMatch = _bulletLineRegex.firstMatch(trimmed);
      if (bulletMatch != null) {
        final content = bulletMatch.group(1)!;
        widgets.add(
          Padding(
            padding: EdgeInsets.only(right: 6.w, top: 2.5.h, bottom: 2.5.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 5.r,
                  height: 5.r,
                  margin: EdgeInsets.only(top: 7.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _buildBulletContent(context, content),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      widgets.add(
        Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: _buildInlineRichText(
            context,
            trimmed,
            baseWeight: FontWeight.w400,
            baseColor: isError ? AppColors.dangerColor : const Color(0xFF28334A),
            fontSize: 12.6.sp,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }

  Widget _buildBulletContent(BuildContext context, String content) {
    final colonIdx = content.indexOf(':');
    if (colonIdx > 0 && colonIdx < 28 && !content.contains('**')) {
      final label = content.substring(0, colonIdx + 1);
      final rest = content.substring(colonIdx + 1);
      final isPriceLine = label.contains('السعر') || label.contains('الأسعار');
      return _buildNonSelectableRichText(
        context,
        TextSpan(
          style: TextStyle(
            fontFamily: 'ReadexPro',
            fontSize: 12.2.sp,
            height: 1.55,
            color: const Color(0xFF33415C),
          ),
          children: [
            TextSpan(
              text: label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF17223B),
              ),
            ),
            TextSpan(
              text: rest,
              style: TextStyle(
                fontWeight: isPriceLine ? FontWeight.w600 : FontWeight.w400,
                color: isPriceLine
                    ? const Color(0xFF0B4FE0)
                    : const Color(0xFF3B4861),
              ),
            ),
          ],
        ),
      );
    }

    return _buildInlineRichText(
      context,
      content,
      baseWeight: FontWeight.w400,
      baseColor: const Color(0xFF33415C),
      fontSize: 12.2.sp,
    );
  }

  Widget _buildInlineRichText(
    BuildContext context,
    String input, {
    required FontWeight baseWeight,
    required Color baseColor,
    required double fontSize,
  }) {
    final spans = <InlineSpan>[];
    var lastEnd = 0;

    for (final match in _boldTokenRegex.allMatches(input)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(text: input.substring(lastEnd, match.start)),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF121E36),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < input.length) {
      spans.add(TextSpan(text: input.substring(lastEnd)));
    }

    return _buildNonSelectableRichText(
      context,
      TextSpan(
        style: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: fontSize,
          fontWeight: baseWeight,
          color: baseColor,
          height: 1.55,
        ),
        children: spans,
      ),
    );
  }

  Widget _buildNonSelectableRichText(BuildContext context, TextSpan span) {
    return RichText(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      text: span,
    );
  }
}
