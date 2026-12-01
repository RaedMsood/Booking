import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mazaji_banner_manager.dart';

/// Emotional and interactive states of the Mazaji AI robot mascot.
enum MazajiRobotMood {
  greeting,
  tracking,
  idleHappy,
  curious,
  excited,
  sleepy,
}

/// Manages scroll-tracking eye targets, tilt, idle emotions, wave triggers,
/// and delegates scheduled signboard messages to [MazajiBannerManager].
class MazajiRobotController extends ChangeNotifier {
  MazajiRobotController({
    DateTime Function()? nowProvider,
    math.Random? random,
    int? maxMessagesPerSession,
  }) {
    _bannerManager = MazajiBannerManager(
      onChanged: _safeNotify,
      nowProvider: nowProvider,
      random: random,
      maxMessagesPerSession: maxMessagesPerSession,
    );
    _scheduleIdleChain();
  }

  late final MazajiBannerManager _bannerManager;

  MazajiRobotMood _mood = MazajiRobotMood.greeting;
  Offset _targetLookOffset = Offset.zero;
  double _targetTilt = 0.0;
  int _waveNonce = 1; // Starts at 1 so the robot greets on initial mount.
  bool _isDisposed = false;
  bool _isHomeTabActive = true;
  bool _isRouteCurrent = true;
  bool _isAppForeground = true;

  /// Smoothly updated by [MazajiRobotButton] so the external signboard overlay
  /// stays locked in phase with the robot's vertical float and pole rise.
  final ValueNotifier<double> floatSineNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<double> signProgressNotifier = ValueNotifier<double>(0.0);

  Timer? _scrollStopTimer;
  Timer? _curiousTimer;
  Timer? _excitedTimer;
  Timer? _sleepyTimer;
  Timer? _greetingEndTimer;
  Timer? _waveDelayTimer;

  MazajiRobotMood get mood => _mood;
  Offset get targetLookOffset => _targetLookOffset;
  double get targetTilt => _targetTilt;
  int get waveNonce => _waveNonce;
  bool get isSignboardVisible => _bannerManager.isVisible;
  String get currentSignboardMessage => _bannerManager.currentMessage;
  MazajiBannerManager get bannerManager => _bannerManager;

  bool get isLifecycleActive =>
      _isHomeTabActive && _isRouteCurrent && _isAppForeground;

  /// Whether the ambient background pulse / hover loop should tick right now.
  /// Pauses automatically during active vertical scroll or when off-screen.
  bool get shouldRunAmbientFloat =>
      isLifecycleActive && _mood != MazajiRobotMood.tracking;

  /// Updates whether the user is currently on the Home tab (index 0).
  void setHomeTabActive(bool isHome) {
    if (_isDisposed || _isHomeTabActive == isHome) return;
    _isHomeTabActive = isHome;
    _syncLifecycleState();
  }

  /// Updates whether the parent route hosting the dock is currently visible on top.
  void setRouteCurrent(bool isCurrent) {
    if (_isDisposed || _isRouteCurrent == isCurrent) return;
    _isRouteCurrent = isCurrent;
    _syncLifecycleState();
  }

  /// Updates whether the application is in the foreground.
  void setAppForeground(bool isForeground) {
    if (_isDisposed || _isAppForeground == isForeground) return;
    _isAppForeground = isForeground;
    _syncLifecycleState();
  }

  void _syncLifecycleState() {
    final active = isLifecycleActive;
    _bannerManager.setLifecycleActive(active);
    if (!active) {
      _cancelIdleTimers();
      _waveDelayTimer?.cancel();
      _greetingEndTimer?.cancel();
    } else if (_mood != MazajiRobotMood.tracking) {
      _scheduleIdleChain();
    }
    _safeNotify();
  }

  /// Processes vertical scroll notifications and updates the robot's gaze,
  /// tilt, and banner scroll-quiet timer without affecting horizontal carousels.
  bool handleScrollNotification(ScrollNotification notification) {
    if (_isDisposed) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0.0;
      if (delta.abs() < 0.4) return false;

      _cancelIdleTimers();
      _greetingEndTimer?.cancel();
      _waveDelayTimer?.cancel();

      if (delta.abs() > 1.0) {
        _bannerManager.onUserScrolled();
      }

      final clampedY = (delta / 14.0).clamp(-1.0, 1.0);
      final subtleX = (delta / 60.0).clamp(-0.22, 0.22);
      final clampedTilt = (delta / 180.0).clamp(-0.09, 0.09);

      final changed = _mood != MazajiRobotMood.tracking ||
          (_targetLookOffset.dy - clampedY).abs() > 0.14 ||
          (_targetTilt - clampedTilt).abs() > 0.015;

      _mood = MazajiRobotMood.tracking;
      if (changed) {
        _targetLookOffset = Offset(subtleX, clampedY);
        _targetTilt = clampedTilt;
        _safeNotify();
      }

      _scrollStopTimer?.cancel();
      _scrollStopTimer =
          Timer(const Duration(milliseconds: 420), _onScrollSettled);
    } else if (notification is ScrollEndNotification) {
      _scrollStopTimer?.cancel();
      _scrollStopTimer =
          Timer(const Duration(milliseconds: 220), _onScrollSettled);
    }

    return false;
  }

  void _onScrollSettled() {
    if (_isDisposed) return;

    _targetLookOffset = Offset.zero;
    _targetTilt = 0.0;
    _mood = MazajiRobotMood.idleHappy;
    _safeNotify();
    _scheduleIdleChain();
  }

  void _scheduleIdleChain() {
    _cancelIdleTimers();
    if (!isLifecycleActive) return;

    _greetingEndTimer?.cancel();
    if (_mood == MazajiRobotMood.greeting) {
      _greetingEndTimer = Timer(const Duration(milliseconds: 2300), () {
        if (_isDisposed || _mood != MazajiRobotMood.greeting) return;
        _mood = MazajiRobotMood.idleHappy;
        _targetLookOffset = Offset.zero;
        _safeNotify();
      });
    }

    _curiousTimer = Timer(const Duration(seconds: 5), () {
      if (_isDisposed || _mood == MazajiRobotMood.tracking) return;
      _mood = MazajiRobotMood.curious;
      _targetLookOffset = const Offset(0.45, -0.18);
      _targetTilt = 0.06;
      _safeNotify();
    });

    _excitedTimer = Timer(const Duration(seconds: 12), () {
      if (_isDisposed ||
          _mood == MazajiRobotMood.tracking ||
          !isLifecycleActive) {
        return;
      }
      _startWaveTransition(MazajiRobotMood.excited);
    });

    _sleepyTimer = Timer(const Duration(seconds: 21), () {
      if (_isDisposed ||
          _mood == MazajiRobotMood.tracking ||
          !isLifecycleActive) {
        return;
      }
      _mood = MazajiRobotMood.sleepy;
      _targetLookOffset = const Offset(0.0, 0.25);
      _targetTilt = -0.04;
      _safeNotify();
    });
  }

  void _startWaveTransition(MazajiRobotMood nextMood) {
    final wasSignboardShowing =
        _bannerManager.isVisible || signProgressNotifier.value > 0.05;
    _bannerManager.onWaveStarting();

    _waveDelayTimer?.cancel();
    if (wasSignboardShowing) {
      // Allow the signboard & pole to retract smoothly before freeing the arm.
      _waveDelayTimer = Timer(const Duration(milliseconds: 320), () {
        if (_isDisposed) return;
        _executeWave(nextMood);
      });
    } else {
      _executeWave(nextMood);
    }
  }

  void _executeWave(MazajiRobotMood nextMood) {
    _mood = nextMood;
    _targetLookOffset = Offset.zero;
    _targetTilt = 0.0;
    _waveNonce++;
    _safeNotify();
  }

  /// Called by [MazajiRobotButton] when a wave animation completes.
  void notifyWaveCompleted() {
    if (_isDisposed) return;
    _bannerManager.onWaveCompleted();
  }

  /// Permanently dismisses automatic signboard messages for this session when
  /// the user taps the (x) close icon.
  void dismissSignboard() {
    if (_isDisposed) return;
    _bannerManager.dismissPermanently();
  }

  /// Hides the signboard immediately when tapped to open the AI chat.
  void hideSignboardOnTap() {
    if (_isDisposed) return;
    _bannerManager.hideOnBannerTap();
  }

  /// Triggers an immediate cheerful greeting wave and hides any active signboard.
  void triggerGreeting() {
    if (_isDisposed) return;
    _cancelIdleTimers();
    _bannerManager.onWaveStarting();
    _mood = MazajiRobotMood.greeting;
    _targetLookOffset = Offset.zero;
    _targetTilt = 0.0;
    _waveNonce++;
    _safeNotify();
    _scheduleIdleChain();
  }

  void _cancelIdleTimers() {
    _scrollStopTimer?.cancel();
    _curiousTimer?.cancel();
    _excitedTimer?.cancel();
    _sleepyTimer?.cancel();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelIdleTimers();
    _greetingEndTimer?.cancel();
    _waveDelayTimer?.cancel();
    _bannerManager.dispose();
    floatSineNotifier.dispose();
    signProgressNotifier.dispose();
    super.dispose();
  }
}
