---
name: x-ship
description: マージまでの依頼で、検証・最終レビュー後に PR または fast-forward で main へ反映し、後片付けする。
allowed-tools: Bash, Read, Grep, Glob, Edit, Write, Skill, ExitWorktree
disable-model-invocation: true
---

## 前提とルール

- [AGENTS.md](../../../AGENTS.md) の「Git 運用」「検証と完了条件」に従い、タスク worktree で実行する。
  PR 指定時は GitHub でマージし、それ以外はローカルで fast-forward する。
  `--no-push` はローカルマージと後片付けまでに限り、リモートへの変更は行わない。
- Claude Code の EnterWorktree では `git -C` と `$(git …)` が制限される。final の前に
  ExitWorktree（`keep`）で戻り、以後は対象の worktree に移動して各 Bash ブロックを実行する。

## 1. コミットと検証

- `git branch --show-current` が空または main なら停止する。
- 再開時は先に `git rev-parse --absolute-git-dir` 配下の `ship-state` と対象 PR の状態を確認する。
  ローカルマージ済みなら clean かつ main が記録と一致する場合だけ push から再開する。
  PR は同一ブランチのものを再利用し、マージ済みなら反映と後片付けを確認する。
- `git status --porcelain --ignored` で生成物を確認し、今回の変更だけをコミットする。
  `git log --oneline main..HEAD` で範囲を確認する。対象がなければ終了する。
- [検証と完了条件](../../../AGENTS.md#検証と完了条件) に従い、失敗したら修正・コミットして再検証する。

## 2. 最終レビュー

次の照合に失敗したら [x-codex-review-impl](../x-codex-review-impl/SKILL.md) の `final` を実施して再照合する。
承認済みの HEAD だけを反映する。ベースが進んでいたら取り込み、検証と final をやり直す。

```bash
set -eu
CURRENT_BRANCH="$(git branch --show-current)"
CURRENT_HEAD="$(git rev-parse HEAD)"
CURRENT_STATUS="$(git status --porcelain)"
case "$CURRENT_BRANCH" in main|'') exit 2;; esac
test -z "$CURRENT_STATUS"
BRANCH_SAFE="$(printf '%s' "$CURRENT_BRANCH" | tr '/' '-')"
RECORD="$(git rev-parse --path-format=absolute --git-path "review-state/final-approval-${BRANCH_SAFE}")"
if [ -f "$RECORD" ] && [ "$(cat "$RECORD")" = "$CURRENT_HEAD" ]; then
  echo "final review gate: APPROVED $CURRENT_HEAD"
else
  echo "final review gate: MISSING_OR_STALE"
  exit 1
fi
```

## 3. PR 指定時

1. 直前に上の照合を行い、確認した SHA をタスクブランチへ push する。PR は `main` 宛てに作成し、
   変更点と検証結果を記載する。ローカルのマージと main への直接 push は省く。
2. PR の head が承認済み SHA、base が検証した `origin/main` と一致し、必要なチェック・レビューを通ったことを確認する。
   GitHub のマージ操作に承認済み head SHA を指定し、履歴を保つマージコミット方式を使う。
3. マージ後、`PR_HEAD` に承認済み SHA、`PR_MERGE` に GitHub が返したマージコミットの SHA を渡す。
   メインチェックアウトが別ブランチや detached HEAD の場合は切り替えずに停止する。

```bash
set -eu
MAIN_ROOT="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
git fetch origin main
git merge-base --is-ancestor "$PR_HEAD" "$PR_MERGE"
test "$(git rev-parse origin/main)" = "$PR_MERGE"
DIRTY_BEFORE="$(git -C "$MAIN_ROOT" status --porcelain)"
test "$(git -C "$MAIN_ROOT" branch --show-current)" = main
git -C "$MAIN_ROOT" merge --ff-only "$PR_MERGE"
test "$(git -C "$MAIN_ROOT" rev-parse main)" = "$PR_MERGE"
DIRTY_AFTER="$(git -C "$MAIN_ROOT" status --porcelain)"
test "$DIRTY_AFTER" = "$DIRTY_BEFORE"
```

今回作成したリモートブランチが残っていれば、先端が承認済み SHA のままか確認して削除する。
「5. 後片付け」に進む。PR 経由では `ship-state` を使わない。

## 4. ローカルマージ時

`--no-push` の場合だけ `SHIP_PUSH=no` を指定する。メインの作業中のファイルと重なる場合は停止する。

```bash
set -eu
SHIP_PUSH="${SHIP_PUSH:-yes}"
case "$SHIP_PUSH" in yes|no) ;; *) exit 2;; esac
MAIN_ROOT="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
TASK_BRANCH="$(git branch --show-current)"
TASK_WORKTREE="$(git rev-parse --show-toplevel)"
case "$TASK_BRANCH" in main|'') echo "停止: タスク worktree が必要です" >&2; exit 2;; esac
test "$TASK_WORKTREE" != "$MAIN_ROOT"
SHIP_STATE="$(git rev-parse --absolute-git-dir)/ship-state"
BRANCH_SAFE="$(printf '%s' "$TASK_BRANCH" | tr '/' '-')"
RECORD="$(git rev-parse --path-format=absolute --git-path "review-state/final-approval-${BRANCH_SAFE}")"
APPROVED_HEAD="$(cat "$RECORD")"
test "$(git rev-parse HEAD)" = "$APPROVED_HEAD"
test "$(git -C "$MAIN_ROOT" branch --show-current)" = main
# メインチェックアウトの未コミット変更（ユーザーの作業中の _zshrc など）は保持する。
DIRTY_BEFORE="$(git -C "$MAIN_ROOT" status --porcelain)"
git -C "$MAIN_ROOT" pull --ff-only origin main
MAIN_HEAD="$(git -C "$MAIN_ROOT" rev-parse HEAD)"
# このステップより前に main が更新されていた場合も検出する。
git merge-base --is-ancestor "$MAIN_HEAD" "$APPROVED_HEAD"
# マージが書き換えるファイルに未コミット変更があれば、git が拒否する前に止める。
# rename は元と先の両方を照合する。見逃しても git 自身が上書きを拒否する。
if [ -n "$DIRTY_BEFORE" ] && git diff --name-only --no-renames "$MAIN_HEAD" "$APPROVED_HEAD" |
   grep -Fx -f <(printf '%s\n' "$DIRTY_BEFORE" | cut -c4- | sed 's/ -> /\n/'); then
  echo "停止: 上記のファイルはメインチェックアウトに未コミット変更があります" >&2
  exit 1
fi
# レビュー後の変更を検出し、ブランチが動いても承認済みのコミットだけを取り込む。
TASK_STATUS="$(git status --porcelain)"
test -z "$TASK_STATUS"
test "$(git branch --show-current)" = "$TASK_BRANCH"
test "$(git rev-parse HEAD)" = "$APPROVED_HEAD"
test "$(cat "$RECORD")" = "$APPROVED_HEAD"
test "$(git -C "$MAIN_ROOT" branch --show-current)" = main
git -C "$MAIN_ROOT" merge --ff-only "$APPROVED_HEAD"
MERGE_SHA="$(git -C "$MAIN_ROOT" rev-parse HEAD)"
test "$MERGE_SHA" = "$APPROVED_HEAD"
DIRTY_AFTER="$(git -C "$MAIN_ROOT" status --porcelain)"
test "$DIRTY_AFTER" = "$DIRTY_BEFORE"
umask 077
printf 'MAIN_ROOT=%q\nTASK_BRANCH=%q\nTASK_WORKTREE=%q\nMERGE_SHA=%q\nSHIP_PUSH=%q\n' \
  "$MAIN_ROOT" "$TASK_BRANCH" "$TASK_WORKTREE" "$MERGE_SHA" "$SHIP_PUSH" > "$SHIP_STATE.tmp"
mv -f "$SHIP_STATE.tmp" "$SHIP_STATE"
echo "merged: $MERGE_SHA"
```

### push

```bash
set -eu
SHIP_STATE="$(git rev-parse --absolute-git-dir)/ship-state"
test -r "$SHIP_STATE"
# マージ時に %q で保存した、このタスク専用の状態だけを読み込む。
source "$SHIP_STATE"
test "$(git branch --show-current)" = "$TASK_BRANCH"
test "$(git rev-parse --show-toplevel)" = "$TASK_WORKTREE"
test "$(git -C "$MAIN_ROOT" rev-parse HEAD)" = "$MERGE_SHA"
if [ "$SHIP_PUSH" = no ]; then exit 0; fi
git -C "$MAIN_ROOT" push origin "$MERGE_SHA:refs/heads/main"
test "$(git -C "$MAIN_ROOT" rev-parse origin/main)" = "$MERGE_SHA"
```

## 5. 後片付け

PR 経由では下のブロックに `PR_HEAD`（承認済み SHA）、`TASK_BRANCH`・`TASK_WORKTREE`（レビューしたブランチと絶対パス）、
`MAIN_ROOT`（メインチェックアウトの絶対パス）を渡す。ローカルマージ時は `PR_HEAD` を指定しない。

```bash
set -eu
if [ -n "${PR_HEAD:-}" ]; then
  MERGE_SHA="$PR_HEAD"
  test "$MAIN_ROOT" = "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
  test "$TASK_WORKTREE" != "$MAIN_ROOT"
  git merge-base --is-ancestor "$PR_HEAD" origin/main
else
  SHIP_STATE="$(git rev-parse --absolute-git-dir)/ship-state"
  test -r "$SHIP_STATE"
  source "$SHIP_STATE"
fi
case "$TASK_BRANCH" in main|'') exit 2;; esac
test "$(git branch --show-current)" = "$TASK_BRANCH"
test "$(git rev-parse --show-toplevel)" = "$TASK_WORKTREE"
test "$(git rev-parse HEAD)" = "$MERGE_SHA"
git merge-base --is-ancestor "$TASK_BRANCH" main
# 無視対象のローカル設定や成果物も worktree と一緒に消えるため、残っていれば保護する。
REMAINING="$(git status --porcelain --ignored --untracked-files=all)"
if [ -n "$REMAINING" ]; then
  echo "停止: worktree に変更または管理外ファイルが残っています。" >&2
  exit 1
fi
cd "$MAIN_ROOT"
git worktree remove "$TASK_WORKTREE"
# -d は upstream を優先する。main への取り込み確認済みの対象だけ解除する。
if [ -n "$(git for-each-ref --format='%(upstream)' "refs/heads/$TASK_BRANCH")" ]; then
  git branch --unset-upstream "$TASK_BRANCH"
fi
git branch -d "$TASK_BRANCH"
```

自分の一時物とレビュー用一時ディレクトリだけを片付ける。ユーザーのファイルが残る場合は保持して報告する。
最後にマージ先の SHA、PR（作成時）、取り込んだ変更、検証・承認・push の結果、削除対象と残件を伝える。
