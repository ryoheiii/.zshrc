# zsh 設定の作業規約

全エージェント共通の正本。固有設定より先に読み、矛盾する場合は安全側を優先する。
コメント・文書・完了報告は日本語で書く。

## 作業開始

- `git status --porcelain` と差分を控える。既存の変更を上書き・破棄・整形しない。
- 依頼範囲を調査・変更し、失敗は原因を切り分けて修正・再検証する。
  調査で解消できない重要な仕様判断、範囲拡大、未承認の破壊的操作・外部公開は事前に確認する。
- 秘密情報・資格情報・個人情報は出力・ログ記録・コミットしない。発見時は場所と対処方針だけを伝える。
- `~/.zshrc` はメインの `_zshrc` への symlink。新しいシェルに即反映される。
  検証で実環境を変更しない。現在のシェルでの `zns` はユーザーに任せる。

## zsh 設定の規約

- 共通設定は [_zshrc](_zshrc)、プロンプトの表示は [starship.toml](starship.toml) に置く。
  既存の節の順序を保ち、同じ分類の設定をまとめ、直前の日本語コメントに目的を書く。
- 環境変数と PATH は非対話ガード `[[ -o interactive ]] || return 0` の前に置く。
  `typeset -gU path PATH` は `__zshrc_has` の直後、最初の PATH 変更より前に置く。
  標準外の導入先は「カスタムインストール先」にまとめ、パスには `$HOME` を使う。
- 未導入のツールは読み飛ばす。コマンドは Windows ドライブを探さない `__zshrc_has`、
  ファイル・ディレクトリは `[ -f ]`・`[ -s ]`・`[ -d ]` で調べる。
  source が正常終了するようガードは `if …; then … fi` で書く。
- OS 分岐は該当の節の `case ${OSTYPE}`、WSL 固有の処理は「その他」の `### WSL` 内に置く。
  呼び出し元の umask・ロケール・端末設定を保つ。alias・関数・キーの変更時は依存する定義も確認する。
- [PC 固有の設定](README.md#pc-固有のカスタマイズ)はリンク解決後の配置先から所定の順序で読む。
  失敗時は警告して続行する。[setup.sh](setup.sh) では未作成のものだけを無効な例入りのテンプレートから用意する。

## Git 運用

- コミット・push は依頼時のみ。小さな変更は `main` へ直接コミットできる。
- マージまでの依頼では `git worktree list` で今回の作業場所を確認する。新規なら `git fetch origin` 後に
  `git worktree add --no-track -b <branch> .claude/worktrees/<name> origin/main` で作り、変更前のテスト結果を控える。
- 今回の変更だけをファイル名指定でステージする。開始時に変更・追加済みのファイルは自分も編集した場合を含め、
  ステージせず扱いを確認する。`git add -A`・`git add .`・`git commit -a` は使わない。
- 整形とロジック変更を分け、論理単位で `type(scope): 日本語の要約` を使う。scope は任意。
  type は feat / fix / docs / style / refactor / chore。`Co-Authored-By` は付けない。
- 明示指示のない rebase・squash・履歴改変・強制 push・`git branch -D` は行わない。
- [x-ship](.claude/skills/x-ship/SKILL.md) の最終レビュー後、PR 指定時は PR 経由、それ以外は fast-forward で
  `main` に反映する。メインの未コミット変更を保ち、反映確認後に今回の worktree とブランチを削除する。

## 検証と完了条件

- 設定・セットアップ・テンプレート・テストの変更はルートで [`bats test`](README.md#回帰テスト) を実行し、
  全件の成否とスキップを確認する。`setup.sh` は `bash -n setup.sh` も実行する。
- [セットアップ用](test/setup-tools.bash)・[zsh 用](test/zsh-home.bash) の一時コピーを使い、実際のローカル設定に触れない。
  Bats がない場合も、空の一時ディレクトリを HOME と ZDOTDIR に指定し、コピーした `_zshrc` に `.zshrc` をリンクする。
  `zsh -n _zshrc`、非対話での明示的な source、`zsh -i -c 'alias zns >/dev/null && zns'` の終了状態と標準エラーを確認する。
- 動作や手順が変われば [README.md](README.md)・[操作](docs/usage.md)・[導入](docs/tools.md) の該当箇所を更新する。
  文書やエージェント設定だけなら参照・コマンド・記述の整合性を検証し、変更した JSON・TOML はパースする。
- 終了時は `git status --porcelain` と `git diff` を開始時と比較し、自分の一時物だけを片付ける。
  並行変更は戻さずファイル名を伝える。検証結果、README への影響、未検証事項と理由を報告し、未確認の動作を完了扱いにしない。

## エージェント設定

[CLAUDE.md](CLAUDE.md) は本書を import する。Codex の設定と共有スキルは [.codex/README.md](.codex/README.md) を参照する。
規約を複製せず、スキルは明示時または必要時だけ使う。外部レビューは [専用スクリプト](.claude/scripts/codex-review.sh)
を通して read-only で実行し、成果物はコミットしない。
