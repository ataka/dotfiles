# concealed-pbcopy

`pass -c` でコピーしたパスワードを、[Tinycast](https://tinycast.dev/) のクリップボード履歴に残さないための `pbcopy` 代替です。

## 仕組み

macOS 版の `pass` は、`pass -c` のときに `pbcopy` でクリップボードへコピーします。
`pbcopy` は普通のテキストとして書き込むので、Tinycast はそれを履歴に記録してしまいます。

このツールは標準入力をクリップボードに書き込み、同時に [`org.nspasteboard.ConcealedType`](http://nspasteboard.org/) マーカーを付けます。
Tinycast はこのマーカーが付いたコピーを記録しません。

`pass` を実行するときだけ、このツールのディレクトリを `PATH` の先頭に置きます。
こうすると `pass` 内部で呼ばれる `pbcopy` だけがこのツールに置き換わり、ほかの場面で使う `pbcopy` には影響しません。

## 必要なもの

macOS、[pass](https://www.passwordstore.org/)、Xcode Command Line Tools が必要です。
Command Line Tools は `swiftc` でビルドするために使い、`xcode-select --install` で入ります。

## インストール

このディレクトリで次を実行します。

```sh
make
```

`~/.local/libexec/pass-concealed/pbcopy` にバイナリが作られます。

次に、シェルの設定ファイル（`~/.zshrc` など）に以下を追加します。

```zsh
pass() {
  PATH="$HOME/.local/libexec/pass-concealed:$PATH" command pass "$@"
}
```

## 動作確認

```sh
pass -c some/entry
osascript -l JavaScript -e 'ObjC.import("AppKit"); ObjC.deepUnwrap($.NSPasteboard.generalPasteboard.types)'
```

出力に `org.nspasteboard.ConcealedType` が含まれていれば、マーカーが付いています。
あわせて、Tinycast のクリップボード履歴に追加されていないことも確認してください。

## 注意点

効くのは、上のシェル関数を通して実行した `pass` だけです。
スクリプトやほかのツールから `pass` を呼ぶ場合は、そちらでも同じように `PATH` を設定する必要があります。

pass は 45 秒後に、元のクリップボード内容を `pbcopy` で書き戻します。
この書き戻しにもマーカーが付くため、元の内容が履歴に重複して記録されることはありません。

導入前に記録されたパスワードは、履歴に残ったままです。
Tinycast のクリップボード履歴から手動で削除してください。

## アンインストール

```sh
rm -rf ~/.local/libexec/pass-concealed
```

シェル設定に追加した `pass` 関数も削除してください。

## 参考

マーカーの規約は [nspasteboard.org](http://nspasteboard.org/)、Tinycast がマーカー付きのコピーを記録しないことは [Tinycast のドキュメント](https://tinycast.dev/docs/features/clipboard/)、pass が macOS で `pbcopy` を使っていることは [pass のソース（`src/platform/darwin.sh`）](https://github.com/zx2c4/password-store/blob/master/src/platform/darwin.sh) で確認できます。
