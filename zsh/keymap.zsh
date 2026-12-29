# Enable vi mode — 必须优先于所有 vicmd/viins 绑定
bindkey -v

# Widgets
function vi-yank-wrapped {
  local last_key="$KEYS[-1]"
  local ori_buffer="$CUTBUFFER"

  zle vi-yank
  if [[ "$last_key" = "Y" && -n "${DOTFILES_CLIPBOARD_COPY:-}" ]] then
    print -rn -- "$CUTBUFFER" | eval "$DOTFILES_CLIPBOARD_COPY"
    CUTBUFFER="$ori_buffer"
  fi
}
zle -N vi-yank-wrapped

function colemak-up-5 {
  local NUMERIC=5
  zle up-line-or-history
}
zle -N colemak-up-5

function colemak-down-5 {
  local NUMERIC=5
  zle down-line-or-history
}
zle -N colemak-down-5

# =====================================================================
# Colemak 水平行 (n=←, e=↓, i=↑, o=→)
# =====================================================================

# Menu select
zmodload zsh/complist
# Keep standard arrows and accept/cancel widgets from complist.
bindkey -M menuselect "^I"        complete-word
bindkey -M menuselect "^["        send-break
bindkey -M menuselect "^[[105;5u" up-line-or-history
bindkey -M menuselect "^E"        down-line-or-history
bindkey -M menuselect "^N"        backward-char
bindkey -M menuselect "^[[111;5u" forward-char

# =====================================================================
# Normal (vicmd) mode — Colemak keybindings
# =====================================================================
bindkey -rpM vicmd ""

bindkey -M vicmd "^W"        backward-delete-word
bindkey -M vicmd "^L"        clear-screen
bindkey -M vicmd "^M"        accept-line

# --- 方向键 (水平行) ---
bindkey -M vicmd "n"  vi-backward-char           # ← 左移
bindkey -M vicmd "e"  down-line                  # ↓ 下移
bindkey -M vicmd "i"  up-line                    # ↑ 上移
bindkey -M vicmd "o"  vi-forward-char            # → 右移

# --- Shift+方向 = 极端位置 ---
bindkey -M vicmd "N"  vi-first-non-blank         # Shift+← = 行首
bindkey -M vicmd "E"  colemak-down-5             # Shift+↓ = 下移 5 行
bindkey -M vicmd "I"  colemak-up-5               # Shift+↑ = 上移 5 行
bindkey -M vicmd "O"  vi-end-of-line             # Shift+→ = 行尾

# --- Ctrl+方向 = 搜索/快速跳转 ---
bindkey -M vicmd "^[[105;5u" history-substring-search-up
bindkey -M vicmd "^E"  history-substring-search-down
bindkey -M vicmd "^N"  vi-insert-bol
bindkey -M vicmd "^[[111;5u" vi-add-eol

# --- Ctrl+, = 编辑命令 ---
bindkey -M vicmd "^[[44;5u"  edit-command-line

# --- 词/行操作 ---
bindkey -M vicmd "b" vi-backward-word
bindkey -M vicmd "B" vi-backward-blank-word
bindkey -M vicmd "w" vi-forward-word
bindkey -M vicmd "W" vi-forward-blank-word
bindkey -M vicmd "a" vi-add-next
bindkey -M vicmd "A" vi-add-eol

# --- 腾出的键 (h j k l) ---
bindkey -M vicmd "j"  vi-forward-word-end        # j = 原 e (词尾)
bindkey -M vicmd "k"  vi-insert                  # k = 原 i (插入)
bindkey -M vicmd "K"  vi-insert-bol
bindkey -M vicmd "l"  vi-open-line-below         # l = 原 o (新行)
bindkey -M vicmd "L"  vi-open-line-above         # L = 原 O (上行新行)

# --- 撤销/恢复 ---
bindkey -M vicmd "u"  undo                       # u = 原保留
bindkey -M vicmd "U"  redo

# --- 删除/修改 ---
bindkey -M vicmd "d" vi-delete
bindkey -M vicmd "D" vi-kill-eol
bindkey -M vicmd "c" vi-change
bindkey -M vicmd "C" vi-change-eol
bindkey -M vicmd "x" vi-delete-char
bindkey -M vicmd "X" vi-backward-delete-char
bindkey -M vicmd "r" vi-replace-chars
bindkey -M vicmd "R" vi-replace

# --- 复制/粘贴 ---
bindkey -M vicmd "y" vi-yank-wrapped
bindkey -M vicmd "Y" vi-yank-wrapped
bindkey -M vicmd "p" vi-put-after
bindkey -M vicmd "P" vi-put-before

# --- 可视模式 ---
bindkey -M vicmd "v" visual-mode
bindkey -M vicmd "V" visual-line-mode

bindkey -M vicmd "."  vi-repeat-change
bindkey -M vicmd ","  edit-command-line
#bindkey -M vicmd "-"  vi-repeat-search   # nvim 功能，zsh 不内置
#bindkey -M vicmd "="  vi-rev-repeat-search
bindkey -M vicmd "J"  vi-forward-blank-word-end

bindkey -M vicmd "0"-"9" digit-argument
bindkey -M vicmd "<"  vi-unindent
bindkey -M vicmd ">"  vi-indent

bindkey -M vicmd "gu" vi-down-case
bindkey -M vicmd "gU" vi-up-case
bindkey -M vicmd "gs" vi-swap-case
bindkey -M vicmd "ge" vi-backward-word-end
bindkey -M vicmd "gE" vi-backward-blank-word-end
bindkey -M vicmd "gg" beginning-of-buffer-or-history
bindkey -M vicmd "fb" vi-match-bracket

# =====================================================================
# Insert mode
# =====================================================================
# Home/End in normal and application cursor mode (Ghostty, Orca, Herdr).
() {
  local map
  for map in viins emacs; do
    bindkey -M "$map" '^[[H' beginning-of-line
    bindkey -M "$map" '^[OH' beginning-of-line
    bindkey -M "$map" '^[[F' end-of-line
    bindkey -M "$map" '^[OF' end-of-line
  done
}
bindkey -M viins "^?"        backward-delete-char  # Backspace
bindkey -M viins "^W"        backward-delete-word
bindkey -M viins "^[[105;5u" history-substring-search-up
bindkey -M viins "^E"        history-substring-search-down
bindkey -M viins "^N"        vi-insert-bol
bindkey -M viins "^[[111;5u" vi-add-eol
bindkey -M viins "^[[44;5u"  edit-command-line

bindkey -M viins 'jk' vi-cmd-mode

() {
  local map key code widget
  for key code widget in n D backward-char e B down-line-or-history i A up-line-or-history o C forward-char; do
    # Reuse the active completion plugin's arrow widgets.
    bindkey -M viins -s "^[$key" "^[[$code"
    for map in vicmd menuselect; do
      bindkey -M "$map" "^[$key" "$widget"
      bindkey -M "$map" "^[[$code" "$widget"
      bindkey -M "$map" "^[O$code" "$widget"
    done
    bindkey -M menuselect "$key" "$widget"
  done
}

# =====================================================================
# Visual mode
# =====================================================================
bindkey -rpM visual ""
bindkey -M visual "^["   deactivate-region
bindkey -M visual "n"    vi-backward-char
bindkey -M visual "i"    up-line
bindkey -M visual "e"    down-line
bindkey -M visual "o"    vi-forward-char
bindkey -M visual "N"    vi-first-non-blank
bindkey -M visual "O"    vi-end-of-line
bindkey -M visual "aw"   select-a-word
bindkey -M visual "aW"   select-a-blank-word
bindkey -M visual "aa"   select-a-shell-word
bindkey -M visual "kw"   select-in-word
bindkey -M visual "kW"   select-in-blank-word
bindkey -M visual "kk"   select-in-shell-word
bindkey -M visual "x"    vi-delete
bindkey -M visual "p"    put-replace-selection

# =====================================================================
# Operator pending mode
# =====================================================================
bindkey -rpM viopp ""
bindkey -M viopp "^[" vi-cmd-mode
bindkey -M viopp "n"  vi-backward-char
bindkey -M viopp "i"  up-line
bindkey -M viopp "e"  down-line
bindkey -M viopp "o"  vi-forward-char
bindkey -M viopp "N"  vi-first-non-blank
bindkey -M viopp "O"  vi-end-of-line
bindkey -M viopp "aw" select-a-word
bindkey -M viopp "aW" select-a-blank-word
bindkey -M viopp "aa" select-a-shell-word
bindkey -M viopp "kw" select-in-word
bindkey -M viopp "kW" select-in-blank-word
bindkey -M viopp "kk" select-in-shell-word
