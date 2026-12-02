import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

/// شريط الإدخال العائم بتصميم كبسولة زجاجية ناعمة وتوهّج خفيف عند التركيز،
/// مع زر إرسال تفاعلي يتغير نشاطه حسب وجود النص وحالة الإرسال.
class ChatInputFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final bool isSending;
  final ValueChanged<String> onSend;

  const ChatInputFieldWidget({
    super.key,
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  @override
  State<ChatInputFieldWidget> createState() => _ChatInputFieldWidgetState();
}

class _ChatInputFieldWidgetState extends State<ChatInputFieldWidget> {
  final FocusNode _focusNode = FocusNode();
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focusNode.hasFocus != _hasFocus) {
      setState(() => _hasFocus = _focusNode.hasFocus);
    }
  }

  void _handleSend() {
    final text = widget.controller.text.trim();
    if (text.isNotEmpty && !widget.isSending) {
      widget.onSend(text);
      widget.controller.clear();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          14.w,
          6.h,
          14.w,
          bottomInset > 0 ? 10.h : 14.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26.r),
                  gradient: const LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFF3F8FF),
                      Color(0xFFFFFFFF),
                    ],
                  ),
                  border: Border.all(
                    color: _hasFocus
                        ? AppColors.primaryColor.withValues(alpha: 0.45)
                        : const Color(0xFFDCE7F7),
                    width: _hasFocus ? 1.3 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(
                        alpha: _hasFocus ? 0.12 : 0.06,
                      ),
                      blurRadius: _hasFocus ? 16 : 12,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width: 14.w),
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 17.sp,
                      color: AppColors.primaryColor.withValues(alpha: 0.65),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        focusNode: _focusNode,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleSend(),
                        style: TextStyle(
                          fontFamily: 'ReadexPro',
                          fontSize: 12.8.sp,
                          color: const Color(0xFF17223B),
                        ),
                        decoration: InputDecoration(
                          hintText: 'اسأل مزاج عن أي مكان...',
                          hintStyle: TextStyle(
                            fontFamily: 'ReadexPro',
                            fontSize: 12.sp,
                            color: AppColors.fontColor2,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                  ],
                ),
              ),
            ),
            SizedBox(width: 8.w),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) {
                final canSend = value.text.trim().isNotEmpty && !widget.isSending;

                return GestureDetector(
                  onTap: canSend ? _handleSend : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 46.r,
                    height: 46.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (!canSend && !widget.isSending)
                          ? Colors.white.withValues(alpha: 0.92)
                          : null,
                      gradient: (canSend || widget.isSending)
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: widget.isSending
                                  ? const [
                                      Color(0xFF94A3B8),
                                      Color(0xFF64748B),
                                    ]
                                  : const [
                                      Color(0xFF288CFF),
                                      AppColors.primaryColor,
                                      Color(0xFF003BB5),
                                    ],
                            )
                          : null,
                      border: (!canSend && !widget.isSending)
                          ? Border.all(
                              color: const Color(0xFFDCE7F7),
                              width: 1,
                            )
                          : null,
                      boxShadow: [
                        if (canSend || widget.isSending)
                          BoxShadow(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        else
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Center(
                      child: widget.isSending
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              Icons.arrow_upward_rounded,
                              size: 21.sp,
                              color: canSend
                                  ? Colors.white
                                  : const Color(0xFF94A3B8),
                            ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
