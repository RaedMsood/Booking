import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/model/chat_message_model.dart';
import '../riverpod/chatbot_riverpod.dart';
import '../widgets/chat_ambient_background.dart';
import '../widgets/chat_bubble_widget.dart';
import '../widgets/chat_empty_state_widget.dart';
import '../widgets/chat_header_widget.dart';
import '../widgets/chat_input_field_widget.dart';
import '../widgets/chat_typing_indicator_widget.dart';

class ChatbotPage extends ConsumerStatefulWidget {
  const ChatbotPage({super.key});

  @override
  ConsumerState<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends ConsumerState<ChatbotPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final distanceFromBottom =
        _scrollController.position.maxScrollExtent - _scrollController.offset;
    final shouldShow = distanceFromBottom > 180;
    if (shouldShow != _showScrollToBottom && mounted) {
      setState(() => _showScrollToBottom = shouldShow);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutQuad,
        );
      }
    });
  }

  String? _findPrecedingUserPrompt(
    List<ChatMessageModel> messages,
    int errorIndex,
  ) {
    for (var i = errorIndex - 1; i >= 0; i--) {
      if (messages[i].isUser) {
        return messages[i].text;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatbotProvider);
    final notifier = ref.read(chatbotProvider.notifier);

    // التمرير التلقائي عند إضافة رسالة جديدة أو بدء الكتابة
    ref.listen(chatbotProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length ||
          previous?.isSending != next.isSending) {
        _scrollToBottom();
      }
    });

    final hasMessages = chatState.messages.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F9FF),
        body: Stack(
          children: [
            const ChatAmbientBackground(),
            Column(
              children: [
                ChatHeaderWidget(
                  hasMessages: hasMessages,
                  isSending: chatState.isSending,
                  onBack: () => Navigator.of(context).pop(),
                  onNewChat: () => notifier.clearConversation(),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      !hasMessages
                          ? ChatEmptyStateWidget(
                              onSuggestionTap: (prompt) {
                                notifier.sendMessage(prompt);
                              },
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              physics: const BouncingScrollPhysics(),
                              padding: EdgeInsets.only(top: 6.h, bottom: 18.h),
                              itemCount: chatState.messages.length +
                                  (chatState.isSending ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < chatState.messages.length) {
                                  final msg = chatState.messages[index];
                                  final retryPrompt = msg.hasError
                                      ? _findPrecedingUserPrompt(
                                          chatState.messages,
                                          index,
                                        )
                                      : null;
                                  return ChatBubbleWidget(
                                    key: ValueKey(msg.id),
                                    message: msg,
                                    onRetry: retryPrompt != null &&
                                            !chatState.isSending
                                        ? () => notifier.sendMessage(retryPrompt)
                                        : null,
                                  );
                                }
                                return const ChatTypingIndicatorWidget();
                              },
                            ),
                      if (hasMessages && _showScrollToBottom)
                        Positioned(
                          bottom: 10.h,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: _ScrollToBottomButton(
                              onTap: _scrollToBottom,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ChatInputFieldWidget(
                  controller: _textController,
                  isSending: chatState.isSending,
                  onSend: (text) {
                    notifier.sendMessage(text);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollToBottomButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ScrollToBottomButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD8E6FA),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22.sp,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}
