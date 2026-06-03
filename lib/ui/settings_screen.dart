import 'package:flutter/material.dart';
import '../game/score_manager.dart';

class SettingsScreen extends StatefulWidget {
  final ScoreManager scoreManager;
  final VoidCallback onBack;

  const SettingsScreen({
    super.key,
    required this.scoreManager,
    required this.onBack,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sfxEnabled = true;
  bool _musicEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E).withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF0F3460), width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.settings, color: Color(0xFF0F3460), size: 28),
                    SizedBox(width: 8),
                    Text(
                      'PENGATURAN',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 1,
                  color: const Color(0xFF0F3460).withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),

                // SFX Toggle
                _SettingRow(
                  icon: Icons.volume_up,
                  label: 'Efek Suara',
                  value: _sfxEnabled,
                  onChanged: (v) => setState(() => _sfxEnabled = v),
                ),
                const SizedBox(height: 12),

                // Music Toggle
                _SettingRow(
                  icon: Icons.music_note,
                  label: 'Musik',
                  value: _musicEnabled,
                  onChanged: (v) => setState(() => _musicEnabled = v),
                ),
                const SizedBox(height: 20),

                Container(
                  height: 1,
                  color: const Color(0xFF0F3460).withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),

                // Stats
                _StatRow(
                  label: 'Skor Tertinggi',
                  value: '${widget.scoreManager.highScore}',
                ),
                const SizedBox(height: 8),
                _StatRow(
                  label: 'Total Koin',
                  value: '${widget.scoreManager.totalCoins}',
                ),
                const SizedBox(height: 16),

                // Reset button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: const Color(0xFF1A1A2E),
                          title: const Text(
                            'Reset Data?',
                            style: TextStyle(color: Colors.white),
                          ),
                          content: const Text(
                            'Semua skor dan koin akan dihapus.',
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text(
                                'BATAL',
                                style: TextStyle(color: Color(0xFF0F3460)),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'RESET',
                                style: TextStyle(color: Color(0xFFE94560)),
                              ),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await widget.scoreManager.resetHighScore();
                        setState(() {});
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE94560)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '🗑 RESET DATA',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFE94560),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Back Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onBack,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F3460),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF0F3460,
                            ).withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Text(
                        '← KEMBALI',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Version
                Text(
                  'MBG Drive v2.0',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF0F3460), size: 22),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFFE94560),
          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
