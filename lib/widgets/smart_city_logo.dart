// P-2.2 – Logo

import 'package:flutter/material.dart';

/// ŞehirCep logosu: dış hattı konum iğnesi olan şehir silueti, gün doğumu ve
/// şehre çıkan yol.
///
/// Logo kendi renklerini taşır; il teması değiştiğinde arayüz rengi değişir,
/// logo aynı kalır. Çizimin aslı `tool/brand/sehircep_logo.svg` dosyasındadır.
class SmartCityLogo extends StatelessWidget {
  const SmartCityLogo({super.key, required this.size});

  /// Logonun yüksekliği; genişlik iğnenin oranından hesaplanır.
  final double size;

  /// Siluetin laciverti; logonun yanındaki uygulama adı da bu renkle yazılır.
  static const ink = Color(0xFF0F3D5C);

  /// İğnenin çizim alanındaki sınırları (512 birimlik ızgara).
  static const _bounds = Rect.fromLTRB(108, 66, 404, 462);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * _bounds.width / _bounds.height,
    height: size,
    child: const CustomPaint(painter: _SmartCityLogoPainter()),
  );
}

class _SmartCityLogoPainter extends CustomPainter {
  const _SmartCityLogoPainter();

  static const _bounds = SmartCityLogo._bounds;
  static const _skyTop = Color(0xFFF9A01B);
  static const _skyHorizon = Color(0xFFFFD773);
  static const _sun = Color(0xFFFFF1C4);

  /// Zeminin başladığı ufuk çizgisi.
  static const _horizon = 252.0;

  /// Soldan sağa binaların çatı çizgileri; her biri zemine kadar iner.
  static const _buildings = <List<Offset>>[
    [Offset(100, 218), Offset(124, 218), Offset(124, 196), Offset(150, 196)],
    [Offset(156, 166), Offset(186, 154)],
    [Offset(192, 188), Offset(212, 188)],
    [
      Offset(216, 126),
      Offset(224, 126),
      Offset(224, 112),
      Offset(238, 112),
      Offset(238, 84),
      Offset(242, 84),
      Offset(242, 112),
      Offset(256, 112),
      Offset(256, 126),
      Offset(264, 126),
    ],
    [Offset(270, 174), Offset(298, 174)],
    [Offset(304, 146), Offset(334, 146)],
    [Offset(340, 192), Offset(366, 202)],
    [Offset(370, 220), Offset(412, 220)],
  ];

  static final _pin = Path()
    ..moveTo(256, 462)
    ..cubicTo(194, 383, 108, 318, 108, 214)
    ..arcToPoint(const Offset(404, 214), radius: const Radius.circular(148))
    ..cubicTo(404, 318, 318, 383, 256, 462)
    ..close();

  /// Binalar, aralarını kapatan alçak şerit ve zemin.
  static final _city = () {
    final path = Path()..addRect(const Rect.fromLTRB(90, 236, 422, 480));
    for (final roof in _buildings) {
      path.addPolygon([
        Offset(roof.first.dx, _horizon),
        ...roof,
        Offset(roof.last.dx, _horizon),
      ], true);
    }
    return path;
  }();

  /// Ufukta incelen, öne geldikçe genişleyen yol.
  static final _road = Path()
    ..moveTo(258, _horizon)
    ..cubicTo(280, 264, 286, 269, 285, 278)
    ..cubicTo(284, 294, 266, 306, 236, 324)
    ..cubicTo(196, 345, 150, 366, 130, 398)
    ..lineTo(118, 482)
    ..lineTo(271, 482)
    ..cubicTo(243, 440, 232, 412, 228, 394)
    ..cubicTo(227, 376, 240, 360, 261, 344)
    ..cubicTo(290, 323, 314, 310, 314, 291)
    ..cubicTo(313, 277, 296, 265, 266, _horizon)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    // Yol, iğneden kesilmiş bir boşluktur; logo hangi zemine konursa yol o
    // zeminin rengini alır.
    final shape = Path.combine(PathOperation.difference, _pin, _road);
    canvas
      ..save()
      ..scale(size.width / _bounds.width, size.height / _bounds.height)
      ..translate(-_bounds.left, -_bounds.top)
      ..clipPath(shape)
      ..drawRect(
        _bounds,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_skyTop, _skyHorizon],
          ).createShader(const Rect.fromLTRB(108, 66, 404, _horizon)),
      )
      ..drawCircle(const Offset(290, 186), 58, Paint()..color = _sun)
      ..drawPath(_city, Paint()..color = SmartCityLogo.ink)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _SmartCityLogoPainter oldDelegate) => false;
}
