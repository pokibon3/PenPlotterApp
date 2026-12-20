# 転送・反映手順

## penplot.html

Macで実行します。

```bash
scp web/penplot.html ooe@192.168.1.213:/home/ooe/mainsail/penplot.html.new
```

端末へ接続し、バックアップ後に入れ替えます。

```bash
ssh ooe@192.168.1.213
cd ~/mainsail
cp penplot.html "penplot.html.backup-$(date +%Y%m%d-%H%M%S)"
mv penplot.html.new penplot.html
```

ブラウザで `http://fraxinus0pen.local/penplot.html?v=1.6.0` を開きます。

## printer.cfg

Macで実行します。

```bash
scp klipper/printer.cfg ooe@192.168.1.213:/home/ooe/printer_data/config/printer.cfg.new
```

端末へ接続し、バックアップ後に入れ替えます。

```bash
ssh ooe@192.168.1.213
cd ~/printer_data/config
cp printer.cfg "printer.cfg.backup-$(date +%Y%m%d-%H%M%S)"
mv printer.cfg.new printer.cfg
curl -s -X POST http://127.0.0.1:7125/printer/restart
curl -s http://127.0.0.1:7125/printer/info
```

`"state":"ready"` が表示されれば反映完了です。

## printer.cfgを戻す

```bash
cd ~/printer_data/config
ls -lt printer.cfg.backup-*
cp <戻したいバックアップ名> printer.cfg
curl -s -X POST http://127.0.0.1:7125/printer/restart
```

## 前面ボタンから印刷を開始

標準設定の前面A/S/D/Fボタン（キーコード30/31/32/33）に、それぞれ
`1.gcode`、`2.gcode`、`3.gcode`、`4.gcode`を割り当てます。G-codeは
あらかじめ`/home/ooe/printer_data/gcodes`に保存してください。誤操作防止のため、
ボタンを1.5秒長押しした場合にだけ印刷を開始します。

Macからファイル一式を転送します。

```bash
scp reterminal/front_button_print.py reterminal/front-button-print.env \
  reterminal/front-button-print.service ooe@192.168.1.213:/tmp/
```

reTerminalへ接続し、サービスを導入します。

```bash
ssh ooe@192.168.1.213
sudo install -m 0755 /tmp/front_button_print.py /usr/local/bin/front-button-print
sudo install -m 0644 /tmp/front-button-print.env /etc/default/front-button-print
sudo install -m 0644 /tmp/front-button-print.service /etc/systemd/system/front-button-print.service
sudo systemctl daemon-reload
sudo systemctl enable --now front-button-print.service
sudo systemctl status front-button-print.service
```

動作確認前にファイルとボタン入力デバイスを確認できます。

```bash
ls -l /home/ooe/printer_data/gcodes/{1,2,3,4}.gcode
cat /sys/class/input/event*/device/name
sudo journalctl -u front-button-print.service -f
```

サービスは`gpio_keys`を自動検出し、各ボタンを1.5秒長押ししたときに一度だけ開始要求を送ります。
長押し時間や割り当ては`/etc/default/front-button-print`で変更できます。
Moonrakerが印刷中などで開始を拒否した場合は新しい印刷を開始せず、journalへ記録します。

停止・削除する場合は次を実行します。

```bash
sudo systemctl disable --now front-button-print.service
sudo rm /etc/systemd/system/front-button-print.service \
  /etc/default/front-button-print /usr/local/bin/front-button-print
sudo systemctl daemon-reload
```

## KlipperからシャットダウンしてNeoPixelを消灯

`printer.cfg`の`SHUTDOWN_MACHINE`マクロを実行するとNeoPixelを消灯し、1秒後に
reTerminalをシャットダウンします。終了処理を遅延マクロに分けることで、消灯命令が
MCUへ送信される前にMoonrakerが終了することを防ぎます。

```gcode
SHUTDOWN_MACHINE
```

Linuxの電源メニュー、物理電源ボタン、`sudo shutdown`から終了した場合、このマクロは
実行されません。KlipperScreen標準のシャットダウンを含むすべての終了経路で消灯するには、
次のサービスも導入します。

```bash
scp reterminal/neopixel_off.py reterminal/neopixel-shutdown.service \
  ooe@192.168.1.213:/tmp/
ssh ooe@192.168.1.213
sudo install -m 0755 /tmp/neopixel_off.py /usr/local/bin/neopixel-off
sudo install -m 0644 /tmp/neopixel-shutdown.service /etc/systemd/system/neopixel-shutdown.service
sudo systemctl daemon-reload
sudo systemctl enable --now neopixel-shutdown.service
```

`systemctl status neopixel-shutdown.service`が`active (exited)`なら待機状態です。
サービスは終了処理時にMoonraker経由で消灯命令を送り、MCUへの反映を1秒待ちます。

## STAを維持したままWi-Fi APを追加

既存の`wlan0`によるSTA接続を残したまま、仮想インターフェース`ap0`で次のAPを
起動します。無線チップの制約に合わせ、現在のSTAと同じ5 GHz・36チャンネルを使います。

- SSID：`fraxinus0pen`
- WPA2パスワード：（設定した値。ここには書かない）
- AP側アドレス：`192.168.50.1/24`
- 接続先：`http://fraxinus0pen.local/penplot.html`

Macから起動スクリプトとサービスを転送します。

```bash
scp reterminal/penplotter-ap reterminal/penplotter-ap.service \
  ooe@192.168.1.213:/tmp/
```

reTerminalへ接続し、NetworkManagerへAP接続プロファイルを登録します。

```bash
ssh ooe@192.168.1.213
sudo nmcli connection add type wifi ifname ap0 con-name fraxinus0pen-ap ssid fraxinus0pen
sudo nmcli connection modify fraxinus0pen-ap \
  connection.autoconnect no \
  802-11-wireless.mode ap \
  802-11-wireless.band a \
  802-11-wireless.channel 36 \
  802-11-wireless.powersave 2 \
  wifi-sec.key-mgmt wpa-psk \
  wifi-sec.psk <パスワード> \
  ipv4.method shared \
  ipv4.addresses 192.168.50.1/24 \
  ipv6.method disabled
sudo install -m 0755 /tmp/penplotter-ap /usr/local/sbin/penplotter-ap
sudo install -m 0644 /tmp/penplotter-ap.service /etc/systemd/system/penplotter-ap.service
sudo systemctl daemon-reload
sudo systemctl enable --now penplotter-ap.service
sudo systemctl status penplotter-ap.service
```

`active (exited)`ならAPは起動済みです。クライアントを`fraxinus0pen`へ接続し、
`http://fraxinus0pen.local/penplot.html`を開きます。mDNSを利用できないクライアントでは
`http://192.168.50.1/penplot.html`を使用します。

状態確認と削除は次のとおりです。

```bash
iw dev
nmcli connection show --active
ip -brief address show ap0

sudo systemctl disable --now penplotter-ap.service
sudo nmcli connection delete fraxinus0pen-ap
sudo rm /etc/systemd/system/penplotter-ap.service /usr/local/sbin/penplotter-ap
sudo systemctl daemon-reload
```

## 安全確認

設定変更後は、ペン機構を安全な状態にして短いG-codeで確認します。

1. 一時停止でペンがOFFになり、拭き取り動作後に `X5 Y150` で停止する。
2. 再開で元の位置に戻り、描画を継続する。
3. キャンセルで拭き取り動作後に `X5 Y150` へ戻り、モーターがOFFになる。

## reTerminal設定のバックアップと復元

Macのプロジェクトディレクトリでバックアップを実行します。端末側のシステムファイルを
読むため、SSH接続後にsudoパスワードを求められます。

```bash
cd /Users/ooe/src/PenPlotterApp
scripts/backup_reterminal.sh
```

バックアップは`backups/reterminal-YYYYMMDD-HHMMSS/`へ保存されます。内容を展開した
`root/`、元の権限を保持した`root.tar.gz`、端末状態を記録した`manifest.txt`を含みます。

最新バックアップを復元する場合は次を実行します。

```bash
scripts/restore_reterminal.sh
```

特定のバックアップを指定する場合は次の形式です。

```bash
scripts/restore_reterminal.sh backups/reterminal-YYYYMMDD-HHMMSS
```

誤操作防止のため`RESTORE`の入力確認があります。復元前の端末ファイルは
`~/printer_data/config/restore-safety-YYYYMMDD-HHMMSS/`へ退避されます。
