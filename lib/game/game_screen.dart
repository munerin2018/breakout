// =============================================================
// game_screen.dart
// ブロック崩しの本体。表示と進行（ready→playing→win/gameOver）。
//
// ・パドルを ← → / ドラッグ で動かす
// ・ボールは壁・パドル・ブロックで反射。ブロックを壊すと得点
// ・下に落とすと残機が減る。全ブロックを壊すとクリア
// 衝突・反射は logic.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';

import 'breakout_painter.dart';
import 'logic.dart';
import 'models.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final FocusNode _focusNode = FocusNode();

  GameState _state = GameState.ready;

  final List<Brick> _bricks = [];
  double _paddleX = World.width / 2;
  Offset _ball = const Offset(World.width / 2, World.paddleY - 20);
  Offset _ballVel = Offset.zero;
  int _score = 0;
  int _lives = World.startLives;
  double _keyDir = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startGame() {
    _bricks.clear();
    for (int r = 0; r < World.rows; r++) {
      for (int c = 0; c < World.cols; c++) {
        _bricks.add(Brick(
          x: World.brickSideMargin + c * (World.brickW + World.brickGap),
          y: World.brickTop + r * (World.brickH + World.brickGap),
          row: r,
        ));
      }
    }
    setState(() {
      _paddleX = World.width / 2;
      _score = 0;
      _lives = World.startLives;
      _keyDir = 0;
      _state = GameState.playing;
      _resetBall();
    });
  }

  // ボールをパドルの上に戻し、斜め上に発射
  void _resetBall() {
    _ball = Offset(_paddleX, World.paddleY - World.ballRadius - 2);
    final dir = Random().nextBool() ? 1 : -1;
    _ballVel = paddleBounceVelocity(0.4 * dir, World.ballSpeed);
  }

  int get _aliveBricks => _bricks.where((b) => b.alive).length;

  // ===========================================================
  // メインループ
  // ===========================================================
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    if (_state != GameState.playing) return;
    if (dt <= 0 || dt > 0.05) return;

    // パドル移動（キー）
    if (_keyDir != 0) {
      _paddleX = _clampPaddle(_paddleX + _keyDir * World.paddleSpeed * dt);
    }

    // ボール移動
    _ball = _ball + _ballVel * dt;

    _bounceWalls();
    _bouncePaddle();
    _bounceBricks();
    _checkFalling();
    _checkWin();

    setState(() {});
  }

  double _clampPaddle(double x) =>
      x.clamp(World.paddleW / 2, World.width - World.paddleW / 2);

  // 壁の反射（左右・上）
  void _bounceWalls() {
    if (_ball.dx - World.ballRadius < 0) {
      _ball = Offset(World.ballRadius, _ball.dy);
      _ballVel = Offset(_ballVel.dx.abs(), _ballVel.dy);
    } else if (_ball.dx + World.ballRadius > World.width) {
      _ball = Offset(World.width - World.ballRadius, _ball.dy);
      _ballVel = Offset(-_ballVel.dx.abs(), _ballVel.dy);
    }
    if (_ball.dy - World.ballRadius < 0) {
      _ball = Offset(_ball.dx, World.ballRadius);
      _ballVel = Offset(_ballVel.dx, _ballVel.dy.abs());
    }
  }

  // パドルの反射（下向きに進んでいるときだけ）
  void _bouncePaddle() {
    if (_ballVel.dy <= 0) return;
    final px = _paddleX - World.paddleW / 2;
    if (circleRectOverlap(_ball.dx, _ball.dy, World.ballRadius, px,
        World.paddleY, World.paddleW, World.paddleH)) {
      final hitFrac = (_ball.dx - _paddleX) / (World.paddleW / 2);
      _ballVel = paddleBounceVelocity(hitFrac, World.ballSpeed);
      _ball = Offset(_ball.dx, World.paddleY - World.ballRadius - 1);
    }
  }

  // ブロックの反射＋破壊
  void _bounceBricks() {
    for (final b in _bricks) {
      if (!b.alive) continue;
      if (circleRectOverlap(_ball.dx, _ball.dy, World.ballRadius, b.x, b.y,
          World.brickW, World.brickH)) {
        b.alive = false;
        _score += 10;
        if (shouldFlipVertical(_ball.dx, _ball.dy, World.ballRadius, b.x, b.y,
            World.brickW, World.brickH)) {
          _ballVel = Offset(_ballVel.dx, -_ballVel.dy);
        } else {
          _ballVel = Offset(-_ballVel.dx, _ballVel.dy);
        }
        break; // 1フレームで1個まで
      }
    }
  }

  // 下に落ちたら残機を減らす
  void _checkFalling() {
    if (_ball.dy - World.ballRadius > World.height) {
      _lives -= 1;
      if (_lives <= 0) {
        _state = GameState.gameOver;
      } else {
        _resetBall();
      }
    }
  }

  void _checkWin() {
    if (_aliveBricks == 0) _state = GameState.win;
  }

  // ===========================================================
  // 入力
  // ===========================================================
  void _onKey(KeyEvent event) {
    final k = event.logicalKey;
    if (event is KeyDownEvent) {
      if (k == LogicalKeyboardKey.arrowLeft) _keyDir = -1;
      if (k == LogicalKeyboardKey.arrowRight) _keyDir = 1;
    } else if (event is KeyUpEvent) {
      if (k == LogicalKeyboardKey.arrowLeft && _keyDir == -1) _keyDir = 0;
      if (k == LogicalKeyboardKey.arrowRight && _keyDir == 1) _keyDir = 0;
    }
  }

  void _moveTo(double worldX) {
    if (_state != GameState.playing) return;
    setState(() => _paddleX = _clampPaddle(worldX));
  }

  // ===========================================================
  // 画面
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1320),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              _buildHud(),
              Expanded(child: Center(child: _buildField())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('得点 $_score',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Row(
            children: [
              for (int i = 0; i < World.startLives; i++)
                Icon(Icons.circle,
                    size: 14,
                    color: i < _lives ? Colors.white : Colors.white24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / World.width;
          return GestureDetector(
            onPanDown: (d) => _moveTo(d.localPosition.dx / scale),
            onPanUpdate: (d) => _moveTo(d.localPosition.dx / scale),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF060912),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: BreakoutPainter(
                        bricks: _bricks,
                        paddleX: _paddleX,
                        ball: _ball,
                      ),
                    ),
                  ),
                  if (_state == GameState.ready) _buildStartOverlay(),
                  if (_state == GameState.win) _buildOverlay('🎉 クリア！', '得点 $_score'),
                  if (_state == GameState.gameOver)
                    _buildOverlay('💥 ゲームオーバー', '得点 $_score'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------
  // オーバーレイ
  // -----------------------------------------------------------
  Widget _buildStartOverlay() {
    return _overlayBox(
      title: '🧱 ブロック崩し',
      lines: const [
        '← → / ドラッグ でパドルを操作',
        'ボールを落とさず全ブロックを崩そう！',
      ],
    );
  }

  Widget _buildOverlay(String title, String sub) =>
      _overlayBox(title: title, lines: [sub]);

  Widget _overlayBox({required String title, required List<String> lines}) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                  child: Text(line,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(_state == GameState.ready ? 'Start Game' : 'Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
