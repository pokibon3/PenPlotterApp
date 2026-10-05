# M5StickS3 Klipper Remote

M5StickS3からpochitronのMoonrakerへ接続する固定設定のリモコンです。

## 固定設定

- Wi-Fi SSID: `pochitron-control`
- Moonraker: `http://pochitron.local:7125`（mDNSで名前解決）
- 長押し印刷ファイル: `card_opt.gcode`
- Aボタン長押し時間: 1.2秒
- Bボタン中止長押し時間: 2秒

APパスワードは`include/secrets.h`に保存します。このファイルはGit管理対象外です。

```cpp
#define WIFI_PASSWORD "実際のAPパスワード"
```

## 操作

- 前面Aボタン長押し: `card_opt.gcode`の印刷開始
- 印刷中のBボタン短押し: 一時停止
- 一時停止中のBボタン短押し: 再開
- 印刷中／一時停止中のBボタン2秒長押し: 印刷中止
- 待機中またはエラー表示中のBボタン短押し: Wi-FiとMoonrakerへ再接続

印刷中または一時停止中は新しい印刷を開始しません。
中止操作中は画面下部に赤い長押しゲージを表示し、2秒到達時に一度だけ中止要求を送信します。

> **注意:** 現在pochitronで確認済みの`RESUME`マクロは、停止前のペン／レーザー状態を復元しません。G-code内で次の`M3`が実行されるまで線が欠ける可能性があるため、再開機能を使う前に`printer.cfg`のPAUSE/RESUMEマクロを整備してください。

## 画面表示

- 240×135横向きレイアウト
- `POCHITRON REMOTE`タイトル
- タイトル行右側のM5StickS3電池アイコンと残量（%）
- Klipper印刷状態
- G-codeファイル名
- 印刷進捗バーと進捗率
- `motion_report`によるリアルタイムX/Y位置
- `motion_report.live_velocity`によるリアルタイム速度
- Wi-Fi受信強度
- Wi-Fi／Moonraker接続エラー

## ビルド

```bash
cd tools/sticks3-klipper-remote
pio run
```

## 書き込み

StickS3をUSBで接続し、必要に応じてダウンロードモードへ入れて実行します。

```bash
pio run -t upload
```

シリアルログ表示:

```bash
pio device monitor
```
