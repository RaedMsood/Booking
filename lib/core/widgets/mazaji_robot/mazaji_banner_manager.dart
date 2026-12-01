import 'dart:async';
import 'dart:math' as math;

/// مدير ذكي وغير مزعج لظهور رسائل لافتة روبوت مزاجي.
///
/// يطبّق القواعد التالية:
/// - إظهار رسالة الترحيب الأولى بعد انتهاء التحية بـ 1.5 ثانية ولمدة 4.5 ثوانٍ
/// - فترة هدوء عشوائية بين 20 و25 ثانية بعد كل رسالة
/// - تدوير عشوائي بدون تكرار يشمل رسائل المساء وعطلة نهاية الأسبوع
/// - حد أقصى للجلسة (4 إلى 5 رسائل تلقائية)
/// - إيقاف دائم في الجلسة عند الضغط على زر الإغلاق (×)
/// - إخفاء فوري عند التمرير العمودي مع انتظار 3 ثوانٍ من الهدوء قبل الظهور
/// - إيقاف وإخفاء تلقائي عند مغادرة تبويب الرئيسية أو فتح شاشة أخرى
class MazajiBannerManager {
  static const String firstWelcomeMessage =
      'إيش مزاجك اليوم؟ هدوء، مسبح، ولا إطلالة؟';

  static const List<String> coreMessages = [
    'اوصف لي مزاجك.. وأجيب لك المكان الصح',
    'خلي البحث عليّ، والروقان عليك!',
    'تعبت من التصفح؟ خلّيني أبحث بدالك',
    'لا تحتار بين الصور.. أختصرها لك بثوانٍ',
    'إطلالة جبلية ولا شاليه بمسبح خاص؟',
    'ميزانيتك محددة؟ أطلع لك أفضل قيمة',
    'اسألني كأنك تكلم صاحبك، وأفهمك فوراً',
    'فخامة ولا جو عائلي؟ قول لي وأضبطك',
    'ناوي على طلعة عائلية؟ أجهز لك الأنسب',
  ];

  static const String eveningMessage =
      'تدور على مكان هادئ لليلة؟ أجهزه لك';
  static const String weekendMessage =
      'تخطط لعطلة الويكند؟ عندي أماكن رهيبة';

  static const Duration initialDelayAfterWave = Duration(milliseconds: 1500);
  static const Duration displayDuration = Duration(milliseconds: 4500);
  static const Duration scrollQuietGate = Duration(seconds: 3);
  static const int minCooldownSeconds = 20;
  static const int maxCooldownSeconds = 25;

  final void Function() onChanged;
  final DateTime Function() _now;
  final math.Random _random;
  final int maxMessagesPerSession;

  bool _isVisible = false;
  String _currentMessage = firstWelcomeMessage;
  bool _hasShownWelcome = false;
  bool _hasCompletedInitialWave = false;
  int _shownCount = 0;
  bool _permanentlyDismissed = false;

  bool _isPaused = false;
  bool _isWaveActive = true;
  bool _isScrolling = false;
  DateTime? _lastScrollTime;
  DateTime? _cooldownTargetTime;

  final List<String> _shuffledQueue = <String>[];
  String? _lastShownMessage;

  Timer? _scheduleTimer;
  Timer? _hideTimer;
  Timer? _scrollQuietTimer;
  Timer? _waveSafetyTimer;
  bool _isDisposed = false;

  MazajiBannerManager({
    required this.onChanged,
    DateTime Function()? nowProvider,
    math.Random? random,
    int? maxMessagesPerSession,
  })  : _now = nowProvider ?? DateTime.now,
        _random = random ?? math.Random(),
        maxMessagesPerSession =
            maxMessagesPerSession ?? (4 + (random ?? math.Random()).nextInt(2)) {
    // مؤقت احتياطي في حال استُخدم المتحكم بدون زر تلويح مثبّت.
    _armWaveSafetyFallback(const Duration(seconds: 3));
  }

  bool get isVisible => _isVisible;
  String get currentMessage => _currentMessage;
  int get shownCount => _shownCount;
  bool get isPermanentlyDismissed => _permanentlyDismissed;
  bool get isCapped => _shownCount >= maxMessagesPerSession;

  bool get _canScheduleAuto =>
      !_isDisposed && !_permanentlyDismissed && !isCapped && !_isPaused;

  void _armWaveSafetyFallback(Duration timeout) {
    _waveSafetyTimer?.cancel();
    _waveSafetyTimer = Timer(timeout, () {
      if (!_isDisposed && _isWaveActive) {
        onWaveCompleted();
      }
    });
  }

  /// يُستدعى عند انتهاء حركة التلويح حتى تصبح اليد جاهزة للافتة.
  void onWaveCompleted() {
    if (_isDisposed) return;
    _waveSafetyTimer?.cancel();
    _isWaveActive = false;

    if (!_hasCompletedInitialWave) {
      _hasCompletedInitialWave = true;
      _scheduleInitialWelcome();
      return;
    }

    if (_canScheduleAuto && _scheduleTimer == null && !_isVisible) {
      _scheduleAfterCooldownIfNeeded();
    }
  }

  /// يخفي أي لافتة نشطة فوراً قبل بدء حركة التلويح.
  void onWaveStarting() {
    if (_isDisposed) return;
    _isWaveActive = true;
    _armWaveSafetyFallback(const Duration(milliseconds: 2500));
    if (_isVisible) {
      _hideTimer?.cancel();
      _isVisible = false;
      onChanged();
      _scheduleCooldown();
    }
  }

  /// يُستدعى عند التمرير العمودي الفعلي في الصفحة الرئيسية.
  void onUserScrolled() {
    if (_isDisposed) return;
    _isScrolling = true;
    _lastScrollTime = _now();

    _scrollQuietTimer?.cancel();
    _scrollQuietTimer = Timer(scrollQuietGate, _onScrollQuietElapsed);

    if (_isVisible) {
      _hideTimer?.cancel();
      _isVisible = false;
      onChanged();
      _scheduleCooldown();
    } else if (_scheduleTimer != null) {
      // إلغاء الإظهار المجدول أثناء التمرير؛ وسيُعاد ضبطه بعد 3 ثوانٍ من التوقف
      // أو بعد انتهاء المدة المتبقية من الهدوء.
      _scheduleTimer?.cancel();
      _scheduleTimer = null;
    }
  }

  void _onScrollQuietElapsed() {
    if (_isDisposed) return;
    _isScrolling = false;
    if (!_canScheduleAuto || _isVisible || !_hasCompletedInitialWave) return;

    if (!_hasShownWelcome) {
      _tryShowNextBanner();
    } else if (_scheduleTimer == null) {
      _scheduleAfterCooldownIfNeeded();
    }
  }

  /// يوقف أو يستأنف الجدولة التلقائية حسب التبويب والشاشة وحالة التطبيق.
  void setLifecycleActive(bool active) {
    if (_isDisposed || _isPaused == !active) return;
    _isPaused = !active;

    if (_isPaused) {
      _scheduleTimer?.cancel();
      _scheduleTimer = null;
      _hideTimer?.cancel();
      if (_isVisible) {
        _isVisible = false;
        onChanged();
        // ضمان فترة هدوء جديدة عند العودة إذا انقطعت رسالة قبل أوانها.
        _cooldownTargetTime = _now().add(_nextCooldownDuration());
      }
      return;
    }

    // استئناف الجدولة بعد العودة إلى تبويب الرئيسية النشط.
    if (!_canScheduleAuto || !_hasCompletedInitialWave) return;
    if (!_hasShownWelcome) {
      _scheduleInitialWelcome();
    } else {
      _scheduleAfterCooldownIfNeeded(minDelay: const Duration(seconds: 3));
    }
  }

  /// يوقف رسائل اللافتة التلقائية نهائياً لبقية الجلسة.
  void dismissPermanently() {
    if (_isDisposed) return;
    _permanentlyDismissed = true;
    _cancelSchedulingTimers();
    if (_isVisible) {
      _isVisible = false;
      onChanged();
    }
  }

  /// يخفي اللافتة عند الضغط عليها لفتح المحادثة مع إبقاء بقية رسائل الجلسة متاحة عند العودة.
  void hideOnBannerTap() {
    if (_isDisposed) return;
    _hideTimer?.cancel();
    if (_isVisible) {
      _isVisible = false;
      onChanged();
    }
    _cooldownTargetTime = _now().add(_nextCooldownDuration());
  }

  void _scheduleInitialWelcome() {
    if (!_canScheduleAuto || _hasShownWelcome) return;
    _scheduleTimer?.cancel();
    _scheduleTimer = Timer(initialDelayAfterWave, _tryShowNextBanner);
  }

  Duration _nextCooldownDuration() {
    final seconds = minCooldownSeconds +
        _random.nextInt(maxCooldownSeconds - minCooldownSeconds + 1);
    return Duration(seconds: seconds);
  }

  void _scheduleCooldown() {
    if (!_canScheduleAuto) return;
    final cooldown = _nextCooldownDuration();
    _cooldownTargetTime = _now().add(cooldown);
    _scheduleTimer?.cancel();
    _scheduleTimer = Timer(cooldown, _tryShowNextBanner);
  }

  void _scheduleAfterCooldownIfNeeded({Duration minDelay = Duration.zero}) {
    if (!_canScheduleAuto) return;
    final now = _now();
    final target = _cooldownTargetTime;
    Duration remaining;
    if (target == null) {
      remaining = minDelay > Duration.zero ? minDelay : _nextCooldownDuration();
    } else if (!target.isAfter(now)) {
      if (minDelay > Duration.zero) {
        remaining = minDelay;
      } else {
        _tryShowNextBanner();
        return;
      }
    } else {
      remaining = target.difference(now);
      if (remaining < minDelay) {
        remaining = minDelay;
      }
    }
    _cooldownTargetTime = now.add(remaining);
    _scheduleTimer?.cancel();
    _scheduleTimer = Timer(remaining, _tryShowNextBanner);
  }

  void _tryShowNextBanner() {
    _scheduleTimer = null;
    if (!_canScheduleAuto || _isVisible || _isWaveActive) return;

    // تطبيق نافذة هدوء لمدة 3 ثوانٍ بعد أي تمرير عمودي.
    final lastScroll = _lastScrollTime;
    if (_isScrolling || lastScroll != null) {
      final elapsed =
          lastScroll == null ? Duration.zero : _now().difference(lastScroll);
      if (_isScrolling || elapsed < scrollQuietGate) {
        final waitTime = _isScrolling
            ? scrollQuietGate
            : (scrollQuietGate - elapsed) + const Duration(milliseconds: 50);
        _scheduleTimer = Timer(waitTime, _tryShowNextBanner);
        return;
      }
    }

    if (!_hasShownWelcome) {
      _hasShownWelcome = true;
      _currentMessage = firstWelcomeMessage;
    } else {
      _currentMessage = _pickNextRotatedMessage();
    }

    _lastShownMessage = _currentMessage;
    _shownCount++;
    _isVisible = true;
    _cooldownTargetTime = null;
    onChanged();

    _hideTimer?.cancel();
    _hideTimer = Timer(displayDuration, _onDisplayExpired);
  }

  void _onDisplayExpired() {
    if (_isDisposed) return;
    if (_isVisible) {
      _isVisible = false;
      onChanged();
    }
    _scheduleCooldown();
  }

  String _pickNextRotatedMessage() {
    if (_shuffledQueue.isEmpty) {
      _refillShuffledQueue();
    }
    return _shuffledQueue.removeAt(0);
  }

  void _refillShuffledQueue() {
    final now = _now();
    final pool = <String>[
      ...coreMessages,
      if (now.hour >= 18) eveningMessage,
      if (now.weekday == DateTime.thursday || now.weekday == DateTime.friday)
        weekendMessage,
    ];
    pool.shuffle(_random);

    // ضمان عدم تكرار نفس آخر رسالة عند بدء دورة تدوير جديدة.
    if (pool.length > 1 && pool.first == _lastShownMessage) {
      final swapIdx = 1 + _random.nextInt(pool.length - 1);
      final tmp = pool[0];
      pool[0] = pool[swapIdx];
      pool[swapIdx] = tmp;
    }

    _shuffledQueue
      ..clear()
      ..addAll(pool);
  }

  void _cancelSchedulingTimers() {
    _scheduleTimer?.cancel();
    _scheduleTimer = null;
    _hideTimer?.cancel();
    _hideTimer = null;
    _scrollQuietTimer?.cancel();
    _scrollQuietTimer = null;
    _waveSafetyTimer?.cancel();
    _waveSafetyTimer = null;
  }

  void dispose() {
    _isDisposed = true;
    _cancelSchedulingTimers();
  }
}
