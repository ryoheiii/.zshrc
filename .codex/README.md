# Codex の設定と共有スキル

共通規約は [AGENTS.md](../AGENTS.md) にある。`.codex/skills` は `../.claude/skills` への symlink。
両エージェントで使えるよう、編集はリンク先の正本だけに行う。

| スキル | 使うとき |
|---|---|
| [x-codex-review-impl](../.claude/skills/x-codex-review-impl/SKILL.md) | 差分の外部レビュー。`step` は途中確認、`final` はマージ前の承認 |
| [x-ship](../.claude/skills/x-ship/SKILL.md) | worktree の検証・最終レビューから PR または fast-forward での反映・後片付けまで |

[レビュー用スクリプト](../.claude/scripts/codex-review.sh) は `codex exec` を read-only で実行する。
モデルと推論の強度はユーザー設定を使い、必要なら `CODEX_REVIEW_MODEL` と `CODEX_REVIEW_EFFORT` で指定する。
一時ファイルは `/tmp`、最終承認とマージの記録はタスク worktree の Git 管理ディレクトリに置く。

## 権限

[config.toml](config.toml) は信頼済みチェックアウトで `approval_policy = "never"` と
`sandbox_mode = "danger-full-access"` を指定する。承認プロンプトとファイル・ネットワークの制限を無効にする。
この 2 値の変更はユーザーの明示依頼時に限る。承認付きに戻す値は `"on-request"` と `"workspace-write"`。
変更は新しいセッションで確認する。CLI オプションや管理ポリシーが優先される場合がある。

マシン固有の信頼設定・書き込み先・モデルは `~/.codex/config.toml` で管理する。
詳細は [Codex の設定](https://learn.chatgpt.com/docs/config-file/config-basic) と
[サンドボックス](https://learn.chatgpt.com/docs/sandboxing) を参照する。
