import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/safety_guide.dart';

/// Crisp vector safety scene illustration that works offline at any size.
class SafetyIllustration extends StatelessWidget {
  const SafetyIllustration({
    super.key,
    required this.scene,
    this.height = 150,
    this.borderRadius = 16,
    this.padding = EdgeInsets.zero,
  });

  final SafetyScene scene;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CustomPaint(
        size: Size(double.infinity, height ?? 180),
        painter: SafetyScenePainter(scene),
      ),
    );

    return Padding(
      padding: padding,
      child: height == null
          ? SizedBox(width: double.infinity, child: art)
          : SizedBox(height: height, width: double.infinity, child: art),
    );
  }
}

class SafetyScenePainter extends CustomPainter {
  const SafetyScenePainter(this.scene);

  final SafetyScene scene;

  static const Size canvasSize = Size(300, 180);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = _bgColors[scene]!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bg.$1, bg.$2],
        ).createShader(rect),
    );

    final s = math.min(size.width / canvasSize.width, size.height / canvasSize.height);
    canvas.save();
    canvas.translate((size.width - canvasSize.width * s) / 2, (size.height - canvasSize.height * s) / 2);
    canvas.scale(s);
    canvas.clipRect(Offset.zero & canvasSize);

    switch (scene) {
      case SafetyScene.floodHero:
        _floodHero(canvas);
      case SafetyScene.floodAlertKit:
        _floodAlertKit(canvas);
      case SafetyScene.floodPowerOff:
        _floodPowerOff(canvas);
      case SafetyScene.floodEvacuation:
        _floodEvacuation(canvas);
      case SafetyScene.floodAvoidWater:
        _floodAvoidWater(canvas);
      case SafetyScene.safetyClearance:
        _safetyClearance(canvas);
      case SafetyScene.cleanup:
        _cleanup(canvas);
      case SafetyScene.fireHero:
        _fireHero(canvas);
      case SafetyScene.fireInspection:
        _fireInspection(canvas);
      case SafetyScene.firePrevention:
        _firePrevention(canvas);
      case SafetyScene.fireAlarm:
        _fireAlarm(canvas);
      case SafetyScene.fireExtinguisher:
        _fireExtinguisher(canvas);
      case SafetyScene.fireSmokeCrawl:
        _fireSmokeCrawl(canvas);
      case SafetyScene.fireExit:
        _fireExit(canvas);
      case SafetyScene.quakeHero:
        _quakeHero(canvas);
      case SafetyScene.quakeSecureShelf:
        _quakeSecureShelf(canvas);
      case SafetyScene.emergencyKit:
        _emergencyKit(canvas);
      case SafetyScene.quakeDropCoverHold:
        _quakeDropCoverHold(canvas);
      case SafetyScene.quakeAwayGlass:
        _quakeAwayGlass(canvas);
      case SafetyScene.quakeOpenSpace:
        _quakeOpenSpace(canvas);
      case SafetyScene.quakeAftershock:
        _quakeAftershock(canvas);
      case SafetyScene.firstAidHero:
        _firstAidHero(canvas);
      case SafetyScene.firstAidSceneCheck:
        _firstAidSceneCheck(canvas);
      case SafetyScene.firstAidCall:
        _firstAidCall(canvas);
      case SafetyScene.firstAidCPR:
        _firstAidCPR(canvas);
      case SafetyScene.firstAidAED:
        _firstAidAED(canvas);
      case SafetyScene.firstAidBandage:
        _firstAidBandage(canvas);
      case SafetyScene.firstAidRecovery:
        _firstAidRecovery(canvas);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SafetyScenePainter oldDelegate) {
    return oldDelegate.scene != scene;
  }

  static const Color _red = Color(0xFFDC2626);
  static const Color _redDark = Color(0xFF991B1B);
  static const Color _green = Color(0xFF16A34A);
  static const Color _greenDark = Color(0xFF15803D);
  static const Color _blue = Color(0xFF2563EB);
  static const Color _blueLight = Color(0xFF60A5FA);
  static const Color _navy = Color(0xFF1E3A8A);
  static const Color _slate = Color(0xFF334155);
  static const Color _slateLight = Color(0xFF94A3B8);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _orange = Color(0xFFF97316);
  static const Color _yellow = Color(0xFFFACC15);
  static const Color _skin = Color(0xFFF3C29D);

  static const Map<SafetyScene, (Color, Color)> _bgColors = {
    SafetyScene.floodHero: (Color(0xFF0F3D75), Color(0xFF38BDF8)),
    SafetyScene.floodAlertKit: (Color(0xFFE0F2FE), Color(0xFFBAE6FD)),
    SafetyScene.floodPowerOff: (Color(0xFFF1F5F9), Color(0xFFE2E8F0)),
    SafetyScene.floodEvacuation: (Color(0xFFDBEAFE), Color(0xFFBFDBFE)),
    SafetyScene.floodAvoidWater: (Color(0xFF1D4ED8), Color(0xFF60A5FA)),
    SafetyScene.safetyClearance: (Color(0xFFECFDF5), Color(0xFFD1FAE5)),
    SafetyScene.cleanup: (Color(0xFFF0F9FF), Color(0xFFE0F2FE)),
    SafetyScene.fireHero: (Color(0xFF450A0A), Color(0xFF991B1B)),
    SafetyScene.fireInspection: (Color(0xFFFFF7ED), Color(0xFFFFEDD5)),
    SafetyScene.firePrevention: (Color(0xFFFFF1F2), Color(0xFFFFE4E6)),
    SafetyScene.fireAlarm: (Color(0xFFFEF2F2), Color(0xFFFEE2E2)),
    SafetyScene.fireExtinguisher: (Color(0xFFF8FAFC), Color(0xFFE2E8F0)),
    SafetyScene.fireSmokeCrawl: (Color(0xFF94A3B8), Color(0xFFCBD5E1)),
    SafetyScene.fireExit: (Color(0xFFECFDF5), Color(0xFFD1FAE5)),
    SafetyScene.quakeHero: (Color(0xFF334155), Color(0xFF94A3B8)),
    SafetyScene.quakeSecureShelf: (Color(0xFFF1F5F9), Color(0xFFE2E8F0)),
    SafetyScene.emergencyKit: (Color(0xFFFFFBEB), Color(0xFFFEF3C7)),
    SafetyScene.quakeDropCoverHold: (Color(0xFFFEF3C7), Color(0xFFFDE68A)),
    SafetyScene.quakeAwayGlass: (Color(0xFFF8FAFC), Color(0xFFE2E8F0)),
    SafetyScene.quakeOpenSpace: (Color(0xFFDBEAFE), Color(0xFFEFF6FF)),
    SafetyScene.quakeAftershock: (Color(0xFF0F172A), Color(0xFF1E293B)),
    SafetyScene.firstAidHero: (Color(0xFF0F766E), Color(0xFF2DD4BF)),
    SafetyScene.firstAidSceneCheck: (Color(0xFFF0FDFA), Color(0xFFCCFBF1)),
    SafetyScene.firstAidCall: (Color(0xFFEFF6FF), Color(0xFFDBEAFE)),
    SafetyScene.firstAidCPR: (Color(0xFFFEF2F2), Color(0xFFFEE2E2)),
    SafetyScene.firstAidAED: (Color(0xFFECFDF5), Color(0xFFD1FAE5)),
    SafetyScene.firstAidBandage: (Color(0xFFF8FAFC), Color(0xFFF1F5F9)),
    SafetyScene.firstAidRecovery: (Color(0xFFEFF6FF), Color(0xFFE0F2FE)),
  };

  void _bg(Canvas c, Color top, Color bottom) {
    final rect = Offset.zero & canvasSize;
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
  }

  void _rr(Canvas c, double x, double y, double w, double h, double r, Color color,
      {Color? border, double stroke = 2}) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.circular(r),
    );
    c.drawRRect(rrect, Paint()..color = color);
    if (border != null) {
      c.drawRRect(
        rrect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  void _circle(Canvas c, double x, double y, double r, Color color,
      {Color? border, double stroke = 2}) {
    c.drawCircle(Offset(x, y), r, Paint()..color = color);
    if (border != null) {
      c.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  void _line(Canvas c, Offset a, Offset b, Color color, double w,
      {StrokeCap cap = StrokeCap.round}) {
    c.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = w
        ..strokeCap = cap,
    );
  }

  void _poly(Canvas c, List<Offset> pts, Color color) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    path.close();
    c.drawPath(path, Paint()..color = color);
  }

  void _strokePoly(Canvas c, List<Offset> pts, Color color, double w) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    c.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  void _label(Canvas c, String text, double cx, double cy, double fontSize,
      Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _arrow(Canvas c, Offset from, Offset to, Color color, double width) {
    final dir = to - from;
    final len = dir.distance;
    if (len < 1) return;
    final unit = dir / len;
    final angle = math.atan2(unit.dy, unit.dx);
    final headLen = width * 3.2;
    final shaftEnd = to - unit * (headLen * 0.6);
    _line(c, from, shaftEnd, color, width);
    final wingA = angle + math.pi * 0.8;
    final wingB = angle - math.pi * 0.8;
    _poly(c, [
      to,
      Offset(to.dx + math.cos(wingA) * headLen, to.dy + math.sin(wingA) * headLen),
      Offset(to.dx + math.cos(wingB) * headLen, to.dy + math.sin(wingB) * headLen),
    ], color);
  }

  void _cross(Canvas c, double cx, double cy, double size, Color color) {
    final t = size * 0.34;
    _rr(c, cx - t / 2, cy - size / 2, t, size, t * 0.25, color);
    _rr(c, cx - size / 2, cy - t / 2, size, t, t * 0.25, color);
  }

  void _check(Canvas c, double cx, double cy, double s, Color color, double w) {
    _strokePoly(c, [
      Offset(cx - s * 0.45, cy + s * 0.02),
      Offset(cx - s * 0.1, cy + s * 0.36),
      Offset(cx + s * 0.48, cy - s * 0.34),
    ], color, w);
  }

  void _prohibition(Canvas c, double cx, double cy, double r) {
    c.drawCircle(Offset(cx, cy), r, Paint()..color = _red.withValues(alpha: 0.14));
    c.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = _red
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.17,
    );
    final d = r * 0.68;
    _line(c, Offset(cx - d, cy - d), Offset(cx + d, cy + d), _red, r * 0.17);
  }

  void _shield(Canvas c, double cx, double cy, double s, Color color) {
    final p = Path()
      ..moveTo(cx, cy - s * 0.55)
      ..quadraticBezierTo(cx + s * 0.4, cy - s * 0.38, cx + s * 0.5, cy - s * 0.42)
      ..lineTo(cx + s * 0.5, cy + s * 0.05)
      ..quadraticBezierTo(cx + s * 0.45, cy + s * 0.42, cx, cy + s * 0.6)
      ..quadraticBezierTo(cx - s * 0.45, cy + s * 0.42, cx - s * 0.5, cy + s * 0.05)
      ..lineTo(cx - s * 0.5, cy - s * 0.42)
      ..quadraticBezierTo(cx - s * 0.4, cy - s * 0.38, cx, cy - s * 0.55)
      ..close();
    c.drawPath(p, Paint()..color = color);
  }

  void _heart(Canvas c, double cx, double cy, double s, Color color) {
    final p = Path()
      ..moveTo(cx, cy + s * 0.48)
      ..cubicTo(cx - s * 0.68, cy + s * 0.05, cx - s * 0.62, cy - s * 0.52, cx - s * 0.25, cy - s * 0.5)
      ..cubicTo(cx - s * 0.08, cy - s * 0.49, cx, cy - s * 0.34, cx, cy - s * 0.3)
      ..cubicTo(cx, cy - s * 0.34, cx + s * 0.08, cy - s * 0.49, cx + s * 0.25, cy - s * 0.5)
      ..cubicTo(cx + s * 0.62, cy - s * 0.52, cx + s * 0.68, cy + s * 0.05, cx, cy + s * 0.48)
      ..close();
    c.drawPath(p, Paint()..color = color);
  }

  void _cloud(Canvas c, double cx, double cy, double s, Color color) {
    _circle(c, cx - s * 0.45, cy + s * 0.08, s * 0.34, color);
    _circle(c, cx, cy - s * 0.1, s * 0.48, color);
    _circle(c, cx + s * 0.48, cy + s * 0.08, s * 0.36, color);
    _rr(c, cx - s * 0.72, cy + s * 0.02, s * 1.44, s * 0.38, s * 0.18, color);
  }

  void _waves(Canvas c, double baseY, Color color, double amp, double wavelength) {
    final p = Path()..moveTo(0, baseY);
    for (double x = 0; x <= 300; x += 4) {
      final y = baseY + math.sin((x / wavelength) * math.pi * 2) * amp;
      p.lineTo(x, y);
    }
    p
      ..lineTo(300, 180)
      ..lineTo(0, 180)
      ..close();
    c.drawPath(p, Paint()..color = color);
  }

  void _house(Canvas c, double x, double y, double w, double h, Color wall, Color roof) {
    _rr(c, x, y + h * 0.3, w, h * 0.7, 2, wall);
    _poly(c, [
      Offset(x - w * 0.1, y + h * 0.36),
      Offset(x + w * 0.5, y),
      Offset(x + w * 1.1, y + h * 0.36),
    ], roof);
    _rr(c, x + w * 0.4, y + h * 0.56, w * 0.2, h * 0.44, 2, _slate);
    _rr(c, x + w * 0.12, y + h * 0.46, w * 0.18, h * 0.18, 2, const Color(0xFFBFDBFE));
    _rr(c, x + w * 0.7, y + h * 0.46, w * 0.18, h * 0.18, 2, const Color(0xFFBFDBFE));
  }

  void _flame(Canvas c, double cx, double baseY, double w, double h) {
    final outer = Path()
      ..moveTo(cx, baseY)
      ..cubicTo(cx - w * 0.65, baseY, cx - w * 0.62, baseY - h * 0.42, cx - w * 0.28, baseY - h * 0.52)
      ..cubicTo(cx - w * 0.38, baseY - h * 0.72, cx - w * 0.06, baseY - h * 0.84, cx, baseY - h)
      ..cubicTo(cx + w * 0.04, baseY - h * 0.78, cx + w * 0.32, baseY - h * 0.74, cx + w * 0.28, baseY - h * 0.5)
      ..cubicTo(cx + w * 0.62, baseY - h * 0.4, cx + w * 0.65, baseY, cx, baseY)
      ..close();
    c.drawPath(outer, Paint()..color = _orange);
    final mid = Path()
      ..moveTo(cx, baseY - 2)
      ..cubicTo(cx - w * 0.4, baseY - 2, cx - w * 0.38, baseY - h * 0.36, cx, baseY - h * 0.72)
      ..cubicTo(cx + w * 0.38, baseY - h * 0.34, cx + w * 0.4, baseY - 2, cx, baseY - 2)
      ..close();
    c.drawPath(mid, Paint()..color = _yellow);
  }

  void _warningTriangle(Canvas c, double cx, double cy, double s) {
    _poly(c, [
      Offset(cx, cy - s * 0.58),
      Offset(cx - s * 0.62, cy + s * 0.48),
      Offset(cx + s * 0.62, cy + s * 0.48),
    ], _yellow);
    _strokePoly(c, [
      Offset(cx, cy - s * 0.58),
      Offset(cx - s * 0.62, cy + s * 0.48),
      Offset(cx + s * 0.62, cy + s * 0.48),
      Offset(cx, cy - s * 0.58),
    ], const Color(0xFF92400E), 2.5);
    _line(c, Offset(cx, cy - s * 0.2), Offset(cx, cy + s * 0.15), const Color(0xFF78350F), 4.5);
    _circle(c, cx, cy + s * 0.3, 2.6, const Color(0xFF78350F));
  }

  void _standingPerson(Canvas c, double cx, double headY, double scale, Color shirt,
      {Color pants = _navy, bool vest = false}) {
    final r = 10 * scale;
    _circle(c, cx, headY, r, _skin);
    c.drawArc(
      Rect.fromCircle(center: Offset(cx, headY), radius: r),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF1F2937),
    );
    final bodyTop = headY + r + 4 * scale;
    _line(c, Offset(cx - 8 * scale, bodyTop + 2), Offset(cx - 15 * scale, bodyTop + 26 * scale), _skin, 7 * scale);
    _line(c, Offset(cx + 8 * scale, bodyTop + 2), Offset(cx + 15 * scale, bodyTop + 26 * scale), _skin, 7 * scale);
    _rr(c, cx - 11 * scale, bodyTop, 22 * scale, 34 * scale, 7 * scale, shirt);
    if (vest) {
      _rr(c, cx - 11 * scale, bodyTop + 8 * scale, 22 * scale, 4 * scale, 1, _yellow);
    }
    _line(c, Offset(cx - 5 * scale, bodyTop + 32 * scale), Offset(cx - 7 * scale, bodyTop + 62 * scale), pants, 8 * scale);
    _line(c, Offset(cx + 5 * scale, bodyTop + 32 * scale), Offset(cx + 7 * scale, bodyTop + 62 * scale), pants, 8 * scale);
  }

  void _phoneFrame(Canvas c, double x, double y, double w, double h) {
    _rr(c, x, y, w, h, 12, _slate);
    _rr(c, x + 5, y + 10, w - 10, h - 20, 8, Colors.white);
    _rr(c, x + w * 0.36, y + 4, w * 0.28, 3, 1.5, _slateLight);
  }

  void _arcs(Canvas c, double cx, double cy, List<double> radii, Color color, double w) {
    for (final r in radii) {
      c.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -math.pi * 0.28,
        math.pi * 0.56,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round,
      );
      c.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        math.pi * 0.72,
        math.pi * 0.56,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  // ---------------- Floods ----------------

  void _floodHero(Canvas c) {
    _bg(c, const Color(0xFF0F3D75), const Color(0xFF38BDF8));
    _cloud(c, 70, 32, 62, const Color(0xFF475569));
    _cloud(c, 175, 24, 74, const Color(0xFF334155));
    _cloud(c, 256, 38, 54, const Color(0xFF475569));
    for (var i = 0; i < 14; i++) {
      final x = 18.0 + i * 20;
      _line(c, Offset(x, 62), Offset(x - 8, 86), const Color(0xFFBAE6FD), 2.5);
      _line(c, Offset(x + 6, 92), Offset(x - 2, 112), const Color(0xFFBAE6FD), 2);
    }
    _house(c, 104, 70, 92, 80, Colors.white, const Color(0xFFB91C1C));
    _waves(c, 118, const Color(0xFF0284C7).withValues(alpha: 0.85), 5, 60);
    _waves(c, 138, const Color(0xFF0369A1).withValues(alpha: 0.92), 6, 74);
    _waves(c, 158, const Color(0xFF075985), 4, 52);

    // Floating life buoy.
    _circle(c, 54, 132, 21, _orange);
    _rr(c, 50, 112, 8, 40, 2, Colors.white);
    _rr(c, 34, 128, 40, 8, 2, Colors.white);
    _circle(c, 54, 132, 10, const Color(0xFF0369A1));
    _warningTriangle(c, 248, 106, 38);
  }

  void _floodAlertKit(Canvas c) {
    _bg(c, const Color(0xFFE0F2FE), const Color(0xFFBAE6FD));
    _phoneFrame(c, 26, 24, 66, 132);
    _cloud(c, 59, 62, 30, _blue);
    _rr(c, 36, 96, 46, 26, 8, const Color(0xFFE0F2FE));
    _label(c, 'ALERT', 59, 109, 13, _blue);

    // Emergency backpack.
    _rr(c, 126, 66, 12, 36, 6, const Color(0xFF9A3412));
    _rr(c, 162, 66, 12, 36, 6, const Color(0xFF9A3412));
    _rr(c, 110, 66, 80, 98, 18, _orange, border: const Color(0xFFC2410C), stroke: 3);
    _rr(c, 118, 98, 64, 56, 12, const Color(0xFFEA580C));
    _cross(c, 150, 126, 28, Colors.white);
    _rr(c, 132, 52, 36, 16, 8, const Color(0xFF9A3412));

    // Radio.
    _line(c, Offset(218, 92), Offset(236, 40), _slate, 4);
    _rr(c, 208, 90, 68, 70, 10, _slate);
    _circle(c, 228, 114, 14, const Color(0xFF475569), border: _slateLight, stroke: 2);
    _rr(c, 248, 104, 20, 5, 2, _yellow);
    _rr(c, 248, 116, 16, 5, 2, _slateLight);
    _circle(c, 256, 136, 4, const Color(0xFF22C55E));
  }

  void _floodPowerOff(Canvas c) {
    _bg(c, const Color(0xFFF1F5F9), const Color(0xFFE2E8F0));
    _waves(c, 142, const Color(0xFF7DD3FC).withValues(alpha: 0.85), 4, 70);

    _rr(c, 98, 26, 108, 104, 12, Colors.white, border: _slateLight, stroke: 3);
    _rr(c, 132, 42, 40, 64, 10, const Color(0xFFE2E8F0));
    _rr(c, 136, 68, 32, 32, 8, _slate);
    _label(c, 'OFF', 152, 116, 13, _red);
    _rr(c, 196, 40, 6, 52, 3, _red);

    // Unplugged cord kept away from water.
    _line(c, Offset(10, 54), Offset(42, 70), _slate, 6);
    _rr(c, 36, 56, 22, 28, 5, _slate);
    _line(c, Offset(58, 62), Offset(66, 62), _slate, 4, cap: StrokeCap.butt);
    _line(c, Offset(58, 78), Offset(66, 78), _slate, 4, cap: StrokeCap.butt);
    _prohibition(c, 48, 96, 30);

    // Warning lightning.
    _poly(c, [
      const Offset(242, 40),
      const Offset(222, 78),
      const Offset(240, 78),
      const Offset(226, 112),
      const Offset(264, 68),
      const Offset(246, 68),
    ], _amber);
  }

  void _floodEvacuation(Canvas c) {
    _bg(c, const Color(0xFFDBEAFE), const Color(0xFFBFDBFE));
    c.drawCircle(const Offset(258, 156), 108, Paint()..color = const Color(0xFF4ADE80));
    c.drawCircle(const Offset(258, 156), 108, Paint()..color = const Color(0xFF4ADE80));
    _house(c, 218, 26, 68, 66, Colors.white, _red);

    // Ascending stairs.
    const stepColor = Color(0xFFCBD5E1);
    for (var i = 0; i < 6; i++) {
      _rr(c, 16.0 + i * 28, 152.0 - i * 16, 32, 18 + i * 16, 2, stepColor);
    }

    // Climbing figure.
    _circle(c, 106, 72, 11, _skin);
    _circle(c, 106, 68, 9, _slate);
    _rr(c, 96, 84, 24, 32, 8, _blue);
    _rr(c, 88, 88, 12, 24, 5, _orange);
    _line(c, Offset(100, 112), Offset(112, 122), _navy, 8);
    _line(c, Offset(112, 122), Offset(120, 136), _navy, 8);
    _line(c, Offset(106, 112), Offset(92, 118), _navy, 8);
    _line(c, Offset(116, 90), Offset(128, 102), _skin, 6);

    _arrow(c, const Offset(30, 40), const Offset(84, 22), _green, 7);
    _waves(c, 162, const Color(0xFF38BDF8).withValues(alpha: 0.7), 3, 40);
  }

  void _floodAvoidWater(Canvas c) {
    _bg(c, const Color(0xFF1D4ED8), const Color(0xFF60A5FA));
    _cloud(c, 90, 26, 60, const Color(0xFF475569));
    _cloud(c, 224, 30, 52, const Color(0xFF475569));
    for (var i = 0; i < 10; i++) {
      final x = 24.0 + i * 26;
      _line(c, Offset(x, 48), Offset(x - 6, 68), const Color(0xFFE0F2FE), 2);
    }

    // Submerged car.
    _rr(c, 94, 96, 112, 34, 10, _red);
    _poly(c, [
      const Offset(112, 98),
      const Offset(128, 76),
      const Offset(174, 76),
      const Offset(192, 98),
    ], _redDark);
    _poly(c, [
      const Offset(120, 95),
      const Offset(131, 81),
      const Offset(171, 81),
      const Offset(183, 95),
    ], const Color(0xFFBAE6FD));
    _circle(c, 120, 128, 13, _slate);
    _circle(c, 180, 128, 13, _slate);

    _waves(c, 118, const Color(0xFF0284C7), 6, 56);
    _waves(c, 144, const Color(0xFF0369A1), 4, 64);

    _prohibition(c, 150, 98, 74);

    // Striped barricade.
    _rr(c, 14, 144, 74, 18, 4, Colors.white, border: _slate, stroke: 2);
    for (var i = 0; i < 4; i++) {
      _rr(c, 20.0 + i * 18, 147, 9, 12, 1, _red);
    }
    _line(c, Offset(24, 162), Offset(24, 174), _slate, 4);
    _line(c, Offset(78, 162), Offset(78, 174), _slate, 4);
  }

  void _safetyClearance(Canvas c) {
    _bg(c, const Color(0xFFECFDF5), const Color(0xFFD1FAE5));
    _rr(c, 52, 58, 104, 108, 4, Colors.white, border: const Color(0xFF86EFAC), stroke: 3);
    _poly(c, [
      const Offset(44, 62),
      const Offset(104, 24),
      const Offset(164, 62),
    ], _greenDark);
    _rr(c, 96, 122, 20, 44, 3, _slate);
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < 3; col++) {
        _rr(c, 62.0 + col * 30, 74.0 + row * 26, 18, 16, 3, const Color(0xFFBAE6FD));
      }
    }
    _shield(c, 214, 92, 100, _green);
    _check(c, 214, 90, 56, Colors.white, 10);
  }

  void _cleanup(Canvas c) {
    _bg(c, const Color(0xFFF0F9FF), const Color(0xFFE0F2FE));
    // Bucket handle.
    c.drawArc(
      const Rect.fromLTWH(40, 52, 72, 72),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = _slate
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    _poly(c, [
      const Offset(34, 88),
      const Offset(118, 88),
      const Offset(108, 160),
      const Offset(44, 160),
    ], _blue);
    _rr(c, 32, 84, 88, 10, 5, const Color(0xFF1D4ED8));
    for (final b in [const Offset(50, 80), const Offset(70, 76), const Offset(90, 80), const Offset(62, 68), const Offset(84, 66)]) {
      _circle(c, b.dx, b.dy, 10, Colors.white, border: const Color(0xFFBAE6FD), stroke: 2);
    }

    // Spray bottle.
    _rr(c, 150, 96, 44, 64, 12, const Color(0xFF14B8A6));
    _rr(c, 162, 74, 18, 24, 4, _slate);
    _rr(c, 156, 66, 34, 12, 4, _blue);
    _line(c, Offset(160, 86), Offset(152, 96), _slate, 5);
    for (final d in [const Offset(202, 62), const Offset(214, 70), const Offset(226, 64), const Offset(220, 82)]) {
      _circle(c, d.dx, d.dy, 3.5, _blue);
    }

    // Bubbles + sparkles.
    _circle(c, 248, 40, 14, Colors.white.withValues(alpha: 0.7), border: _blueLight, stroke: 2);
    _circle(c, 266, 66, 8, Colors.white.withValues(alpha: 0.7), border: _blueLight, stroke: 2);
    _poly(c, [
      const Offset(246, 120),
      const Offset(251, 130),
      const Offset(262, 134),
      const Offset(251, 138),
      const Offset(246, 148),
      const Offset(241, 138),
      const Offset(230, 134),
      const Offset(241, 130),
    ], _amber);
    _poly(c, [
      const Offset(136, 42),
      const Offset(140, 50),
      const Offset(148, 54),
      const Offset(140, 58),
      const Offset(136, 66),
      const Offset(132, 58),
      const Offset(124, 54),
      const Offset(132, 50),
    ], _blue);
  }

  // ---------------- Fire ----------------

  void _fireHero(Canvas c) {
    _bg(c, const Color(0xFF450A0A), const Color(0xFF991B1B));
    for (final e in [
      const Offset(24, 30),
      const Offset(58, 18),
      const Offset(170, 20),
      const Offset(266, 28),
      const Offset(284, 90),
      const Offset(16, 120),
      const Offset(192, 42),
    ]) {
      _circle(c, e.dx, e.dy, 3, _amber.withValues(alpha: 0.7));
    }
    _flame(c, 92, 162, 74, 86);
    _flame(c, 146, 164, 108, 132);
    _flame(c, 194, 162, 62, 76);

    // Spray cone toward flames.
    _poly(c, [
      const Offset(206, 66),
      const Offset(146, 78),
      const Offset(148, 118),
    ], Colors.white.withValues(alpha: 0.75));

    // Extinguisher body.
    _line(c, Offset(246, 62), Offset(224, 52), _slate, 8);
    _line(c, Offset(224, 52), Offset(206, 64), _slate, 8);
    _rr(c, 238, 50, 32, 14, 4, _slate);
    _rr(c, 236, 62, 44, 100, 16, _red);
    _rr(c, 244, 92, 28, 36, 4, Colors.white);
    _flame(c, 258, 124, 16, 24);
    _circle(c, 258, 52, 8, Colors.white, border: _slate, stroke: 2);
    _line(c, Offset(258, 52), Offset(262, 48), _green, 2);
  }

  void _fireInspection(Canvas c) {
    _bg(c, const Color(0xFFFFF7ED), const Color(0xFFFFEDD5));
    _rr(c, 28, 28, 94, 128, 10, const Color(0xFF92400E));
    _rr(c, 36, 40, 78, 108, 6, Colors.white);
    _rr(c, 58, 20, 34, 16, 5, _slateLight);
    for (var i = 0; i < 3; i++) {
      final y = 58.0 + i * 28;
      _rr(c, 46, y, 14, 14, 3, const Color(0xFFDCFCE7), border: _green, stroke: 2);
      _check(c, 53, y + 7, 12, _greenDark, 2.5);
      _rr(c, 68, y + 4, 36, 6, 3, _slateLight);
    }

    // Extinguisher.
    _line(c, Offset(214, 62), Offset(236, 80), _slate, 7);
    _line(c, Offset(236, 80), Offset(232, 124), _slate, 7);
    _rr(c, 178, 54, 36, 16, 5, _slate);
    _rr(c, 168, 72, 56, 98, 16, _red);
    _rr(c, 178, 102, 36, 40, 4, Colors.white);
    _circle(c, 196, 54, 19, Colors.white, border: _slate, stroke: 3);
    c.drawArc(
      Rect.fromCircle(center: const Offset(196, 54), radius: 12),
      -math.pi * 0.85,
      math.pi * 0.7,
      false,
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    _line(c, const Offset(196, 54), const Offset(202, 48), _slate, 2.5);

    // Magnifying glass highlight.
    _circle(c, 214, 62, 19, _blueLight.withValues(alpha: 0.18), border: _blue, stroke: 4);
    _line(c, Offset(228, 76), Offset(248, 96), _blue, 8);
  }

  void _firePrevention(Canvas c) {
    _bg(c, const Color(0xFFFFF1F2), const Color(0xFFFFE4E6));

    // Fuel container.
    _rr(c, 42, 76, 58, 78, 8, _red);
    _rr(c, 52, 64, 26, 14, 4, _redDark);
    _line(c, Offset(92, 76), Offset(102, 62), _redDark, 8);
    c.save();
    c.translate(71, 115);
    c.rotate(math.pi / 4);
    _rr(c, -13, -13, 26, 26, 3, _yellow);
    c.restore();
    _flame(c, 71, 122, 14, 20);

    // Heat source with hot coils.
    _rr(c, 204, 80, 62, 74, 8, _slate);
    for (var i = 0; i < 3; i++) {
      _rr(c, 214, 92.0 + i * 18, 42, 8, 4, _orange);
    }
    for (var i = 0; i < 3; i++) {
      final x = 218.0 + i * 18;
      _strokePoly(c, [
        Offset(x, 66),
        Offset(x - 5, 56),
        Offset(x + 5, 46),
        Offset(x, 36),
      ], _orange, 3);
    }

    // Safe separation gap.
    for (var x = 116.0; x < 190; x += 12) {
      _line(c, Offset(x, 116), Offset(x + 6, 116), _red, 3);
    }
    _rr(c, 122, 78, 62, 26, 13, Colors.white, border: _red, stroke: 2);
    _label(c, '2m+', 153, 91, 14, _red);
    _arrow(c, const Offset(118, 130), const Offset(132, 130), _red, 3);
    _arrow(c, const Offset(192, 130), const Offset(178, 130), _red, 3);
  }

  void _fireAlarm(Canvas c) {
    _bg(c, const Color(0xFFFEF2F2), const Color(0xFFFEE2E2));
    _arcs(c, 92, 92, [62, 78], _red, 5);
    _circle(c, 92, 92, 48, _redDark);
    _circle(c, 92, 92, 40, _red);
    _circle(c, 92, 92, 18, const Color(0xFFFCA5A5));
    _rr(c, 80, 38, 24, 12, 4, _slate);

    _phoneFrame(c, 196, 32, 68, 120);
    _flame(c, 230, 74, 22, 30);
    _label(c, '101', 230, 96, 22, _red);
    _circle(c, 230, 128, 13, _green);
    _rr(c, 224, 124, 12, 8, 4, Colors.white);
  }

  void _fireExtinguisher(Canvas c) {
    _bg(c, const Color(0xFFF8FAFC), const Color(0xFFE2E8F0));
    _rr(c, 14, 12, 72, 26, 13, _red);
    _label(c, 'PASS', 50, 25, 14, Colors.white);

    // Extinguisher + squeeze levers.
    _rr(c, 52, 54, 30, 14, 4, _slate);
    _line(c, Offset(58, 52), Offset(92, 42), _slate, 6);
    _line(c, Offset(58, 56), Offset(90, 54), _slateLight, 5);
    _circle(c, 96, 40, 5, Colors.white, border: _slate, stroke: 2);
    _rr(c, 46, 68, 46, 96, 14, _red);
    _rr(c, 54, 98, 30, 34, 4, Colors.white);

    // Hose and spray.
    _line(c, Offset(70, 64), Offset(136, 70), _slate, 8);
    _line(c, Offset(136, 70), Offset(152, 78), _slate, 10);
    _poly(c, [
      const Offset(154, 74),
      const Offset(214, 104),
      const Offset(212, 148),
      const Offset(152, 86),
    ], Colors.white);
    _poly(c, [
      const Offset(154, 76),
      const Offset(210, 112),
      const Offset(208, 140),
      const Offset(154, 84),
    ], const Color(0xFFBAE6FD).withValues(alpha: 0.6));

    _flame(c, 236, 156, 42, 52);
    _arrow(c, const Offset(164, 122), const Offset(202, 134), _blue, 4);
  }

  void _fireSmokeCrawl(Canvas c) {
    _bg(c, const Color(0xFF94A3B8), const Color(0xFFCBD5E1));
    // Smoke ceiling.
    _cloud(c, 50, 26, 86, const Color(0xFF1F2937));
    _cloud(c, 150, 34, 96, const Color(0xFF111827));
    _cloud(c, 254, 24, 88, const Color(0xFF1F2937));
    _rr(c, 0, 62, 300, 20, 0, const Color(0xFF374151).withValues(alpha: 0.85));

    // Exit door at right.
    _rr(c, 238, 76, 50, 78, 3, _greenDark);
    _rr(c, 244, 82, 38, 72, 2, _green);
    _rr(c, 232, 52, 62, 20, 4, _green);
    _label(c, 'EXIT', 263, 62, 12, Colors.white);

    // Floor line.
    _rr(c, 0, 152, 300, 28, 0, _slate);

    // Crawling person.
    _line(c, Offset(96, 128), Offset(76, 150), _navy, 10);
    _line(c, Offset(82, 132), Offset(62, 150), _navy, 10);
    _rr(c, 92, 114, 62, 24, 10, _orange);
    _circle(c, 166, 114, 13, _skin);
    _circle(c, 166, 110, 11, _slate);
    _line(c, Offset(142, 130), Offset(154, 150), _skin, 8);
    _line(c, Offset(130, 132), Offset(138, 150), _skin, 8);

    // Low air arrow pointing toward exit under smoke.
    _arrow(c, const Offset(18, 96), const Offset(74, 96), Colors.white, 4);
  }

  void _fireExit(Canvas c) {
    _bg(c, const Color(0xFFECFDF5), const Color(0xFFD1FAE5));
    _rr(c, 20, 22, 92, 32, 6, _green);
    _label(c, 'EXIT', 58, 38, 16, Colors.white);
    _arrow(c, const Offset(82, 38), const Offset(100, 38), Colors.white, 3);

    _rr(c, 26, 68, 64, 102, 4, _greenDark);
    _poly(c, [
      const Offset(30, 72),
      const Offset(76, 84),
      const Offset(76, 170),
      const Offset(30, 170),
    ], const Color(0xFF86EFAC));
    _arrow(c, const Offset(98, 122), const Offset(138, 122), _greenDark, 5);

    // Assembly point sign.
    _line(c, Offset(236, 88), Offset(236, 170), _slate, 6);
    _rr(c, 198, 20, 76, 70, 6, _green);
    _arrow(c, const Offset(210, 32), const Offset(226, 46), Colors.white, 4);
    _arrow(c, const Offset(262, 32), const Offset(246, 46), Colors.white, 4);
    _arrow(c, const Offset(210, 78), const Offset(226, 64), Colors.white, 4);
    _arrow(c, const Offset(262, 78), const Offset(246, 64), Colors.white, 4);

    // Gathered people.
    for (final x in [162.0, 202.0, 242.0, 274.0]) {
      _circle(c, x, 112, 9, _skin);
      _rr(c, x - 10, 123, 20, 28, 7, _slate);
      _line(c, Offset(x - 4, 150), Offset(x - 5, 168), _navy, 6);
      _line(c, Offset(x + 4, 150), Offset(x + 5, 168), _navy, 6);
    }
  }

  // ---------------- Earthquake ----------------

  void _quakeHero(Canvas c) {
    _bg(c, const Color(0xFF334155), const Color(0xFF94A3B8));

    c.save();
    c.translate(80, 140);
    c.rotate(-0.12);
    _rr(c, -34, -100, 68, 100, 3, const Color(0xFFE2E8F0));
    for (var r = 0; r < 4; r++) {
      for (var col = 0; col < 2; col++) {
        _rr(c, -24.0 + col * 28, -90.0 + r * 23, 18, 14, 2, _blueLight);
      }
    }
    c.restore();

    c.save();
    c.translate(220, 140);
    c.rotate(0.14);
    _rr(c, -38, -114, 76, 114, 3, const Color(0xFFCBD5E1));
    for (var r = 0; r < 4; r++) {
      for (var col = 0; col < 2; col++) {
        _rr(c, -26.0 + col * 30, -102.0 + r * 26, 20, 15, 2, const Color(0xFF64748B));
      }
    }
    c.restore();

    _strokePoly(c, [
      const Offset(28, 70),
      const Offset(20, 82),
      const Offset(30, 92),
      const Offset(20, 106),
    ], _amber, 3.5);
    _strokePoly(c, [
      const Offset(268, 66),
      const Offset(280, 80),
      const Offset(270, 94),
      const Offset(282, 110),
    ], _amber, 3.5);

    // Ground with fault crack.
    _rr(c, 0, 138, 300, 42, 0, const Color(0xFF57534E));
    _strokePoly(c, [
      const Offset(150, 138),
      const Offset(140, 150),
      const Offset(158, 160),
      const Offset(144, 180),
    ], const Color(0xFF1C1917), 5);
    _strokePoly(c, [
      const Offset(140, 150),
      const Offset(118, 158),
    ], const Color(0xFF1C1917), 3);

    _warningTriangle(c, 150, 44, 54);
  }

  void _quakeSecureShelf(Canvas c) {
    _bg(c, const Color(0xFFF1F5F9), const Color(0xFFE2E8F0));
    const steel = Color(0xFF475569);
    // Wall anchor brackets.
    _line(c, Offset(74, 24), Offset(40, 24), steel, 6);
    _line(c, Offset(226, 24), Offset(260, 24), steel, 6);
    _circle(c, 44, 24, 3, _slateLight);
    _circle(c, 256, 24, 3, _slateLight);

    // Uprights and beams.
    _rr(c, 70, 20, 7, 142, 2, steel);
    _rr(c, 223, 20, 7, 142, 2, steel);
    for (final y in [64.0, 110.0, 158.0]) {
      _rr(c, 70, y, 160, 7, 2, steel);
    }

    // Heavy boxes low.
    _rr(c, 82, 120, 66, 38, 3, const Color(0xFFD97706));
    _rr(c, 154, 122, 64, 36, 3, const Color(0xFFB45309));
    _rr(c, 110, 120, 10, 38, 0, const Color(0xFFFDE68A));
    _rr(c, 180, 122, 10, 36, 0, const Color(0xFFFDE68A));

    // Medium boxes middle.
    _rr(c, 88, 80, 48, 30, 3, const Color(0xFFF59E0B));
    _rr(c, 144, 84, 56, 26, 3, const Color(0xFFFBBF24));

    // Light item top.
    _rr(c, 128, 36, 44, 28, 6, const Color(0xFF38BDF8));

    _circle(c, 44, 140, 20, _green);
    _check(c, 44, 140, 24, Colors.white, 4.5);
  }

  void _emergencyKit(Canvas c) {
    _bg(c, const Color(0xFFFFFBEB), const Color(0xFFFEF3C7));

    // Water bottle on side.
    _rr(c, 62, 60, 24, 90, 8, const Color(0xFF7DD3FC), border: _blue, stroke: 2);
    _rr(c, 66, 50, 16, 12, 3, _blue);
    _rr(c, 63, 88, 22, 18, 2, Colors.white);

    // Backpack.
    _rr(c, 126, 30, 48, 22, 10, _redDark);
    _rr(c, 88, 48, 124, 118, 22, _red);
    _rr(c, 96, 56, 108, 30, 12, _redDark);
    _rr(c, 110, 98, 80, 54, 12, _redDark);
    _rr(c, 126, 104, 48, 42, 8, Colors.white);
    _cross(c, 150, 125, 28, _red);

    // Flashlight beam.
    _poly(c, [
      const Offset(236, 120),
      const Offset(292, 96),
      const Offset(292, 168),
    ], _yellow.withValues(alpha: 0.55));
    _rr(c, 196, 126, 36, 20, 5, _slate);
    _rr(c, 228, 122, 12, 28, 4, _amber);

    // Whistle.
    _circle(c, 248, 66, 14, _orange);
    _rr(c, 232, 58, 28, 14, 5, _orange);
    _circle(c, 248, 66, 5, const Color(0xFFFEF3C7));
  }

  void _quakeDropCoverHold(Canvas c) {
    _bg(c, const Color(0xFFFEF3C7), const Color(0xFFFDE68A));

    // Falling debris above table.
    _rr(c, 88, 14, 18, 12, 2, _slateLight);
    _rr(c, 176, 10, 20, 14, 2, const Color(0xFFB45309));
    _rr(c, 210, 26, 14, 10, 2, _slateLight);
    _line(c, Offset(98, 32), Offset(96, 56), _red, 2.5);
    _line(c, Offset(186, 28), Offset(188, 54), _red, 2.5);
    _line(c, Offset(218, 40), Offset(220, 60), _red, 2.5);

    // Person crouched beneath table (drawn before front legs/tabletop? Tabletop above person).
    _circle(c, 172, 114, 14, _skin);
    _rr(c, 160, 98, 24, 10, 4, _slate);
    _rr(c, 118, 114, 48, 26, 12, _blue);
    _line(c, Offset(122, 132), Offset(142, 150), _navy, 11);
    _line(c, Offset(142, 150), Offset(122, 152), _navy, 10);
    _line(c, Offset(160, 120), Offset(178, 102), _skin, 7);
    _line(c, Offset(178, 102), Offset(186, 108), _skin, 7);

    // Sturdy table.
    _rr(c, 84, 102, 10, 54, 2, const Color(0xFF78350F));
    _rr(c, 224, 102, 10, 54, 2, const Color(0xFF78350F));
    _rr(c, 66, 86, 178, 17, 5, const Color(0xFFB45309));

    _circle(c, 264, 140, 20, _green);
    _check(c, 264, 140, 24, Colors.white, 4.5);
  }

  void _quakeAwayGlass(Canvas c) {
    _bg(c, const Color(0xFFF8FAFC), const Color(0xFFE2E8F0));
    _rr(c, 0, 152, 300, 28, 0, const Color(0xFFCBD5E1));

    // Cracked window.
    _rr(c, 28, 24, 110, 128, 4, _slateLight);
    _rr(c, 36, 32, 94, 112, 2, const Color(0xFFBAE6FD));
    _line(c, Offset(83, 32), Offset(83, 144), _slateLight, 4);
    _line(c, Offset(36, 88), Offset(130, 88), _slateLight, 4);
    _strokePoly(c, [
      const Offset(60, 48),
      const Offset(92, 78),
      const Offset(118, 66),
    ], Colors.white, 3);
    _strokePoly(c, [
      const Offset(92, 78),
      const Offset(72, 112),
      const Offset(46, 124),
    ], Colors.white, 3);
    _strokePoly(c, [
      const Offset(92, 78),
      const Offset(120, 120),
    ], Colors.white, 3);

    // Move-away arrow.
    _arrow(c, const Offset(138, 96), const Offset(182, 96), _blue, 6);

    // Person stepping back away from glass.
    _standingPerson(c, 226, 50, 1.1, _blue);
    _circle(c, 262, 42, 18, _amber);
    _label(c, '!', 262, 43, 22, Colors.white);
  }

  void _quakeOpenSpace(Canvas c) {
    _bg(c, const Color(0xFFDBEAFE), const Color(0xFFEFF6FF));
    _rr(c, 0, 132, 300, 48, 0, const Color(0xFF86EFAC));

    // Distant buildings outside safe zone.
    _rr(c, 6, 66, 44, 66, 2, _slateLight.withValues(alpha: 0.6));
    _rr(c, 250, 60, 44, 72, 2, _slateLight.withValues(alpha: 0.6));

    // Safety perimeter dashed ring.
    for (var i = 0; i < 16; i++) {
      final start = i * (math.pi * 2 / 16);
      c.drawArc(
        Rect.fromCircle(center: const Offset(150, 118), radius: 74),
        start,
        math.pi * 2 / 16 * 0.6,
        false,
        Paint()
          ..color = _green
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // Tree at edge of park.
    _line(c, Offset(230, 118), Offset(230, 144), const Color(0xFF78350F), 6);
    _circle(c, 230, 108, 16, const Color(0xFF22C55E));

    _standingPerson(c, 150, 70, 1.15, _green, vest: true);
    _circle(c, 150, 30, 18, _green);
    _check(c, 150, 30, 22, Colors.white, 4);
  }

  void _quakeAftershock(Canvas c) {
    _bg(c, const Color(0xFF0F172A), const Color(0xFF1E293B));
    for (var x = 20.0; x < 300; x += 30) {
      _line(c, Offset(x, 12), Offset(x, 168), const Color(0xFF334155), 1);
    }
    for (var y = 24.0; y < 170; y += 28) {
      _line(c, Offset(8, y), Offset(292, y), const Color(0xFF334155), 1);
    }

    _strokePoly(c, [
      const Offset(10, 84),
      const Offset(40, 84),
      const Offset(48, 68),
      const Offset(56, 102),
      const Offset(64, 84),
      const Offset(92, 84),
      const Offset(104, 24),
      const Offset(118, 152),
      const Offset(130, 48),
      const Offset(140, 112),
      const Offset(152, 84),
      const Offset(182, 84),
      const Offset(192, 62),
      const Offset(202, 108),
      const Offset(212, 84),
      const Offset(290, 84),
    ], _yellow, 4);

    _warningTriangle(c, 244, 138, 44);
  }

  // ---------------- First Aid ----------------

  void _firstAidHero(Canvas c) {
    _bg(c, const Color(0xFF0F766E), const Color(0xFF2DD4BF));

    // First aid kit.
    _rr(c, 86, 28, 60, 28, 10, _slate);
    _rr(c, 40, 48, 152, 98, 18, Colors.white);
    _rr(c, 40, 84, 152, 5, 0, const Color(0xFFCCFBF1));
    _cross(c, 116, 108, 48, _red);

    // Heart + pulse.
    _heart(c, 226, 88, 74, _red);
    _circle(c, 226, 88, 42, Colors.white.withValues(alpha: 0.12));

    // ECG banner.
    _rr(c, 26, 146, 248, 26, 13, Colors.white);
    _strokePoly(c, [
      const Offset(44, 159),
      const Offset(86, 159),
      const Offset(96, 150),
      const Offset(108, 168),
      const Offset(120, 153),
      const Offset(132, 159),
      const Offset(176, 159),
      const Offset(186, 150),
      const Offset(198, 168),
      const Offset(210, 159),
      const Offset(256, 159),
    ], _red, 3);
  }

  void _firstAidSceneCheck(Canvas c) {
    _bg(c, const Color(0xFFF0FDFA), const Color(0xFFCCFBF1));
    _rr(c, 0, 142, 300, 38, 0, const Color(0xFFCBD5E1));

    // Hazard cone outside magnifier.
    _poly(c, [
      const Offset(234, 102),
      const Offset(218, 142),
      const Offset(250, 142),
    ], _orange);
    _rr(c, 224, 120, 20, 7, 1, Colors.white);
    _rr(c, 210, 140, 48, 8, 2, _slate);

    // Magnifying glass.
    _line(c, Offset(152, 118), Offset(196, 162), _slate, 15);
    _circle(c, 114, 82, 54, Colors.white.withValues(alpha: 0.55), border: const Color(0xFF0D9488), stroke: 9);
    _circle(c, 114, 82, 28, _green);
    _check(c, 114, 82, 34, Colors.white, 6);
  }

  void _firstAidCall(Canvas c) {
    _bg(c, const Color(0xFFEFF6FF), const Color(0xFFDBEAFE));
    _arcs(c, 104, 94, [64, 78], _blue, 4);

    _phoneFrame(c, 64, 20, 88, 146);
    _circle(c, 108, 62, 20, _red);
    _cross(c, 108, 62, 22, Colors.white);
    _label(c, '108', 108, 104, 26, _red);
    _circle(c, 108, 140, 16, _green);
    _line(c, const Offset(102, 134), const Offset(114, 146), Colors.white, 5);
    _circle(c, 102, 134, 3.5, Colors.white);
    _circle(c, 114, 146, 3.5, Colors.white);

    // Speech bubble with 112 + pin.
    _rr(c, 186, 44, 88, 54, 12, Colors.white, border: _blue, stroke: 2.5);
    _poly(c, [
      const Offset(196, 96),
      const Offset(190, 110),
      const Offset(210, 98),
    ], Colors.white);
    _label(c, '112', 230, 71, 22, _blue);
  }

  void _firstAidCPR(Canvas c) {
    _bg(c, const Color(0xFFFEF2F2), const Color(0xFFFEE2E2));

    // Label pill.
    _rr(c, 94, 6, 112, 24, 12, Colors.white, border: _red, stroke: 1.5);
    _label(c, '100-120/min', 150, 18, 12, _red);

    // Mat and patient torso.
    _rr(c, 22, 144, 256, 22, 8, _slateLight);
    _circle(c, 52, 124, 18, _skin);
    _rr(c, 68, 108, 176, 38, 16, _blue);

    // Compression target ring on chest.
    _circle(c, 148, 124, 20, _red.withValues(alpha: 0.2));
    _heart(c, 148, 124, 24, _red);

    // Compression arrows.
    _arrow(c, const Offset(104, 48), const Offset(104, 92), _red, 6);
    _arrow(c, const Offset(196, 48), const Offset(196, 92), _red, 6);

    // Forearms and hands stacked.
    _rr(c, 134, 28, 20, 58, 9, _skin);
    _rr(c, 152, 32, 20, 52, 9, const Color(0xFFE8B48C));
    _rr(c, 126, 82, 44, 14, 7, _skin);
    _rr(c, 128, 92, 44, 13, 6, const Color(0xFFE8B48C));
  }

  void _firstAidAED(Canvas c) {
    _bg(c, const Color(0xFFECFDF5), const Color(0xFFD1FAE5));

    // AED unit.
    _rr(c, 126, 24, 48, 18, 8, _slate);
    _rr(c, 76, 38, 144, 128, 18, const Color(0xFF65A30D));
    _rr(c, 92, 52, 112, 48, 8, Colors.white);
    _heart(c, 148, 76, 34, _red);
    _poly(c, [
      const Offset(150, 60),
      const Offset(138, 78),
      const Offset(150, 78),
      const Offset(144, 92),
      const Offset(162, 72),
      const Offset(150, 72),
    ], _yellow);

    _circle(c, 128, 130, 14, _red);
    _circle(c, 128, 130, 7, Colors.white);
    _circle(c, 178, 130, 12, _orange);
    _cross(c, 178, 130, 12, Colors.white);

    // Pads with connecting wires.
    _strokePoly(c, [
      const Offset(220, 108),
      const Offset(246, 104),
      const Offset(256, 68),
    ], _slate, 2.5);
    _rr(c, 232, 42, 42, 42, 8, Colors.white, border: _slateLight, stroke: 2);
    _heart(c, 253, 63, 22, _red);

    _rr(c, 228, 112, 42, 42, 8, Colors.white, border: _slateLight, stroke: 2);
    _heart(c, 249, 133, 22, _red);

    // Energy badge.
    _circle(c, 50, 48, 22, _yellow);
    _poly(c, [
      const Offset(53, 34),
      const Offset(41, 50),
      const Offset(49, 50),
      const Offset(46, 62),
      const Offset(59, 45),
      const Offset(51, 45),
    ], _slate);
  }

  void _firstAidBandage(Canvas c) {
    _bg(c, const Color(0xFFF8FAFC), const Color(0xFFF1F5F9));

    // Standing bandage roll top-left.
    _rr(c, 38, 30, 48, 48, 4, Colors.white, border: _slateLight, stroke: 2);
    c.drawOval(Rect.fromLTWH(38, 22, 48, 16), Paint()..color = const Color(0xFFE2E8F0));
    _rr(c, 56, 28, 12, 48, 2, const Color(0xFF99F6E4));

    // Arm.
    _rr(c, 20, 104, 260, 46, 23, _skin);

    // Sterile pad with blood spot hint covered + wrap band.
    _rr(c, 108, 94, 66, 66, 6, Colors.white);
    _rr(c, 102, 92, 78, 70, 8, const Color(0xFFF8FAFC), border: const Color(0xFFCBD5E1), stroke: 2);
    for (var i = 0; i < 4; i++) {
      _line(c, Offset(108.0 + i * 19, 94), Offset(120.0 + i * 19, 160), const Color(0xFFE2E8F0), 3);
    }

    // Unfurled bandage tail.
    _poly(c, [
      const Offset(178, 126),
      const Offset(252, 154),
      const Offset(246, 172),
      const Offset(176, 158),
    ], Colors.white);
    _line(c, Offset(178, 126), Offset(252, 154), _slateLight, 1.5);

    _circle(c, 258, 44, 20, _green);
    _check(c, 258, 44, 24, Colors.white, 4.5);
  }

  void _firstAidRecovery(Canvas c) {
    _bg(c, const Color(0xFFEFF6FF), const Color(0xFFE0F2FE));

    // Mat.
    _rr(c, 24, 142, 252, 16, 8, const Color(0xFF5EEAD4));

    // Recovery position figure (lying on side, top knee bent).
    _line(c, Offset(106, 134), Offset(68, 140), _skin, 11);
    _rr(c, 100, 114, 82, 30, 12, _blue);
    _line(c, Offset(176, 130), Offset(150, 142), _navy, 12);
    _line(c, Offset(150, 142), Offset(194, 142), _navy, 12);
    _line(c, Offset(164, 132), Offset(186, 152), _navy, 11);
    _circle(c, 86, 114, 19, _skin);
    c.drawArc(
      Rect.fromCircle(center: const Offset(88, 110), radius: 19),
      math.pi * 0.85,
      math.pi * 1.05,
      false,
      Paint()
        ..color = _slate
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );
    _line(c, Offset(112, 118), Offset(136, 134), _skin, 8);

    // Breathing airflow lines.
    _strokePoly(c, [
      const Offset(62, 120),
      const Offset(48, 118),
      const Offset(40, 122),
    ], const Color(0xFF0D9488), 3);
    _strokePoly(c, [
      const Offset(62, 128),
      const Offset(50, 128),
      const Offset(44, 132),
    ], const Color(0xFF0D9488), 3);

    _heart(c, 238, 44, 44, _red);
    _circle(c, 266, 32, 14, _green);
    _check(c, 266, 32, 16, Colors.white, 3);
  }
}
