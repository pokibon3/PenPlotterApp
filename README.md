# PenPlotter

Klipper搭載ペンプロッタ用の設定とWeb操作画面を管理するプロジェクトです。

## 内容

- `web/penplot.html` — ペンプロッタ操作画面（v1.8.0）
- `web/pochitron2/` — pochitron2 用の操作画面 `penplot.html` と、それを本体に置く `upload_www.py`（下の「pochitron2 版」）
- `klipper/printer.cfg` — Klipper設定（2026.09.26 rev4）
- `reterminal/` — 前面ボタン印刷、NeoPixel消灯、Wi-Fi APのサービス
- `docs/INSTALL.md` — reTerminalへの転送・反映・復旧手順
- `CHANGELOG.md` — 変更履歴
- `backups/` — 手動で取得したバックアップの保管場所
- `scripts/backup_reterminal.sh` — reTerminal設定をMacへバックアップ
- `scripts/restore_reterminal.sh` — バックアップから端末へ復元

対象端末：`192.168.1.213`（`Fraxinus0pen`）

設定を変更するときは、対象ファイルの更新と同時に `CHANGELOG.md` に内容を記録してください。

## pochitron2 版

[web/pochitron2/penplot.html](web/pochitron2/penplot.html) は、`web/penplot.html` を [pochitron2](https://github.com/pokibon3/pochitron2) 用に直したものです。iPad の Safari で絵を描いて、そのまま pochitron2 に描かせます。描ける範囲は 78×54 mm（X 0.7〜78.7、Y 1.175〜55.175 mm）で、画面は iPad mini 6 の横向きに合わせています。

- えんぴつ・けしごむ・やりなおしで描き、「ぷろっと」で本体に送って描かせる。描き終わったら、送ったファイルは本体から消す
- 「しゃしん」で写真を線にする。モードは 写真・輪郭（初期値）、写真・濃淡（線を重ねて塗る）、線画・イラストの 3 つ。「回転」で写真を 90° ずつ回せる
- 「ほぞん」「よみこみ」で本体の G-code を読み書きする。名刺の G-code を下絵（テンプレート）にもできる
- 「せってい」で描画と移動の速度（既定 6000 / 9000 mm/分）を変える

本体（[ESP32Klipper](https://github.com/pokibon3/ESP32Klipper)）に置いて、本体から開きます。ストレージのほかのファイル（G-code、printer.cfg、設定）は変わりません（ESP32Klipper のファイル API の `www` ルートを使う）。このリポジトリのルートで、次のどちらかを実行します。

```sh
python3 web/pochitron2/upload_www.py              # 本体のアクセスポイント（192.168.4.1）につないでいるとき
python3 web/pochitron2/upload_www.py --host <本体の IP>   # 家の WiFi などで本体の IP がわかっているとき
```

iPad の Safari で `http://192.168.4.1/penplot.html`（または `http://<本体の IP>/penplot.html`）を開きます。

## 関連リポジトリ

| リポジトリ | 内容 |
| --- | --- |
| [pochitron2](https://github.com/pokibon3/pochitron2) | カードサイズのペンプロッタ。`web/penplot.html` を pochitron2 用（描ける範囲 78×54 mm、iPad mini の横向きの画面）に直した版は、このリポジトリの `web/pochitron2/` にある |
| [ESP32Klipper](https://github.com/pokibon3/ESP32Klipper) | Klipper のホストを ESP32 に移植したもの。pochitron2 のファームウェア。`penplot.html` は ESP32Klipper の本体にもつながる |
