// =============================================================
// models.dart
// ブロック崩しで使うデータの形と、ゲーム世界の固定値です。
// 物理・衝突は logic.dart、画面は game_screen.dart に分けています。
// =============================================================

import 'package:flutter/material.dart';

// ゲームの進行段階
//   ready    … 開始前
//   playing  … プレイ中
//   win      … 全ブロック破壊でクリア
//   gameOver … 残機が尽きた
enum GameState { ready, playing, win, gameOver }

// ブロック1個（x,y は左上）
class Brick {
  final double x;
  final double y;
  bool alive;
  final int row;

  Brick({required this.x, required this.y, required this.row, this.alive = true});
}

// ゲーム世界の大きさ・各種パラメータ（画面サイズに依存しない論理座標）
class World {
  static const double width = 400;
  static const double height = 480;

  // パドル
  static const double paddleW = 72;
  static const double paddleH = 12;
  static const double paddleY = 444; // 上端のY
  static const double paddleSpeed = 380;

  // ボール
  static const double ballRadius = 7;
  static const double ballSpeed = 270;

  // ブロック
  static const int cols = 7;
  static const int rows = 5;
  static const double brickGap = 4;
  static const double brickTop = 50; // 上の余白
  static const double brickSideMargin = 12;
  static const double brickH = 18;
  // 横幅は画面幅から余白とすき間を引いて等分
  static double get brickW =>
      (width - brickSideMargin * 2 - brickGap * (cols - 1)) / cols;

  static const int startLives = 3;

  // 段ごとの色
  static const List<Color> rowColors = [
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFFFDD835),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
  ];
}
