import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';

/// نموذج عنصر اقتراح واحد في صفوف الاقتراحات المتحركة.
class ChatSuggestionItem {
  final String label;
  final String prompt;
  final IconData icon;
  final Color accentColor;

  const ChatSuggestionItem({
    required this.label,
    required this.prompt,
    required this.icon,
    required this.accentColor,
  });
}

/// صفوف اقتراحات أفقية متحركة بانسيابية (3 صفوف متداخلة مع تلاشي الحواف)
/// مستوحاة من أسلوب الكبسولات المتحركة، ترسل الطلب الكامل عند النقر.
class ChatSuggestionMarquee extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;

  const ChatSuggestionMarquee({
    super.key,
    required this.onSuggestionTap,
  });

  static const List<List<ChatSuggestionItem>> _rows = [
    // الصف الأول: الاحتياج المباشر ونوع الإقامة
    [
      ChatSuggestionItem(
        label: 'فنادق متاحة الليلة',
        prompt: 'ما هي أفضل الفنادق المتاحة للحجز الليلة مع لمحة عن أسعارها؟',
        icon: Icons.nights_stay_rounded,
        accentColor: Color(0xFF0EA5E9),
      ),
      ChatSuggestionItem(
        label: 'جناح عائلي واسع',
        prompt: 'أبحث عن جناح فندقي واسع ومناسب لعائلة مع مواقف سيارات وقرب من الخدمات',
        icon: Icons.family_restroom_rounded,
        accentColor: AppColors.primaryColor,
      ),
      ChatSuggestionItem(
        label: 'فندق لرحلة عمل',
        prompt: 'رشّح لي فندقاً هادئاً مناسباً لرحلة عمل مع إنترنت سريع وموقع قريب من الخدمات',
        icon: Icons.business_center_rounded,
        accentColor: Color(0xFF3B82F6),
      ),
    ],

    // الصف الثاني: التميّز والراحة
    [
      ChatSuggestionItem(
        label: 'جناح فاخر للعرسان',
        prompt: 'اقترح لي أفضل الأجنحة الفندقية الراقية المناسبة للعرسان مع الخدمات والأسعار',
        icon: Icons.favorite_rounded,
        accentColor: Color(0xFFEC4899),
      ),
      ChatSuggestionItem(
        label: 'فنادق بإطلالة مميزة',
        prompt: 'ما هي أفضل الفنادق النظيفة التي تتميز بإطلالة جميلة وخدمة ممتازة؟',
        icon: Icons.balcony_rounded,
        accentColor: Color(0xFF0D9488),
      ),
      ChatSuggestionItem(
        label: 'الأعلى تقييماً',
        prompt: 'قارن لي بين أعلى 3 فنادق تقييماً من النزلاء حالياً في مزاجي ولماذا يفضلونها',
        icon: Icons.star_rounded,
        accentColor: Color(0xFFF59E0B),
      ),
    ],

    // الصف الثالث: الميزانية والتوفير الذكي
    [
      ChatSuggestionItem(
        label: 'اختَر لي حسب ميزانيتي',
        prompt: 'ساعدني أختار أفضل إقامة مناسبة، اسألني عن المدينة والميزانية وعدد الأشخاص',
        icon: Icons.account_balance_wallet_rounded,
        accentColor: Color(0xFF6366F1),
      ),
      ChatSuggestionItem(
        label: 'أرخص فندق نظيف',
        prompt: 'ما هي أفضل الفنادق الاقتصادية التي تجمع بين السعر المناسب والنظافة العالية؟',
        icon: Icons.price_check_rounded,
        accentColor: Color(0xFF10B981),
      ),
      ChatSuggestionItem(
        label: 'عروض وخصومات اليوم',
        prompt: 'ما هي الفنادق والأجنحة التي عليها عروض أو خصومات حالياً في مزاجي؟',
        icon: Icons.local_offer_rounded,
        accentColor: Color(0xFFEF4444),
      ),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) {
        return const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0.0, 0.06, 0.94, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AutoScrollMarqueeRow(
            items: _rows[0],
            speedPxPerSecond: 24,
            reverseDirection: false,
            onTap: onSuggestionTap,
          ),
          SizedBox(height: 13.h),
          _AutoScrollMarqueeRow(
            items: _rows[1],
            speedPxPerSecond: 20,
            reverseDirection: true,
            onTap: onSuggestionTap,
          ),
          SizedBox(height: 13.h),
          _AutoScrollMarqueeRow(
            items: _rows[2],
            speedPxPerSecond: 26,
            reverseDirection: false,
            onTap: onSuggestionTap,
          ),
        ],
      ),
    );
  }
}

class _AutoScrollMarqueeRow extends StatefulWidget {
  final List<ChatSuggestionItem> items;
  final double speedPxPerSecond;
  final bool reverseDirection;
  final ValueChanged<String> onTap;

  const _AutoScrollMarqueeRow({
    required this.items,
    required this.speedPxPerSecond,
    required this.reverseDirection,
    required this.onTap,
  });

  @override
  State<_AutoScrollMarqueeRow> createState() => _AutoScrollMarqueeRowState();
}

class _AutoScrollMarqueeRowState extends State<_AutoScrollMarqueeRow>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  bool _isUserInteracting = false;
  bool _initializedOffset = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (!mounted || !_scrollController.hasClients) {
      _lastElapsed = elapsed;
      return;
    }

    final maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) {
      _lastElapsed = elapsed;
      return;
    }

    // نكرر المجموعة 3 مرات بتباعد موحّد لكل عنصر، لذا يكون عرض المجموعة الواحدة ثلث الطول الكلي تماماً.
    final loopSpan =
        (maxExtent + _scrollController.position.viewportDimension) / 3;
    if (loopSpan <= 0) {
      _lastElapsed = elapsed;
      return;
    }

    if (!_initializedOffset) {
      _initializedOffset = true;
      if (widget.reverseDirection) {
        _scrollController.jumpTo(loopSpan);
      }
      _lastElapsed = elapsed;
      return;
    }

    final prev = _lastElapsed;
    _lastElapsed = elapsed;
    if (_isUserInteracting || prev == null) return;

    final dtSeconds = (elapsed - prev).inMicroseconds / 1000000.0;
    if (dtSeconds <= 0 || dtSeconds > 0.1) return;

    final delta = widget.speedPxPerSecond * dtSeconds;
    var nextOffset = widget.reverseDirection
        ? _scrollController.offset - delta
        : _scrollController.offset + delta;

    if (!widget.reverseDirection && nextOffset >= loopSpan * 2) {
      nextOffset -= loopSpan;
    } else if (widget.reverseDirection && nextOffset <= loopSpan * 0.2) {
      nextOffset += loopSpan;
    }

    _scrollController.jumpTo(nextOffset.clamp(0.0, maxExtent));
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repeatedItems = [
      ...widget.items,
      ...widget.items,
      ...widget.items,
    ];

    return Listener(
      onPointerDown: (_) => _isUserInteracting = true,
      onPointerUp: (_) => _isUserInteracting = false,
      onPointerCancel: (_) => _isUserInteracting = false,
      child: SizedBox(
        height: 35.h,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: repeatedItems.length,
            itemBuilder: (context, index) {
              final item = repeatedItems[index];
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: _SuggestionMarqueePill(
                    item: item,
                    onTap: () => widget.onTap(item.prompt),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SuggestionMarqueePill extends StatelessWidget {
  final ChatSuggestionItem item;
  final VoidCallback onTap;

  const _SuggestionMarqueePill({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: const Color(0xFFE5EDF8),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0E63FF).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22.r,
                height: 22.r,
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  size: 12.sp,
                  color: item.accentColor,
                ),
              ),
              SizedBox(width: 7.w),
              AutoSizeTextWidget(
                text: item.label,
                fontSize: 10.6.sp,
                fontWeight: FontWeight.w500,
                colorText: const Color(0xFF1F2A44),
                maxLines: 1,
                minFontSize: 9.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
