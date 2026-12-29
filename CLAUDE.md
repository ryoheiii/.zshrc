@AGENTS.md

# Claude Code 固有の手順

- 仕様・設計の判断や影響範囲の調査が必要なら計画モードを使う。局所的な修正は直接進める。
- 共有の権限とコミット属性は [.claude/settings.json](.claude/settings.json) に置く。
  自動追加された権限はコミット前に確認し、PC 固有の設定は Git 管理外の `.claude/settings.local.json`、
  個人用の指示は `CLAUDE.local.md` に置く。
- サブエージェントのモデルは明示する。設計・レビュー・検証は `opus`、機械的な照合・整形は `sonnet` を使う。
  親の会話が必要なときだけ `fork` を使う。
- worktree は `EnterWorktree` で作成する。外部レビューは `run_in_background: true` で起動して通知を待つ。
  `/x-codex-review-impl final` の開始前に `ExitWorktree` の `keep` で戻り、
  [x-ship の手順](.claude/skills/x-ship/SKILL.md) に従って対象の worktree で承認・マージ・後片付けを行う。
