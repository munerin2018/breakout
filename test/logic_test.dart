// 当たり判定・反射（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:breakout/game/logic.dart';

void main() {
  group('円と長方形の重なり', () {
    test('内側にあれば重なる', () {
      // 長方形(10,10,40,20)、円中心(20,15)
      expect(circleRectOverlap(20, 15, 5, 10, 10, 40, 20), isTrue);
    });
    test('離れていれば重ならない', () {
      expect(circleRectOverlap(200, 200, 5, 10, 10, 40, 20), isFalse);
    });
    test('角の近く（半径ぶん）でも判定できる', () {
      // 長方形(0,0,10,10)、円中心(13,13)半径5 → 角(10,10)まで距離≈4.2<5
      expect(circleRectOverlap(13, 13, 5, 0, 0, 10, 10), isTrue);
    });
  });

  group('反射方向', () {
    test('上下のめり込みが浅ければ縦反射', () {
      // ボールが長方形の上から薄く当たる
      expect(shouldFlipVertical(20, 9, 5, 10, 10, 40, 20), isTrue);
    });
  });

  group('パドルの反射', () {
    test('中央に当たると真上（横成分0）', () {
      final v = paddleBounceVelocity(0, 270);
      expect(v.dx, closeTo(0, 1e-9));
      expect(v.dy < 0, isTrue); // 上向き
    });
    test('右寄りに当たると右へ飛ぶ', () {
      final v = paddleBounceVelocity(1, 270);
      expect(v.dx > 0, isTrue);
      expect(v.dy < 0, isTrue);
    });
    test('速さ（大きさ）はほぼ一定', () {
      final v = paddleBounceVelocity(0.5, 270);
      final speed = sqrt(v.dx * v.dx + v.dy * v.dy);
      expect(speed, closeTo(270, 1.0));
    });
  });
}
