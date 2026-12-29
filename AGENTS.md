# zsh 設定の作業規約

全エージェント共通の正本。固有設定より先に読み、矛盾する場合は安全側を優先する。
コメント・文書・完了報告は日本語で書く。

## 作業開始

- `git status --porcelain` と差分を控える。既存の変更を上書き・破棄・整形しない。
- 依頼に必要な箇所だけ調査・変更・検証する。失敗は原因を切り分け、修正して再検証する。
  調査で解消できない重要な仕様判断、範囲拡大、未承認の破壊的操作・外部公開は事前に確認する。
- 秘密情報・資格情報・個人情報は出力・ログ記録・コミットしない。見つけたら場所と対処方針だけを伝える。
- `~/.zshrc` はメインの `_zshrc` への symlink。保存直後から新しいシェルに影響する。
  実環境へのインストールや設定の差し替えは行わず、現在のシェルでの `zns` はユーザーに任せる。

## zsh 設定の規約

- 共通設定は [_zshrc](_zshrc)、プロンプトの表示は [starship.toml](starship.toml) に置く。
  既存の節の順序を守り、同じ分類の設定をまとめ、設定直前の日本語コメントに目的を書く。
- 環境変数と PATH は `[[ -o interactive ]] || return 0` の前に置く。
  非対話シェルから明示的に source した場合はここまでで正常終了する。alias・関数・オプションは対話用。
- `typeset -gU path PATH` は `__zshrc_has` の直後、最初の PATH 変更より前に置く。
  標準外の導入先は「カスタムインストール先」にまとめる。パスには `$HOME` を使う。
- ツールがない環境では何もしない。コマンドは Windows ドライブの探索を省く `__zshrc_has`、
  ファイルやディレクトリは `[ -f ]`・`[ -s ]`・`[ -d ]` で調べる。
  単独の `条件 && 処理` で source を失敗させないよう、ガードは `if …; then … fi` で書く。
- OS 分岐は該当の節の `case ${OSTYPE}`、WSL 固有の処理は「その他」の `### WSL` 内に置く。
  呼び出し元の umask・ロケール・端末設定を保つ。alias・関数・キーの変更時は依存する定義も確認する。
- PC 固有の設定は symlink 解決後の `_zshrc` と同じディレクトリから読む。
  `_zshrc.env.local` は共通 PATH の後、ツール初期化の前、`_zshrc.local` は WSL 設定後の最後に読む。
  読み込みに失敗したら警告し、共通設定を続ける。
- ローカル設定は Git 管理外。説明と無効な例だけを同名の `.template` に置く。
  [setup.sh](setup.sh) の install・update・オフライン展開では未作成のファイルだけを用意する。
- 動作や手順が変われば [README.md](README.md) と [操作](docs/usage.md)・[導入](docs/tools.md) の該当箇所を更新する。

## Git 運用

- コミット・push は依頼時のみ。小さな変更は `main` へ直接コミットできる。
- マージまでの依頼は `git worktree list` とブランチを確認し、今回の worktree があれば再利用する。
  新規なら `git fetch origin` 後に `git worktree add --no-track -b <branch> .claude/worktrees/<name> origin/main` で作成する。
  実装前に対象のテストを実行し、変更前の結果を控える。
- 今回の変更だけをファイル名指定でステージする。開始時に変更・追加済みのファイルは自分も編集した場合を含め、
  ステージせず扱いを確認する。`git add -A`・`git add .`・`git commit -a` は使わない。
- 整形とロジック変更を分け、論理単位で `type(scope): 日本語の要約` を使う。scope は任意。
  type は feat / fix / docs / style / refactor / chore。`Co-Authored-By` は付けない。
- 明示指示のない rebase・squash・履歴改変・強制 push・`git branch -D` は行わない。
  worktree からのマージは [x-ship](.claude/skills/x-ship/SKILL.md) で最終レビュー後に `main` へ fast-forward し、
  push 後に今回の worktree とブランチを削除する。メインの未コミット変更を保つ。

## 検証と完了条件

- `_zshrc`・Starship・セットアップ・テンプレート・テストの変更はルートで `bats test` を実行する
  （bats-core 1.5 以上、Python 3.9 以上）。全件の成否とスキップを確認する。`setup.sh` は `bash -n setup.sh` も実行する。
- テストは [セットアップ用](test/setup-tools.bash)・[zsh 用](test/zsh-home.bash) の一時コピーで行い、
  実際のローカル設定を読み書きしない。Bats がない場合は下の起動検査を行い、未実施の検証を明記する。
- 文書・エージェント設定だけなら参照先・コマンド・記述の整合性を確認する。
  変更した JSON は `jq empty .claude/settings.json`、TOML は Python 3.11 以上の `tomllib` などで読み込む。
- 最後に `git status --porcelain` と `git diff` を開始時と比較し、自分の一時ファイルだけを片付ける。
  意図しない並行変更は戻さずファイル名を伝える。検証結果、README への影響、未検証事項と理由を報告する。
  動作・整合性を確認できなければ完了扱いにしない。

```sh
(
  set -eu
  d=$(mktemp -d)
  trap 'rm -rf -- "$d"' EXIT
  cp _zshrc starship.toml "$d/"
  ln -s _zshrc "$d/.zshrc"
  export HOME="$d" ZDOTDIR="$d" ZSH="$d/no-omz" PATH=/usr/bin:/bin
  zsh -n "$d/_zshrc"
  zsh -df -c 'source "$ZDOTDIR/.zshrc" && (( ! $+aliases[zns] ))' 2>"$d/noninteractive.err"
  zsh -di -c 'alias zns >/dev/null && zns' 2>"$d/interactive.err"
  test ! -s "$d/noninteractive.err" && test ! -s "$d/interactive.err"
)
```

## エージェント設定

[CLAUDE.md](CLAUDE.md) は本書を import する。Codex 固有の設定と共有スキルは
[.codex/README.md](.codex/README.md) を参照する。規約を複製せず、スキルは明示時または必要時だけ使う。
外部レビューは [codex-review.sh](.claude/scripts/codex-review.sh) を通して read-only で実行し、成果物はコミットしない。
