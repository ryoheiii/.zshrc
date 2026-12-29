<!-- -*- gfm -*- -->

# zsh 設定

WSL2 / Ubuntu・zsh 5.9 で動作確認した個人用設定です。
Oh My Zsh に Starship・fzf・fzf-tab・zoxide を組み合わせ、履歴検索、補完、入力候補、構文色分け、Git の状態表示を使えます。
専用フォントやプラグインマネージャーは不要です。起動時の取得・自動更新は行いません。

[操作リファレンス](docs/usage.md) · [ツールの導入先と追加設定](docs/tools.md) · [オフラインでの移行](#オフラインでの移行)

## セットアップ

Ubuntu / WSL でインターネットに接続し、一般ユーザーで実行します。
`ZDOTDIR` は未設定か `$HOME` にしてください。既に clone 済みなら `git clone` の行を省きます。

```sh
sudo apt update
sudo apt install zsh git bash coreutils curl tar gzip ca-certificates
git clone https://github.com/ryoheiii/.zshrc.git "$HOME/.config/zsh"
cd "$HOME/.config/zsh" && bash setup.sh install && exec zsh
```

`install` はツールを導入し、既存の `~/.zshrc` と `~/.zshrc.zwc` を `~/.zshrc.zsh-config-backup/` に退避します。
新しい `~/.zshrc` は [_zshrc](_zshrc) へのリンクです。設定の追記は不要です。
取得に失敗しても元の設定は残り、再実行しても退避内容は上書きしません。

ログインシェルも変更したい場合は `chsh -s "$(command -v zsh)"` を実行してログインし直します。
言語と端末設定は OS から引き継ぎます。日本語ロケールの生成は任意です。

## 使い方

| 操作 | 内容 |
|---|---|
| Tab | 候補を検索して Enter で採用。Esc でキャンセル。fzf-tab がなければ標準の補完メニュー |
| ↑ / ↓、Ctrl+p / Ctrl+n | 入力した先頭文字に一致する履歴を検索。空なら通常の履歴移動。Shift は不要 |
| Ctrl+R | fzf で履歴を絞り込み検索。fzf がなければ標準の履歴検索 |
| Ctrl+T / Alt+C | ファイルのパスを挿入 / ディレクトリを検索して移動（fzf） |
| 行末で → | 薄く表示された入力候補を採用（autosuggestions） |
| `z 名前` / `zi` | 訪問したディレクトリへ移動 / 候補を検索して移動 |
| `up` / `up src` | 親へ / 現在地を含め最寄りの `src` ディレクトリへ移動 |
| `ll` / `lla` | 詳細一覧 / 隠しファイルも含む詳細一覧 |
| `gst` / `gd` / `gco` | `git status` / `git diff` / `git checkout` |
| `zns` | 現在のシェルへ設定を再読み込み |

ディレクトリ名だけでも移動できます。履歴は `~/.zsh_history` に最大 10,000 件保存し、シェル間で共有します。
キー操作は emacs 形式です。Oh My Zsh がない場合も移動・履歴の基本設定は有効で、↑ / ↓ と Ctrl+p / Ctrl+n は通常の履歴移動になります。

行編集できる端末では Starship が現在地・Git の状態・失敗時の終了コードを表示します。
Starship が使えない場合も現在地を表示し、記号の色で成否を示します。`TERM=dumb` では装飾を省きます。
[操作リファレンス](docs/usage.md) に、ほかのキー操作や短縮コマンド、端末の表示、VS Code と WSL の設定をまとめています。

## 設定の変更

共通設定は [_zshrc](_zshrc)、プロンプトの表示は [starship.toml](starship.toml) で管理します。
別のプロンプト設定は `STARSHIP_CONFIG` で指定できます。Emacs と Node.js は[追加ツールの導入](docs/tools.md)を参照してください。

### PC 固有のカスタマイズ

`install`・`update`・`--extract-package` は、未作成のローカルファイルを同名の `.template` から用意します。
下表のファイルで必要な例のコメントを外し、この PC の値に変更してください。初期状態では何も変更しません。

| ファイル（リポジトリ直下） | 記入する設定 | 読み込み順 |
|---|---|---|
| `_zshrc.env.local` | `http_proxy`・`https_proxy`・`no_proxy`、PATH など | 共通 PATH 設定後、fnm などの初期化前 |
| `_zshrc.local` | 特殊なビルド用 alias・関数・対話用設定など | 共通設定の最後。同名の定義を上書きできる |

`~/.zshrc` のリンクをたどった `_zshrc` と同じディレクトリ（標準は `~/.config/zsh/`）に置きます。
セットアップの再実行やテンプレートの更新で既存の設定は上書きしません。
ローカルファイルは Git 管理外で、オフライン配布用アーカイブにも含みません。
`git clean -fdX`・`git clean -fdx` では削除されるため、必要に応じて個別にバックアップしてください。

通常の `zsh -c` は `.zshrc` を読みません。非対話シェルから明示的に source した場合、
ローカル設定は `_zshrc.env.local` だけを読みます。ここでは対話操作や出力を避けます。
fnm がある場合は選択中の Node.js の PATH がローカル設定より優先されます。

ローカルファイルがなければ読み飛ばし、読み込みが失敗の終了状態を返したら警告して共通設定を続けます。
条件付き設定は末尾が偽の終了状態にならないよう `if 条件; then 設定; fi` で記述してください。

### 変更の反映

- `zns` で共通設定と両ローカルファイルを読み直します。追加した補完登録と fnm で選択中の Node.js は保持します。
- 補完・プラグイン・ツールの変更後や alias・関数・オプションの削除後は `exec zsh` で起動し直します。
- export した環境変数は行の削除や `exec zsh` だけでは解除されません。proxy の解除などには `unset` を使います。

## 共通設定とツールの更新

```sh
cd "$HOME/.config/zsh" && git pull --ff-only && bash setup.sh update && exec zsh
```

`git pull` はこの設定リポジトリを、`update` は依存ツールを更新します。
Oh My Zsh・fzf・fzf-tab は公式の `origin` と `master` ブランチを使います。
別ブランチや detached HEAD、未コミット変更、取得元の相違、作業状態の確認失敗があれば停止します。
エラーに示された依存リポジトリで `git status` を確認します。別ブランチや detached HEAD の場合は、
手元の作業を保存した上で `master` に戻し、更新を再実行してください。
途中で失敗しても先に更新したツールは元に戻りません。

## オフラインでの移行

通常のセットアップを済ませた PC から、同じ OS・CPU アーキテクチャで共有ライブラリに互換性がある PC へ移します。
梱包・展開の両方で Python 3.9 以上が必要です。`ZSH` と `ZSH_CUSTOM` は未設定か標準配置にしてください。

### 配布元で梱包

```sh
sudo apt install python3
cd "$HOME/.config/zsh" && bash setup.sh --packing-package
```

`package.tar.gz` に Oh My Zsh（同梱プラグインを含む）、fzf、fzf-tab、Starship、zoxide を保存します。
tar のヘッダーには配布元のユーザー名・グループ名を記録せず、所有者とグループの ID は 0 に揃えます。
Git のローカル設定・hooks・未追跡ファイル、独自の custom 設定、シェル履歴、キャッシュ、資格情報、
任意の Emacs・fnm・Node.js も含めません。

依存リポジトリの追跡ファイルに未コミット変更がある場合や、変更を確認できない場合は停止します。
HEAD とローカルの `master` が取得済みの `origin/master` と一致することも確認します。
圧縮に失敗しても既存のアーカイブは保持します。

### 移行先で展開

**自分で作成した信頼できるアーカイブだけを使ってください。** 展開時に同梱バイナリを実行して動作を確認します。
移行先の `~/.config/zsh/` に `package.tar.gz` と以下の 5 ファイルを置きます。

- `setup.sh`、`_zshrc`、`starship.toml`
- `_zshrc.env.local.template`、`_zshrc.local.template`

設定は Git で取得しても構いません。手動でコピーする場合は、PC 固有の設定が混ざらないよう対象ファイルだけを選びます。
独自の `STARSHIP_CONFIG` は別途移行してください。OS パッケージは事前に用意します。

```sh
sudo apt install zsh git bash coreutils tar gzip python3
cd "$HOME/.config/zsh" && bash setup.sh --extract-package && exec zsh
```

`--extract-package` は通信せず依存物を配置し、`install` と同じく設定を退避してリンクを作ります。追加の `install` は不要です。
梱包は `-p`、展開は `-x` とも書けます。どちらも `bash setup.sh -x /path/to/package.tar.gz` のようにパスを指定できます。
展開先の外へ向くパス・リンク、形式不一致、不足ファイル、バイナリの実行失敗は配置前に拒否します。

既存のツールは `~/.zsh-package-backup.XXXXXX/` に退避し、配置途中の失敗時は復元します。
復元に失敗した場合は、戻せなかった旧ツールと `restore-map.txt` が退避先に残ります。
成功後も退避先は残り、`restore-map.txt` で元の配置先を確認できます。独自の custom 設定は
自動統合しないため、必要なら退避先から移行してください。動作確認後に不要な退避先を手動で削除できます。
`uninstall` は設定リンクの復元だけを行い、ツールの版は戻しません。
通信できる環境では、展開した依存物も `bash setup.sh update` で更新できます。

## 回帰テスト

通常のセットアップ後、Git で取得したリポジトリのルートで実行します。
bats-core 1.5 以上と Python 3.9 以上が必要です。Oh My Zsh の Git 補完や alias を検査し、
fzf・fzf-tab・Starship・zoxide がない場合は対応する一部のテストをスキップします。

```sh
sudo apt install bats python3
cd "$HOME/.config/zsh" && bats test
```

変更時の規約は [AGENTS.md](AGENTS.md)、エージェント設定は [.codex/README.md](.codex/README.md) にあります。

## アンインストール

```sh
cd "$HOME/.config/zsh" && bash setup.sh uninstall
```

`~/.zshrc` と `~/.zshrc.zwc` を導入前の状態に戻します。新しいシェルで確認してください。
導入済みのツール・リポジトリ・ローカル設定・キャッシュ・履歴・ログインシェルは残ります。

リンク先の変更、退避先の権限不足、退避した設定以外のファイルを検出した場合は、復元前に停止します。
復元途中に失敗した場合は導入中の状態に戻します。原因を解消してから `bash setup.sh uninstall` を再実行してください。
巻き戻しにも失敗した場合は、退避先とその中の `current/` に残ったファイルを削除せず確認してください。
