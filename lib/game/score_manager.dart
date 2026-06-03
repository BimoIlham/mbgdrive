import 'package:shared_preferences/shared_preferences.dart';

class ScoreManager {
  int _score = 0;
  int _highScore = 0;
  int _coins = 0;
  int _totalCoins = 0;
  double _distanceAccumulator = 0;
  double _distanceKm = 0;
  int _nearMissStreak = 0;
  int _bestCombo = 0;
  int _nearMissCount = 0;
  double _nearMissTimer = 0;
  int _comboMultiplier = 1;
  static const double nearMissWindow = 2.0;

  int get score => _score;
  int get highScore => _highScore;
  int get coins => _coins;
  int get totalCoins => _totalCoins;
  double get distanceKm => _distanceKm;
  int get nearMissStreak => _nearMissStreak;
  int get nearMissCount => _nearMissCount;
  int get bestCombo => _bestCombo;
  int get comboMultiplier => _comboMultiplier;

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('highScore') ?? 0;
    _totalCoins = prefs.getInt('totalCoins') ?? 0;
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', _highScore);
    await prefs.setInt('totalCoins', _totalCoins);
  }

  Future<void> resetHighScore() async {
    _highScore = 0;
    _totalCoins = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', 0);
    await prefs.setInt('totalCoins', 0);
  }

  void reset() {
    _score = 0;
    _coins = 0;
    _distanceAccumulator = 0;
    _distanceKm = 0;
    _nearMissStreak = 0;
    _nearMissTimer = 0;
    _comboMultiplier = 1;
    _nearMissCount = 0;
    _bestCombo = 0;
  }

  void update(double dt, double gameSpeed) {
    _distanceAccumulator += gameSpeed * dt;
    if (_distanceAccumulator >= 10) {
      final points = (_distanceAccumulator ~/ 10) * _comboMultiplier;
      _score += points;
      _distanceAccumulator = _distanceAccumulator % 10;
    }

    // Track distance in km (1 pixel ≈ 0.01m for game purposes)
    _distanceKm += gameSpeed * dt * 0.00001;

    if (_nearMissTimer > 0) {
      _nearMissTimer -= dt;
      if (_nearMissTimer <= 0) {
        _nearMissStreak = 0;
        _comboMultiplier = 1;
      }
    }
  }

  void addNearMissBonus() {
    _nearMissStreak++;
    _nearMissCount++;
    _nearMissTimer = nearMissWindow;
    _comboMultiplier = (_nearMissStreak).clamp(1, 5);
    _score += 10 * _comboMultiplier;
    if (_nearMissStreak > _bestCombo) {
      _bestCombo = _nearMissStreak;
    }
  }

  void addCoins(int amount) {
    _coins += amount;
    _score += amount * 5;
  }

  void reduceScore(int amount) {
    _score = (_score - amount).clamp(0, double.infinity).toInt();
  }

  Future<void> finalizeScore() async {
    _totalCoins += _coins;
    if (_score > _highScore) {
      _highScore = _score;
    }
    await _saveHighScore();
  }
}
