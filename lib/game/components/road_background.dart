import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart' hide Gradient;
import '../mbg_drive_game.dart';

class RoadBackground extends PositionComponent
    with HasGameReference<MbgDriveGame> {
  double _scrollOffset = 0;
  double _cloudOffset = 0;
  final Random _random = Random(42);

  late List<_Building> _buildings;
  late List<_Cloud> _clouds;
  late List<_Tree> _trees;
  late List<_Mountain> _mountains;

  @override
  Future<void> onLoad() async {
    size = game.size;
    _generateBuildings();
    _generateClouds();
    _generateTrees();
    _generateMountains();
  }

  void _generateBuildings() {
    _buildings = [];
    double x = 0;
    while (x < game.size.x * 2) {
      final w = 40.0 + _random.nextDouble() * 60;
      final h = 60.0 + _random.nextDouble() * 80;
      final colorIndex = _random.nextInt(7);
      final colors = [
        const Color(0xFFD4A574),
        const Color(0xFFB8860B),
        const Color(0xFF8FBC8F),
        const Color(0xFFCD853F),
        const Color(0xFFDEB887),
        const Color(0xFFE8B4B8),
        const Color(0xFFA0C4E8),
      ];
      final signTexts = [
        'WARUNG',
        'TOKO',
        'ALFAMART',
        'INDOMARET',
        'BAKSO',
        'LAUNDRY',
        'BENGKEL',
      ];
      _buildings.add(
        _Building(
          x: x,
          width: w,
          height: h,
          color: colors[colorIndex],
          hasSign: _random.nextBool(),
          signText: signTexts[_random.nextInt(signTexts.length)],
          signColor: _random.nextBool()
              ? const Color(0xFFE74C3C)
              : const Color(0xFF2ECC71),
          hasBanner: _random.nextInt(4) == 0,
        ),
      );
      x += w + 5 + _random.nextDouble() * 15;
    }
  }

  void _generateClouds() {
    _clouds = [];
    for (int i = 0; i < 6; i++) {
      _clouds.add(
        _Cloud(
          x: _random.nextDouble() * game.size.x * 2,
          y: 10 + _random.nextDouble() * 35,
          width: 50 + _random.nextDouble() * 70,
          height: 18 + _random.nextDouble() * 15,
        ),
      );
    }
  }

  void _generateTrees() {
    _trees = [];
    double x = 0;
    while (x < game.size.x * 2) {
      _trees.add(
        _Tree(
          x: x,
          height: 30 + _random.nextDouble() * 30,
          width: 15 + _random.nextDouble() * 10,
          type: _random.nextInt(3),
        ),
      );
      x += 60 + _random.nextDouble() * 80;
    }
  }

  void _generateMountains() {
    _mountains = [];
    double x = 0;
    while (x < game.size.x * 3) {
      _mountains.add(
        _Mountain(
          x: x,
          height: 30 + _random.nextDouble() * 40,
          width: 80 + _random.nextDouble() * 120,
        ),
      );
      x += 100 + _random.nextDouble() * 80;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _scrollOffset += game.gameSpeed * dt;
    _cloudOffset += game.gameSpeed * 0.08 * dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = game.size.x;
    final h = game.size.y;

    // === SKY (gradient) ===
    final skyPaint = Paint()
      ..shader = Gradient.linear(
        Offset.zero,
        Offset(0, h * 0.35),
        [
          const Color(0xFF2C5F8A),
          const Color(0xFF6BA3D6),
          const Color(0xFFA8D4F0),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.35), skyPaint);

    // === SUN with halo ===
    canvas.drawCircle(
      Offset(w * 0.85, 35),
      35,
      Paint()..color = const Color.fromRGBO(255, 230, 150, 0.08),
    );
    canvas.drawCircle(
      Offset(w * 0.85, 35),
      28,
      Paint()..color = const Color.fromRGBO(255, 215, 0, 0.15),
    );
    canvas.drawCircle(
      Offset(w * 0.85, 35),
      20,
      Paint()
        ..shader = Gradient.radial(Offset(w * 0.85, 35), 20, [
          const Color(0xFFFFEEAA),
          const Color(0xFFFFD700),
        ]),
    );

    // === CLOUDS ===
    for (final cloud in _clouds) {
      final cx = (cloud.x - _cloudOffset) % (w + cloud.width) - cloud.width / 2;
      _drawCloud(canvas, cx, cloud.y, cloud.width, cloud.height);
    }

    // === MOUNTAINS (far parallax) ===
    final mountainBaseY = h * 0.35;
    for (final m in _mountains) {
      final mx = (m.x - _scrollOffset * 0.05) % (w * 3) - 150;
      if (mx > w + 150 || mx + m.width < -150) continue;

      final path = Path()
        ..moveTo(mx, mountainBaseY)
        ..lineTo(mx + m.width / 2, mountainBaseY - m.height)
        ..lineTo(mx + m.width, mountainBaseY)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = Gradient.linear(
            Offset(mx + m.width / 2, mountainBaseY - m.height),
            Offset(mx + m.width / 2, mountainBaseY),
            [const Color(0xFF7BA3C7), const Color(0xFF8FB8D4)],
          ),
      );

      // Snow cap
      if (m.height > 45) {
        final snowPath = Path()
          ..moveTo(mx + m.width * 0.35, mountainBaseY - m.height * 0.65)
          ..lineTo(mx + m.width / 2, mountainBaseY - m.height)
          ..lineTo(mx + m.width * 0.65, mountainBaseY - m.height * 0.65)
          ..close();
        canvas.drawPath(
          snowPath,
          Paint()..color = const Color.fromRGBO(255, 255, 255, 0.4),
        );
      }
    }

    // === BUILDINGS ===
    final buildingBaseY = h * 0.35;
    for (final b in _buildings) {
      final bx = (b.x - _scrollOffset * 0.3) % (w * 2) - 100;
      if (bx > w + 100 || bx + b.width < -100) continue;

      final buildingTop = buildingBaseY - b.height;

      // Building body with gradient
      canvas.drawRect(
        Rect.fromLTWH(bx, buildingTop, b.width, b.height),
        Paint()
          ..shader = Gradient.linear(
            Offset(bx, buildingTop),
            Offset(bx + b.width, buildingTop),
            [b.color, b.color.withValues(alpha: 0.8)],
          ),
      );

      // Building outline
      canvas.drawRect(
        Rect.fromLTWH(bx, buildingTop, b.width, b.height),
        Paint()
          ..color = const Color(0xFF666666)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      // Roof line
      canvas.drawRect(
        Rect.fromLTWH(bx - 2, buildingTop - 3, b.width + 4, 5),
        Paint()..color = const Color(0xFF885533),
      );

      // Windows with lit/unlit variation
      final windowLit = Paint()..color = const Color(0xFFFFEE99);
      final windowDark = Paint()..color = const Color(0xFF2C3E50);
      final windowReflect = Paint()..color = const Color(0xFF87CEEB);
      for (double wy = buildingTop + 10; wy < buildingBaseY - 20; wy += 18) {
        for (double wx = bx + 8; wx < bx + b.width - 12; wx += 16) {
          final r = _random.nextInt(5);
          final paint = r == 0
              ? windowLit
              : (r == 1 ? windowDark : windowReflect);
          canvas.drawRect(Rect.fromLTWH(wx, wy, 10, 12), paint);
          // Window frame
          canvas.drawRect(
            Rect.fromLTWH(wx, wy, 10, 12),
            Paint()
              ..color = const Color(0xFF888888)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.5,
          );
        }
      }

      // Door on ground level
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx + b.width / 2 - 6, buildingBaseY - 18, 12, 18),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF6B4226),
      );

      // Shop sign
      if (b.hasSign) {
        final signWidth = b.width * 0.7;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              bx + (b.width - signWidth) / 2,
              buildingBaseY - 24,
              signWidth,
              14,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = b.signColor,
        );
        // Sign text
        final signTp = TextPainter(
          text: TextSpan(
            text: b.signText,
            style: TextStyle(
              fontSize: 6,
              color: const Color(0xFFFFFFFF),
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        signTp.layout();
        signTp.paint(
          canvas,
          Offset(bx + (b.width - signTp.width) / 2, buildingBaseY - 22),
        );
      }

      // Power pole occasionally
      if (b.x.toInt() % 4 == 0) {
        final poleX = bx + b.width + 5;
        canvas.drawRect(
          Rect.fromLTWH(poleX, buildingBaseY - 100, 3, 100),
          Paint()..color = const Color(0xFF555555),
        );
        // Cross bar
        canvas.drawRect(
          Rect.fromLTWH(poleX - 10, buildingBaseY - 95, 23, 2),
          Paint()..color = const Color(0xFF555555),
        );
        // Wires
        canvas.drawLine(
          Offset(poleX - 10, buildingBaseY - 93),
          Offset(poleX + 50, buildingBaseY - 85),
          Paint()
            ..color = const Color(0xFF333333)
            ..strokeWidth = 0.8,
        );
      }
    }

    // === TREES (between buildings) ===
    for (final tree in _trees) {
      final tx = (tree.x - _scrollOffset * 0.3) % (w * 2) - 50;
      if (tx > w + 50 || tx < -50) continue;

      // Trunk
      canvas.drawRect(
        Rect.fromLTWH(
          tx + tree.width / 2 - 2,
          buildingBaseY - tree.height / 2,
          4,
          tree.height / 2,
        ),
        Paint()..color = const Color(0xFF6B4226),
      );

      // Canopy
      if (tree.type == 0) {
        // Round tree
        canvas.drawCircle(
          Offset(tx + tree.width / 2, buildingBaseY - tree.height * 0.6),
          tree.width * 0.8,
          Paint()
            ..shader = Gradient.radial(
              Offset(
                tx + tree.width / 2 - 3,
                buildingBaseY - tree.height * 0.65,
              ),
              tree.width * 0.8,
              [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
            ),
        );
      } else if (tree.type == 1) {
        // Palm tree
        for (int i = 0; i < 5; i++) {
          final angle = -pi / 2 + (i - 2) * 0.5;
          final leafPath = Path()
            ..moveTo(tx + tree.width / 2, buildingBaseY - tree.height * 0.7)
            ..quadraticBezierTo(
              tx + tree.width / 2 + cos(angle) * 20,
              buildingBaseY - tree.height * 0.7 + sin(angle) * 5,
              tx + tree.width / 2 + cos(angle) * 25,
              buildingBaseY - tree.height * 0.6 + sin(angle) * 10,
            );
          canvas.drawPath(
            leafPath,
            Paint()
              ..color = const Color(0xFF2E7D32)
              ..strokeWidth = 3
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round,
          );
        }
      } else {
        // Cone/pine tree
        final treePath = Path()
          ..moveTo(tx + tree.width / 2, buildingBaseY - tree.height)
          ..lineTo(tx - 2, buildingBaseY - tree.height / 3)
          ..lineTo(tx + tree.width + 2, buildingBaseY - tree.height / 3)
          ..close();
        canvas.drawPath(treePath, Paint()..color = const Color(0xFF2E7D32));
      }
    }

    // === SIDEWALK ===
    canvas.drawRect(
      Rect.fromLTWH(0, buildingBaseY, w, 12),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, buildingBaseY),
          Offset(0, buildingBaseY + 12),
          [const Color(0xFFCCCCCC), const Color(0xFFAAAAAA)],
        ),
    );
    // Sidewalk tiles
    final tilePaint = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;
    double tileX = -(_scrollOffset * 0.5 % 20);
    while (tileX < w) {
      canvas.drawLine(
        Offset(tileX, buildingBaseY),
        Offset(tileX, buildingBaseY + 12),
        tilePaint,
      );
      tileX += 20;
    }

    // === ROAD ===
    final roadTop = h * 0.35 + 12;
    final roadBottom = h * 0.85;
    final roadHeight = roadBottom - roadTop;

    // Road surface with gradient (asphalt look)
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, w, roadHeight),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, roadTop),
          Offset(0, roadBottom),
          [
            const Color(0xFF3A3A3A),
            const Color(0xFF4A4A4A),
            const Color(0xFF3A3A3A),
          ],
          [0.0, 0.5, 1.0],
        ),
    );

    // Road edge lines (thicker, white)
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, w, 4),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, roadBottom - 4, w, 4),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Yellow curb line (inner edge)
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop + 4, w, 2),
      Paint()..color = const Color(0xFFFFCC00),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, roadBottom - 6, w, 2),
      Paint()..color = const Color(0xFFFFCC00),
    );

    // Lane dividers (dashed white)
    final laneHeight = roadHeight / 3;
    final dashPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.5;

    for (int lane = 1; lane < 3; lane++) {
      final y = roadTop + laneHeight * lane;
      double dashX = -(_scrollOffset % 30);
      while (dashX < w) {
        canvas.drawLine(Offset(dashX, y), Offset(dashX + 15, y), dashPaint);
        dashX += 30;
      }
    }

    // Road texture (subtle dots/gravel)
    final gravelPaint = Paint()..color = const Color.fromRGBO(80, 80, 80, 0.3);
    final gravelRandom = Random(42);
    for (int i = 0; i < 30; i++) {
      final gx = (gravelRandom.nextDouble() * w + _scrollOffset * 0.5) % w;
      final gy = roadTop + 10 + gravelRandom.nextDouble() * (roadHeight - 20);
      canvas.drawCircle(Offset(gx, gy), 0.8, gravelPaint);
    }

    // === BOTTOM AREA (grass with gradient) ===
    canvas.drawRect(
      Rect.fromLTWH(0, roadBottom, w, h - roadBottom),
      Paint()
        ..shader = Gradient.linear(Offset(0, roadBottom), Offset(0, h), [
          const Color(0xFF5B8C23),
          const Color(0xFF4A7A1C),
        ]),
    );

    // Grass tufts
    final grassColors = [
      const Color(0xFF3D6B14),
      const Color(0xFF4A8020),
      const Color(0xFF6B9E23),
    ];
    double grassX = -(_scrollOffset * 0.5 % 30);
    int gi = 0;
    while (grassX < w) {
      canvas.drawOval(
        Rect.fromLTWH(grassX, roadBottom + 1, 12, 7),
        Paint()..color = grassColors[gi % grassColors.length],
      );
      grassX += 25 + (_random.nextDouble() * 10);
      gi++;
    }

    // Grass flowers occasionally
    double flowerX = -(_scrollOffset * 0.4 % 60);
    while (flowerX < w) {
      canvas.drawCircle(
        Offset(flowerX, roadBottom + 8),
        2,
        Paint()
          ..color = _random.nextBool()
              ? const Color(0xFFFF6B99)
              : const Color(0xFFFFFF00),
      );
      flowerX += 55 + _random.nextDouble() * 30;
    }
  }

  void _drawCloud(Canvas canvas, double x, double y, double w, double h) {
    final paint = Paint()..color = const Color.fromRGBO(255, 255, 255, 0.75);
    canvas.drawOval(Rect.fromLTWH(x, y, w, h), paint);
    canvas.drawOval(
      Rect.fromLTWH(x + w * 0.15, y - h * 0.3, w * 0.5, h * 0.8),
      paint,
    );
    canvas.drawOval(
      Rect.fromLTWH(x + w * 0.4, y - h * 0.15, w * 0.4, h * 0.7),
      paint,
    );
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }
}

class _Building {
  final double x, width, height;
  final Color color;
  final bool hasSign;
  final String signText;
  final Color signColor;
  final bool hasBanner;

  _Building({
    required this.x,
    required this.width,
    required this.height,
    required this.color,
    required this.hasSign,
    required this.signText,
    required this.signColor,
    required this.hasBanner,
  });
}

class _Cloud {
  final double x, y, width, height;
  _Cloud({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

class _Tree {
  final double x, height, width;
  final int type;
  _Tree({
    required this.x,
    required this.height,
    required this.width,
    required this.type,
  });
}

class _Mountain {
  final double x, height, width;
  _Mountain({required this.x, required this.height, required this.width});
}
