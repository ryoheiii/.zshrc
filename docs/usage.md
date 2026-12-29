# 操作リファレンス

## 検索・編集・移動

| 操作 | 動作 |
|---|---|
| Tab | fzf-tab で補完候補を検索。`cd` では選択中のディレクトリの内容を右側に表示。未導入なら標準補完 |
| 補完候補の表示中に文字入力 / ↑↓ / Enter | 候補の絞り込み / 選択 / 採用（コマンドはまだ実行しない） |
| 補完候補の表示中に `<` / `>` | 候補のグループ（`git` のサブコマンドと alias など）を切り替え |
| ↑ / ↓、Ctrl+p / Ctrl+n | 入力中の先頭文字に一致する履歴を検索。複数行入力では行間を移動。Shift は不要 |
| Ctrl+R | fzf で履歴を絞り込む。選択したコマンドは編集してから Enter で実行 |
| Ctrl+T | fzf でファイル・ディレクトリを選んでパスを挿入 |
| Alt+C | fzf でディレクトリを選んで移動 |
| 行末で → / End | 薄く表示された入力候補を採用 |
| Ctrl+A / Ctrl+E、Home / End | 行頭 / 行末へ移動 |
| Ctrl+← / Ctrl+→ | 単語単位で移動。パスは `/` ごとに区切る |
| Ctrl+K / Ctrl+W | 行末まで / 直前の単語を削除 |
| Ctrl+L | 画面を再描画 |
| Ctrl+X Ctrl+E | 入力中のコマンドをエディターで編集 |
| Esc を2回 | `sudo` がある場合、入力中または直前のコマンドへ `sudo` を付ける。Enter で実行 |
| `z <名前>` / `zi` | 訪問したディレクトリへ移動 / fzf で候補を選択 |
| `up` / `..` | 親ディレクトリへ移動 |
| `up <名前>` | カレント自身も含め、上位の最も近い同名ディレクトリへ移動 |
| `cd -1` / `cd -<Tab>` | 直前のディレクトリへ / 移動履歴から選択 |

fzf と入力候補・色分けは、対応ツールが導入されており、行編集できる端末の場合に有効です。
候補に共通する先頭部分がある場合は、最初の Tab でそこまで補完し、次の Tab で検索画面を開きます。
fzf がなければ Ctrl+R は標準の履歴検索、Ctrl+T / Alt+C は emacs キーマップの標準動作になります。
fzf の選択は Esc / Ctrl+C でキャンセルできます。入力候補は Enter だけでは採用されません。
補完候補の表示中の `<` / `>` はグループ切替に使うため、検索文字としては入力できません。
別のキーにするには `_zshrc.local` で `zstyle ':fzf-tab:*' switch-group ',' '.'` のように設定します。
Alt 系のキーは端末側のショートカット設定にも依存します。
Oh My Zsh がない場合は zsh 標準の emacs キーマップとなり、↑ / ↓ と Ctrl+p / Ctrl+n は通常の履歴移動になります。

## 短縮コマンド

| コマンド | 内容 |
|---|---|
| `gst` `gd` `ga` `gc` | `git status` / `diff` / `add` / `commit --verbose` |
| `gm` `gp` `gl` `gco` | `git merge` / `push` / `pull` / `checkout` |
| `glog` | `git log --oneline --decorate --graph` |
| `la` `ll` `lla` | 隠しファイルも表示 / 詳細一覧 / 隠しファイルも含む詳細一覧 |
| `e` / `ecli` | ターミナル版 Emacs / emacsclient（各コマンドがある場合） |
| `zns` | `${ZDOTDIR:-$HOME}/.zshrc` を再読み込み |
| `vsc` / `vscr .` / `vscn .` | VS Code で現在地を開く / 既存ウィンドウを再利用 / 新しいウィンドウ |
| `vscg file:42` / `vscd a b` | VS Code で指定行を開く / 2ファイルの差分表示 |
| `extract archive.tar.gz` | 形式に応じて展開し、現在地は保持。元ファイルは保持（`-r` を付けると削除する） |
| `copypath` / `copypath file` | 現在地 / 指定ファイルの絶対パスをコピー |

Linux の `ls` は色・種別記号付きで、標準の名前順に並べます。
`la` と `lla` は `.` / `..` を省きます。
`cp`・`mv`・`ln` は上書きを確認します。素のコマンドが必要なら `command cp` などを使います。
Git の alias は Oh My Zsh の [git プラグイン](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git)を使い、展開後のコマンドに補完が働きます。
展開には形式に応じた `tar`・`unzip`・`7z` などが必要です。コピーには利用可能なクリップボードが必要です。
WSL では Windows の `clip.exe`・`powershell.exe` に対応し、パスは Linux 形式のままです。

## 端末での表示

Starship はホームの `~` 以外を省略せず、入力と同じ行に現在地・Git のブランチ・変更状態・rebase などの進行状態を表示します。
長いパスや入力は端末で折り返します。時間のかかったコマンドには実行時間、失敗時には終了コードと赤い記号が付きます。
SSH 接続時はユーザーとホスト、root ではユーザーも表示します。

補完候補の色は `ls` と同じ `LS_COLORS` を使い、fzf の画面（Tab 補完、Ctrl+R、Ctrl+T、Alt+C、`zi`）は fzf 既定の配色で表示します。
`FZF_DEFAULT_OPTS` が未指定なら `--no-unicode` を設定し、fzf の目印や罫線を ASCII に統一して、`▌` や `─` のような
曖昧幅の記号を全角で表示する端末設定でも位置がずれないようにします。
Tab 補完の検索画面は入力行の下に、候補数に応じた高さ（最大で画面の約 2/3）で表示します。
`cd` のプレビューは右半分に出し、端末の幅が 60 桁未満なら候補の表示幅を優先して隠します。

WSL では `/mnt` 配下などで緑の背景が付く、他ユーザー書き込み可のディレクトリ（`ow`）を
`ls` と補完候補の両方で通常のディレクトリ（`LS_COLORS` の `di`）と同じ配色にします。
`di` が複数ある場合は GNU ls と同じく最後の指定を使います。

配色を変えたい場合は `_zshrc.local` で `FZF_DEFAULT_OPTS`（明るい背景なら `--no-unicode --color=light` など）や
`LS_COLORS` を上書きしてください。`FZF_DEFAULT_OPTS` には色や記号などの表示用オプションだけを入れます
（`--height` や `--bind` は Tab 補完の動作を変えます）。fzf の `--no-bold` は fzf 自身の強調だけに効き、
`LS_COLORS` 由来のディレクトリ名の太字は変わりません。

RLogin の黒背景でも読めるよう、SSH 接続時のホスト名には太字や淡色を使わないシアンを指定しています。
RLogin の接続設定で文字コードを `UTF-8`、Terminal を `xterm-256color` に揃えると 256 色の配色になります。
`TERM` は `_zshrc` で上書きしません。
端末の動作と `TERM` の不一致については [RLogin 公式の説明](https://kmiya-culti.github.io/RLogin/faq.html)を参照してください。

### VS Code と WSL

WSL の Linux 側の PATH で `code` を見つけた場合、`vsc` で現在のフォルダーを開けます。
`vscr .` は既存ウィンドウを再利用し、`vscn .` は新しいウィンドウを開きます。
このプラグインは VS Code 本体や拡張機能をインストールせず、既存の `code` を短縮します。
Windows 側の `/mnt/<ドライブ>/` にしか `code` がない場合は、起動時の遅い探索を避けるため読み込みません。
その場合も `code .` 自体は直接利用できます。

VS Code の WSL 接続先では「Terminal: Select Default Profile」で zsh を選ぶと、この設定を使えます。
成功・失敗表示や出力コピーを提供する [Shell Integration](https://code.visualstudio.com/docs/terminal/shell-integration) は
VS Code が通常自動で有効にします。ターミナルタブの詳細で状態を確認でき、追加の source は通常不要です。
VS Code 側の補完ポップアップが Tab を受け取る場合は、`terminal.integrated.suggest.enabled` を無効にすると
zsh / fzf-tab の補完操作に統一できます。

## 設定と注意点

- 履歴は `~/.zsh_history` に最大 10,000 件保存し、シェル間で共有します。重複を整理し、先頭が空白の入力は保存しません。
- `!!` などの履歴展開は編集画面に戻してから実行します。ファイル名やコマンドの自動修正確認は出しません。
- `LANG`・`LC_ALL`・`TERM`・`DISPLAY`・umask は呼び出し元から引き継ぎます。WSL の X 認証ファイルは未指定時だけ補います。
- 改行で終わらない出力は zsh 標準の印で示し、プロンプトと重ならないようにします。
- SSH 補完は zsh 標準の処理に任せます。ハッシュ化された `known_hosts` から元のホスト名は復元できません。
- `zns` はコンパイルファイルを作りません。以前の `~/.zshrc.zwc` は設定本体より古ければ無視されます。
- `zns` では Oh My Zsh・補完・Starship を再初期化しません。出力をリダイレクトしても初期化済みの Starship を保持します。
- 補完・プラグイン・ツールの変更後は `exec zsh` で起動し直します。
- `zns` は fnm で選択中の Node.js と PATH を保持します。新しいシェルの Node.js は独立して切り替えられます。
- PC 固有の proxy・PATH は `_zshrc.env.local`、alias・関数は `_zshrc.local` へ記入します。[PC 固有のカスタマイズ](../README.md#pc-固有のカスタマイズ)を参照してください。
- 非対話で明示的に source した場合は PATH・fnm・未指定の場合の EDITOR と FZF_DEFAULT_OPTS、`_zshrc.env.local` を適用し、対話用の `_zshrc.local` や補完・画面操作用の拡張は読み込みません。

## 以前の設定からの変更

今回の移行時は `exec zsh` で起動し直してください。`zns` だけでは削除した定義やオプションが旧シェルに残ります。

引数まで置き換えるグローバル alias（`G` / `X` / `toclip` など）、拡張子による自動起動、
打ち間違い用の alias、古いツール専用の短縮コマンド、入力行を引用符で囲む独自キーを削除しました。
パイプは `| grep` や `| xsel -bi` と書き、ツールは `g++`・`nkf`・`gtags`・`nautilus` などを直接呼び出します。
`poweroff`・`reboot` に自動で sudo を付ける設定も削除しました。
Emacs の起動は `e` / `ecli` に集約し、`ecli` はデーモンがなければ起動します。
端末タイトルの上書きと右側の時計も削除しました。
Git の独自 alias `gts` / `gtd` などは Oh My Zsh の `gst` / `gd` などへ変更しました。
以前の `gts` / `gta` / `gtl` は、それぞれ `gst` / `ga` / `glog` を使ってください。
Oh My Zsh では `gts` は署名付きタグ、`gta` は注釈付きタグの作成、`gtl` はタグ一覧です。
独自の Alt+矢印キーは削除し、移動は `up`・`cd -1`・`z` / `zi` を使います。

実装は [_zshrc](../_zshrc)、変更規約と検証方法は [AGENTS.md](../AGENTS.md) を参照してください。
