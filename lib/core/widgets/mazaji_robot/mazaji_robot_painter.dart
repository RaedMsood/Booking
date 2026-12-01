import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'mazaji_robot_controller.dart';

/// يرسم تميمة روبوت مزاجي بتظليل ثلاثي الأبعاد مع أذرع متصلة ووشاح عنق،
/// وسماعات متوهجة، وشعار مزاجي على الصدر، وتعابير وجه تتبع التمرير.
class MazajiRobotPainter extends CustomPainter {
  final MazajiRobotMood mood;
  final Offset eyeOffset;
  final double headTilt;
  final double floatValue; // من -1.0 إلى 1.0
  final double waveRaise; // من 0.0 (منخفضة) إلى 1.0 (مرفوعة للتلويح)
  final double waveAngle; // زاوية اهتزاز اليد أثناء التلويح بالراديان
  final double signProgress; // من 0.0 (مخفية) إلى 1.0 (ممسكة بعصا اللافتة)
  final double blinkFactor; // من 0.0 (مفتوحة) إلى 1.0 (مغمضة)
  final double glowPulse; // من 0.0 إلى 1.0
  final bool drawGroundShadow;

  /// الإحداثي X النسبي لمركز قبضة الروبوت عند الإمساك بعصا اللافتة.
  static const double handXNorm = 0.8701;

  /// الإحداثي Y النسبي (من الأعلى) لمركز قبضة الروبوت عند الإمساك بعصا اللافتة.
  static const double handYNorm = 0.6542;

  /// يحسب الإزاحة العمودية للطفو بالبكسل المنطقي لقطر [diameter]
  /// مع إزاحة بسيطة للأسفل تمنع انقصاص السماعة وتحقق طفواً واضحاً (~5.5px).
  static double computeFloatDy(
    double diameter,
    double floatValue, {
    bool isSleepy = false,
  }) {
    final effective = isSleepy ? floatValue * 0.55 : floatValue;
    return (0.015 + effective * 0.038) * diameter * 1.13;
  }

  const MazajiRobotPainter({
    required this.mood,
    required this.eyeOffset,
    required this.headTilt,
    this.floatValue = 0.0,
    required this.waveRaise,
    required this.waveAngle,
    required this.signProgress,
    required this.blinkFactor,
    this.glowPulse = 0.65,
    this.drawGroundShadow = true,
  });

  static const Color _cyanGlow = Color(0xFF4CF2FF);
  static const Color _cyanCore = Color(0xFFB5FCFF);
  static const Color _brightBlue = Color(0xFF4DB8FF);
  static const Color _royalBlue = Color(0xFF0E63FF);
  static const Color _deepBlue = Color(0xFF0033A8);
  static const Color _navyShadow = Color(0xFF031B63);
  static const Color _visorDark = Color(0xFF09102A);
  static const Color _visorMid = Color(0xFF172863);

  @override
  void paint(Canvas canvas, Size size) {
    final base = math.min(size.width, size.height);
    final s = base * 1.13;
    final cx = size.width * 0.5;
    final cy = size.height * 0.49;

    final effectiveFloat =
        mood == MazajiRobotMood.sleepy ? floatValue * 0.55 : floatValue;
    final floatDy = effectiveFloat * s * 0.028;

    // 1. ظل محيطي ناعم أسفل الجسم (تدرّج دائري بدلاً من MaskFilter.blur للأداء).
    if (drawGroundShadow) {
      final shadowScale = 1.0 - (effectiveFloat * 0.12);
      final shadowCenter = Offset(cx, cy + s * 0.415);
      canvas.drawOval(
        Rect.fromCenter(
          center: shadowCenter,
          width: s * 0.40 * shadowScale,
          height: s * 0.08 * shadowScale,
        ),
        Paint()
          ..shader = ui.Gradient.radial(
            shadowCenter,
            s * 0.21 * shadowScale,
            [
              _deepBlue.withValues(alpha: 0.20 * shadowScale),
              _deepBlue.withValues(alpha: 0.0),
            ],
          ),
      );
    }

    canvas.save();
    canvas.translate(cx, cy + floatDy);

    // 2. ذيل الوشاح خلف الكتف الأيسر
    _drawScarfTail(canvas, s, effectiveFloat);

    // 3. الجذع ثلاثي الأبعاد وشعار مزاجي على الصدر (يُرسم قبل الذراعين والوشاح)
    _drawTorso(canvas, s);

    // 4. الذراع اليسرى المنحنية مع الكم الأبيض والقفاز
    _drawLeftArm(canvas, s, effectiveFloat);

    // 5. الذراع اليمنى المفصلية: تستقر لأسفل، تمسك بعصا اللافتة، أو ترتفع للتلويح
    _drawWavingRightArm(canvas, s, effectiveFloat);

    // 6. الوشاح المنسدل حول الرقبة مع ظله على الصدر
    _drawNeckScarf(canvas, s);

    // 7. الخوذة + السماعات المضيئة + الشاشة الزجاجية + العيون التفاعلية
    canvas.save();
    canvas.translate(0, -s * 0.06);
    canvas.rotate(headTilt);
    _drawHeadphones(canvas, s);
    _drawHeadShell(canvas, s);
    _drawChinContactShadow(canvas, s);
    _drawVisorAndFace(canvas, s);
    canvas.restore();

    canvas.restore();
  }

  void _drawScarfTail(Canvas canvas, double s, double floatVal) {
    final flutter = floatVal * s * 0.016;

    // الطية السفلية الخلفية لذيل الوشاح لإعطاء عمق للنسيج
    final backFold = Path()
      ..moveTo(-s * 0.13, s * 0.125)
      ..cubicTo(
        -s * 0.21,
        s * 0.135,
        -s * 0.265,
        s * 0.12 + flutter * 0.6,
        -s * 0.295,
        s * 0.088 + flutter * 0.8,
      )
      ..cubicTo(
        -s * 0.275,
        s * 0.158 + flutter * 0.4,
        -s * 0.21,
        s * 0.175,
        -s * 0.13,
        s * 0.162,
      )
      ..close();

    canvas.drawPath(
      backFold,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(-s * 0.295, s * 0.088),
          Offset(-s * 0.13, s * 0.175),
          [const Color(0xFF0A49CF), _navyShadow],
        ),
    );

    // الشريط الأمامي الرئيسي لذيل الوشاح بطرف دائري ناعم
    final frontTail = Path()
      ..moveTo(-s * 0.145, s * 0.095)
      ..cubicTo(
        -s * 0.22,
        s * 0.095 + flutter * 0.3,
        -s * 0.285,
        s * 0.065 + flutter * 0.8,
        -s * 0.325,
        s * 0.038 + flutter,
      )
      ..quadraticBezierTo(
        -s * 0.34,
        s * 0.062 + flutter,
        -s * 0.312,
        s * 0.086 + flutter * 0.85,
      )
      ..cubicTo(
        -s * 0.265,
        s * 0.125 + flutter * 0.4,
        -s * 0.20,
        s * 0.138,
        -s * 0.14,
        s * 0.14,
      )
      ..close();

    canvas.drawPath(
      frontTail,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(-s * 0.25, s * 0.035),
          Offset(-s * 0.21, s * 0.145),
          [_brightBlue, _royalBlue, _deepBlue],
          [0.0, 0.55, 1.0],
        ),
    );

    // لمعة خفيفة على الحافة العلوية لذيل الوشاح
    final ridgePath = Path()
      ..moveTo(-s * 0.16, s * 0.104)
      ..cubicTo(
        -s * 0.225,
        s * 0.102 + flutter * 0.3,
        -s * 0.28,
        s * 0.074 + flutter * 0.8,
        -s * 0.318,
        s * 0.048 + flutter * 0.95,
      );
    canvas.drawPath(
      ridgePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.011
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.42),
    );
  }

  void _drawTorso(Canvas canvas, double s) {
    final torsoRect = Rect.fromCenter(
      center: Offset(0, s * 0.255),
      width: s * 0.335,
      height: s * 0.265,
    );
    final torsoRRect = RRect.fromRectAndCorners(
      torsoRect,
      topLeft: Radius.circular(s * 0.125),
      topRight: Radius.circular(s * 0.125),
      bottomLeft: Radius.circular(s * 0.165),
      bottomRight: Radius.circular(s * 0.165),
    );

    // هيكل الجذع اللامع بتظليل ثلاثي الأبعاد
    canvas.drawRRect(
      torsoRRect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-s * 0.07, s * 0.18),
          s * 0.28,
          [
            Colors.white,
            const Color(0xFFE7F0FE),
            const Color(0xFFABC4EC),
          ],
          [0.0, 0.58, 1.0],
        ),
    );

    // الدرع الأزرق الملتف على الصدر
    canvas.save();
    canvas.clipRRect(torsoRRect);
    final chestPlate = Path()
      ..moveTo(-s * 0.20, s * 0.115)
      ..lineTo(s * 0.20, s * 0.115)
      ..lineTo(s * 0.20, s * 0.265)
      ..cubicTo(
        s * 0.10,
        s * 0.34,
        -s * 0.10,
        s * 0.34,
        -s * 0.20,
        s * 0.265,
      )
      ..close();
    canvas.drawPath(
      chestPlate,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-s * 0.05, s * 0.19),
          s * 0.26,
          [const Color(0xFF39A0FF), _royalBlue, _deepBlue],
          [0.0, 0.58, 1.0],
        ),
    );

    // ظل ناعم من الوشاح على درع الصدر
    final scarfShadow = Path()
      ..moveTo(-s * 0.19, s * 0.135)
      ..quadraticBezierTo(0, s * 0.205, s * 0.19, s * 0.135)
      ..lineTo(s * 0.19, s * 0.185)
      ..quadraticBezierTo(0, s * 0.245, -s * 0.19, s * 0.185)
      ..close();
    canvas.drawPath(
      scarfShadow,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, s * 0.145),
          Offset(0, s * 0.235),
          [
            _navyShadow.withValues(alpha: 0.45),
            _navyShadow.withValues(alpha: 0.0),
          ],
        ),
    );
    canvas.restore();

    // ميدالية شعار مزاجي المضيئة في الصدر
    final badgeCenter = Offset(0, s * 0.258);
    final badgeRadius = s * 0.063;

    // هالة سماوية خارجية
    canvas.drawCircle(
      badgeCenter,
      badgeRadius + s * 0.022,
      Paint()
        ..shader = ui.Gradient.radial(
          badgeCenter,
          badgeRadius + s * 0.022,
          [
            _cyanGlow.withValues(alpha: 0.34 + glowPulse * 0.16),
            _cyanGlow.withValues(alpha: 0.0),
          ],
        ),
    );

    // الإطار المعدني الخارجي للميدالية
    canvas.drawCircle(
      badgeCenter,
      badgeRadius,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, badgeCenter.dy - badgeRadius),
          Offset(0, badgeCenter.dy + badgeRadius),
          [_navyShadow, const Color(0xFF288CFF)],
        ),
    );

    // القلب الداخلي المضيء للميدالية
    canvas.drawCircle(
      badgeCenter,
      badgeRadius * 0.84,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-s * 0.014, badgeCenter.dy - s * 0.016),
          badgeRadius * 1.1,
          [const Color(0xFF47B7FF), _royalBlue, _deepBlue],
          [0.0, 0.65, 1.0],
        ),
    );

    // حافة عاكسة حادة
    canvas.drawCircle(
      badgeCenter,
      badgeRadius * 0.86,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.007
        ..color = _cyanGlow.withValues(alpha: 0.7),
    );

    // شعار حرف M الخاص بمزاجي مع ظل خفيف
    final mW = s * 0.062;
    final mL = badgeCenter.dx - mW * 0.5;
    final mR = badgeCenter.dx + mW * 0.5;
    final mTop = badgeCenter.dy - s * 0.021;
    final mBot = badgeCenter.dy + s * 0.024;

    final mPath = Path()
      ..moveTo(mL, mBot)
      ..lineTo(mL, mTop)
      ..quadraticBezierTo(badgeCenter.dx, badgeCenter.dy + s * 0.015, mR, mTop)
      ..lineTo(mR, mBot);

    canvas.drawPath(
      mPath.shift(Offset(0, s * 0.004)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.013
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _navyShadow.withValues(alpha: 0.45),
    );
    canvas.drawPath(
      mPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.022
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _cyanGlow.withValues(alpha: 0.38),
    );
    canvas.drawPath(
      mPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.0115
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  void _drawLeftArm(Canvas canvas, double s, double floatVal) {
    canvas.save();
    canvas.translate(-s * 0.145, s * 0.155);
    canvas.rotate(floatVal * 0.035);
    canvas.translate(s * 0.145, -s * 0.155);

    // كم منحني طبيعي يلتف بجانب الجذع الأيسر
    final sleevePath = Path()
      ..moveTo(-s * 0.14, s * 0.145)
      ..cubicTo(
        -s * 0.225,
        s * 0.165,
        -s * 0.245,
        s * 0.225,
        -s * 0.225,
        s * 0.285,
      )
      ..lineTo(-s * 0.145, s * 0.275)
      ..cubicTo(
        -s * 0.155,
        s * 0.23,
        -s * 0.145,
        s * 0.19,
        -s * 0.125,
        s * 0.175,
      )
      ..close();

    // ظل ناعم خلف الكم على حافة الجذع
    canvas.drawPath(
      sleevePath.shift(Offset(s * 0.012, s * 0.01)),
      Paint()..color = _navyShadow.withValues(alpha: 0.16),
    );

    canvas.drawPath(
      sleevePath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(-s * 0.24, s * 0.17),
          Offset(-s * 0.13, s * 0.28),
          [_brightBlue, _royalBlue, _deepBlue],
          [0.0, 0.5, 1.0],
        ),
    );

    // لمعة إضاءة على الحافة الخارجية للذراع
    final armShine = Path()
      ..moveTo(-s * 0.155, s * 0.16)
      ..cubicTo(
        -s * 0.212,
        s * 0.18,
        -s * 0.228,
        s * 0.225,
        -s * 0.215,
        s * 0.268,
      );
    canvas.drawPath(
      armShine,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.012
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // كم معصم أبيض منحني ثلاثي الأبعاد
    canvas.save();
    canvas.translate(-s * 0.185, s * 0.282);
    canvas.rotate(-0.14);
    final cuffRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.095, height: s * 0.036),
      Radius.circular(s * 0.018),
    );
    canvas.drawRRect(
      cuffRRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(-s * 0.048, 0),
          Offset(s * 0.048, 0),
          [Colors.white, const Color(0xFFE7F0FE), const Color(0xFFAEC8EC)],
          [0.0, 0.55, 1.0],
        ),
    );

    // يد قفازة ثلاثية الأبعاد مع الإبهام والأصابع المطوية
    final handCenter = Offset(0, s * 0.046);
    canvas.drawOval(
      Rect.fromCenter(center: handCenter, width: s * 0.092, height: s * 0.082),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-s * 0.018, handCenter.dy - s * 0.018),
          s * 0.068,
          [_brightBlue, _royalBlue, _deepBlue],
          [0.0, 0.62, 1.0],
        ),
    );
    // الإبهام الداخلي الطبيعي
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.038, handCenter.dy - s * 0.008),
        width: s * 0.032,
        height: s * 0.044,
      ),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(s * 0.035, handCenter.dy - s * 0.012),
          s * 0.03,
          [const Color(0xFF63C4FF), _royalBlue],
        ),
    );
    canvas.restore();
    canvas.restore();
  }

  void _drawWavingRightArm(Canvas canvas, double s, double floatVal) {
    final t = waveRaise.clamp(0.0, 1.0);
    final signT = signProgress.clamp(0.0, 1.0);
    final effectiveSign = signT * (1.0 - t);

    // تتحرك الذراع بين وضعية الراحة للأسفل (+2.50 rad) والإمساك
    // بعصا اللافتة (+1.50 rad) والتلويح (+0.86 rad).
    final restAngle = 2.50 - (floatVal * 0.045);
    const holdPoleAngle = 1.50;
    const waveBaseAngle = 0.86;
    final idleOrHoldAngle = ui.lerpDouble(restAngle, holdPoleAngle, effectiveSign)!;
    final armAngle = ui.lerpDouble(idleOrHoldAngle, waveBaseAngle, t)! + waveAngle;

    canvas.save();
    canvas.translate(s * 0.148, s * 0.158);
    canvas.rotate(armAngle);

    // ذراع منحنية متدرجة السمك من الكتف حتى المعصم
    final armPath = Path()
      ..moveTo(-s * 0.034, s * 0.012)
      ..cubicTo(
        -s * 0.048,
        -s * 0.04,
        -s * 0.052,
        -s * 0.088,
        -s * 0.046,
        -s * 0.132,
      )
      ..lineTo(s * 0.046, -s * 0.132)
      ..cubicTo(
        s * 0.052,
        -s * 0.082,
        s * 0.046,
        -s * 0.036,
        s * 0.034,
        s * 0.012,
      )
      ..close();

    canvas.drawPath(
      armPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(s * 0.048, -s * 0.08),
          Offset(-s * 0.048, -s * 0.04),
          [_brightBlue, _royalBlue, _deepBlue],
          [0.0, 0.52, 1.0],
        ),
    );

    // لمعة خفيفة على الحافة الخارجية للذراع
    final armHighlight = Path()
      ..moveTo(s * 0.026, -s * 0.01)
      ..quadraticBezierTo(s * 0.043, -s * 0.068, s * 0.036, -s * 0.122);
    canvas.drawPath(
      armHighlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.011
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.42),
    );

    // كم معصم أبيض ثلاثي الأبعاد
    final cuffRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -s * 0.138),
        width: s * 0.102,
        height: s * 0.035,
      ),
      Radius.circular(s * 0.0175),
    );
    canvas.drawRRect(
      cuffRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(s * 0.05, -s * 0.138),
          Offset(-s * 0.05, -s * 0.138),
          [Colors.white, const Color(0xFFE7F0FE), const Color(0xFFAAC4EB)],
          [0.0, 0.55, 1.0],
        ),
    );

    // اليد: تتحول بسلاسة بين وضعية القبضة الممسكة بالعصا
    // والكف المفتوح بخمسة أصابع أثناء التلويح.
    final handCenter = Offset(0, -s * 0.180);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, -s * 0.152),
        width: s * 0.072,
        height: s * 0.02,
      ),
      Paint()..color = _navyShadow.withValues(alpha: 0.25),
    );

    if (t > 0.08) {
      final fingerReveal = t.clamp(0.0, 1.0);
      final fingers = [
        [-0.042, -0.177, 0.023, 0.046, -0.68], // الإبهام
        [-0.031, -0.217, 0.020, 0.048, -0.26], // السبابة
        [-0.008, -0.229, 0.021, 0.054, -0.04], // الوسطى
        [0.017, -0.224, 0.020, 0.050, 0.18], // البنصر
        [0.038, -0.208, 0.018, 0.040, 0.42], // الخنصر
      ];

      for (final f in fingers) {
        canvas.save();
        final fx = ui.lerpDouble(0.0, f[0] * s, fingerReveal)!;
        final fy = ui.lerpDouble(-0.180 * s, f[1] * s, fingerReveal)!;
        canvas.translate(fx, fy);
        canvas.rotate(f[4] * fingerReveal);
        final fRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: f[2] * s,
            height: f[3] * s * (0.4 + 0.6 * fingerReveal),
          ),
          Radius.circular(f[2] * s * 0.5),
        );
        canvas.drawRRect(
          fRect,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, -f[3] * s * 0.5),
              Offset(0, f[3] * s * 0.5),
              [const Color(0xFF6BC9FF), _royalBlue, _deepBlue],
              [0.0, 0.6, 1.0],
            ),
        );
        canvas.restore();
      }
    }

    // قبضة الكف الرئيسية المظللة
    canvas.drawOval(
      Rect.fromCenter(
        center: handCenter,
        width: s * 0.090,
        height: s * 0.074,
      ),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(s * 0.012, handCenter.dy - s * 0.015),
          s * 0.065,
          [const Color(0xFF69C6FF), _royalBlue, _deepBlue],
          [0.0, 0.62, 1.0],
        ),
    );

    // الإبهام الطبيعي
    if (t < 0.75) {
      final thumbAlpha = (1.0 - (t / 0.75)).clamp(0.0, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(s * 0.034, handCenter.dy + s * 0.004),
          width: s * 0.032,
          height: s * 0.044,
        ),
        Paint()
          ..color = const Color(0xFF4FB8FF).withValues(alpha: thumbAlpha),
      );
    }

    canvas.restore();
  }

  void _drawNeckScarf(Canvas canvas, double s) {
    // طوق الوشاح الملتف على شكل حرف U حول الرقبة
    final scarfPath = Path()
      ..moveTo(-s * 0.175, s * 0.095)
      ..quadraticBezierTo(0, s * 0.132, s * 0.175, s * 0.095)
      ..cubicTo(
        s * 0.215,
        s * 0.105,
        s * 0.215,
        s * 0.158,
        s * 0.165,
        s * 0.168,
      )
      ..quadraticBezierTo(0, s * 0.202, -s * 0.165, s * 0.168)
      ..cubicTo(
        -s * 0.215,
        s * 0.158,
        -s * 0.215,
        s * 0.105,
        -s * 0.175,
        s * 0.095,
      )
      ..close();

    // تظليل قماشي متدرج من الطية العليا الفاتحة إلى الأسفل الداكن
    canvas.drawPath(
      scarfPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, s * 0.098),
          Offset(0, s * 0.195),
          [
            const Color(0xFF66C5FF),
            const Color(0xFF1D7FFF),
            _royalBlue,
            _deepBlue,
          ],
          [0.0, 0.32, 0.72, 1.0],
        ),
    );

    // التفاف الشريط الأبيض بانسيابية فوق الوشاح ثلاثي الأبعاد
    canvas.save();
    canvas.clipPath(scarfPath);
    final whiteWrap = Path()
      ..moveTo(s * 0.005, s * 0.095)
      ..quadraticBezierTo(s * 0.055, s * 0.10, s * 0.088, s * 0.095)
      ..cubicTo(
        s * 0.068,
        s * 0.145,
        s * 0.052,
        s * 0.175,
        s * 0.035,
        s * 0.20,
      )
      ..lineTo(-s * 0.032, s * 0.20)
      ..cubicTo(
        -s * 0.015,
        s * 0.168,
        -s * 0.004,
        s * 0.138,
        s * 0.005,
        s * 0.095,
      )
      ..close();

    canvas.drawPath(
      whiteWrap,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(s * 0.02, s * 0.10),
          Offset(s * 0.02, s * 0.195),
          [Colors.white, const Color(0xFFEAF3FF), const Color(0xFFBAD1F3)],
          [0.0, 0.55, 1.0],
        ),
    );

    // خط ثنية خفيف على الجانب الأيسر من الوشاح لملمس واقعي
    final foldLine = Path()
      ..moveTo(-s * 0.14, s * 0.118)
      ..quadraticBezierTo(-s * 0.09, s * 0.145, -s * 0.035, s * 0.155);
    canvas.drawPath(
      foldLine,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..strokeCap = StrokeCap.round
        ..color = _navyShadow.withValues(alpha: 0.28),
    );
    canvas.restore();

    // لمعة ناعمة على الحافة العلوية للوشاح
    final topRim = Path()
      ..moveTo(-s * 0.155, s * 0.106)
      ..quadraticBezierTo(0, s * 0.142, s * 0.155, s * 0.106);
    canvas.drawPath(
      topRim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.008
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  void _drawChinContactShadow(Canvas canvas, double s) {
    // ظل تماس خفيف أسفل ذقن الخوذة
    final center = Offset(0, s * 0.168);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: s * 0.30,
        height: s * 0.045,
      ),
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          s * 0.15,
          [_navyShadow.withValues(alpha: 0.22), _navyShadow.withValues(alpha: 0.0)],
        ),
    );
  }

  void _drawHeadphones(Canvas canvas, double s) {
    // قوس السماعة المضيء فوق الخوذة
    final bandRect = Rect.fromCenter(
      center: Offset(0, -s * 0.035),
      width: s * 0.61,
      height: s * 0.55,
    );
    final bandPath = Path()..addArc(bandRect, math.pi * 1.03, math.pi * 0.94);

    // هالة توهّج سماوية خارجية
    canvas.drawPath(
      bandPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.072
        ..strokeCap = StrokeCap.round
        ..color = _brightBlue.withValues(alpha: 0.20 + glowPulse * 0.12),
    );

    // القوس الرئيسي للسماعة
    canvas.drawPath(
      bandPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.042
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          Offset(0, -s * 0.31),
          Offset(0, -s * 0.04),
          [const Color(0xFF9DF3FF), _brightBlue, _royalBlue],
          [0.0, 0.52, 1.0],
        ),
    );

    // لمعة ضوئية أعلى قوس السماعة
    final highlightArc =
        Path()..addArc(bandRect, math.pi * 1.18, math.pi * 0.64);
    canvas.drawPath(
      highlightArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.011
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.68),
    );

    // سماعتا الأذن اليسرى واليمنى متعددة الطبقات
    for (final dir in [-1.0, 1.0]) {
      final cupCenter = Offset(dir * s * 0.282, -s * 0.045);

      // وسادة داخلية ناعمة تحتضن الخوذة
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(dir * s * 0.258, -s * 0.045),
            width: s * 0.05,
            height: s * 0.175,
          ),
          Radius.circular(s * 0.025),
        ),
        Paint()..color = _deepBlue,
      );

      // الغلاف الخارجي للسماعة
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: cupCenter,
            width: s * 0.088,
            height: s * 0.162,
          ),
          Radius.circular(s * 0.044),
        ),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cupCenter.dx, cupCenter.dy - s * 0.08),
            Offset(cupCenter.dx, cupCenter.dy + s * 0.08),
            [const Color(0xFF5DC4FF), _royalBlue, _deepBlue],
            [0.0, 0.55, 1.0],
          ),
      );

      // إضاءة LED سماوية متوهجة في منتصف السماعة
      final ledCenter = Offset(dir * s * 0.303, -s * 0.045);
      canvas.drawOval(
        Rect.fromCenter(
          center: ledCenter,
          width: s * 0.052,
          height: s * 0.105,
        ),
        Paint()
          ..shader = ui.Gradient.radial(
            ledCenter,
            s * 0.055,
            [
              _cyanGlow.withValues(alpha: 0.58 + glowPulse * 0.22),
              _cyanGlow.withValues(alpha: 0.0),
            ],
          ),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: ledCenter,
          width: s * 0.024,
          height: s * 0.068,
        ),
        Paint()..color = _cyanCore,
      );
    }
  }

  void _drawHeadShell(Canvas canvas, double s) {
    final headRect = Rect.fromCenter(
      center: Offset(0, -s * 0.05),
      width: s * 0.53,
      height: s * 0.435,
    );
    final headRRect = RRect.fromRectAndRadius(
      headRect,
      Radius.circular(s * 0.188),
    );

    // حافة ظل خفيفة حول الخوذة
    canvas.drawRRect(
      headRRect.inflate(s * 0.012),
      Paint()..color = _deepBlue.withValues(alpha: 0.10),
    );

    // هيكل الخوذة الأبيض ثلاثي الأبعاد
    canvas.drawRRect(
      headRRect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(-s * 0.11, -s * 0.18),
          s * 0.39,
          [
            Colors.white,
            const Color(0xFFF1F7FF),
            const Color(0xFFBBD2F5),
          ],
          [0.0, 0.56, 1.0],
        ),
    );

    // انعكاس ضوئي ناعم أعلى الخوذة
    canvas.save();
    canvas.clipRRect(headRRect);
    final specCenter = Offset(-s * 0.09, -s * 0.22);
    canvas.drawOval(
      Rect.fromCenter(
        center: specCenter,
        width: s * 0.22,
        height: s * 0.055,
      ),
      Paint()
        ..shader = ui.Gradient.radial(
          specCenter,
          s * 0.11,
          [Colors.white.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0.0)],
        ),
    );
    canvas.restore();
  }

  void _drawVisorAndFace(Canvas canvas, double s) {
    final visorRect = Rect.fromCenter(
      center: Offset(0, -s * 0.042),
      width: s * 0.415,
      height: s * 0.305,
    );
    final visorRRect = RRect.fromRectAndRadius(
      visorRect,
      Radius.circular(s * 0.122),
    );

    // إطار معدني بارز حول الشاشة الداكنة
    canvas.drawRRect(
      visorRRect.inflate(s * 0.007),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, visorRect.top),
          Offset(0, visorRect.bottom),
          [const Color(0xFF90C2FF), const Color(0xFF20459F)],
        ),
    );

    // زجاج الشاشة الداكن اللامع
    canvas.drawRRect(
      visorRRect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(0, -s * 0.065),
          s * 0.24,
          [_visorMid, _visorDark, const Color(0xFF040819)],
          [0.0, 0.62, 1.0],
        ),
    );

    // انعكاس الزجاج المنحني + تعابير الوجه المضيئة
    canvas.save();
    canvas.clipRRect(visorRRect);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-s * 0.055, visorRect.top + s * 0.032),
        width: s * 0.27,
        height: s * 0.075,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.10),
    );

    final faceShift = Offset(
      eyeOffset.dx * s * 0.042,
      eyeOffset.dy * s * 0.038,
    );
    canvas.translate(faceShift.dx, faceShift.dy);
    _drawFacialFeatures(canvas, s);
    canvas.restore();
  }

  void _drawBothEyes(
    Canvas canvas,
    Offset left,
    Offset right,
    void Function(Offset center) drawEye,
  ) {
    drawEye(left);
    drawEye(right);
  }

  void _drawNeonPath(
    Canvas canvas,
    Path path, {
    double glowWidth = 0.0,
    double coreWidth = 0.0,
  }) {
    final isStroke = coreWidth > 0.0;
    canvas.drawPath(path, _glowPaint(glowWidth, stroke: isStroke));
    canvas.drawPath(path, _corePaint(coreWidth, stroke: isStroke));
  }

  void _drawFacialFeatures(Canvas canvas, double s) {
    final eyeY = -s * 0.062;
    final eyeSpacing = s * 0.086;
    final leftCenter = Offset(-eyeSpacing, eyeY);
    final rightCenter = Offset(eyeSpacing, eyeY);

    final openScale = (1.0 - blinkFactor).clamp(0.08, 1.0);

    if (openScale < 0.22) {
      _drawBothEyes(
        canvas,
        leftCenter,
        rightCenter,
        (c) => _drawGlowingLineEye(canvas, c, s * 0.068, s),
      );
      _drawSmile(canvas, s, scale: 0.85);
      return;
    }

    switch (mood) {
      case MazajiRobotMood.greeting:
      case MazajiRobotMood.idleHappy:
        _drawBothEyes(
          canvas,
          leftCenter,
          rightCenter,
          (c) => _drawHappyArcEye(canvas, c, s, openScale),
        );
        _drawOpenDSmile(canvas, s);
        break;

      case MazajiRobotMood.tracking:
        _drawBothEyes(
          canvas,
          leftCenter,
          rightCenter,
          (c) => _drawTrackingPillEye(canvas, c, s, openScale, 1.0),
        );
        _drawSmile(canvas, s);
        break;

      case MazajiRobotMood.curious:
        _drawTrackingPillEye(canvas, leftCenter, s, openScale * 0.82, 0.9);
        _drawTrackingPillEye(canvas, rightCenter, s, openScale * 1.15, 1.12);
        _drawCuriousMouth(canvas, s);
        break;

      case MazajiRobotMood.excited:
        _drawBothEyes(
          canvas,
          leftCenter,
          rightCenter,
          (c) => _drawSparkleEye(canvas, c, s * 0.048 * openScale),
        );
        _drawOpenDSmile(canvas, s);
        break;

      case MazajiRobotMood.sleepy:
        _drawBothEyes(
          canvas,
          leftCenter,
          rightCenter,
          (c) => _drawSleepyEye(canvas, c, s),
        );
        _drawTinySleepyMouth(canvas, s);
        break;
    }
  }

  Paint _glowPaint(double strokeWidth, {bool stroke = true}) {
    return Paint()
      ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = strokeWidth * 1.85
      ..strokeCap = StrokeCap.round
      ..color = _cyanGlow.withValues(alpha: 0.34);
  }

  Paint _corePaint(double strokeWidth, {bool stroke = true}) {
    return Paint()
      ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = _cyanCore;
  }

  void _drawHappyArcEye(
      Canvas canvas, Offset center, double s, double openScale) {
    final w = s * 0.082;
    final h = s * 0.056 * openScale;
    final path = Path()
      ..moveTo(center.dx - w * 0.5, center.dy + h * 0.35)
      ..quadraticBezierTo(
        center.dx,
        center.dy - h * 0.85,
        center.dx + w * 0.5,
        center.dy + h * 0.35,
      );
    _drawNeonPath(canvas, path, glowWidth: s * 0.028, coreWidth: s * 0.02);
  }

  void _drawTrackingPillEye(
    Canvas canvas,
    Offset center,
    double s,
    double openScale,
    double sizeMul,
  ) {
    final w = s * 0.055 * sizeMul;
    final h = s * 0.074 * openScale * sizeMul;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w, height: h),
      Radius.circular(w * 0.5),
    );
    canvas.drawRRect(rrect, _glowPaint(0, stroke: false));
    canvas.drawRRect(rrect, _corePaint(0, stroke: false));

    canvas.drawCircle(
      Offset(center.dx - w * 0.16, center.dy - h * 0.22),
      s * 0.0085 * sizeMul,
      Paint()..color = Colors.white,
    );
  }

  void _drawGlowingLineEye(
      Canvas canvas, Offset center, double width, double s) {
    final p1 = Offset(center.dx - width * 0.5, center.dy);
    final p2 = Offset(center.dx + width * 0.5, center.dy);
    canvas.drawLine(p1, p2, _glowPaint(s * 0.022));
    canvas.drawLine(p1, p2, _corePaint(s * 0.016));
  }

  void _drawSparkleEye(Canvas canvas, Offset c, double r) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy - r * 0.18, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * 0.18, c.dy + r * 0.18, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy + r * 0.18, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * 0.18, c.dy - r * 0.18, c.dx, c.dy - r)
      ..close();
    _drawNeonPath(canvas, path);
  }

  void _drawSleepyEye(Canvas canvas, Offset center, double s) {
    final w = s * 0.074;
    final h = s * 0.032;
    final path = Path()
      ..moveTo(center.dx - w * 0.5, center.dy - h * 0.2)
      ..quadraticBezierTo(
        center.dx,
        center.dy + h * 0.9,
        center.dx + w * 0.5,
        center.dy - h * 0.2,
      );
    _drawNeonPath(canvas, path, glowWidth: s * 0.022, coreWidth: s * 0.016);
  }

  void _drawOpenDSmile(Canvas canvas, double s) {
    final mouthCenter = Offset(0, s * 0.008);
    final w = s * 0.115;
    final h = s * 0.056;
    final path = Path()
      ..moveTo(mouthCenter.dx - w * 0.5, mouthCenter.dy - h * 0.25)
      ..quadraticBezierTo(
        mouthCenter.dx,
        mouthCenter.dy + h * 1.15,
        mouthCenter.dx + w * 0.5,
        mouthCenter.dy - h * 0.25,
      )
      ..quadraticBezierTo(
        mouthCenter.dx,
        mouthCenter.dy - h * 0.05,
        mouthCenter.dx - w * 0.5,
        mouthCenter.dy - h * 0.25,
      )
      ..close();
    _drawNeonPath(canvas, path);
  }

  void _drawSmile(Canvas canvas, double s, {double scale = 1.0}) {
    final w = s * 0.095 * scale;
    final y = s * 0.015;
    final path = Path()
      ..moveTo(-w * 0.5, y)
      ..quadraticBezierTo(0, y + s * 0.035 * scale, w * 0.5, y);
    _drawNeonPath(canvas, path, glowWidth: s * 0.022, coreWidth: s * 0.015);
  }

  void _drawCuriousMouth(Canvas canvas, double s) {
    final center = Offset(s * 0.01, s * 0.02);
    canvas.drawCircle(center, s * 0.022, _glowPaint(s * 0.016));
    canvas.drawCircle(center, s * 0.022, _corePaint(s * 0.012));
  }

  void _drawTinySleepyMouth(Canvas canvas, double s) {
    canvas.drawCircle(
      Offset(0, s * 0.022),
      s * 0.012,
      _corePaint(0, stroke: false),
    );
  }

  @override
  bool shouldRepaint(covariant MazajiRobotPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.eyeOffset != eyeOffset ||
        oldDelegate.headTilt != headTilt ||
        oldDelegate.floatValue != floatValue ||
        oldDelegate.waveRaise != waveRaise ||
        oldDelegate.waveAngle != waveAngle ||
        oldDelegate.signProgress != signProgress ||
        oldDelegate.blinkFactor != blinkFactor ||
        oldDelegate.glowPulse != glowPulse ||
        oldDelegate.drawGroundShadow != drawGroundShadow;
  }
}
