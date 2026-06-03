import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/mbg_drive_game.dart';
import 'game/components/power_up.dart';
import 'ui/splash_screen.dart';
import 'ui/main_menu.dart';
import 'ui/hud_overlay.dart';
import 'ui/game_over_screen.dart';
import 'ui/pause_overlay.dart';
import 'ui/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MbgDriveApp());
}

class MbgDriveApp extends StatefulWidget {
  const MbgDriveApp({super.key});

  @override
  State<MbgDriveApp> createState() => _MbgDriveAppState();
}

class _MbgDriveAppState extends State<MbgDriveApp> {
  late MbgDriveGame _game;
  bool _showSplash = true;
  bool _showSettings = false;

  // HUD data
  final ValueNotifier<_HudData> _hudData = ValueNotifier<_HudData>(
    _HudData(
      score: 0,
      speed: 200,
      coins: 0,
      lives: 3,
      distance: 0,
      combo: 1,
      activePowerUp: null,
      powerUpTimer: 0,
    ),
  );

  // Game over data
  final ValueNotifier<_GameOverData> _gameOverData =
      ValueNotifier<_GameOverData>(
        _GameOverData(
          score: 0,
          highScore: 0,
          isNewHighScore: false,
          coins: 0,
          distance: 0,
          nearMisses: 0,
          bestCombo: 0,
        ),
      );

  @override
  void initState() {
    super.initState();
    _game = MbgDriveGame();

    _game.onScoreUpdate =
        (score, speed, coins, lives, distance, combo, powerUp, powerUpTimer) {
          _hudData.value = _HudData(
            score: score,
            speed: speed,
            coins: coins,
            lives: lives,
            distance: distance,
            combo: combo,
            activePowerUp: powerUp,
            powerUpTimer: powerUpTimer,
          );
        };

    _game.onGameOver =
        (score, highScore, isNew, coins, distance, nearMisses, bestCombo) {
          _gameOverData.value = _GameOverData(
            score: score,
            highScore: highScore,
            isNewHighScore: isNew,
            coins: coins,
            distance: distance,
            nearMisses: nearMisses,
            bestCombo: bestCombo,
          );
        };
  }

  @override
  void dispose() {
    _hudData.dispose();
    _gameOverData.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(
          onFinished: () => setState(() => _showSplash = false),
        ),
      );
    }

    if (_showSettings) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: SettingsScreen(
            scoreManager: _game.scoreManager,
            onBack: () => setState(() => _showSettings = false),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: _game,
          overlayBuilderMap: {
            'menu': (context, game) => MainMenu(
              onPlay: () => _game.startGame(),
              scoreManager: _game.scoreManager,
              onSettings: () => setState(() => _showSettings = true),
            ),
            'hud': (context, game) => ValueListenableBuilder<_HudData>(
              valueListenable: _hudData,
              builder: (context, data, _) => HudOverlay(
                score: data.score,
                speed: data.speed,
                coins: data.coins,
                lives: data.lives,
                distance: data.distance,
                combo: data.combo,
                activePowerUp: data.activePowerUp,
                powerUpTimer: data.powerUpTimer,
                onPause: () => _game.pauseGame(),
              ),
            ),
            'gameOver': (context, game) =>
                ValueListenableBuilder<_GameOverData>(
                  valueListenable: _gameOverData,
                  builder: (context, data, _) => GameOverScreen(
                    score: data.score,
                    highScore: data.highScore,
                    isNewHighScore: data.isNewHighScore,
                    coins: data.coins,
                    distance: data.distance,
                    nearMisses: data.nearMisses,
                    bestCombo: data.bestCombo,
                    onRestart: () => _game.startGame(),
                    onMenu: () => _game.returnToMenu(),
                  ),
                ),
            'pause': (context, game) => PauseOverlay(
              onResume: () => _game.resumeGame(),
              onRestart: () => _game.startGame(),
              onMenu: () => _game.returnToMenu(),
            ),
          },
        ),
      ),
    );
  }
}

class _HudData {
  final int score;
  final double speed;
  final int coins;
  final int lives;
  final double distance;
  final int combo;
  final PowerUpType? activePowerUp;
  final double powerUpTimer;

  _HudData({
    required this.score,
    required this.speed,
    required this.coins,
    required this.lives,
    required this.distance,
    required this.combo,
    required this.activePowerUp,
    required this.powerUpTimer,
  });
}

class _GameOverData {
  final int score;
  final int highScore;
  final bool isNewHighScore;
  final int coins;
  final double distance;
  final int nearMisses;
  final int bestCombo;

  _GameOverData({
    required this.score,
    required this.highScore,
    required this.isNewHighScore,
    required this.coins,
    required this.distance,
    required this.nearMisses,
    required this.bestCombo,
  });
}
