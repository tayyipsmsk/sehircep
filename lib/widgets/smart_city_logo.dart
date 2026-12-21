import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

class SmartCityLogo extends StatelessWidget {
  const SmartCityLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SmartCityLogoPainter(AppBrand.primaryDark)),
    );
  }
}

class _SmartCityLogoPainter extends CustomPainter {
  const _SmartCityLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;
    final base = h * .76;

    final leftBuilding = Path()
      ..moveTo(w * .20, base)
      ..lineTo(w * .20, h * .47)
      ..lineTo(w * .37, h * .37)
      ..lineTo(w * .37, base)
      ..close();
    final centerBuilding = Path()
      ..moveTo(w * .37, base)
      ..lineTo(w * .37, h * .24)
      ..lineTo(w * .57, h * .24)
      ..lineTo(w * .57, base)
      ..close();
    final rightBuilding = Path()
      ..moveTo(w * .57, base)
      ..lineTo(w * .57, h * .42)
      ..lineTo(w * .76, h * .42)
      ..lineTo(w * .76, base)
      ..close();
    canvas.drawPath(leftBuilding, stroke);
    canvas.drawPath(centerBuilding, stroke);
    canvas.drawPath(rightBuilding, stroke);
    canvas.drawLine(Offset(w * .25, base), Offset(w * .50, h * .89), stroke);
    canvas.drawLine(Offset(w * .50, h * .89), Offset(w * .73, base), stroke);

    for (final point in [
      Offset(w * .27, h * .54),
      Offset(w * .27, h * .64),
      Offset(w * .47, h * .36),
      Offset(w * .47, h * .49),
      Offset(w * .65, h * .53),
      Offset(w * .65, h * .63),
    ]) {
      canvas.drawCircle(point, w * .025, fill);
    }

    final nodes = [
      Offset(w * .08, h * .39),
      Offset(w * .25, h * .17),
      Offset(w * .50, h * .08),
      Offset(w * .76, h * .18),
      Offset(w * .92, h * .40),
      Offset(w * .08, h * .67),
      Offset(w * .92, h * .67),
    ];
    final connections = [
      [0, 1],
      [1, 2],
      [2, 3],
      [3, 4],
      [0, 5],
      [4, 6],
      [5, 0],
      [6, 4],
    ];
    for (final line in connections) {
      canvas.drawLine(nodes[line[0]], nodes[line[1]], stroke);
    }
    for (final node in nodes) {
      canvas.drawCircle(node, w * .058, Paint()..color = Colors.white);
      canvas.drawCircle(node, w * .058, stroke);
      canvas.drawCircle(node, w * .018, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _SmartCityLogoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
