import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/mazaji_robot/mazaji_robot_widget.dart';
import '../../data/model/chat_message_model.dart';
import 'chat_hotel_card_widget.dart';
import 'chat_mazaji_avatar.dart';
import 'chat_rich_text.dart';

/// فقاعة المحادثة الموحّدة لرسائل المستخدم وردود مستشار مزاجي الذكي،
/// مع حركة دخول ناعمة، وتنسيق غني للنصوص، وعرض الكروت المقترحة بانسيابية.
class ChatBubbleWidget extends StatelessWidget {
  final ChatMessageModel message;
  final VoidCallback? onRetry;

  const ChatBubbleWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 10),
            child: child,
          ),
        );
      },
      child: message.isUser
          ? _ChatUserBubble(text: message.text)
          : _ChatAssistantBubble(
              message: message,
              onRetry: onRetry,
            ),
    );
  }
}

class _ChatUserBubble extends StatelessWidget {
  final String text;

  const _ChatUserBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.78,
              ),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color(0xFF1D74FF),
                      AppColors.primaryColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20.r).copyWith(
                    bottomLeft: Radius.circular(6.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AutoSizeTextWidget(
                  text: text,
                  fontSize: 13.sp,
                  colorText: Colors.white,
                  fontWeight: FontWeight.w500,
                  maxLines: 50,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatAssistantBubble extends StatefulWidget {
  final ChatMessageModel message;
  final VoidCallback? onRetry;

  const _ChatAssistantBubble({
    required this.message,
    this.onRetry,
  });

  @override
  State<_ChatAssistantBubble> createState() => _ChatAssistantBubbleState();
}

class _ChatAssistantBubbleState extends State<_ChatAssistantBubble> {
  bool _copied = false;

  Future<void> _copyReply() async {
    await Clipboard.setData(ClipboardData(text: widget.message.text));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    final hasHotels = msg.suggestedHotels.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // بطاقة الإجابة الزجاجية بأسلوب Guru AI
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 12.h),
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22.r),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: msg.hasError
                          ? [
                              const Color(0xFFFFF5F5),
                              const Color(0xFFFFEAEA),
                            ]
                          : const [
                              Color(0xFFFFFFFF),
                              Color(0xFFF3F8FF),
                              Color(0xFFEAF3FF),
                            ],
                      stops: msg.hasError ? null : const [0.0, 0.55, 1.0],
                    ),
                    border: Border.all(
                      color: msg.hasError
                          ? AppColors.dangerColor.withValues(alpha: 0.30)
                          : Colors.white.withValues(alpha: 0.95),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (msg.hasError
                                ? AppColors.dangerColor
                                : AppColors.primaryColor)
                            .withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ترويسة داخلية للبطاقة مع ترك مسافة آمنة للأفاتار المطلع
                      Padding(
                        padding: EdgeInsets.only(right: 34.w),
                        child: Row(
                          children: [
                            if (!msg.hasError) ...[
                              MazajiSparkBadge(
                                size: 20.r,
                                borderWidth: 1.0,
                                shadowAlpha: 0.2,
                              ),
                              SizedBox(width: 6.w),
                            ],
                            Expanded(
                              child: AutoSizeTextWidget(
                                text: msg.hasError
                                    ? 'تعذر إكمال الطلب'
                                    : 'إجابة مزاج',
                                fontSize: 11.2.sp,
                                fontWeight: FontWeight.w700,
                                colorText: msg.hasError
                                    ? AppColors.dangerColor
                                    : AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10.h),

                      // النص المنسق بدون رموز Markdown الخام
                      ChatRichText(
                        text: msg.text,
                        isError: msg.hasError,
                      ),
                      SizedBox(height: 10.h),

                      // شريط الإجراءات الفعلي أسفل البطاقة (نسخ أو إعادة المحاولة)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (msg.hasError && widget.onRetry != null)
                            _CardActionChip(
                              icon: Icons.refresh_rounded,
                              label: 'إعادة المحاولة',
                              accent: AppColors.dangerColor,
                              onTap: widget.onRetry!,
                            ),
                          if (!msg.hasError)
                            _CardActionChip(
                              icon: _copied
                                  ? Icons.check_rounded
                                  : Icons.copy_rounded,
                              label: _copied ? 'تم النسخ' : 'نسخ',
                              accent: _copied
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFF475569),
                              onTap: _copyReply,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // أفاتار روبوت مزاجي الحي مطلاً من الزاوية العلوية اليمنى للبطاقة
                Positioned(
                  top: -2.h,
                  right: 8.w,
                  child: ChatMazajiAvatar(
                    size: 38.r,
                    hasError: msg.hasError,
                  ),
                ),
              ],
            ),
          ),

          // سلايدر الفنادق المقترحة ممتداً من الحافة للحافة (مع الحفاظ على ChatHotelCardWidget كما هو)
          if (hasHotels) ...[
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(5.r),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 15.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 7.w),
                  AutoSizeTextWidget(
                    text: 'الفنادق المقترحة لك (${msg.suggestedHotels.length})',
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    colorText: const Color(0xFF17223B),
                  ),
                ],
              ),
            ),
            SizedBox(height: 4.h),
            SizedBox(
              height: 220.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: msg.suggestedHotels.length,
                itemBuilder: (context, index) {
                  return ChatHotelCardWidget(
                    property: msg.suggestedHotels[index],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _CardActionChip({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: accent.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13.sp, color: accent),
              SizedBox(width: 4.w),
              AutoSizeTextWidget(
                text: label,
                fontSize: 10.2.sp,
                fontWeight: FontWeight.w600,
                colorText: accent,
                minFontSize: 9,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
