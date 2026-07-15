// =============================================================
// breakout_painter.dart
// プレイ領域（ブロック・パドル・ボール）を描く部品です。
// 論理座標（World）を CustomPaint の大きさに合わせて拡大して描きます。
// 描画領域は World と同じ縦横比なので倍率は一定です。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class BreakoutPainter extends CustomPainter {
  final List<Brick> bricks;
  final double paddleX; // パドル中心X
  final Offset ball; // ボール中心

  BreakoutPainter({
    required this.bricks,
    required this.paddleX,
    required this.ball,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;

    // ブロック
    for (final b in bricks) {
      if (!b.alive) continue;
      final rect = Rect.fromLTWH(
        b.x * scale,
        b.y * scale,
        World.brickW * scale,
        World.brickH * scale,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(3 * scale)),
        Paint()..color = World.rowColors[b.row % World.rowColors.length],
      );
    }

    // パドル
    final paddleRect = Rect.fromLTWH(
      (paddleX - World.paddleW / 2) * scale,
      World.paddleY * scale,
      World.paddleW * scale,
      World.paddleH * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(paddleRect, Radius.circular(6 * scale)),
      Paint()..color = const Color(0xFF4FC3F7),
    );

    // ボール
    canvas.drawCircle(
      ball * scale,
      World.ballRadius * scale,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant BreakoutPainter oldDelegate) => true;
}
