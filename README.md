# PenPlotter

Klipper搭載ペンプロッター用の設定とWeb操作画面を管理するプロジェクトです。

## 内容

- `web/penplot.html` — ペンプロッター操作画面（v1.8.0）
- `klipper/printer.cfg` — Klipper設定（2026.09.26 rev4）
- `reterminal/` — 前面ボタン印刷、NeoPixel消灯、Wi-Fi APのサービス
- `docs/INSTALL.md` — reTerminalへの転送・反映・復旧手順
- `CHANGELOG.md` — 変更履歴
- `backups/` — 手動で取得したバックアップの保管場所
- `scripts/backup_reterminal.sh` — reTerminal設定をMacへバックアップ
- `scripts/restore_reterminal.sh` — バックアップから端末へ復元

対象端末：`192.168.1.213`（`Fraxinus0pen`）

設定を変更するときは、対象ファイルの更新と同時に `CHANGELOG.md` に内容を記録してください。

## 関連リポジトリ

| リポジトリ | 内容 |
| --- | --- |
| [pochitron2](https://github.com/pokibon3/pochitron2) | カードサイズのペンプロッター。`web/penplot.html` を pochitron2 用（描ける範囲 78×50.35 mm、iPad mini の横向きの画面）に直した版が `tools/penplot.html` にある |
| [ESP32Klipper](https://github.com/pokibon3/ESP32Klipper) | Klipper のホストを ESP32 に移植したもの。pochitron2 のファームウェア。`penplot.html` は ESP32Klipper の本体にもつながる |
