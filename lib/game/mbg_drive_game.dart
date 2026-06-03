import 'dart:ui';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game_state.dart';
import 'score_manager.dart';
import 'components/player.dart';
import 'components/obstacle.dart';
import 'components/obstacle_manager.dart';
import 'components/road_background.dart';
import 'components/coin.dart';
import 'components/power_up.dart';
import 'components/floating_text.dart';
import 'components/speed_lines.dart';

class MbgDriveGame extends FlameGame
    with HasCollisionDetection, TapCallbacks, DragCallbacks {
  late Player player;
  late ObstacleManager obstacleManager;
  late RoadBackground roadBackground;
  late SpeedLines speedLines;
  final ScoreManager scoreManager = ScoreManager();

  GameState gameState = GameState.menu;
  double gameSpeed = 200;
  static const double initialSpeed = 200;
  static const double maxSpeed = 600;
  static const double speedIncrement = 3;

  // Drag tracking
  Offset? _dragStart;

  // Screen shake
  double _shakeTimer = 0;
  double _shakeIntensity = 0;

  // Callbacks for UI updates
  Function(
    int score,
    double speed,
    int coins,
    int lives,
    double distance,
    int combo,
    PowerUpType? powerUp,
    double powerUpTimer,
  )?
  onScoreUpdate;
  Function(
    int score,
    int highScore,
    bool isNewHighScore,
    int coins,
    double distance,
    int nearMisses,
    int bestCombo,
  )?
  onGameOver;

  @override
  Future<void> onLoad() async {
    await scoreManager.loadHighScore();

    roadBackground = RoadBackground();
    add(roadBackground);

    player = Player();
    add(player);

    obstacleManager = ObstacleManager();
    add(obstacleManager);

    speedLines = SpeedLines();
    add(speedLines);

    overlays.add('menu');
  }

  void startGame() {
    gameState = GameState.playing;
    gameSpeed = initialSpeed;
    scoreManager.reset();

    // Remove all obstacles, coins, power-ups, floating texts
    children.whereType<Obstacle>().toList().forEach(
      (o) => o.removeFromParent(),
    );
    children.whereType<Coin>().toList().forEach((c) => c.removeFromParent());
    children.whereType<PowerUp>().toList().forEach((p) => p.removeFromParent());
    children.whereType<FloatingText>().toList().forEach(
      (f) => f.removeFromParent(),
    );
    obstacleManager.reset();

    // Reset player (start near the bottom center)
    player.position.setValues(size.x / 2, size.y - 120);
    player.resetLives();

    overlays.remove('menu');
    overlays.remove('gameOver');
    overlays.remove('pause');
    overlays.add('hud');

    _shakeTimer = 0;
    _shakeIntensity = 0;
  }

  void pauseGame() {
    if (gameState == GameState.playing) {
      gameState = GameState.paused;
      overlays.add('pause');
    }
  }

  void resumeGame() {
    if (gameState == GameState.paused) {
      gameState = GameState.playing;
      overlays.remove('pause');
    }
  }

  void endGame() async {
    gameState = GameState.gameOver;
    await scoreManager.finalizeScore();

    overlays.remove('hud');

    final isNewHighScore = scoreManager.score >= scoreManager.highScore;
    onGameOver?.call(
      scoreManager.score,
      scoreManager.highScore,
      isNewHighScore,
      scoreManager.coins,
      scoreManager.distanceKm,
      scoreManager.nearMissCount,
      scoreManager.bestCombo,
    );
    overlays.add('gameOver');
  }

  void returnToMenu() {
    gameState = GameState.menu;

    children.whereType<Obstacle>().toList().forEach(
      (o) => o.removeFromParent(),
    );
    children.whereType<Coin>().toList().forEach((c) => c.removeFromParent());
    children.whereType<PowerUp>().toList().forEach((p) => p.removeFromParent());
    children.whereType<FloatingText>().toList().forEach(
      (f) => f.removeFromParent(),
    );

    overlays.remove('gameOver');
    overlays.remove('hud');
    overlays.remove('pause');
    overlays.add('menu');
  }

  void onObstaclePassed(Obstacle obstacle) {
    if (gameState != GameState.playing) return;

    // Near miss bonus if obstacle was in same lane as player
    if (obstacle.lane == player.currentLane) {
      scoreManager.addNearMissBonus();
      _showFloatingText(
        '+${10 * scoreManager.comboMultiplier} NEAR MISS!',
        const Color(0xFFFFD700),
        obstacle.position,
      );

      if (scoreManager.nearMissStreak >= 3) {
        _showFloatingText(
          'COMBO x${scoreManager.comboMultiplier}!',
          const Color(0xFFFF6B00),
          obstacle.position + Vector2(0, -20),
        );
      }
    }
  }

  void collectCoin(Coin coin) {
    if (gameState != GameState.playing) return;
    scoreManager.addCoins(coin.value);
    _showFloatingText(
      '+${coin.value} 🪙',
      const Color(0xFFFFD700),
      coin.position,
    );
    coin.collect();
  }

  void collectPowerUp(PowerUp powerUp) {
    if (gameState != GameState.playing) return;
    player.activatePowerUp(powerUp.type);
    _showFloatingText(
      '${powerUp.label} AKTIF!',
      const Color(0xFF00BFFF),
      powerUp.position,
    );
    powerUp.collect();
  }

  void _showFloatingText(String text, Color color, Vector2 pos) {
    add(FloatingText(text: text, color: color, pos: pos.clone()));
  }

  void _triggerShake(double intensity) {
    _shakeTimer = 0.3;
    _shakeIntensity = intensity;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameState != GameState.playing) return;

    // Speed modification from power-ups
    double effectiveSpeed = gameSpeed;
    if (player.hasSpeedBoost) {
      effectiveSpeed *= 1.5;
    } else if (player.hasSlowMotion) {
      effectiveSpeed *= 0.6;
    }

    // Increase speed over time
    if (gameSpeed < maxSpeed) {
      gameSpeed += speedIncrement * dt;
    }

    // Update score
    scoreManager.update(dt, effectiveSpeed);

    // Update shake
    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
    }

    onScoreUpdate?.call(
      scoreManager.score,
      effectiveSpeed,
      scoreManager.coins,
      player.lives,
      scoreManager.distanceKm,
      scoreManager.comboMultiplier,
      player.activePowerUp,
      player.activePowerUpTimer,
    );
  }

  @override
  void render(Canvas canvas) {
    // Screen shake effect
    if (_shakeTimer > 0) {
      final shakeMag = _shakeIntensity * (_shakeTimer / 0.3);
      final dx = (shakeMag * 2 * (0.5 - (_shakeTimer * 37 % 1)));
      final dy = (shakeMag * 2 * (0.5 - (_shakeTimer * 53 % 1)));
      canvas.translate(dx, dy);
    }
    super.render(canvas);
  }

  @override
  Color backgroundColor() => const Color(0xFF87CEEB);

  // --- Input Handling ---

  @override
  void onTapDown(TapDownEvent event) {
    if (gameState != GameState.playing) return;

    // Tap left half = move left, tap right half = move right
    final tapX = event.localPosition.x;
    if (tapX < size.x / 2) {
      player.moveLeft();
    } else {
      player.moveRight();
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (gameState != GameState.playing) return;
    _dragStart = event.localPosition.toOffset();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    if (_dragStart == null || gameState != GameState.playing) return;
    _dragStart = null;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_dragStart == null || gameState != GameState.playing) return;

    final current =
        event.localStartPosition.toOffset() +
        Offset(
          event.localEndPosition.x - event.localStartPosition.x,
          event.localEndPosition.y - event.localStartPosition.y,
        );
    final delta = current - _dragStart!;

    if (delta.dx.abs() > 30) {
      if (delta.dx < 0) {
        player.moveLeft();
      } else {
        player.moveRight();
      }
      _dragStart = current;
    }
  }

  // --- Collision handling ---

  void handleCollision(ObstacleType type) {
    if (gameState != GameState.playing) return;

    switch (type) {
      case ObstacleType.child:
      case ObstacleType.motorcycle:
      case ObstacleType.truck:
      case ObstacleType.bajaj:
        player.takeDamage();
        _triggerShake(8);
        if (player.isDead) {
          endGame();
        }
        break;
      case ObstacleType.pothole:
      case ObstacleType.oilSpill:
        // Slow down effect
        gameSpeed = (gameSpeed - 60).clamp(initialSpeed, maxSpeed);
        _showFloatingText(
          'SLOW!',
          const Color(0xFFFF4444),
          player.position + Vector2(30, -10),
        );
        break;
      case ObstacleType.cart:
        scoreManager.reduceScore(50);
        _showFloatingText(
          '-50',
          const Color(0xFFFF4444),
          player.position + Vector2(30, -10),
        );
        break;
      case ObstacleType.speedBump:
        gameSpeed = (gameSpeed - 80).clamp(initialSpeed, maxSpeed);
        _showFloatingText(
          'BUMP!',
          const Color(0xFFFFAA00),
          player.position + Vector2(30, -10),
        );
        break;
    }
  }
}
