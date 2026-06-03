import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

class FloatingText extends PositionComponent {
  final String text;
  final Color color;
  double _life = 1.2;
  final double _maxLife = 1.2;

  FloatingText({
    required this.text,
    required this.color,
    required Vector2 pos,
  }) {
    position = pos;
    size = Vector2(120, 30);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= 60 * dt;
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final opacity = (_life / _maxLife).clamp(0.0, 1.0);

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          color: color.withValues(alpha: opacity),
          shadows: [
            Shadow(
              color: Color.fromRGBO(0, 0, 0, opacity * 0.5),
              blurRadius: 4,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, 0));
  }
}
