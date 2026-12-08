# Portable zsh config. Machine-specific settings and secrets (work env vars,
# tokens, internal aliases) belong in ~/.zshrc.local, which is NOT tracked.

# Initialize pyenv shell integration
if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init -)"
fi

# Git aliases
alias gcm="git checkout main"
alias gp="git pull"
alias gagpf="git commit --amend --no-edit && git push --force-with-lease"

export PATH="$HOME/.local/bin:$PATH"

# ─── Shell quality-of-life (starship · zoxide · fzf · eza) ───
eval "$(starship init zsh)"        # informative prompt (config: ~/.config/starship.toml)
eval "$(zoxide init zsh)"          # smart cd: `z <dir>` jumps to frecent dirs, `zi` = interactive
source <(fzf --zsh)                # fuzzy finder: Ctrl-R history · Ctrl-T files · Alt-C cd

# ─── fzf: fast sources (fd), previews (bat/eza), float in a tmux popup ───
# --tmux opens a centered popup when inside tmux; ignored (falls back to --height) outside tmux.
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='--height 40% --reverse --border --tmux center,80%,60%'
# Ctrl-T (insert file paths at cursor) — preview file contents / dir tree
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers {} 2>/dev/null || eza --tree --color=always --icons {} 2>/dev/null || cat {}'"
# Alt-C (cd into a dir) — preview the tree
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons {}'"
# Ctrl-R (history) — full command in a togglable preview (press ? to toggle)
export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"

# ─── fzf-git: insert git objects at the cursor for ANY command (Ctrl-G Ctrl-<key>) ───
#   Ctrl-G Ctrl-F Files   Ctrl-G Ctrl-B Branches  Ctrl-G Ctrl-T Tags     Ctrl-G Ctrl-R Remotes
#   Ctrl-G Ctrl-C Hashes  Ctrl-G Ctrl-S Stashes   Ctrl-G Ctrl-L refLogs  Ctrl-G Ctrl-E for-Each-ref
#   Ctrl-G Ctrl-W Worktrees   → e.g. `nvim <C-g C-f>`, `git worktree move <C-g C-w>`
[ -f ~/.config/zsh/fzf-git.sh ] && source ~/.config/zsh/fzf-git.sh
# Bare Ctrl-G defaults to send-break, which races the KEYTIMEOUT against the
# Ctrl-G Ctrl-<key> chords (line resets if you pause). Drop it so Ctrl-G is a
# pure prefix and zsh waits indefinitely for the second key.
for _m in emacs viins vicmd; do bindkey -M $_m -r '^g' 2>/dev/null; done; unset _m

# Remap the commit-hashes chord off Ctrl-H. tmux's vim-nav binding (root-table
# C-h in ~/.config/tmux/conf/keybinds.conf) grabs Ctrl-H before zsh sees it and
# splits a pane, so Ctrl-G Ctrl-H can never complete inside tmux. Move hashes to
# Ctrl-G Ctrl-C ("commit"), which nothing in tmux binds.
for _m in emacs viins vicmd; do
  bindkey -M $_m -r '^g^h' 2>/dev/null                  # drop the tmux-shadowed chord
  bindkey -M $_m -r '^gh'  2>/dev/null
  bindkey -M $_m '^g^c' fzf-git-hashes-widget           # Ctrl-G Ctrl-C
  bindkey -M $_m '^gc'   fzf-git-hashes-widget           # plain second key too
done; unset _m

# Alt-D: fuzzy-pick a DIRECTORY and insert its path at the cursor (like Ctrl-T, but dirs — no cd)
fzf-insert-dir() {
  local dir
  dir=$(fd --type d --hidden --follow --exclude .git 2>/dev/null \
        | fzf --tmux center,80%,60% --reverse \
              --preview 'eza --tree --level=2 --color=always --icons {}') || return
  [ -n "$dir" ] && LBUFFER+="${(q)dir} "
  zle reset-prompt
}
zle -N fzf-insert-dir
for _m in emacs viins; do bindkey -M $_m '\ed' fzf-insert-dir; done; unset _m
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first --git'
alias lt='eza --tree --level=2 --icons'

# Go-installed binaries (goimports, sqls, etc.) on PATH — added for nvim tooling 2026-08-28
export PATH="$HOME/go/bin:$PATH"

# lazygit shortcut (git ergonomics track)
alias lg=lazygit

# mine — list all of my commits across every branch (oneline). Accepts extra
# git-log args: `mine --since=yesterday`, `mine --stat`, `mine -- path/to/dir`.
mine() { git log --all --author="$(git config user.email)" --oneline "$@"; }

# ─── Git worktree helpers (worktree-per-branch workflow) ───
# Sibling layout: worktrees live NEXT TO the repo at <repo>.worktrees/<branch>, never nested.
# wt <branch>  — create (or reuse) a sibling worktree for <branch> and cd into it.
#                Branch is created if it doesn't exist; if it exists, it's checked out.
# wtrm [<branch>] — remove the worktree for <branch> (default: the one you're in) and prune.
wt() {
  if [ -z "$1" ]; then echo "usage: wt <branch>" >&2; return 1; fi
  # Resolve the MAIN checkout (not the current worktree) so the sibling path never nests.
  local common; common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || { echo "wt: not in a git repo" >&2; return 1; }
  local main; main=$(dirname "$common")
  local branch="$1"
  local dir="${main}.worktrees/${branch}"
  # tmux window label: just the ticket id (e.g. ABC-123), not the full branch.
  local short="$branch"
  [[ "$branch" =~ '^[A-Za-z]+-[0-9]+' ]] && short="$MATCH"
  if [ -d "$dir" ]; then
    echo "wt: worktree already exists → $dir"
  elif git show-ref --verify --quiet "refs/heads/${branch}"; then
    git worktree add "$dir" "$branch" || return 1
  else
    git worktree add "$dir" -b "$branch" || return 1
  fi

  # Not in tmux → keep it simple: just cd into the worktree.
  if [ -z "$TMUX" ]; then cd "$dir"; return; fi

  # In tmux: build the workstream window (unless it already exists).
  #   <branch>  → claude (left, large) + lg (right); a shell pane sits below claude.
  if tmux list-windows -F '#{window_name}' | grep -qx "$short"; then
    tmux select-window -t "=${short}"
    return
  fi

  local out w1 claude_pane lg_pane
  out=$(tmux new-window -a -c "$dir" -n "$short" -P -F '#{window_id} #{pane_id}')
  w1="${out%% *}"; claude_pane="${out##* }"
  tmux set-window-option -t "$w1" automatic-rename off
  lg_pane=$(tmux split-window -h -t "$claude_pane" -c "$dir" -l 35% -P -F '#{pane_id}')
  tmux send-keys -t "$lg_pane" 'lg' Enter
  # Split the left/claude pane horizontally → a shell pane underneath it.
  tmux split-window -v -t "$claude_pane" -c "$dir" -l 30%
  tmux send-keys -t "$claude_pane" 'claude' Enter
  tmux select-pane -t "$claude_pane"

  tmux select-window -t "$w1"
}
wtrm() {
  local top; top=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "wtrm: not in a git repo" >&2; return 1; }
  local common; common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
  local main; main=$(dirname "$common")
  local branch="$1"
  local dir
  if [ -n "$branch" ]; then
    dir="${main}.worktrees/${branch}"
  else
    dir="$top"   # remove the worktree we're standing in
    branch=$(basename "$top")
    cd "$main" || return 1
  fi
  git worktree remove "$dir" && git worktree prune && echo "wtrm: removed $dir" || return 1

  # Close the workstream's tmux window: <branch>.
  if [ -n "$TMUX" ]; then
    local wid
    for wid in ${(f)"$(tmux list-windows -F '#{window_name} #{window_id}' | awk -v b="$branch" '$1==b{print $2}')"}; do
      [ -n "$wid" ] && tmux kill-window -t "$wid"
    done
  fi
}

# Machine-local overrides and secrets (untracked)

[ -f ~/.zshrc.local ] && source ~/.zshrc.local
