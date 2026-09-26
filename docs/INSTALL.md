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

## 安全確認

設定変更後は、ペン機構を安全な状態にして短いG-codeで確認します。

1. 一時停止でペンがOFFになり、拭き取り動作後に `X5 Y150` で停止する。
2. 再開で元の位置に戻り、描画を継続する。
3. キャンセルで拭き取り動作後に `X5 Y150` へ戻り、モーターがOFFになる。
