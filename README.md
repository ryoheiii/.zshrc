<!-- -*- gfm -*- -->

# zsh 設定

履歴検索、Tab 補完、入力候補、構文色分け、Git ブランチ表示をまとめた個人用設定です。
共通設定は [_zshrc](_zshrc) の 1 ファイル。PC 固有の設定は Git 管理外のローカルファイルへ分離できます。
WSL2 / Ubuntu・zsh 5.9 で動作確認しています。
Oh My Zsh を土台に、Starship・fzf・zoxide を組み合わせます。追加ツールがなくても基本機能は動きます。

## 構成の考え方

継続的に開発されるツールへ基本機能を任せ、独自コードを減らします。
追加のプラグインマネージャーと専用フォントは不要です。起動時の取得・自動更新は行いません。

| ツール | 役割 |
|---|---|
| [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) | 補完・履歴・キー操作・Git alias とプラグインの読み込み |
| [Starship](https://starship.rs/guide/) | 現在地・Git ブランチと変更状態・実行時間・終了コード |
| [fzf](https://github.com/junegunn/fzf#key-bindings-for-command-line) | 履歴・ファイル・ディレクトリの絞り込み検索 |
| [fzf-tab](https://github.com/Aloxaf/fzf-tab) | Tab 補完の候補を検索して選択 |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | よく訪問するディレクトリへ `z` / `zi` で移動 |

入力候補の `zsh-autosuggestions` と色分けの `zsh-syntax-highlighting` は、
現在の Oh My Zsh に同梱されたプラグインを使います。別途 clone する必要はありません。
プロンプトの見た目は [starship.toml](starship.toml) で管理します。
`ZSH_THEME` は空のままにし、Starship でプロンプトと入力位置を同じ行に表示します。
パスはホームの `~` 以外を省略せず、Git のブランチ・変更状態・rebase などの進行状態を表示します。
パスや入力が端末の幅を超える場合は、端末側で折り返されます。

### 有効なプラグイン

| プラグイン | できること |
|---|---|
| `git` | `gst`・`gd`・`gco` などで Git 操作を短縮 |
| `fzf` | Ctrl+R の履歴検索、Ctrl+T のファイル選択、Alt+C の移動 |
| `fzf-tab` | Tab で出た補完候補を文字入力で絞り込む。`<` / `>` でグループを切り替え、`cd` では選択中のディレクトリの内容を右側に表示。Enter は候補の採用で、コマンド実行はしない |
| `zoxide` | `z`・`zi` で訪問済みディレクトリへ移動 |
| `zsh-autosuggestions` | 入力候補を薄く表示。行末の → で採用 |
| `zsh-syntax-highlighting` | 入力中の構文を色分け |
| `vscode` | `vsc` で現在地を開き、`vscg file:42` で指定行、`vscd a b` で差分を表示 |
| `extract` | `extract archive.tar.gz` で形式に応じて展開。元のアーカイブと現在地は保持 |
| `sudo` | Esc を2回押して、入力中または直前のコマンドに `sudo` を付ける。実行は Enter |
| `copypath` | `copypath` または `copypath file` で絶対パスをクリップボードへコピー |

`fzf-tab` だけを外部プラグインとして取得し、残りは Oh My Zsh 同梱版を使います。
`vscode` は `code` が利用できる場合、`sudo` は同名のコマンドがある場合に有効になります。
必要なコマンドやプラグインファイルがない機能は読み飛ばします。
入力支援は行編集できる端末でだけ有効になります。
共通する先頭部分がある候補は、最初の Tab でそこまで補完し、次の Tab で検索画面を開きます。
fzf-tab が未導入なら標準の補完メニューへ戻ります。起動時のダウンロードはありません。
Oh My Zsh の補完キャッシュは `${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh/` に保存します。
行編集できる端末では `.zcompdump`、それ以外では `.zcompdump-basic` を使い、
プラグインの異なる起動を繰り返しても互いのキャッシュや OS 側のキャッシュを作り直さずに済みます。
展開には形式に応じた `tar`・`unzip`・`7z` などが必要です。コピーには利用可能なクリップボードが必要で、
WSL では Windows の `clip.exe`・`powershell.exe` に対応します。パスは Linux 形式のままです。

### 端末での表示

補完候補の色は `ls` と同じ `LS_COLORS` を使い、fzf の画面（Tab 補完、Ctrl+R、Ctrl+T、Alt+C、`zi`）は fzf 既定の配色で表示します。
`FZF_DEFAULT_OPTS` が未指定なら `--no-unicode` を設定し、fzf の目印や罫線を ASCII に統一して、`▌` や `─` のような
曖昧幅の記号を全角で表示する端末設定でも位置がずれないようにします。
Tab 補完の検索画面は入力行の下に、候補数に応じた高さ（最大で画面の約 2/3）で表示します。
`cd` のプレビューは右半分に出し、端末の幅が 60 桁未満なら候補の表示幅を優先して隠します。
Enter で採用、Esc でキャンセルすると入力行へ戻ります。採用だけではコマンドを実行しません。
WSL では `/mnt` 配下のディレクトリが他ユーザー書き込み可の扱いになり、既定の配色では緑の背景が付くため、
`ls` と補完候補の両方で通常のディレクトリ（`LS_COLORS` の `di`）と同じ配色にします。
`di` が複数ある場合は GNU ls と同じく最後の指定を使います。
SSH 接続時のホスト名は、黒背景の RLogin で淡色が読みにくいため、太字・淡色を使わないシアンにしています。
配色を変えたい場合は `_zshrc.local` で `FZF_DEFAULT_OPTS`（明るい背景なら `--no-unicode --color=light` など）や
`LS_COLORS` を上書きしてください。`FZF_DEFAULT_OPTS` には色や記号などの表示用オプションだけを入れます
（`--height` や `--bind` は Tab 補完の動作を変えます）。fzf の `--no-bold` は fzf 自身の強調だけに効き、
`LS_COLORS` 由来のディレクトリ名の太字は変わりません。

RLogin では接続設定で文字コードを `UTF-8`、Terminal を `xterm-256color` に揃えると 256 色の配色になります。
`TERM` は `_zshrc` で上書きしません。
端末の動作と `TERM` の不一致については [RLogin 公式の説明](https://kmiya-culti.github.io/RLogin/faq.html)を参照してください。

### VS Code と WSL

WSL 内で `code .` が使える状態なら、`vsc` でも同じフォルダーを開けます。
`vscr .` は既存ウィンドウを再利用し、`vscn .` は新しいウィンドウを開きます。
このプラグインは VS Code 本体や拡張機能をインストールせず、既存の `code` を短縮します。
Windows 側の `/mnt/<ドライブ>/` にしか `code` がない場合は、起動時の遅い探索を避けるため読み込みません。
その場合も `code .` 自体は直接利用できます。

VS Code の WSL 接続先では「Terminal: Select Default Profile」で zsh を選ぶと、この設定を使えます。
成功・失敗表示や出力コピーを提供する [Shell Integration](https://code.visualstudio.com/docs/terminal/shell-integration) は
VS Code が通常自動で有効にします。ターミナルタブの詳細で状態を確認でき、追加の source は通常不要です。
VS Code 側の補完ポップアップが Tab を受け取る場合は、`terminal.integrated.suggest.enabled` を無効にすると
zsh / fzf-tab の補完操作に統一できます。既存の Emacs 用 `EDITOR` は変更しません。

## セットアップ

Ubuntu / WSL では次を実行します。公式ツールの取得にはインターネット接続が必要です。

```sh
sudo apt update
sudo apt install zsh git bash coreutils curl tar gzip ca-certificates
git clone git@github.com:ryoheiii/.zshrc.git "$HOME/.config/zsh"
cd "$HOME/.config/zsh"
bash setup.sh install
exec zsh
```

必要な apt パッケージは次のとおりです。fzf・Starship・zoxide は公式配布版を使うため、
これらの apt パッケージや Rust・Go のビルド環境は不要です。

| 用途 | apt パッケージ |
|---|---|
| 通常のセットアップ | `zsh git bash coreutils curl tar gzip ca-certificates` |
| オフライン用の梱包・展開 | 上記に加えて `python3`（3.9 以上。アーカイブの検査用） |
| 回帰テスト | `bats`（1.5 以上）、`python3`（3.9 以上） |
| 任意の追加ツール | `emacs`、fnm 導入時は `unzip` |

clone にはリポジトリへのアクセス権と GitHub に登録した SSH 鍵が必要です。
既に clone 済みなら `cd` から実行してください。

`setup.sh` はツールを導入してから `~/.zshrc` を設定本体へのリンクにします。既存の設定とコンパイル結果は
`~/.zshrc.zsh-config-backup/` に退避し、再実行しても上書きしません。
取得に失敗した場合は元の設定を保持するため、原因を解消して再実行できます。
ログインシェルの変更は手動です。`ZDOTDIR` は未設定か `$HOME` にしてください。

ログインシェルも zsh にする場合:

```sh
chsh -s "$(command -v zsh)"
```

変更後はログインし直します。
言語と端末の設定は OS から引き継ぐため、日本語ロケールの生成は必須ではありません。
Emacs・Node.js は任意です。[追加ツールの導入](docs/tools.md)を参照してください。

## オフライン用の梱包・展開

通信できる PC で通常のセットアップを済ませ、導入済みの依存物を圧縮します。
[Emacs の梱包・展開コマンド](https://github.com/ryoheiii/.emacs.d/blob/main/emacs-setup.sh) と同じ名前です。

```sh
sudo apt install python3
cd "$HOME/.config/zsh"
bash setup.sh --packing-package
```

`package.tar.gz` に Oh My Zsh（同梱プラグインを含む）、fzf、fzf-tab、Starship、zoxide を保存します。
Git のローカル設定・hooks・未追跡ファイル、
独自の custom 設定、履歴・キャッシュ・資格情報、任意の Emacs・fnm・Node.js は含めません。
zsh 本体などの OS パッケージは移行先の apt で用意します。依存リポジトリの追跡ファイルにある未コミット変更は
梱包せず、エラーにします。変更の有無を確認できない場合や、HEAD とローカルの master が取得済みの `origin/master` と一致しない場合も
拒否するため、ローカルコミットや別バージョンの checkout は混入しません。圧縮に失敗した場合は
既存のアーカイブを保持します。

会社 PC へは、この設定リポジトリと `package.tar.gz` の両方を渡してください。
設定リポジトリは Git で取得しても、必要なファイル（`setup.sh`・`_zshrc`・`starship.toml`・
`_zshrc.env.local.template`・`_zshrc.local.template`）を
コピーしても構いません。アーカイブを `setup.sh` と同じディレクトリへ置き、次を実行します。

```sh
sudo apt install zsh git bash coreutils tar gzip python3
cd "$HOME/.config/zsh"
bash setup.sh --extract-package
exec zsh
```

`--extract-package` はネットワークへ接続せず依存物を配置し、通常の `install` と同じく
既存の `~/.zshrc`・コンパイル結果を退避して設定リンクを作ります。続けて `install` を実行する必要はありません。
`-p` / `-x` も使え、`bash setup.sh --extract-package /path/to/package.tar.gz` のように
アーカイブの場所を指定できます（梱包時も同様）。自分で作成した信頼できるアーカイブだけを使ってください。

配布元と配布先は同じ OS・CPU アーキテクチャに揃えてください。共有ライブラリの互換性も必要です。
展開先の外へ向くパス・リンク、形式不一致、不足ファイル、バイナリの実行失敗は配置前に拒否します。
梱包・展開では `ZSH` / `ZSH_CUSTOM` は未設定か標準配置にしてください。
プロンプトに独自の `STARSHIP_CONFIG` を指定している場合、その設定は別途移行してください。

既存のツールは `~/.zsh-package-backup.XXXXXX/` に退避し、配置途中の失敗時は復元します。
復元に失敗した場合は、戻せなかった旧ツールと `restore-map.txt` が退避先に残ります。
成功後も退避先は残り、`restore-map.txt` で元の配置先を確認できます。独自の custom 設定は
自動統合しないため、必要なら退避先から移行してください。動作確認後に不要な退避先を手動で削除できます。
`uninstall` は設定リンクの復元だけを行い、ツールの版は戻しません。
通信できる環境では、展開した依存物も `bash setup.sh update` で更新できます。

## 使い方

| 操作 | 内容 |
|---|---|
| Tab | 補完候補を検索して選択（fzf-tab）。`<` / `>` でグループを切り替え、`cd` では右側にディレクトリの内容を表示。未導入なら標準の補完メニュー |
| ↑ / ↓、Ctrl+p / Ctrl+n | 入力した先頭文字に一致する履歴を検索。空なら通常の履歴移動。Shift は不要 |
| Ctrl+R | fzf で履歴を絞り込み検索。fzf がなければ標準の履歴検索 |
| Ctrl+T / Alt+C | ファイルのパスを挿入 / ディレクトリを検索して移動（fzf） |
| 行末で → | 薄く表示された入力候補を採用（autosuggestions） |
| `z 名前` / `zi` | 訪問したディレクトリへ移動 / 候補を検索して移動 |
| `up` / `up src` | 親へ / 上位にある最寄りの `src` ディレクトリへ移動 |
| `ll` / `lla` | 詳細一覧 / 隠しファイルも含む詳細一覧 |
| `gst` / `gd` / `gco` | `git status` / `git diff` / `git checkout` |
| `zns` | 現在のシェルへ設定を再読み込み |

ディレクトリ名だけでも移動できます。履歴は `~/.zsh_history` に最大 10,000 件保存し、シェル間で共有します。
キー操作は emacs キーマップに統一しています。プロンプトには現在地と Git ブランチを表示し、失敗時には終了コードを赤く表示します。
Oh My Zsh がない場合も移動・履歴の設定は共通ですが、キー操作は zsh 標準となり、↑ / ↓ と Ctrl+p / Ctrl+n は通常の履歴移動になります。

そのほかのコマンドと注意点は[操作リファレンス](docs/usage.md)へ。

## 設定の変更

`_zshrc` は、環境変数 → 基本設定 → プロンプト → シェル変数 → 関数 → alias →
キーバインド → 補完ルール → その他の順です。変更したい項目の節に設定をまとめます。
環境変数と PATH だけは非対話で明示的に読み込む場合にも適用し、それ以降は対話シェル専用です。

共通設定は `~/.config/zsh/_zshrc` と `starship.toml` を編集します。別のプロンプト設定は `STARSHIP_CONFIG` で指定できます。
現在のシェルには `zns` で反映できますが、読み込み済みプラグインは再初期化しません。
追加した補完登録と fnm で選択中の Node.js も保持します。
補完・プラグインの変更や alias・関数・オプションの削除後は `exec zsh` で起動し直してください。

### PC 固有のカスタマイズ

`setup.sh install`・`update`・`--extract-package` は、次のファイルがなければ
同名の `.template` から作成します。日本語の説明とコメントアウトした設定例が入り、
初期状態では何も変更しません。使いたい例のコメントを外し、この PC の値に変更してください。
編集するのは `.template` ではなく、次のローカルファイルです。

| ファイル（リポジトリ直下） | 記入する設定 | 読み込み順 |
|---|---|---|
| `_zshrc.env.local` | `http_proxy`・`https_proxy`・`no_proxy`、PATH など | 共通 PATH 設定後、fnm などの初期化前 |
| `_zshrc.local` | 特殊なビルド用 alias・関数・対話用設定など | 共通設定の最後。同名の定義を上書きできる |

標準の配置なら、`~/.config/zsh/_zshrc.env.local` と `~/.config/zsh/_zshrc.local` です。
`~/.zshrc` の symlink をたどった `_zshrc` の配置先から読むため、別の場所へ clone しても使えます。
Git 管理するのはテンプレートだけです。ローカルファイルは `.gitignore` で除外するので、
カスタマイズしても `git pull` と競合しません。セットアップを再実行しても編集済みの内容は保持します。
テンプレートを更新しても既存のローカルファイルへ自動反映せず、必要な例だけ手動で取り込みます。

`zns` で両方を読み直します。alias・関数の削除後は `exec zsh` で起動し直してください。
export した環境変数は行の削除や `exec zsh` だけでは解除されないため、proxy の解除時は
現在のシェルでも該当変数を `unset` してください。

通常の `zsh -c` は `.zshrc` を読みません。非対話シェルから明示的に `.zshrc` を source した場合は
`_zshrc.env.local` だけ読み込みます。ここには環境変数と PATH の設定を置き、対話操作や出力は行いません。
fnm がある場合、選択中の Node.js の PATH はローカルの PATH 設定より前に追加されます。
ローカルファイルがなければ読み飛ばします。読み込みが失敗の終了状態で戻った場合は警告して共通設定を継続します。
条件付き設定は、末尾が偽の終了状態にならないよう `if 条件; then 設定; fi` で記述してください。

ローカル設定はオフライン配布の依存物アーカイブに含めず、`uninstall` でも削除しません。
別 PC へ移す場合は個別に管理してください。Git の追跡対象ではないため、`git clean -fdX`・`-fdx` の削除対象になります。

### 共通設定とツールの更新

ツールの更新は次のとおりです。

```sh
cd "$HOME/.config/zsh"
git pull --ff-only
bash setup.sh update
exec zsh
```

`update` は Oh My Zsh・fzf・fzf-tab・Starship・zoxide を公式の最新版へ更新します。
fzf-tab の配置先は `${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/fzf-tab` です。
依存リポジトリに未コミット変更がある場合、変更を確認できない場合、取得元が異なる場合は停止します。
途中で失敗した場合、先に更新したツールは元へ戻りません。

検証には bats-core 1.5 以上と Python 3.9 以上（TTY 付き検査とオフライン展開用）を使います。

```sh
sudo apt install bats python3
cd "$HOME/.config/zsh"
bats test
```

変更時の規約は [AGENTS.md](AGENTS.md)、エージェント設定は [.codex/README.md](.codex/README.md) にあります。

## アンインストール

```sh
cd "$HOME/.config/zsh"
bash setup.sh uninstall
```

リンクと使用中のコンパイル結果を削除し、退避した設定を復元します。
リンク先が変更されている場合は、安全のため処理を中止します。
導入済みのツール・リポジトリ・ローカル設定・キャッシュ・履歴・ログインシェルは残ります。
