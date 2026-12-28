import 'package:material_ui/material_ui.dart';

/// Custom vector isometric inventory box logo mark crafted for Stocka.
class StockaLogoMark extends StatelessWidget {
  const StockaLogoMark({
    super.key,
    this.size = 112,
    this.showBadgeContainer = true,
  });

  final double size;
  final bool showBadgeContainer;

  @override
  Widget build(BuildContext context) {
    final logo = CustomPaint(
      size: Size.square(showBadgeContainer ? size * 0.62 : size),
      painter: _InventoryBoxLogoPainter(),
    );

    if (!showBadgeContainer) return logo;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B3B8C), Color(0xFF1565D8), Color(0xFF2B88F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.42),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565D8).withValues(alpha: 0.34),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Center(child: logo),
    );
  }
}

class _InventoryBoxLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Key isometric cube vertices
    final top = Offset(cx, h * 0.08);
    final topRight = Offset(w * 0.90, h * 0.29);
    final topLeft = Offset(w * 0.10, h * 0.29);
    final center = Offset(cx, h * 0.50);
    final bottom = Offset(cx, h * 0.92);
    final bottomRight = Offset(w * 0.90, h * 0.71);
    final bottomLeft = Offset(w * 0.10, h * 0.71);

    // Top face (pure crisp white with soft ice highlight)
    final topFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(topRight.dx, topRight.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(topLeft.dx, topLeft.dy)
      ..close();
    canvas.drawPath(
      topFace,
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white, const Color(0xFFE0EEFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.55)),
    );

    // Left face (cool frosted sky white)
    final leftFace = Path()
      ..moveTo(topLeft.dx, topLeft.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..close();
    canvas.drawPath(
      leftFace,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFCDE2FF), Color(0xFF93C5FD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, h * 0.25, cx, h * 0.7)),
    );

    // Right face (vibrant sky-azure to deep white-blue shading)
    final rightFace = Path()
      ..moveTo(topRight.dx, topRight.dy)
      ..lineTo(center.dx, center.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..close();
    canvas.drawPath(
      rightFace,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF60A5FA), Color(0xFF1D4ED8)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(Rect.fromLTWH(cx, h * 0.25, cx, h * 0.7)),
    );

    // Crisp box tape stripe across the top face
    final tapePath = Path()
      ..moveTo(cx - w * 0.08, h * 0.13)
      ..lineTo(cx + w * 0.08, h * 0.13)
      ..lineTo(cx + w * 0.20, h * 0.40)
      ..lineTo(cx + w * 0.04, h * 0.48)
      ..close();
    canvas.drawPath(
      tapePath,
      Paint()..color = const Color(0xFF1565D8).withValues(alpha: 0.72),
    );

    // Safety / verified checkmark badge on the left face
    final checkPaint = Paint()
      ..color = const Color(0xFF0B3B8C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path()
      ..moveTo(w * 0.21, h * 0.56)
      ..lineTo(w * 0.29, h * 0.65)
      ..lineTo(w * 0.41, h * 0.52);
    canvas.drawPath(checkPath, checkPaint);

    // Crisp edge highlight outlines for studio precision
    final outlinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(topLeft, center, outlinePaint);
    canvas.drawLine(topRight, center, outlinePaint);
    canvas.drawLine(center, bottom, outlinePaint);

    // Subtle shelf bar indicators on the right face
    final shelfPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.60, h * 0.55),
      Offset(w * 0.80, h * 0.46),
      shelfPaint,
    );
    canvas.drawLine(
      Offset(w * 0.60, h * 0.66),
      Offset(w * 0.74, h * 0.60),
      shelfPaint..color = Colors.white.withValues(alpha: 0.62),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
