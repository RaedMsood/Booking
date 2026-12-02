import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

/// شعار اسم «مزاج» بالخط العربي الحديث (`ReadexPro`) حيث تمتد نزلة حرف «ج»
/// في النهاية لتشكّل ابتسامة مزاجي بانسيابية أسفل الكلمة، مع لمعة نجوم الذكاء الاصطناعي.
class ChatMazajWordmark extends StatelessWidget {
  final bool isCompact;

  const ChatMazajWordmark({
    super.key,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = isCompact ? 20.sp : 26.sp;
    final sparkleSize = isCompact ? 20.r : 24.r;
    final logoWidth = fontSize * 2.55;
    final logoHeight = fontSize * 1.72;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomPaint(
          size: Size(logoWidth, logoHeight),
          painter: _MazajSmilingWordmarkPainter(fontSize: fontSize),
        ),
        Transform.translate(
          offset: Offset(isCompact ? 4.w : 6.w, isCompact ? 0.5.h : 1.h),
          child: CustomPaint(
            size: Size(sparkleSize, sparkleSize),
            painter: const _AiSparkleClusterPainter(),
          ),
        ),
      ],
    );
  }
}

class _MazajSmilingWordmarkPainter extends CustomPainter {
  final double fontSize;

  const _MazajSmilingWordmarkPainter({required this.fontSize});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final wordShader = const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Color(0xFF0A183B),
        Color(0xFF0047DE),
        AppColors.primaryColor,
        Color(0xFF1F9BFF),
      ],
      stops: [0.0, 0.35, 0.72, 1.0],
    ).createShader(Offset.zero & size);

    // قياس ورسم «مز» بخط ReadexPro-Bold مع رسم الألف بزوايا مستديرة خفيفة لانسجام أنعم
    final mzPainter = TextPainter(
      text: TextSpan(
        text: 'مز',
        style: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1.15,
          letterSpacing: -0.3,
          foreground: Paint()..shader = wordShader,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();

    final mzX = w - mzPainter.width;
    final mzY = h * 0.04;
    mzPainter.paint(canvas, Offset(mzX, mzY));

    // خط القاعدة لـ «مز» لتناسق ارتفاع الألف وسماكة الجيم
    final metrics = mzPainter.computeLineMetrics();
    final baselineY =
        mzY + (metrics.isNotEmpty ? metrics.first.baseline : fontSize * 0.85);
    final strokeW = fontSize * 0.145;

    // حرف الألف على يسار الزاي مع تدوير خفيف جداً لزواياه
    final alefRight = mzX - fontSize * 0.10;
    final alefLeft = alefRight - strokeW;
    final alefTop = baselineY - fontSize * 0.68;
    final alefBottom = baselineY + fontSize * 0.01;
    canvas.drawRRect(
      RRect.fromLTRBR(
        alefLeft,
        alefTop,
        alefRight,
        alefBottom,
        Radius.circular(strokeW * 0.28),
      ),
      Paint()..shader = wordShader,
    );

    // إحداثيات حرف الجيم المبتسم مع مسافة مريحة عن الألف
    final jRight = alefLeft - fontSize * 0.21;
    final jLeft = jRight - fontSize * 0.62;
    final jTop = baselineY - fontSize * 0.44;
    final jMidY = baselineY - fontSize * 0.01;
    final smileBottomY = baselineY + fontSize * 0.50;
    final smileEndX = w - fontSize * 0.08;
    final smileEndY = baselineY + fontSize * 0.23;

    // مسار متدرج السماكة لنزلة الجيم بحيث تبدأ بسماكة الحرف وتستدق في طرف الابتسامة
    final smileShader = const LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        Color(0xFF1992FF),
        AppColors.primaryColor,
        Color(0xFF28B8FF),
      ],
      stops: [0.0, 0.45, 1.0],
    ).createShader(Offset.zero & size);

    // 1. حاجب الجيم العلوي + عنق النزول بسماكة مطابقة لخط ReadexPro
    final jeemHeadPath = Path()
      ..moveTo(jLeft + fontSize * 0.05, jTop + fontSize * 0.07)
      ..cubicTo(
        jLeft + fontSize * 0.18,
        jTop - fontSize * 0.06,
        jLeft + fontSize * 0.44,
        jTop - fontSize * 0.04,
        jRight,
        jTop + fontSize * 0.06,
      )
      ..cubicTo(
        jLeft + fontSize * 0.34,
        jTop + fontSize * 0.16,
        jLeft + fontSize * 0.04,
        jMidY - fontSize * 0.12,
        jLeft,
        jMidY + fontSize * 0.10,
      );

    canvas.drawPath(
      jeemHeadPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.butt
        ..strokeJoin = StrokeJoin.round
        ..shader = wordShader,
    );

    // 2. نزلة الجيم الممتدة بانسيابية أسفل «مزا» لتشكّل الابتسامة الهلالية
    final smileTailPath = Path()
      ..moveTo(jLeft - strokeW * 0.48, jMidY + fontSize * 0.08)
      // الجدار الخارجي السفلي لنزلة الجيم الممتد كابتسامة
      ..cubicTo(
        jLeft - strokeW * 0.35,
        smileBottomY + fontSize * 0.09,
        w * 0.46,
        smileBottomY + fontSize * 0.13,
        smileEndX,
        smileEndY,
      )
      // طرف الابتسامة الأيمن الناعم
      ..quadraticBezierTo(
        smileEndX + fontSize * 0.03,
        smileEndY - fontSize * 0.04,
        smileEndX - fontSize * 0.02,
        smileEndY - fontSize * 0.04,
      )
      // الجدار الداخلي للابتسامة العائد نحو بطن الجيم
      ..cubicTo(
        w * 0.46,
        smileBottomY,
        jLeft + strokeW * 0.50,
        smileBottomY - fontSize * 0.05,
        jLeft + strokeW * 0.48,
        jMidY + fontSize * 0.10,
      )
      ..close();

    canvas.drawPath(
      smileTailPath,
      Paint()
        ..style = PaintingStyle.fill
        ..shader = smileShader,
    );

    // 3. نقطة الجيم داخل البطن (مربع مائل خفيف أو دائرة أنيقة مطابقة لـ ReadexPro)
    final dotCenter = Offset(
      (jLeft + jRight) * 0.52,
      baselineY + fontSize * 0.07,
    );
    final dotSize = fontSize * 0.125;
    canvas.save();
    canvas.translate(dotCenter.dx, dotCenter.dy);
    canvas.rotate(0.785398); // 45 درجة لمحاكاة نقطة ReadexPro المعينية
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: dotSize, height: dotSize),
        Radius.circular(dotSize * 0.18),
      ),
      Paint()..shader = wordShader,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MazajSmilingWordmarkPainter oldDelegate) {
    return oldDelegate.fontSize != fontSize;
  }
}

/// يرسم ثنائي نجوم الذكاء الاصطناعي (نجمة رئيسية + نجمة مرافقة صغيرة)
/// بتدرّج سماوي ملكي وهالة ضوئية ناعمة.
class _AiSparkleClusterPainter extends CustomPainter {
  const _AiSparkleClusterPainter();

  Path _fourPointStar(Offset center, double radius) {
    final c = center;
    final inner = radius * 0.28;
    return Path()
      ..moveTo(c.dx, c.dy - radius)
      ..quadraticBezierTo(c.dx + inner, c.dy - inner, c.dx + radius, c.dy)
      ..quadraticBezierTo(c.dx + inner, c.dy + inner, c.dx, c.dy + radius)
      ..quadraticBezierTo(c.dx - inner, c.dy + inner, c.dx - radius, c.dy)
      ..quadraticBezierTo(c.dx - inner, c.dy - inner, c.dx, c.dy - radius)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final mainCenter = Offset(s * 0.56, s * 0.56);
    final mainRadius = s * 0.35;
    final miniCenter = Offset(s * 0.21, s * 0.23);
    final miniRadius = s * 0.18;

    canvas.drawCircle(
      mainCenter,
      mainRadius * 1.25,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF4CF2FF).withValues(alpha: 0.36),
            const Color(0xFF4CF2FF).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: mainCenter, radius: mainRadius * 1.25),
        ),
    );

    final starShader = const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Color(0xFF00C2FF),
        AppColors.primaryColor,
        Color(0xFF003BB5),
      ],
    ).createShader(Offset.zero & size);

    final starPaint = Paint()..shader = starShader;
    canvas.drawPath(_fourPointStar(mainCenter, mainRadius), starPaint);
    canvas.drawPath(_fourPointStar(miniCenter, miniRadius), starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
