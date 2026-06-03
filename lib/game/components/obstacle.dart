import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart' hide Gradient;
import '../mbg_drive_game.dart';

enum ObstacleType {
  child, // Anak kecil - lose life
  pothole, // Jalan berlubang - slow down
  cart, // Gerobak - score reduction
  motorcycle, // Motor - lose life
  speedBump, // Polisi tidur - speed reduction
  truck, // Truk besar - lose life
  bajaj, // Bajaj - lose life
  oilSpill, // Tumpahan oli - slow down
}

class Obstacle extends PositionComponent
    with HasGameReference<MbgDriveGame>, CollisionCallbacks {
  final ObstacleType type;
  final int lane;
  bool _hasBeenPassed = false;
  double _animTimer = 0;

  Obstacle({required this.type, required this.lane});

  bool get hasBeenPassed => _hasBeenPassed;

  @override
  Future<void> onLoad() async {
    switch (type) {
      case ObstacleType.child:
        size = Vector2(40, 55);
        break;
      case ObstacleType.pothole:
        size = Vector2(80, 25);
        break;
      case ObstacleType.cart:
        size = Vector2(70, 50);
        break;
      case ObstacleType.motorcycle:
        size = Vector2(80, 45);
        break;
      case ObstacleType.speedBump:
        size = Vector2(90, 12);
        break;
      case ObstacleType.truck:
        size = Vector2(140, 60);
        break;
      case ObstacleType.bajaj:
        size = Vector2(65, 50);
        break;
      case ObstacleType.oilSpill:
        size = Vector2(70, 30);
        break;
    }

    position = Vector2(game.size.x + 50, _getLaneY());
    add(RectangleHitbox());
  }

  double _getLaneY() {
    final gameHeight = game.size.y;
    final roadTop = gameHeight * 0.35;
    final roadBottom = gameHeight * 0.85;
    final laneHeight = (roadBottom - roadTop) / 3;
    return roadTop + laneHeight * lane + laneHeight / 2 - size.y / 2;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _animTimer += dt;
    position.x -= game.gameSpeed * dt;

    // Check if player has passed this obstacle (for near-miss bonus)
    if (!_hasBeenPassed && position.x + size.x < 80) {
      _hasBeenPassed = true;
      game.onObstaclePassed(this);
    }

    if (position.x < -size.x - 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    switch (type) {
      case ObstacleType.child:
        _drawChild(canvas);
        break;
      case ObstacleType.pothole:
        _drawPothole(canvas);
        break;
      case ObstacleType.cart:
        _drawCart(canvas);
        break;
      case ObstacleType.motorcycle:
        _drawMotorcycle(canvas);
        break;
      case ObstacleType.speedBump:
        _drawSpeedBump(canvas);
        break;
      case ObstacleType.truck:
        _drawTruck(canvas);
        break;
      case ObstacleType.bajaj:
        _drawBajaj(canvas);
        break;
      case ObstacleType.oilSpill:
        _drawOilSpill(canvas);
        break;
    }
  }

  void _drawChild(Canvas canvas) {
    // Shadow
    canvas.drawOval(
      Rect.fromLTWH(size.x / 2 - 10, size.y - 5, 20, 6),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.15),
    );

    // Head
    canvas.drawCircle(
      Offset(size.x / 2, 10),
      8,
      Paint()..color = const Color(0xFFF5CBA7),
    );

    // Hair
    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.x / 2, 9), radius: 8),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF333333),
    );

    // Eyes
    canvas.drawCircle(
      Offset(size.x / 2 - 3, 10),
      1.5,
      Paint()..color = const Color(0xFF222222),
    );
    canvas.drawCircle(
      Offset(size.x / 2 + 3, 10),
      1.5,
      Paint()..color = const Color(0xFF222222),
    );

    // Body (school uniform - white shirt with gradient)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 2 - 10, 18, 20, 20),
        const Radius.circular(3),
      ),
      Paint()
        ..shader = Gradient.linear(
          Offset(size.x / 2, 18),
          Offset(size.x / 2, 38),
          [const Color(0xFFFFFFFF), const Color(0xFFE8E8E8)],
        ),
    );

    // Collar
    final path = Path()
      ..moveTo(size.x / 2, 18)
      ..lineTo(size.x / 2 - 6, 24)
      ..lineTo(size.x / 2, 22)
      ..lineTo(size.x / 2 + 6, 24)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFDDDDDD));

    // Pants (red - SD uniform)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 2 - 10, 35, 20, 12),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFCC0000),
    );

    // Legs
    canvas.drawRect(
      Rect.fromLTWH(size.x / 2 - 7, 45, 5, 8),
      Paint()..color = const Color(0xFFF5CBA7),
    );
    canvas.drawRect(
      Rect.fromLTWH(size.x / 2 + 2, 45, 5, 8),
      Paint()..color = const Color(0xFFF5CBA7),
    );

    // Shoes
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 2 - 8, size.y - 5, 7, 4),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFF333333),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 2 + 1, size.y - 5, 7, 4),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFF333333),
    );

    // Backpack (orange)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x / 2 - 14, 20, 8, 14),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFF8C00),
    );

    // Warning icon above (!)
    final warningOpacity = (0.5 + sin(_animTimer * 5) * 0.5).clamp(0.0, 1.0);
    final warningBg = Paint()
      ..color = Color.fromRGBO(255, 0, 0, 0.7 * warningOpacity);
    canvas.drawCircle(Offset(size.x / 2, -5), 6, warningBg);
    final tp = TextPainter(
      text: TextSpan(
        text: '!',
        style: const TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(size.x / 2 - tp.width / 2, -5 - tp.height / 2));
  }

  void _drawPothole(Canvas canvas) {
    // Outer crack ring
    final crackPaint = Paint()
      ..color = const Color(0xFF555555)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawOval(Rect.fromLTWH(0, 0, size.x, size.y), crackPaint);

    // Outer pothole
    canvas.drawOval(
      Rect.fromLTWH(2, 2, size.x - 4, size.y - 4),
      Paint()..color = const Color(0xFF333333),
    );
    // Inner pothole (deeper)
    canvas.drawOval(
      Rect.fromLTWH(8, 6, size.x - 16, size.y - 12),
      Paint()..color = const Color(0xFF1A1A1A),
    );
    // Water puddle
    canvas.drawOval(
      Rect.fromLTWH(15, 8, size.x - 30, size.y - 16),
      Paint()..color = const Color.fromRGBO(80, 100, 120, 0.4),
    );
    // Reflection
    canvas.drawOval(
      Rect.fromLTWH(20, 9, 15, 5),
      Paint()..color = const Color.fromRGBO(150, 180, 200, 0.3),
    );
    // Crack lines
    final crackLine = Paint()
      ..color = const Color(0xFF555555)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.x * 0.15, 0),
      Offset(size.x * 0.25, size.y * 0.3),
      crackLine,
    );
    canvas.drawLine(
      Offset(size.x * 0.85, 0),
      Offset(size.x * 0.7, size.y * 0.4),
      crackLine,
    );
    canvas.drawLine(
      Offset(size.x * 0.5, size.y),
      Offset(size.x * 0.45, size.y * 0.6),
      crackLine,
    );
  }

  void _drawCart(Canvas canvas) {
    // Shadow
    canvas.drawOval(
      Rect.fromLTWH(5, size.y - 5, size.x - 10, 8),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.15),
    );

    // Cart body (wood with gradient)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 10, size.x - 10, size.y - 25),
        const Radius.circular(3),
      ),
      Paint()
        ..shader = Gradient.linear(
          const Offset(5, 10),
          Offset(5, size.y - 15),
          [const Color(0xFF9B5B2B), const Color(0xFF6B3410)],
        ),
    );

    // Wood planks
    final plankPaint = Paint()
      ..color = const Color(0xFF5B2810)
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(5, 15.0 + i * 7),
        Offset(size.x - 5, 15.0 + i * 7),
        plankPaint,
      );
    }

    // Goods on cart
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 2, 18, 12),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF2ECC71),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(30, 4, 15, 10),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFE74C3C),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(47, 3, 12, 11),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF3498DB),
    );

    // Wheels
    _drawSmallWheel(canvas, 18, size.y - 8);
    _drawSmallWheel(canvas, size.x - 18, size.y - 8);
  }

  void _drawSmallWheel(Canvas canvas, double cx, double cy) {
    canvas.drawCircle(
      Offset(cx, cy),
      7,
      Paint()..color = const Color(0xFF333333),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      4,
      Paint()..color = const Color(0xFF999999),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      1.5,
      Paint()..color = const Color(0xFF555555),
    );
  }

  void _drawMotorcycle(Canvas canvas) {
    // Shadow
    canvas.drawOval(
      Rect.fromLTWH(10, size.y - 4, size.x - 20, 6),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.15),
    );

    // Body frame with gradient
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 15, 45, 12),
        const Radius.circular(4),
      ),
      Paint()
        ..shader = Gradient.linear(const Offset(20, 15), const Offset(20, 27), [
          const Color(0xFF333333),
          const Color(0xFF1A1A1A),
        ]),
    );

    // Seat (leather look)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(28, 8, 25, 10),
        const Radius.circular(5),
      ),
      Paint()
        ..shader = Gradient.linear(const Offset(28, 8), const Offset(28, 18), [
          const Color(0xFFA52A2A),
          const Color(0xFF6B1010),
        ]),
    );

    // Fuel tank (metallic)
    canvas.drawOval(
      Rect.fromLTWH(48, 10, 15, 10),
      Paint()
        ..shader = Gradient.radial(const Offset(53, 13), 8, [
          const Color(0xFF4488DD),
          const Color(0xFF0044AA),
        ]),
    );

    // Handlebar
    canvas.drawRect(
      Rect.fromLTWH(62, 5, 4, 15),
      Paint()..color = const Color(0xFF444444),
    );

    // Headlight (glowing)
    canvas.drawCircle(
      const Offset(66, 12),
      5,
      Paint()..color = const Color.fromRGBO(255, 255, 100, 0.3),
    );
    canvas.drawCircle(
      const Offset(66, 12),
      4,
      Paint()..color = const Color(0xFFFFFF00),
    );

    // Tail light
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(15, 17, 6, 5),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFFF0000),
    );

    // Exhaust pipe
    canvas.drawRect(
      Rect.fromLTWH(8, 22, 14, 4),
      Paint()
        ..shader = Gradient.linear(const Offset(8, 22), const Offset(8, 26), [
          const Color(0xFF888888),
          const Color(0xFF555555),
        ]),
    );

    // Wheels
    _drawMotorWheel(canvas, 20, size.y - 10);
    _drawMotorWheel(canvas, size.x - 16, size.y - 10);
  }

  void _drawMotorWheel(Canvas canvas, double cx, double cy) {
    canvas.drawCircle(
      Offset(cx, cy),
      10,
      Paint()..color = const Color(0xFF333333),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      5,
      Paint()..color = const Color(0xFFAAAAAA),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      2,
      Paint()..color = const Color(0xFF666666),
    );
  }

  void _drawSpeedBump(Canvas canvas) {
    // Speed bump with gradient
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.x, size.y),
        const Radius.circular(4),
      ),
      Paint()
        ..shader = Gradient.linear(Offset.zero, Offset(0, size.y), [
          const Color(0xFFFFDD00),
          const Color(0xFFDDAA00),
        ]),
    );

    // Black stripes
    final stripePaint = Paint()..color = const Color(0xFF333333);
    for (int i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(5.0 + i * 15, 0, 7, size.y), stripePaint);
    }

    // Highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 0, size.x - 4, 3),
        const Radius.circular(1),
      ),
      Paint()..color = const Color.fromRGBO(255, 255, 255, 0.3),
    );
  }

  void _drawTruck(Canvas canvas) {
    // Shadow
    canvas.drawOval(
      Rect.fromLTWH(10, size.y - 5, size.x - 20, 8),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.2),
    );

    // Cargo container
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 5, size.x - 50, size.y - 22),
        const Radius.circular(3),
      ),
      Paint()
        ..shader = Gradient.linear(const Offset(5, 5), Offset(5, size.y - 17), [
          const Color(0xFF2E7D32),
          const Color(0xFF1B5E20),
        ]),
    );

    // Container details (panels)
    final panelPaint = Paint()
      ..color = const Color(0xFF1B5E20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (double x = 15; x < size.x - 55; x += 20) {
      canvas.drawRect(Rect.fromLTWH(x, 8, 15, size.y - 28), panelPaint);
    }

    // Cabin
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 48, 8, 38, size.y - 25),
        const Radius.circular(4),
      ),
      Paint()
        ..shader = Gradient.linear(
          Offset(size.x - 48, 8),
          Offset(size.x - 48, size.y - 17),
          [const Color(0xFFE0E0E0), const Color(0xFFB0B0B0)],
        ),
    );

    // Windshield
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 42, 12, 12, size.y - 32),
        const Radius.circular(3),
      ),
      Paint()
        ..shader = Gradient.linear(
          Offset(size.x - 42, 12),
          Offset(size.x - 30, 12),
          [const Color(0xFF6BB8E8), const Color(0xFFB3D9F2)],
        ),
    );

    // Headlights
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 12, 14, 5, 6),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFFFEE00),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 12, size.y - 28, 5, 6),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFFFEE00),
    );

    // Wheels (double rear)
    _drawTruckWheel(canvas, 22, size.y - 10);
    _drawTruckWheel(canvas, 40, size.y - 10);
    _drawTruckWheel(canvas, size.x - 28, size.y - 10);

    // Warning label
    final tp = TextPainter(
      text: TextSpan(
        text: 'TRUK',
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(30, size.y / 2 - tp.height / 2));
  }

  void _drawTruckWheel(Canvas canvas, double cx, double cy) {
    canvas.drawCircle(
      Offset(cx, cy),
      8,
      Paint()..color = const Color(0xFF333333),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      4,
      Paint()..color = const Color(0xFF999999),
    );
  }

  void _drawBajaj(Canvas canvas) {
    // Shadow
    canvas.drawOval(
      Rect.fromLTWH(8, size.y - 4, size.x - 16, 6),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.15),
    );

    // Main body (iconic orange)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 5, size.x - 20, size.y - 20),
        const Radius.circular(8),
      ),
      Paint()
        ..shader = Gradient.linear(
          const Offset(10, 5),
          Offset(10, size.y - 15),
          [const Color(0xFFFF8C00), const Color(0xFFCC6600)],
        ),
    );

    // Roof
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(15, 2, size.x - 30, 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFAA33),
    );

    // Window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 25, 10, 12, size.y - 30),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF87CEEB),
    );

    // Headlight
    canvas.drawCircle(
      Offset(size.x - 10, size.y / 2 - 3),
      4,
      Paint()..color = const Color(0xFFFFFF00),
    );

    // Front wheel
    canvas.drawCircle(
      Offset(size.x - 15, size.y - 8),
      6,
      Paint()..color = const Color(0xFF333333),
    );
    // Rear wheels
    canvas.drawCircle(
      Offset(18, size.y - 8),
      6,
      Paint()..color = const Color(0xFF333333),
    );

    // "BAJAJ" text
    final tp = TextPainter(
      text: TextSpan(
        text: 'BJJ',
        style: const TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFFFFFF),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(22, 15));
  }

  void _drawOilSpill(Canvas canvas) {
    // Oil spill (dark puddle with rainbow sheen)
    canvas.drawOval(
      Rect.fromLTWH(2, 2, size.x - 4, size.y - 4),
      Paint()..color = const Color(0xFF1A1A1A),
    );

    // Rainbow sheen effect
    final sheenPaint = Paint()
      ..shader = Gradient.linear(
        const Offset(10, 5),
        Offset(size.x - 10, size.y - 5),
        [
          const Color.fromRGBO(128, 0, 128, 0.3),
          const Color.fromRGBO(0, 0, 255, 0.2),
          const Color.fromRGBO(0, 128, 0, 0.2),
          const Color.fromRGBO(255, 165, 0, 0.3),
        ],
        [0.0, 0.3, 0.6, 1.0],
      );
    canvas.drawOval(Rect.fromLTWH(5, 4, size.x - 10, size.y - 8), sheenPaint);

    // Drip edges
    canvas.drawOval(
      Rect.fromLTWH(0, size.y / 2 - 3, 8, 6),
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawOval(
      Rect.fromLTWH(size.x - 8, size.y / 2 + 2, 8, 5),
      Paint()..color = const Color(0xFF1A1A1A),
    );
  }
}
