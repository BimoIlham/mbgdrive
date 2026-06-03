import 'dart:math';
import 'package:flame/components.dart';
import '../mbg_drive_game.dart';
import '../game_state.dart';
import 'obstacle.dart';
import 'coin.dart';
import 'power_up.dart';

class ObstacleManager extends Component with HasGameReference<MbgDriveGame> {
  final Random _random = Random();
  double _spawnTimer = 0;
  double _spawnInterval = 2.5;
  double _coinTimer = 0;
  double _powerUpTimer = 0;
  static const double minSpawnInterval = 0.8;

  // Track recent spawns to prevent impossible patterns
  final List<_SpawnRecord> _recentSpawns = [];

  @override
  void update(double dt) {
    super.update(dt);
    if (game.gameState != GameState.playing) return;

    _spawnTimer += dt;
    _coinTimer += dt;
    _powerUpTimer += dt;

    // Decrease spawn interval as game progresses
    _spawnInterval = (2.5 - game.gameSpeed * 0.003).clamp(
      minSpawnInterval,
      2.5,
    );

    if (_spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawnObstacle();
    }

    // Spawn coins more frequently
    if (_coinTimer >= 1.5) {
      _coinTimer = 0;
      _spawnCoinPattern();
    }

    // Spawn power-ups occasionally
    if (_powerUpTimer >= 12.0 + _random.nextDouble() * 8.0) {
      _powerUpTimer = 0;
      _spawnPowerUp();
    }

    // Clean old spawn records
    _recentSpawns.removeWhere((r) => r.age > 3.0);
    for (final r in _recentSpawns) {
      r.age += dt;
    }
  }

  void _spawnObstacle() {
    int lane = _random.nextInt(3);

    // Prevent blocking all lanes - check if other lanes are blocked
    final blockedLanes = _recentSpawns
        .where((r) => r.age < 0.5)
        .map((r) => r.lane)
        .toSet();

    if (blockedLanes.length >= 2) {
      // Don't spawn if 2 lanes already blocked recently
      return;
    }

    // Find an unblocked lane
    int attempts = 0;
    while (blockedLanes.contains(lane) && attempts < 5) {
      lane = _random.nextInt(3);
      attempts++;
    }

    // Weighted random obstacle type (harder obstacles less frequent)
    final weights = [
      ObstacleType.motorcycle, // Common
      ObstacleType.motorcycle,
      ObstacleType.cart,
      ObstacleType.cart,
      ObstacleType.speedBump,
      ObstacleType.speedBump,
      ObstacleType.pothole,
      ObstacleType.child,
      ObstacleType.oilSpill,
      ObstacleType.bajaj,
    ];

    // Add truck only at higher speeds
    if (game.gameSpeed > 350) {
      weights.add(ObstacleType.truck);
    }

    final type = weights[_random.nextInt(weights.length)];

    final obstacle = Obstacle(type: type, lane: lane);
    game.add(obstacle);
    _recentSpawns.add(_SpawnRecord(lane: lane));
  }

  void _spawnCoinPattern() {
    final lane = _random.nextInt(3);

    // Check if there's an obstacle in this lane recently
    final hasObstacle = _recentSpawns
        .where((r) => r.lane == lane && r.age < 1.0)
        .isNotEmpty;
    if (hasObstacle) return;

    // Random coin type (mostly bronze)
    CoinType type;
    final roll = _random.nextDouble();
    if (roll < 0.6) {
      type = CoinType.bronze;
    } else if (roll < 0.9) {
      type = CoinType.silver;
    } else {
      type = CoinType.gold;
    }

    final coin = Coin(type: type, lane: lane);
    game.add(coin);
  }

  void _spawnPowerUp() {
    final lane = _random.nextInt(3);
    final types = PowerUpType.values;
    final type = types[_random.nextInt(types.length)];

    final powerUp = PowerUp(type: type, lane: lane);
    game.add(powerUp);
  }

  void reset() {
    _spawnTimer = 0;
    _spawnInterval = 2.5;
    _coinTimer = 0;
    _powerUpTimer = 0;
    _recentSpawns.clear();
  }
}

class _SpawnRecord {
  final int lane;
  double age;

  _SpawnRecord({required this.lane}) : age = 0;
}
