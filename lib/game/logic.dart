// =============================================================
// logic.dart
// 「当たり判定」と「反射の計算」だけを集めた純粋ロジック。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'dart:math';
import 'dart:ui' show Offset;

// 円（ボール）と長方形（ブロック/パドル）が重なっているか。
//   cx,cy,r … 円の中心と半径
//   rx,ry,rw,rh … 長方形の左上と幅・高さ
bool circleRectOverlap(
  double cx, double cy, double r,
  double rx, double ry, double rw, double rh,
) {
  // 長方形内で円の中心に最も近い点
  final nx = cx.clamp(rx, rx + rw);
  final ny = cy.clamp(ry, ry + rh);
  final dx = cx - nx;
  final dy = cy - ny;
  return dx * dx + dy * dy <= r * r;
}

// 長方形に当たったとき、縦反射（vyを反転）すべきか。
// 上下方向のめり込みが左右より浅ければ縦反射。
bool shouldFlipVertical(
  double cx, double cy, double r,
  double rx, double ry, double rw, double rh,
) {
  final overlapLeft = (cx + r) - rx;
  final overlapRight = (rx + rw) - (cx - r);
  final overlapTop = (cy + r) - ry;
  final overlapBottom = (ry + rh) - (cy - r);
  final minHorizontal = min(overlapLeft, overlapRight);
  final minVertical = min(overlapTop, overlapBottom);
  return minVertical < minHorizontal;
}

// パドルに当たったときの新しい速度（上向き）。
//   hitFrac … パドル中心からのずれ（-1=左端, 0=中央, 1=右端）
//   speed   … ボールの速さ（大きさは一定に保つ）
// 端で当たるほど横に強く飛びます。
Offset paddleBounceVelocity(double hitFrac, double speed) {
  final f = hitFrac.clamp(-1.0, 1.0);
  final vx = f * speed * 0.75;
  // 速さ一定：vy は上向き（負）。vx を引いた残りを縦に。
  final vy = -sqrt(max(speed * speed - vx * vx, 1.0));
  return Offset(vx, vy);
}
