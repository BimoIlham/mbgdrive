import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart' hide Gradient;
import '../mbg_drive_game.dart';

enum PowerUpType { shield, magnet, speedBoost, slowMotion }

class PowerUp extends PositionComponent
    with HasGameReference<MbgDriveGame>, CollisionCallbacks {
  final PowerUpType type;
  final int lane;
  double _animTimer = 0;
  bool _collected = false;

  PowerUp({required this.type, required this.lane});

  double get duration {
    switch (type) {
      case PowerUpType.shield:
        return 5.0;
      case PowerUpType.magnet:
        return 6.0;
      case PowerUpType.speedBoost:
        return 4.0;
      case PowerUpType.slowMotion:
        return 4.0;
    }
  }

  String get label {
    switch (type) {
      case PowerUpType.shield:
        return '🛡';
      case PowerUpType.magnet:
        return '🧲';
      case PowerUpType.speedBoost:
        return '⚡';
      case PowerUpType.slowMotion:
        return '🕐';
    }
  }

  Color get _glowColor {
    switch (type) {
      case PowerUpType.shield:
        return const Color(0xFF00BFFF);
      case PowerUpType.magnet:
        return const Color(0xFFFF4500);
      case PowerUpType.speedBoost:
        return const Color(0xFFFFD700);
      case PowerUpType.slowMotion:
        return const Color(0xFF9370DB);
    }
  }

  @override
  Future<void> onLoad() async {
    size = Vector2(36, 36);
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
    final pulseRadius = radius + sin(_animTimer * 3) * 3;

    // Outer glow pulse
    canvas.drawCircle(
      Offset(cx, cy),
      pulseRadius + 5,
      Paint()
        ..color = Color.fromRGBO(
          _glowColor.red,
          _glowColor.green,
          _glowColor.blue,
          0.2,
        ),
    );

    // Background circle
    canvas.drawCircle(
      Offset(cx, cy),
      radius,
      Paint()
        ..shader = Gradient.radial(Offset(cx, cy), radius, [
          _glowColor,
          _glowColor.withValues(alpha: 0.6),
        ]),
    );

    // Border
    canvas.drawCircle(
      Offset(cx, cy),
      radius,
      Paint()
        ..color = const Color.fromRGBO(255, 255, 255, 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Icon
    final textPainter = TextPainter(
      text: TextSpan(text: label, style: const TextStyle(fontSize: 18)),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
    );

    // Sparkle particles
    final sparkPaint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.8);
    for (int i = 0; i < 3; i++) {
      final angle = _animTimer * 2 + (i * pi * 2 / 3);
      final sparkR = radius + 4;
      canvas.drawCircle(
        Offset(cx + cos(angle) * sparkR, cy + sin(angle) * sparkR),
        2,
        sparkPaint,
      );
    }
  }

  void collect() {
    _collected = true;
    removeFromParent();
  }
}
