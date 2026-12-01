import 'dart:async';
import 'dart:math' as math;

/// Non-intrusive display manager for the Mazaji AI robot's signboard messages.
///
/// Enforces:
/// - Guaranteed initial welcome message 1.5s after opening wave completes (4.5s duration)
/// - 20-25s randomized cooldown between appearances
/// - Non-repeating shuffled rotation including time-aware (evening & weekend) tips
/// - Session cap (4-5 messages max per session)
/// - Immediate permanent session opt-out when dismissed with (x)
/// - Immediate hide on vertical scroll + 3s scroll-quiet gate before showing
/// - Automatic pause/hide when switching away from Home or pushing another route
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
    // Safety fallback in case controller is used without a mounted wave button.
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

  /// Called when the opening or periodic wave finishes so the arm is free.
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

  /// Hides any active signboard immediately before the robot starts waving.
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

  /// Must be called on deliberate vertical scroll activity in the Home page.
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
      // Cancel pending auto-show during scroll; it will reschedule 3s after
      // scroll stops or after remaining cooldown.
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

  /// Pauses/resumes automatic scheduling based on tab, route, and app state.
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
        // Ensure a fresh cooldown window upon returning if a message was cut short.
        _cooldownTargetTime = _now().add(_nextCooldownDuration());
      }
      return;
    }

    // Resumed back onto active Home screen.
    if (!_canScheduleAuto || !_hasCompletedInitialWave) return;
    if (!_hasShownWelcome) {
      _scheduleInitialWelcome();
    } else {
      _scheduleAfterCooldownIfNeeded(minDelay: const Duration(seconds: 3));
    }
  }

  /// Permanently stops automatic signboard messages for the rest of the session.
  void dismissPermanently() {
    if (_isDisposed) return;
    _permanentlyDismissed = true;
    _cancelSchedulingTimers();
    if (_isVisible) {
      _isVisible = false;
      onChanged();
    }
  }

  /// Hides the active signboard when tapped to open chat, preserving session
  /// eligibility for remaining messages on return.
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

    // Enforce the 3-second quiet window after any vertical scroll.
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

    // Guarantee the first message of the new cycle never repeats the previous one.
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
