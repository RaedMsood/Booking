import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_colors.dart';
import 'mazaji_robot_controller.dart';
import 'mazaji_robot_painter.dart';

/// زر دائري تفاعلي ومتحرك في الشريط السفلي يحتضن روبوت مزاجي الحي.
class MazajiRobotButton extends StatefulWidget {
  final MazajiRobotController controller;
  final VoidCallback onTap;
  final double? diameter;
  final LayerLink? layerLink;

  const MazajiRobotButton({
    super.key,
    required this.controller,
    required this.onTap,
    this.diameter,
    this.layerLink,
  });

  @override
  State<MazajiRobotButton> createState() => _MazajiRobotButtonState();
}

class _EyeTiltNotifier extends ChangeNotifier {
  Offset eyeOffset = Offset.zero;
  double headTilt = 0.0;

  void update(Offset nextEye, double nextTilt) {
    eyeOffset = nextEye;
    headTilt = nextTilt;
    notifyListeners();
  }
}

class _MazajiRobotButtonState extends State<MazajiRobotButton>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _auraOpacityAnimation;
  late final AnimationController _waveController;
  late final AnimationController _signController;
  late final AnimationController _blinkController;
  late final AnimationController _tapBounceController;
  late final Ticker _smoothingTicker;
  late final _EyeTiltNotifier _eyeTiltNotifier;

  Timer? _blinkScheduleTimer;
  int _lastHandledWaveNonce = 0;
  bool _floatGoingForward = true;

  double get _currentFloatSine =>
      math.sin(_floatController.value * math.pi - math.pi / 2);

  @override
  void initState() {
    super.initState();

    _eyeTiltNotifier = _EyeTiltNotifier();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
      value: 0.5,
    )
      ..addListener(() {
        widget.controller.floatSineNotifier.value = _currentFloatSine;
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _floatGoingForward = false;
          if (widget.controller.shouldRunAmbientFloat) {
            _floatController.reverse();
          }
        } else if (status == AnimationStatus.dismissed) {
          _floatGoingForward = true;
          if (widget.controller.shouldRunAmbientFloat) {
            _floatController.forward();
          }
        }
      });

    _auraOpacityAnimation = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.controller.notifyWaveCompleted();
        }
      });

    _signController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
      reverseDuration: const Duration(milliseconds: 300),
    )..addListener(() {
        final curved = _signController.status == AnimationStatus.reverse
            ? Curves.easeInCubic.transform(_signController.value)
            : Curves.easeOutBack.transform(_signController.value);
        widget.controller.signProgressNotifier.value = curved;
      });

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 130),
    );

    _tapBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _smoothingTicker = createTicker(_onTick);

    widget.controller.addListener(_onControllerChanged);

    // تلويحة ترحيبية خفيفة بعد التثبيت ليشاهد المستخدم التحية مباشرة.
    _lastHandledWaveNonce = widget.controller.waveNonce;
    _syncAmbientFloat();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        _playWave();
      }
    });

    _scheduleNextBlink();
  }

  void _syncAmbientFloat() {
    if (widget.controller.shouldRunAmbientFloat) {
      if (!_floatController.isAnimating) {
        if (_floatGoingForward) {
          _floatController.forward();
        } else {
          _floatController.reverse();
        }
      }
    } else if (_floatController.isAnimating) {
      _floatGoingForward = _floatController.status != AnimationStatus.reverse;
      _floatController.stop();
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    _syncAmbientFloat();

    if (widget.controller.waveNonce != _lastHandledWaveNonce) {
      _lastHandledWaveNonce = widget.controller.waveNonce;
      _playWave();
    }
    if ((widget.controller.targetLookOffset - _eyeTiltNotifier.eyeOffset)
                .distance >
            0.002 ||
        (widget.controller.targetTilt - _eyeTiltNotifier.headTilt).abs() >
            0.001) {
      if (!_smoothingTicker.isActive) {
        _smoothingTicker.start();
      }
    }
    if (widget.controller.isSignboardVisible &&
        _signController.status != AnimationStatus.forward &&
        _signController.status != AnimationStatus.completed) {
      widget.controller.floatSineNotifier.value = _currentFloatSine;
      _signController.forward();
    } else if (!widget.controller.isSignboardVisible &&
        _signController.status != AnimationStatus.reverse &&
        _signController.status != AnimationStatus.dismissed) {
      _signController.reverse();
    }
  }

  void _onTick(Duration _) {
    final targetEye = widget.controller.targetLookOffset;
    final targetTilt = widget.controller.targetTilt;

    final nextEye =
        Offset.lerp(_eyeTiltNotifier.eyeOffset, targetEye, 0.16) ?? targetEye;
    final nextTilt = _eyeTiltNotifier.headTilt +
        (targetTilt - _eyeTiltNotifier.headTilt) * 0.16;

    if ((nextEye - _eyeTiltNotifier.eyeOffset).distance > 0.002 ||
        (nextTilt - _eyeTiltNotifier.headTilt).abs() > 0.001) {
      _eyeTiltNotifier.update(nextEye, nextTilt);
    } else {
      _eyeTiltNotifier.update(targetEye, targetTilt);
      _smoothingTicker.stop();
    }
  }

  void _playWave() {
    if (!mounted) return;
    _waveController.forward(from: 0.0);
  }

  void _scheduleNextBlink() {
    _blinkScheduleTimer?.cancel();
    final delayMs = 3100 + math.Random().nextInt(2200);
    _blinkScheduleTimer = Timer(Duration(milliseconds: delayMs), () async {
      if (!mounted) return;
      if (widget.controller.isLifecycleActive &&
          widget.controller.mood != MazajiRobotMood.sleepy) {
        await _blinkController.forward();
        if (mounted) {
          await _blinkController.reverse();
        }
      }
      if (mounted) {
        _scheduleNextBlink();
      }
    });
  }

  Future<void> _handleTap() async {
    widget.controller.triggerGreeting();
    await _tapBounceController.forward(from: 0.0);
    if (mounted) {
      unawaited(_tapBounceController.reverse());
      widget.onTap();
    }
  }

  double _computeWaveRaise(double t) {
    if (t <= 0.0 || t >= 1.0) return 0.0;
    if (t < 0.22) {
      return Curves.easeOutCubic.transform(t / 0.22);
    }
    if (t > 0.76) {
      return 1.0 - Curves.easeInCubic.transform((t - 0.76) / 0.24);
    }
    return 1.0;
  }

  double _computeWaveAngle(double t) {
    if (t <= 0.16 || t >= 0.84) return 0.0;
    final activeT = (t - 0.16) / 0.68;
    final envelope = math.sin(activeT * math.pi);
    return envelope * math.sin(activeT * math.pi * 4.0) * 0.28;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _blinkScheduleTimer?.cancel();
    _smoothingTicker.dispose();
    _eyeTiltNotifier.dispose();
    _floatController.dispose();
    _waveController.dispose();
    _signController.dispose();
    _blinkController.dispose();
    _tapBounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.diameter ?? 58.r;
    final badgeSize = (size * 0.235).clamp(13.0, 18.0);

    // حاوية خارجية ثابتة + نبض هالة بالـ GPU + رسام CustomPaint معزول
    // (بدون استدعاء setState أو إعادة رسم اللوحة أثناء السكون).
    final orbBody = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.25, -0.35),
          radius: 0.98,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFE6F1FF),
            Color(0xFFC2DCFF),
          ],
          stops: [0.0, 0.56, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.26),
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFF39B8FF).withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // هالة داخلية ناعمة تنبض عبر FadeTransition على الـ GPU
          // دون إعادة رسم CustomPaint عندما يكون الروبوت ساكناً.
          FadeTransition(
            opacity: _auraOpacityAnimation,
            child: Container(
              width: size * 0.78,
              height: size * 0.78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF47F0FF).withValues(alpha: 0.24),
                    AppColors.primaryColor.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // ظل أرضي ثابت أسفل الدائرة ليظهر ارتفاع الروبوت وهبوطه بوضوح
                  // دون الحاجة لإعادة رسم اللوحة.
                  Positioned(
                    bottom: size * 0.012,
                    child: Container(
                      width: size * 0.45,
                      height: size * 0.09,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(size),
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF0033A8).withValues(alpha: 0.22),
                            const Color(0xFF0033A8).withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // إزاحة عمودية للطفو على الـ GPU حول طبقة RepaintBoundary المرسومة
                  // مسبقاً: صفر إعادة رسم للروبوت أثناء حركة الطفو.
                  AnimatedBuilder(
                    animation: Listenable.merge([
                      widget.controller.floatSineNotifier,
                      widget.controller,
                    ]),
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          _waveController,
                          _signController,
                          _blinkController,
                          _eyeTiltNotifier,
                          widget.controller,
                        ]),
                        builder: (context, _) {
                          return CustomPaint(
                            size: Size(size, size),
                            painter: MazajiRobotPainter(
                              mood: widget.controller.mood,
                              eyeOffset: _eyeTiltNotifier.eyeOffset,
                              headTilt: _eyeTiltNotifier.headTilt,
                              waveRaise:
                                  _computeWaveRaise(_waveController.value),
                              waveAngle:
                                  _computeWaveAngle(_waveController.value),
                              signProgress: widget
                                  .controller.signProgressNotifier.value,
                              blinkFactor: _blinkController.value,
                              drawGroundShadow: false,
                            ),
                          );
                        },
                      ),
                    ),
                    builder: (context, robotChild) {
                      final dy = MazajiRobotPainter.computeFloatDy(
                        size,
                        widget.controller.floatSineNotifier.value,
                        isSleepy:
                            widget.controller.mood == MazajiRobotMood.sleepy,
                      );
                      return Transform.translate(
                        offset: Offset(0, dy),
                        child: robotChild,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // إطار أبيض منفصل فوق الدائرة كي لا يضغط حدود مساحة الرسم.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: (size * 0.037).clamp(2.0, 2.8),
                ),
              ),
              child: SizedBox(width: size, height: size),
            ),
          ),
          // شارة نجمة الذكاء الاصطناعي الصغيرة في الزاوية العلوية متناسبة مع القطر
          Positioned(
            top: -size * 0.015,
            left: -size * 0.015,
            child: MazajiSparkBadge(
              size: badgeSize,
              borderWidth: 1.5,
              shadowAlpha: 0.35,
            ),
          ),
        ],
      ),
    );

    final orb = GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _tapBounceController,
        child: orbBody,
        builder: (context, child) {
          final tapScale =
              1.0 + math.sin(_tapBounceController.value * math.pi) * 0.09;
          return Transform.scale(
            scale: tapScale,
            child: child,
          );
        },
      ),
    );

    if (widget.layerLink != null) {
      return CompositedTransformTarget(
        link: widget.layerLink!,
        child: orb,
      );
    }
    return orb;
  }
}

/// شارة شرارة الذكاء الاصطناعي الدائرية الموحدة لزر الروبوت وبطاقة اللافتة.
class MazajiSparkBadge extends StatelessWidget {
  final double size;
  final double borderWidth;
  final double shadowAlpha;

  const MazajiSparkBadge({
    super.key,
    required this.size,
    this.borderWidth = 0.0,
    this.shadowAlpha = 0.30,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF39B8FF), AppColors.primaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: borderWidth > 0
            ? Border.all(color: Colors.white, width: borderWidth)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: shadowAlpha),
            blurRadius: 6,
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome,
        size: size * 0.56,
        color: Colors.white,
      ),
    );
  }
}
