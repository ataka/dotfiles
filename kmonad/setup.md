# KMonad を macOS で自動起動する

再ログインのたびに手動で

```sh
sudo '/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon'
sudo kmonad ~/project/dotfiles/kmonad/home-row-mods-qwerty-apple-space-cadet.kbd
```

を叩くのをやめるための手順。**LaunchDaemon を 2 枚入れれば毎回の sudo は不要**になる。

- VHID Daemon 用 … `org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon`
- KMonad 用 … `local.kmonad`

インストール自体（DriverKit の pkg、`activate`、`stack install`）は [README.org](../README.org) の「KMonad」節を参照。

## 前提の確認

```sh
kmonad --version                          # 0.4.5.1 で確認
ls /Library/LaunchDaemons | grep -i pqrs  # 空なら VHID Daemon は未登録
systemextensionsctl list | grep pqrs      # dext が activated enabled であること
```

## 1. VHID Daemon を LaunchDaemon 化

DriverKit 4.0.0 以降、pkg は Daemon の面倒を見てくれない。上流が公式の plist を同梱しているので、自分で書かずにそれをコピーする。

```sh
sudo install -o root -g wheel -m 644 \
  ~/project/kmonad/c_src/mac/Karabiner-DriverKit-VirtualHIDDevice/files/LaunchDaemons/org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon.plist \
  /Library/LaunchDaemons/

sudo launchctl bootstrap system /Library/LaunchDaemons/org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon.plist
sudo launchctl list | grep org.pqrs   # 確認
```

中身（参考）:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>Label</key>
    <string>org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon</string>
    <key>KeepAlive</key>
    <true/>
    <key>ProcessType</key>
    <string>Interactive</string>
    <key>ProgramArguments</key>
    <array>
      <string>/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon</string>
    </array>
  </dict>
</plist>
```

> **メモ**: 手で `sudo ...Karabiner-VirtualHIDDevice-Daemon` を叩いたときにプロンプトが返ってこないのは正常。フォアグラウンドで常駐するデーモンなので、そういうもの。

## 2. KMonad を LaunchDaemon 化

**LaunchAgent ではなく LaunchDaemon** にすること。KMonad が root を要求するのは、VHID Daemon の IPC が `/Library/Application Support/org.pqrs/tmp/rootonly/`（root only, mode 700）に置かれているためで、ユーザー権限で動く LaunchAgent では届かない。

### 2-1. バイナリを root 所有のパスへ

`~/.local/bin` のままでも動くが、root デーモンがユーザー書き込み可能なパスの実行ファイルを exec するのは行儀が悪い。TCC 的にも安定するので `/usr/local/bin` に置く。

```sh
sudo install -o root -g wheel -m 755 ~/.local/bin/kmonad /usr/local/bin/kmonad
```

### 2-2. plist を置く

`/Library/LaunchDaemons/local.kmonad.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>local.kmonad</string>

    <key>ProgramArguments</key>
    <array>
        <string>/usr/local/bin/kmonad</string>
        <string>/Users/ataka/project/dotfiles/kmonad/home-row-mods-qwerty-apple-space-cadet-2.kbd</string>
    </array>

    <key>UserName</key>
    <string>root</string>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>ThrottleInterval</key>
    <integer>10</integer>

    <key>ProcessType</key>
    <string>Interactive</string>

    <key>StandardOutPath</key>
    <string>/var/log/kmonad.log</string>
    <key>StandardErrorPath</key>
    <string>/var/log/kmonad.log</string>
</dict>
</plist>
```

各キーの意図:

| キー | 理由 |
|---|---|
| `KeepAlive` | **必須級**。launchd は起動順序を保証しないので、VHID Daemon より先に KMonad が上がると接続に失敗する。落ちても再試行させれば自然に繋がる。スリープ復帰やキーボードの抜き差しでの死亡にも効く |
| `ThrottleInterval` | 設定ファイルが壊れているときの再起動ループを 10 秒間隔に抑える |
| `ProcessType Interactive` | App Nap / CPU スロットリングを回避 |
| `UserName root` | 明示。LaunchDaemon はデフォルトで root だが意図をはっきりさせる |

`.kbd` は dotfiles に置いたままでよい（root が読めれば OK）。

### 2-3. 登録

```sh
sudo launchctl bootstrap system /Library/LaunchDaemons/local.kmonad.plist
```

## 3. 入力監視 (TCC) の許可

**ここが唯一のハマりどころ。** root でも TCC は迂回できない。

ターミナルから `sudo kmonad` で動いていたのは、責任プロセスとしてターミナル側の許可が使われていたケースが多く、パスが `/usr/local/bin/kmonad` に変わると別物として扱われる。事前に登録しておくこと。

「設定 > プライバシーとセキュリティ > 入力監視」で `+` を押し、`Command + Shift + G` で `/usr/local/bin/kmonad` を直接指定して追加する。Karabiner-Elements が `karabiner_grabber` に対してやっているのと同じ。

> **注意**: TCC はパス＋コードサイン (cdhash) で識別する。`stack install` で KMonad を再ビルドして `/usr/local/bin` に置き直すと ad-hoc 署名のハッシュが変わり、許可が無効化される。アップデート後にキーが効かなくなったら、リストから削除して再登録すること。

ネット上に「KMonad の LaunchDaemon 化は動かない」と書かれた記事（[kmonad#105](https://github.com/kmonad/kmonad/issues/105) など）があるが、あれは 2020 年の話で、原因はこの TCC。事前登録すれば動く。

## 運用コマンド

```sh
# 状態確認
sudo launchctl print system/local.kmonad
sudo launchctl list | grep -E 'kmonad|org.pqrs'

# .kbd や plist を編集したあとのリロード
sudo launchctl kickstart -k system/local.kmonad

# 停止
sudo launchctl bootout system/local.kmonad

# ログ
tail -f /var/log/kmonad.log
```

## トラブルシューティング

| 症状 | 対処 |
|---|---|
| `IOHIDDeviceOpen error: e00002e2` | 入力監視の許可がない。3 章を実施。再ビルド後なら再登録 |
| 再ビルド後にキーが効かない | TCC の cdhash が変わっている。入力監視から削除して再追加 |
| 起動直後だけ効かない | VHID Daemon より先に上がっている。`KeepAlive` が入っていれば 10 秒程度で自動復帰する |
| `launchctl bootstrap` が `Input/output error` | 既に登録済み。`bootout` してから再度 `bootstrap` |
| デバイス名を確認したい | `cd ~/project/kmonad/c_src/mac && make` して `./list-keyboards` |

## 代替案

### (a) sudoers で NOPASSWD だけ外す

自動起動までは要らず、パスワード入力だけが面倒な場合。`sudo visudo -f /etc/sudoers.d/kmonad` で:

```
ataka ALL=(root) NOPASSWD: /usr/local/bin/kmonad
```

ただし KMonad は任意のキー入力を注入できるので、実質パスワードなしの権限昇格経路になる。LaunchDaemon 方式のほうがよい。

### (b) kanata への移行

検討する価値はある。

- KMonad は macOS 周りの更新が鈍い（0.4.5.1）
- [kanata](https://github.com/jtroo/kanata) は同じ Karabiner VHID ドライバを使いつつ、[macOS の LaunchDaemon 手順とサンプル plist を公式ドキュメントに持っている](https://github.com/jtroo/kanata/blob/main/docs/setup-macos.md)
- 設定構文も KMonad 由来なので `.kbd` の移植コストは低め
- ただし kanata v1.13.0 以降は DriverKit **v8.0.0** が必要（KMonad が同梱しているのは 6.8.0）。ドライバの入れ替えが発生する

## 参考

- [kmonad — doc/installation.md](https://github.com/kmonad/kmonad/blob/master/doc/installation.md)
- [Karabiner-DriverKit-VirtualHIDDevice — LaunchDaemons plist](https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice/blob/main/files/LaunchDaemons/org.pqrs.service.daemon.Karabiner-VirtualHIDDevice-Daemon.plist)
- [kanata — docs/setup-macos.md](https://github.com/jtroo/kanata/blob/main/docs/setup-macos.md)
- [kmonad issue #105 — Question: running kmonad automatically on mac](https://github.com/kmonad/kmonad/issues/105)
- [What to do when your macOS daemon gets blocked by TCC dialogues](https://chrispaynter.medium.com/what-to-do-when-your-macos-daemon-gets-blocked-by-tcc-dialogues-d3a1b991151f)
- [Setting up KMonad on macOS](https://tgc54.com/en/post/kmonad-macos/)
