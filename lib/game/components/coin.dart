import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart' hide Gradient;
import '../mbg_drive_game.dart';

enum CoinType { bronze, silver, gold }

class Coin extends PositionComponent
    with HasGameReference<MbgDriveGame>, CollisionCallbacks {
  final CoinType type;
  final int lane;
  double _animTimer = 0;
  bool _collected = false;

  Coin({required this.type, required this.lane});

  int get value {
    switch (type) {
      case CoinType.bronze:
        return 1;
      case CoinType.silver:
        return 5;
      case CoinType.gold:
        return 10;
    }
  }

  Color get _baseColor {
    switch (type) {
      case CoinType.bronze:
        return const Color(0xFFCD7F32);
      case CoinType.silver:
        return const Color(0xFFC0C0C0);
      case CoinType.gold:
        return const Color(0xFFFFD700);
    }
  }

  Color get _shineColor {
    switch (type) {
      case CoinType.bronze:
        return const Color(0xFFE8A860);
      case CoinType.silver:
        return const Color(0xFFE8E8E8);
      case CoinType.gold:
        return const Color(0xFFFFF44F);
    }
  }

  @override
  Future<void> onLoad() async {
    size = Vector2(28, 28);
    position = Vector2(_getLaneX(), -50);
    add(CircleHitbox());
  }

  double _getLaneX() {
    final gameWidth = game.size.x;
    final laneWidth = gameWidth / 3;
    return laneWidth * lane + laneWidth / 2 - size.x / 2;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_collected) return;

    _animTimer += dt;
    position.y += game.gameSpeed * dt;

    if (position.y > game.size.y + 50) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_collected) return;

    final cx = size.x / 2;
    final cy = size.y / 2;
    final radius = size.x / 2 - 2;

    // Coin squish effect (simulating rotation)
    final scaleX = (cos(_animTimer * 4)).abs().clamp(0.3, 1.0);

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(scaleX, 1.0);

    // Outer glow
    canvas.drawCircle(
      Offset.zero,
      radius + 3,
      Paint()
        ..color = Color.fromRGBO(
          _baseColor.red,
          _baseColor.green,
          _baseColor.blue,
          0.3,
        ),
    );

    // Main coin body
    canvas.drawCircle(Offset.zero, radius, Paint()..color = _baseColor);

    // Inner ring
    canvas.drawCircle(
      Offset.zero,
      radius - 3,
      Paint()
        ..color = _shineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Center symbol
    final textPainter = TextPainter(
      text: TextSpan(
        text: type == CoinType.gold
            ? '★'
            : (type == CoinType.silver ? '◆' : '●'),
        style: TextStyle(
          fontSize: 10,
          color: _baseColor.withValues(alpha: 0.8),
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    // Shine highlight
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(-2, -2), radius: radius - 1),
      -pi / 2,
      pi / 3,
      false,
      Paint()
        ..color = const Color.fromRGBO(255, 255, 255, 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    canvas.restore();
  }

  void collect() {
    _collected = true;
    removeFromParent();
  }
}
