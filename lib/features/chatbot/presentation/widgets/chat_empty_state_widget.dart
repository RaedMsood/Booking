import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import 'chat_suggestion_marquee.dart';
import 'chat_welcome_hero_card.dart';

/// شاشة البداية الترحيبية لـ «مزاج»:
/// تربط بطاقة الترحيب بالاقتراحات بمسافة متزنة، وتضع التلميح الإرشادي قرب شريط الكتابة.
class ChatEmptyStateWidget extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;

  const ChatEmptyStateWidget({
    super.key,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(top: 2.h, bottom: 12.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 14.h).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ChatWelcomeHeroCard(),
                    SizedBox(height: 30.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: AutoSizeTextWidget(
                        text: 'جرّب أن تسأل مزاج:',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        colorText: const Color(0xFF17223B),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    ChatSuggestionMarquee(
                      onSuggestionTap: onSuggestionTap,
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 22.h, 18.w, 2.h),
                  child: AutoSizeTextWidget(
                    text: 'اكتب المدينة، الميزانية، أو نوع الإقامة التي تفضلها',
                    textAlign: TextAlign.center,
                    fontSize: 10.6.sp,
                    colorText: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.w400,
                    maxLines: 2,
                    minFontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
