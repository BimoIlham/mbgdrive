import 'dart:math';
import 'dart:ui';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart' hide Gradient;
import '../mbg_drive_game.dart';
import 'obstacle.dart';
import 'coin.dart';
import 'power_up.dart';

class Player extends PositionComponent
    with HasGameReference<MbgDriveGame>, CollisionCallbacks {
  // Lane system
  int _currentLane = 1; // 0=left, 1=middle, 2=right
  double _targetX = 0;
  static const double laneTransitionSpeed = 500;

  // Lives system
  int _lives = 3;
  static const int maxLives = 3;
  bool _isInvincible = false;
  double _invincibleTimer = 0;
  static const double invincibleDuration = 2.0;
  double _flashTimer = 0;

  // Power-up state
  bool hasShield = false;
  double shieldTimer = 0;
  bool hasMagnet = false;
  double magnetTimer = 0;
  bool hasSpeedBoost = false;
  double speedBoostTimer = 0;
  bool hasSlowMotion = false;
  double slowMotionTimer = 0;

  // Visual
  double _wheelAngle = 0;
  final List<_SmokeParticle> _smokeParticles = [];
  final List<_SparkParticle> _sparkParticles = [];
  final Random _random = Random();
  double _brakeLightTimer = 0;
  double _tiltAngle = 0;

  int get currentLane => _currentLane;
  int get lives => _lives;
  bool get isInvincible => _isInvincible;
  bool get isDead => _lives <= 0;

  @override
  Future<void> onLoad() async {
    size = Vector2(65, 130);
    _updateLanePositions();
    position = Vector2(_getLaneX(_currentLane), game.size.y - 150);

    add(RectangleHitbox(size: Vector2(52, 115), position: Vector2(7, 7)));
  }

  void _updateLanePositions() {
    // Called when screen size changes
  }

  double _getLaneX(int lane) {
    final gameWidth = game.size.x;
    final laneWidth = gameWidth / 3;
    return laneWidth * lane + laneWidth / 2 - size.x / 2;
  }

  void moveLeft() {
    if (_currentLane > 0) {
      _currentLane--;
      _targetX = _getLaneX(_currentLane);
      _brakeLightTimer = 0.3;
      _tiltAngle = -0.05;
    }
  }

  void moveRight() {
    if (_currentLane < 2) {
      _currentLane++;
      _targetX = _getLaneX(_currentLane);
      _brakeLightTimer = 0.3;
      _tiltAngle = 0.05;
    }
  }

  void takeDamage() {
    if (_isInvincible || hasShield) {
      if (hasShield) {
        hasShield = false;
        shieldTimer = 0;
        // Spark effect
        _spawnSparkBurst();
      }
      return;
    }

    _lives--;
    _isInvincible = true;
    _invincibleTimer = invincibleDuration;
    _spawnSparkBurst();
  }

  void heal() {
    if (_lives < maxLives) _lives++;
  }

  void resetLives() {
    _lives = maxLives;
    _isInvincible = false;
    _invincibleTimer = 0;
    hasShield = false;
    shieldTimer = 0;
    hasMagnet = false;
    magnetTimer = 0;
    hasSpeedBoost = false;
    speedBoostTimer = 0;
    hasSlowMotion = false;
    slowMotionTimer = 0;
  }

  void activatePowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.shield:
        hasShield = true;
        shieldTimer = 5.0;
        break;
      case PowerUpType.magnet:
        hasMagnet = true;
        magnetTimer = 6.0;
        break;
      case PowerUpType.speedBoost:
        hasSpeedBoost = true;
        speedBoostTimer = 4.0;
        break;
      case PowerUpType.slowMotion:
        hasSlowMotion = true;
        slowMotionTimer = 4.0;
        break;
    }
  }

  PowerUpType? get activePowerUp {
    if (hasShield) return PowerUpType.shield;
    if (hasMagnet) return PowerUpType.magnet;
    if (hasSpeedBoost) return PowerUpType.speedBoost;
    if (hasSlowMotion) return PowerUpType.slowMotion;
    return null;
  }

  double get activePowerUpTimer {
    if (hasShield) return shieldTimer;
    if (hasMagnet) return magnetTimer;
    if (hasSpeedBoost) return speedBoostTimer;
    if (hasSlowMotion) return slowMotionTimer;
    return 0;
  }

  void _spawnSparkBurst() {
    for (int i = 0; i < 12; i++) {
      final angle = _random.nextDouble() * pi * 2;
      final speed = 80 + _random.nextDouble() * 120;
      _sparkParticles.add(
        _SparkParticle(
          x: position.x + size.x / 2,
          y: position.y + size.y / 2,
          life: 0.5 + _random.nextDouble() * 0.3,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed,
          color: _random.nextBool()
              ? const Color(0xFFFFAA00)
              : const Color(0xFFFFFF00),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Lane transition (smooth)
    _targetX = _getLaneX(_currentLane);
    final diff = _targetX - position.x;
    if (diff.abs() > 1) {
      position.x += diff.sign * laneTransitionSpeed * dt;
      if ((position.x - _targetX).abs() < 2) {
        position.x = _targetX;
      }
    } else {
      position.x = _targetX;
    }

    // Tilt recovery
    if (_tiltAngle.abs() > 0.001) {
      _tiltAngle *= 0.92;
    } else {
      _tiltAngle = 0;
    }

    // Brake light timer
    if (_brakeLightTimer > 0) _brakeLightTimer -= dt;

    // Invincibility timer
    if (_isInvincible) {
      _invincibleTimer -= dt;
      _flashTimer += dt;
      if (_invincibleTimer <= 0) {
        _isInvincible = false;
        _flashTimer = 0;
      }
    }

    // Power-up timers
    if (hasShield) {
      shieldTimer -= dt;
      if (shieldTimer <= 0) hasShield = false;
    }
    if (hasMagnet) {
      magnetTimer -= dt;
      if (magnetTimer <= 0) hasMagnet = false;
    }
    if (hasSpeedBoost) {
      speedBoostTimer -= dt;
      if (speedBoostTimer <= 0) hasSpeedBoost = false;
    }
    if (hasSlowMotion) {
      slowMotionTimer -= dt;
      if (slowMotionTimer <= 0) hasSlowMotion = false;
    }

    // Wheel animation
    _wheelAngle += game.gameSpeed * 0.02 * dt * 60;

    // Smoke particles
    if (game.gameSpeed > 250) {
      if (_random.nextDouble() < 0.3) {
        _smokeParticles.add(
          _SmokeParticle(
            x: position.x + size.x / 2 - 5 + _random.nextDouble() * 10,
            y: position.y + size.y,
            life: 0.5 + _random.nextDouble() * 0.5,
            radius: 3 + _random.nextDouble() * 4,
            vx: -10 + _random.nextDouble() * 20,
            vy: 30 + _random.nextDouble() * 20,
          ),
        );
      }
    }

    _smokeParticles.removeWhere((p) {
      p.update(dt);
      return p.isDead;
    });

    _sparkParticles.removeWhere((p) {
      p.update(dt);
      return p.isDead;
    });

    // Magnet: attract nearby coins
    if (hasMagnet) {
      final coins = game.children.whereType<Coin>();
      for (final coin in coins) {
        final dist = position.distanceTo(coin.position);
        if (dist < 150) {
          final dir = (position - coin.position)..normalize();
          coin.position += dir * 200 * dt;
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Don't render during invincibility flash
    if (_isInvincible && ((_flashTimer * 10).toInt() % 2 == 0)) {
      return;
    }

    // Draw smoke particles first (behind car)
    for (final p in _smokeParticles) {
      final paint = Paint()..color = Color.fromRGBO(180, 180, 180, p.opacity);
      canvas.drawCircle(
        Offset(p.x - position.x, p.y - position.y),
        p.radius,
        paint,
      );
    }

    // Draw spark particles
    for (final p in _sparkParticles) {
      final paint = Paint()..color = p.color.withValues(alpha: p.opacity);
      canvas.drawCircle(Offset(p.x - position.x, p.y - position.y), 2, paint);
    }

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(_tiltAngle);
    canvas.translate(-size.x / 2, -size.y / 2);

    _drawGrandMax3D(canvas);

    canvas.restore();

    // Shield overlay
    if (hasShield) {
      _drawShieldOverlay(canvas);
    }
  }

  void _drawGrandMax3D(Canvas canvas) {
    // Wheels (4 rectangles)
    final wheelPaint = Paint()..color = const Color(0xFF222222);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 20, 6, 15),
        const Radius.circular(2),
      ),
      wheelPaint,
    ); // Front left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 6, 20, 6, 15),
        const Radius.circular(2),
      ),
      wheelPaint,
    ); // Front right
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.y - 30, 6, 15),
        const Radius.circular(2),
      ),
      wheelPaint,
    ); // Rear left
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x - 6, size.y - 30, 6, 15),
        const Radius.circular(2),
      ),
      wheelPaint,
    ); // Rear right

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-5, 5, size.x + 10, size.y + 5),
        const Radius.circular(8),
      ),
      Paint()..color = const Color.fromRGBO(0, 0, 0, 0.25),
    );

    // Body (cargo box at bottom/rear, cabin at top/front)
    // Cargo box (y: 35 to size.y)
    final cargoRect = Rect.fromLTWH(5, 35, size.x - 10, size.y - 40);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cargoRect, const Radius.circular(4)),
      Paint()
        ..shader = Gradient.linear(Offset(5, 35), Offset(size.x - 5, 35), [
          const Color(0xFFEEEEEE),
          const Color(0xFFCCCCCC),
        ]),
    );

    // Cabin roof (y: 10 to 35)
    final cabinRect = Rect.fromLTWH(8, 15, size.x - 16, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cabinRect, const Radius.circular(6)),
      Paint()
        ..shader = Gradient.linear(Offset(8, 15), Offset(size.x - 8, 15), [
          const Color(0xFFD0D0D0),
          const Color(0xFFAAAAAA),
        ]),
    );

    // Windshield (front sloping down, y: 5 to 15)
    final glassPaint = Paint()
      ..shader = Gradient.linear(Offset(10, 5), Offset(10, 15), [
        const Color(0xFF5BA3D9),
        const Color(0xFF2B73B9),
      ]);
    final wsPath = Path()
      ..moveTo(12, 5)
      ..lineTo(size.x - 12, 5)
      ..lineTo(size.x - 8, 15)
      ..lineTo(8, 15)
      ..close();
    canvas.drawPath(wsPath, glassPaint);

    // Rear window
    final rWsPath = Path()
      ..moveTo(8, 35)
      ..lineTo(size.x - 8, 35)
      ..lineTo(size.x - 12, 40)
      ..lineTo(12, 40)
      ..close();
    canvas.drawPath(rWsPath, glassPaint);

    // Headlights
    canvas.drawOval(
      Rect.fromLTWH(12, 1, 8, 5),
      Paint()..color = const Color.fromRGBO(255, 255, 200, 0.8),
    );
    canvas.drawOval(
      Rect.fromLTWH(size.x - 20, 1, 8, 5),
      Paint()..color = const Color.fromRGBO(255, 255, 200, 0.8),
    );

    // Headlight glow
    canvas.drawOval(
      Rect.fromLTWH(8, -5, 16, 10),
      Paint()..color = const Color.fromRGBO(255, 255, 200, 0.3),
    );
    canvas.drawOval(
      Rect.fromLTWH(size.x - 24, -5, 16, 10),
      Paint()..color = const Color.fromRGBO(255, 255, 200, 0.3),
    );

    // Tail lights
    final brakeBright = _brakeLightTimer > 0;
    final tailColor = brakeBright
        ? const Color(0xFFFF2222)
        : const Color(0xFFCC0000);
    canvas.drawRect(
      Rect.fromLTWH(8, size.y - 5, 10, 5),
      Paint()..color = tailColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.x - 18, size.y - 5, 10, 5),
      Paint()..color = tailColor,
    );

    // Brake glow
    if (brakeBright) {
      canvas.drawCircle(
        Offset(13, size.y - 2),
        8,
        Paint()..color = const Color.fromRGBO(255, 0, 0, 0.4),
      );
      canvas.drawCircle(
        Offset(size.x - 13, size.y - 2),
        8,
        Paint()..color = const Color.fromRGBO(255, 0, 0, 0.4),
      );
    }

    // Cargo text (GRAND MAX)
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2 + 10);
    canvas.rotate(-pi / 2);
    final brandPainter = TextPainter(
      text: TextSpan(
        text: 'GRAND MAX',
        style: TextStyle(
          fontSize: 8,
          color: const Color(0xFF888888),
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    brandPainter.layout();
    brandPainter.paint(
      canvas,
      Offset(-brandPainter.width / 2, -brandPainter.height / 2),
    );
    canvas.restore();
  }

  void _drawShieldOverlay(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2;
    final rx = size.x / 2 + 8;
    final ry = size.y / 2 + 5;

    // Shield bubble
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      Paint()
        ..color = const Color.fromRGBO(0, 191, 255, 0.15)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      Paint()
        ..color = const Color.fromRGBO(0, 191, 255, 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Shield shimmer
    final shimmerAngle = _wheelAngle * 0.5;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
      shimmerAngle,
      0.5,
      false,
      Paint()
        ..color = const Color.fromRGBO(255, 255, 255, 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _targetX = _getLaneX(_currentLane);
    position.x = _targetX;
    position.y = size.y - 150;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Obstacle) {
      game.handleCollision(other.type);
    } else if (other is Coin) {
      game.collectCoin(other);
    } else if (other is PowerUp) {
      game.collectPowerUp(other);
    }
  }
}

class _SmokeParticle {
  double x, y;
  double life;
  double maxLife;
  double radius;
  double vx, vy;

  _SmokeParticle({
    required this.x,
    required this.y,
    required this.life,
    required this.radius,
    required this.vx,
    required this.vy,
  }) : maxLife = life;

  bool get isDead => life <= 0;
  double get opacity => (life / maxLife).clamp(0.0, 0.6);

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    life -= dt;
    radius += dt * 3;
  }
}

class _SparkParticle {
  double x, y;
  double life;
  double maxLife;
  double vx, vy;
  Color color;

  _SparkParticle({
    required this.x,
    required this.y,
    required this.life,
    required this.vx,
    required this.vy,
    required this.color,
  }) : maxLife = life;

  bool get isDead => life <= 0;
  double get opacity => (life / maxLife).clamp(0.0, 1.0);

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    life -= dt;
    vx *= 0.95;
    vy *= 0.95;
  }
}
