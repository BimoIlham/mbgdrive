import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/score_manager.dart';

class MainMenu extends StatefulWidget {
  final VoidCallback onPlay;
  final ScoreManager scoreManager;
  final VoidCallback onSettings;

  const MainMenu({
    super.key,
    required this.onPlay,
    required this.scoreManager,
    required this.onSettings,
  });

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideUp;
  late Animation<double> _fadeIn;
  bool _showHighScore = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _slideUp = Tween<double>(
      begin: 50,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeIn = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeIn.value,
              child: Transform.translate(
                offset: Offset(0, _slideUp.value),
                child: _showHighScore
                    ? _buildHighScoreView()
                    : _buildMenuView(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMenuView() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title with premium border
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFE94560).withValues(alpha: 0.1),
                    const Color(0xFF0F3460).withValues(alpha: 0.1),
                  ],
                ),
                border: Border.all(color: const Color(0xFFE94560), width: 2),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE94560).withValues(alpha: 0.15),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'MBG DRIVE',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(color: Color(0xFFE94560), blurRadius: 15),
                      ],
                    ),
                  ),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFE94560), Color(0xFFFF8C69)],
                    ).createShader(bounds),
                    child: const Text(
                      '🚐 Grand Max Runner 🇮🇩',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Quick stats
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    color: Color(0xFFFFD700),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Best: ${widget.scoreManager.highScore}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.monetization_on,
                    color: Color(0xFFFFD700),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${widget.scoreManager.totalCoins}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Play button (highlighted)
            _MenuButton(
              label: '▶  MAIN',
              gradient: const [Color(0xFFE94560), Color(0xFFFF6B81)],
              onTap: widget.onPlay,
              isLarge: true,
            ),
            const SizedBox(height: 14),

            // Row of smaller buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MenuButton(
                  label: '🏆  SKOR',
                  gradient: const [Color(0xFF0F3460), Color(0xFF1A5276)],
                  onTap: () => setState(() => _showHighScore = true),
                ),
                const SizedBox(width: 12),
                _MenuButton(
                  label: '⚙  SETELAN',
                  gradient: const [Color(0xFF0F3460), Color(0xFF1A5276)],
                  onTap: widget.onSettings,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Exit
            _MenuButton(
              label: '✕  KELUAR',
              gradient: const [Color(0xFF333333), Color(0xFF444444)],
              onTap: () => SystemNavigator.pop(),
            ),

            const SizedBox(height: 24),

            // Instructions
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Text(
                    'CARA BERMAIN',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.6),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '⬆ Geser atas/bawah: Pindah Jalur\n👆 Tap kiri/kanan: Pindah Jalur\n🪙 Kumpulkan koin & power-up!\n❤️ 3 nyawa, hindari rintangan!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.45),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighScoreView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 12),
          const Text(
            'SKOR TERTINGGI',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE94560),
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE94560), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE94560).withValues(alpha: 0.2),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Text(
              '${widget.scoreManager.highScore}',
              style: const TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Total coins
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on,
                color: Color(0xFFFFD700),
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                'Total Koin: ${widget.scoreManager.totalCoins}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _MenuButton(
            label: '← KEMBALI',
            gradient: const [Color(0xFF0F3460), Color(0xFF1A5276)],
            onTap: () => setState(() => _showHighScore = false),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool isLarge;

  const _MenuButton({
    required this.label,
    required this.gradient,
    required this.onTap,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: isLarge ? 260 : 150,
          padding: EdgeInsets.symmetric(vertical: isLarge ? 16 : 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: gradient[0].withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isLarge ? 18 : 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
