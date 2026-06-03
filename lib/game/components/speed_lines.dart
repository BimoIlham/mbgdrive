import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../mbg_drive_game.dart';

class SpeedLines extends PositionComponent with HasGameReference<MbgDriveGame> {
  final List<_SpeedLine> _lines = [];
  final Random _random = Random();

  @override
  void update(double dt) {
    super.update(dt);

    final speed = game.gameSpeed;
    if (speed < 350) {
      _lines.clear();
      return;
    }

    // Spawn new lines based on speed
    final spawnRate = (speed - 350) / 250; // 0 to 1
    if (_random.nextDouble() < spawnRate * 2 * dt * 60) {
      final gameH = game.size.y;
      final roadTop = gameH * 0.35;
      final roadBottom = gameH * 0.85;
      _lines.add(
        _SpeedLine(
          x: game.size.x + 10,
          y: roadTop + _random.nextDouble() * (roadBottom - roadTop),
          length: 20 + _random.nextDouble() * 40,
          speed: speed * (0.8 + _random.nextDouble() * 0.4),
          opacity: 0.2 + _random.nextDouble() * 0.3,
        ),
      );
    }

    _lines.removeWhere((line) {
      line.x -= line.speed * dt;
      return line.x + line.length < 0;
    });
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (final line in _lines) {
      canvas.drawLine(
        Offset(line.x, line.y),
        Offset(line.x + line.length, line.y),
        Paint()
          ..color = Color.fromRGBO(255, 255, 255, line.opacity)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }
}

class _SpeedLine {
  double x, y, length, speed, opacity;

  _SpeedLine({
    required this.x,
    required this.y,
    required this.length,
    required this.speed,
    required this.opacity,
  });
}
