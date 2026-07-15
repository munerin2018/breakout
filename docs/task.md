## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `breakout`）
* 当たり判定・反射ロジック（円×長方形・反射方向・パドル反射角：純粋ロジック）
* ゲーム本体（Tickerループ・壁/パドル/ブロック反射・破壊・残機）
* 操作（←→/ドラッグでパドル移動）
* プレイ領域の描画（ブロック・パドル・ボール／論理座標を自動スケール）
* クリア／ゲームオーバー判定・スタート/結果オーバーレイ・HUD（得点・残機）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## 作業中

* 動作確認・調整（ボール速度・難易度）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] 効果音・破壊エフェクト
* [ ] アイテム（パドル拡大・多重ボール）
* [ ] ステージ進行・ボール加速
* [ ] ハイスコアの保存
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/models.dart` … 状態・世界定数（World）・Brick
  * `lib/game/logic.dart` … 当たり判定・反射（純粋ロジック）
  * `lib/game/breakout_painter.dart` … プレイ領域の描画
  * `lib/game/game_screen.dart` … ゲーム本体（Ticker・操作・進行）
* テスト:
  * `test/widget_test.dart` … 開始画面
  * `test/logic_test.dart` … 当たり判定・反射
