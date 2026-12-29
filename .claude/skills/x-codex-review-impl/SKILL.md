---
name: x-codex-review-impl
description: タスク worktree の未コミット変更とブランチ差分を外部レビューする。実装レビュー依頼や x-ship の最終承認に使う。
allowed-tools: Bash, Read, Write, Grep, Glob
---

## 対象

タスク worktree のルートで実行する。main 上では実行しない。

- `step`（既定）は作業途中の確認。承認記録は作らない。
- `final` は [x-ship](../x-ship/SKILL.md) 用。先に [承認手順](references/final-approval.md) に従い、
  clean な状態でブランチ・ベース・HEAD を記録し、前回の承認を失効させる。

## レビュー

1. ベースは `origin/main`、なければ `main` とする。`git merge-base --is-ancestor "$BASE" HEAD` が失敗した場合、
   step ではベース未統合を明記し、final は統合・再検証まで進めない。
2. `d=$(mktemp -d /tmp/x-impl-XXXXXXXX)` で今回専用の場所を作り、次の材料を集める。
   - `git status --porcelain`、`git diff HEAD`、今回追加した未追跡ファイルの内容
   - `git diff --name-status "$BASE"...HEAD`、`git diff "$BASE"...HEAD`、両端の SHA、
     `git rev-list --left-right --count "$BASE"...HEAD` と祖先判定結果
   - ユーザーの要求・制約と検証結果、未検証事項。両範囲に差分がなければ終了する。
3. `$d/prompt.txt` に材料または絶対パスを記載する。[AGENTS.md](../../../AGENTS.md) の該当規約、
   実装・テスト・文書を照合し、要件漏れ、退行、検証不足を根拠と範囲（UNCOMMITTED / BRANCH / BOTH）付きで
   指摘するよう依頼する。最終行は `VERDICT: APPROVED` または `VERDICT: REVISE` と指定する。
4. 次のラッパーで read-only レビューを実行する。別シェルでは `d` に同じ絶対パスを設定する。

```bash
bash .claude/scripts/codex-review.sh "$d/prompt.txt" "$d/reply.md" "$d/session.txt"
```

終了コード 0、新しい非空の回答、有効なセッション ID、指定形式の判定を確認する。
失敗・不明な判定は承認扱いにしない。利用上限・レート制限・認証失敗時は自動再試行しない。

## 判定後

- レビューだけの依頼では実装や index を変更せず、結果を報告する。
- 修正まで依頼済みで REVISE なら、指摘を修正・再検証する。final は修正をコミットし、新しい HEAD で承認手順を繰り返す。
  材料を更新して第 3 引数を `--resume "$(cat "$d/session.txt")"` に置き換える。
  既出指摘の解決を優先し、新規指摘は具体的な根拠のある High / Critical に限る。初回を含め最大 3 回とする。
- final の APPROVED は承認手順どおり記録する。範囲、判定、主な指摘と対応、検証結果、残るリスクを伝える。
  再レビューやマージで使い終えた一時ファイルは削除する。
