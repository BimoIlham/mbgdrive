import 'package:flutter/material.dart';
import '../game/components/power_up.dart';

class HudOverlay extends StatelessWidget {
  final int score;
  final double speed;
  final int coins;
  final int lives;
  final double distance;
  final int combo;
  final PowerUpType? activePowerUp;
  final double powerUpTimer;
  final VoidCallback onPause;

  const HudOverlay({
    super.key,
    required this.score,
    required this.speed,
    required this.coins,
    required this.lives,
    required this.distance,
    required this.combo,
    required this.activePowerUp,
    required this.powerUpTimer,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            // Top row: Score, Lives, Coins, Pause
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Score
                _HudBadge(
                  icon: Icons.star,
                  iconColor: const Color(0xFFFFD700),
                  text: '$score',
                  borderColor: const Color(0xFFE94560),
                ),
                // Lives
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        i < lives ? Icons.favorite : Icons.favorite_border,
                        color: i < lives
                            ? const Color(0xFFFF4444)
                            : const Color.fromRGBO(255, 68, 68, 0.3),
                        size: 22,
                      ),
                    );
                  }),
                ),
                // Coins
                _HudBadge(
                  icon: Icons.monetization_on,
                  iconColor: const Color(0xFFFFD700),
                  text: '$coins',
                  borderColor: const Color(0xFFFFAA00),
                ),
                // Speed & Distance
                _HudBadge(
                  icon: Icons.speed,
                  iconColor: const Color(0xFF00D2FF),
                  text: '${speed.toStringAsFixed(0)} km/h',
                  borderColor: const Color(0xFF0F3460),
                ),
                // Pause button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onPause,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E).withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.pause,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Bottom row: Distance, Combo, Power-up
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Distance
                _HudBadge(
                  icon: Icons.route,
                  iconColor: const Color(0xFF66BB6A),
                  text: '${distance.toStringAsFixed(1)} km',
                  borderColor: const Color(0xFF388E3C),
                  small: true,
                ),
                // Combo
                if (combo > 1) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B00), Color(0xFFFFAA00)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B00).withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      'COMBO x$combo 🔥',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
                // Active power-up indicator
                if (activePowerUp != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getPowerUpColor(
                        activePowerUp!,
                      ).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _getPowerUpColor(activePowerUp!),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getPowerUpEmoji(activePowerUp!),
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${powerUpTimer.toStringAsFixed(1)}s',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getPowerUpColor(PowerUpType type) {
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

  String _getPowerUpEmoji(PowerUpType type) {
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
}

class _HudBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color borderColor;
  final bool small;

  const _HudBadge({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.borderColor,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(color: borderColor.withValues(alpha: 0.2), blurRadius: 6),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: small ? 14 : 18),
          SizedBox(width: small ? 4 : 6),
          Text(
            text,
            style: TextStyle(
              fontSize: small ? 11 : 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
