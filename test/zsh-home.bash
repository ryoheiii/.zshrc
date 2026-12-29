# 実際のツールを使い、履歴・キャッシュ・fnm のリンクは各テスト内に閉じ込める。
load setup-tools

setup_zsh_home() {
    prepare_configuration_repo
    ZSHRC="$SOURCE_FILE"
    export ZDOTDIR="$BATS_TEST_TMPDIR"
    ln -s "$ZSHRC" "$ZDOTDIR/.zshrc"

    # HOME を切り替える前に通常の導入先を確保し、個人の custom/*.zsh は読み込まない。
    export PATH="$HOME/.local/share/fnm:$HOME/.fzf/bin:$HOME/.local/bin:$PATH"
    export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
    local fzf_tab="${ZSH_CUSTOM:-$ZSH/custom}/plugins/fzf-tab"
    export ZSH_CUSTOM="$ZDOTDIR/custom"
    mkdir -p "$ZSH_CUSTOM/plugins"
    if [[ -d $fzf_tab ]]; then
        ln -s "$fzf_tab" "$ZSH_CUSTOM/plugins/fzf-tab"
    fi

    export HOME="$ZDOTDIR/home"
    export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
    export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"
    export XDG_RUNTIME_DIR="$ZDOTDIR/runtime"
    mkdir -m 700 "$HOME" "$XDG_RUNTIME_DIR"
    export FNM_DIR="$XDG_DATA_HOME/fnm"
    unset HISTFILE FNM_MULTISHELL_PATH _ZO_DATA_DIR ZOXIDE_CMD_OVERRIDE STARSHIP_CONFIG STARSHIP_CACHE
    unset FZF_DEFAULT_OPTS FZF_DEFAULT_OPTS_FILE
}
