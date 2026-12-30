# One preference shared by the launcher, the interactive shell and Neovim.
_dot_language() {
  emulate -L zsh
  local file=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/language
  local tag=auto first
  [[ -r $file ]] && tag=$(<"$file")
  if [[ $tag != (en|zh-CN) ]]; then
    tag=${LC_ALL:-${LC_MESSAGES:-$LANG}}
    if [[ $OSTYPE == darwin* ]]; then
      first=$(/usr/bin/defaults read -g AppleLanguages 2>/dev/null)
      [[ $first =~ '[(][[:space:]]*"?([a-zA-Z_-]+)' ]] && tag=$match[1]
    fi
  fi
  case ${tag:l} in
    zh|zh[-_]*|zh.*) export DOTFILES_LANGUAGE=zh-CN LANGUAGE=zh_CN:zh LC_MESSAGES=zh_CN.UTF-8 ;;
    *) export DOTFILES_LANGUAGE=en LANGUAGE=en LC_MESSAGES=en_US.UTF-8 ;;
  esac
  # LazyGit on macOS ignores LC_MESSAGES. Keep personal overrides intact.
  local base=${XDG_CONFIG_HOME:-$HOME/.config}/lazygit/config.yml
  local overlay=${file:h}/lazygit-$DOTFILES_LANGUAGE.yml
  if [[ -r $base && ( -z ${LG_CONFIG_FILE:-} || ${LG_CONFIG_FILE:-} == "$base,${file:h}/lazygit-"*.yml ) ]]; then
    if [[ ! -r $overlay ]]; then
      mkdir -p "${file:h}" || return 0
      (setopt noclobber; print -r -- $'gui:\n  language: '"$DOTFILES_LANGUAGE" > "$overlay") 2>/dev/null || :
    fi
    [[ ! -r $overlay ]] || export LG_CONFIG_FILE="$base,$overlay"
  fi
}
_dot_language

_dot_text() {
  if [[ $DOTFILES_LANGUAGE == zh* ]]; then print -r -- "$2"; else print -r -- "$1"; fi
}

# Launch only a locally installed agent, with its own auth and approval settings.
ha() {
  emulate -L zsh
  local agent=$1 name header='Ctrl-I/E  Choose assistant    Enter  Open    Esc  Cancel'
  [[ $DOTFILES_LANGUAGE == zh* ]] && header='Ctrl-I/E  选择助手    Enter  打开    Esc  取消'
  local -a installed
  for name in codex claude pi opencode agy grok muse; do
    (( $+commands[$name] )) && installed+=($name)
  done
  if (( ! $#installed )); then
    [[ $DOTFILES_LANGUAGE == en ]] && { print -u2 'Install Codex or Claude Code, then choose a model in Magpie.'; return 1; }
    print -u2 '请先安装 Codex 或 Claude Code，再在 Magpie 中选择模型。'
    return 1
  fi
  if [[ -z $agent ]]; then
    (( $+commands[fzf] )) || { _dot_text 'Run ha codex or ha claude' '请运行 ha codex 或 ha claude' >&2; return 1; }
    # Orca sends Ctrl-I as Tab. Override the global toggle+down only in this picker.
    agent=$(print -rl -- $installed | fzf --bind='tab:up,ctrl-e:down,ctrl-p:up' --prompt='AI  › ' --header="$header" --reverse) || return 1
  fi
  (( $installed[(Ie)$agent] )) || { _dot_text "Available agents: $installed" "可用助手：$installed" >&2; return 2; }
  # The other CLIs already read Magpie's per-agent config. agy uses its launcher.
  if [[ $agent == agy ]] && (( $+commands[magpie] )); then
    command magpie agy run "${@:2}"
  else
    command "$agent" "${@:2}"
  fi
}

# Keep the full picker and Magpie CLI off the shell startup path.
start() {
  command zsh -f "${ZDOTDIR:-${XDG_CONFIG_HOME:-$HOME/.config}/zsh}/start.zsh" "$@" || return $?
  _dot_language
}
