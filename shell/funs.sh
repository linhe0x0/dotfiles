# Function to get the internal IP address of the current machine
#
# Automatically detects the operating system and uses appropriate commands:
# - On macOS: Uses ipconfig with the default network interface
# - On Linux: First tries hostname -I, falls back to ip route if needed
# Returns the first valid internal IP address found
#
# Usage: get_internal_ip (no arguments needed)
#
# This function is aliased as 'iip' for convenience
get_internal_ip() {
  if [[ "$OSTYPE" == "darwin"* ]]; then
    # For macOS
    ipconfig getifaddr $(route get default | awk '/interface:/ {print $2}')
  else
    # For Linux
    hostname -I | awk '{print $1}' 2>/dev/null ||
      ip route get 1.2.3.4 | awk '{for(i=1;i<=NF;i++)if($i=="src")print $(i+1)}'
  fi
}

# Open a brew package's homepage in the default browser
#
# Usage: open_brew_package_home <package>
#
# Output is one line, always:
#   success -> "→ <url>"   (already open in your browser)
#   failure -> "✗ <reason>" (and a non-zero exit)
#
open_brew_package_home() {
  if (($# == 0)); then
    echo "✗ Which package?" >&2
    return 1
  fi

  local url
  url=$(brew info "$1" 2>/dev/null | awk '/^https?:\/\// {print; exit}')

  if [[ -z "$url" ]]; then
    echo "✗ '$1' not found (no formula or cask by that name)" >&2
    return 1
  fi

  open "$url" && echo "→ $url"
}

# SSH Port Forwarding Functions
#
# Usage:
#   ssh_forward_port <host> <port1> [port2] ...  - Forward local ports to remote host
#   ssh_disconnect_port <port1> [port2] ...     - Disconnect port forwarding
#   ssh_list_forwards                          - List active port forwards
#
# Aliases: fip, dip, lip
ssh_forward_port() {
  (($# < 2)) && echo "Usage: fip <host> <port1> [port2] ..." && return 1
  local host="$1"
  shift
  for port in "$@"; do
    ssh -f -N -L "$port:localhost:$port" "$host" && echo "Forwarding localhost:$port -> $host:$port"
  done
}

ssh_disconnect_port() {
  (($# == 0)) && echo "Usage: dip <port1> [port2] ..." && return 1
  for port in "$@"; do
    pkill -f "ssh.*-L $port:localhost:$port" && echo "Stopped forwarding port $port" || echo "No forwarding on port $port"
  done
}

ssh_list_forwards() {
  pgrep -af "ssh.*-L [0-9]+:localhost:[0-9]+" || echo "No active forwards"
}

# Open a dev layout in tmux: a full-width pane spans the top quarter, below
# it the left pane starts the `ai` command, and the right pane is a plain
# terminal. Herdr is not involved. The window
# is named dev-<slug>, where slug is the enclosing git repository's name
# (the current directory when outside a repo). Inside tmux it focuses the
# dev-<slug> window if one exists, otherwise the current window is renamed
# and the layout is built in place; outside tmux it
# creates and attaches a session named dev first (attaching to the existing
# one if it already exists).
#
# This function is aliased as 'tdl' for convenience.
tmux_dev_layout() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  local slug="${root##*/}"
  slug="${slug//[.:]/-}" # avoid '.' and ':' in tmux names
  local name="dev-$slug"

  local left right term
  if [[ -n "$TMUX" ]]; then
    if tmux list-windows -F '#{window_name}' | grep -qx "$name"; then
      tmux select-window -t "$name"
      return
    fi
    tmux rename-window "$name"
    left=$(tmux display-message -p '#{pane_id}')
  else
    if tmux has-session -t dev 2>/dev/null; then
      tmux attach -t dev
      return
    fi
    tmux new-session -d -s dev -n "$name" -c "$PWD"
    left=$(tmux list-panes -t dev: -F '#{pane_id}')
  fi

  # Layout: the top pane spans the full width at a quarter of the height;
  # below it the left pane starts the `ai` command and the right pane is a
  # plain terminal.
  top=$(tmux split-window -v -b -l 25% -t "$left" -c "$PWD" -P -F '#{pane_id}')
  right=$(tmux split-window -h -l 50% -t "$left" -c "$PWD" -P -F '#{pane_id}')

  tmux send-keys -t "$left" 'ai' Enter

  tmux select-pane -t "$left"
  if [[ -z "$TMUX" ]]; then
    tmux attach -t dev
  fi
}

# Open a dev layout in Rex: the focused pane becomes the full-width top
# pane at a quarter of the height, below it the left pane starts the `ai`
# command and the right pane is a plain terminal. The window is named
# dev-<slug>, where slug is the enclosing git repository's name (the
# current directory when outside a repo); an existing dev-<slug> window is
# focused instead, and without a focused pane a new window is created.
# The layout itself is built by the dev_layout
# action in the Rex configuration (see rex/actions.lua in this repo), so
# it also works from the Rex command palette or a key binding.
#
# This function is aliased as 'rdl' for convenience.
rex_dev_layout() {
  if ! command -v rex >/dev/null 2>&1; then
    echo "⚠ rex not found. Run 'rdl' inside Rex.app, which puts the rex CLI on your PATH." >&2
    return 1
  fi
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
  local slug="${root##*/}"
  slug="${slug//[.:]/-}"
  rex do dev_layout "name=dev-$slug" "dir=$PWD" >/dev/null
}

# Run a command while preventing idle sleep (wraps it in caffeinate -i)
#
# Usage: nosleep <command> [args...]
# Example: nosleep ./slow-build.sh
#
# Exits with the wrapped command's exit status
nosleep() {
  echo "🔋 Mac will stay awake while the command runs; sleep resumes automatically when it finishes."
  caffeinate -i "$@"
}

# Prevent idle sleep or display sleep (caffeinate wrappers)
#
# Each prints a hint, then runs caffeinate until Ctrl-C (or for a fixed time).
# Extra args are passed through, e.g. `stay ./build.sh`
stay() {
  echo "🔋 Mac will stay awake until you press Ctrl-C"
  caffeinate -i "$@"
}

stay1h() {
  echo "🔋 Mac will stay awake for the next hour"
  caffeinate -i -t 3600 "$@"
}

stay2h() {
  echo "🔋 Mac will stay awake for the next 2 hours"
  caffeinate -i -t 7200 "$@"
}

stay4h() {
  echo "🔋 Mac will stay awake for the next 4 hours"
  caffeinate -i -t 14400 "$@"
}

stay8h() {
  echo "🔋 Mac will stay awake for the next 8 hours"
  caffeinate -i -t 28800 "$@"
}

screenon() {
  echo "🔋 Display will stay on until you press Ctrl-C"
  caffeinate -d "$@"
}

# Git worktree workflow
#
# Worktrees live in sibling directories of the main worktree, named
# "<repo>-worktree-<branch>". A branch's "/" becomes "-" in the name:
#   repo:  ~/Sites/github.com/acme/api                     (main worktree)
#   work:  ~/Sites/github.com/acme/api-worktree-feat-login
#
# Aliases: gwf gwl gwc gwd gwp (see aliases.sh)
git_worktree_main() {
  git worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p' | head -n 1
}

# Create a worktree for a branch and cd into it. The branch is created first
# when it does not exist; an existing worktree for the branch is reused.
#   git_worktree_create <branch>
git_worktree_create() {
  git rev-parse --git-dir >/dev/null 2>&1 || {
    echo "✗ Not inside a git repository" >&2
    return 1
  }
  if (($# != 1)); then
    echo "Usage: gwc <branch>" >&2
    return 1
  fi

  local branch="$1"
  if git show-ref --verify --quiet "refs/heads/$branch"; then
    echo "• Branch '$branch' already exists; reusing it"
  else
    git branch "$branch" || return 1
    echo "✓ Created branch '$branch'"
  fi

  # Never name a local 'path': in zsh it shadows the tied PATH array.
  local main dir
  main=$(git_worktree_main) || return 1
  dir="$(dirname "$main")/${main##*/}-worktree-${branch//\//-}"

  if git worktree list --porcelain 2>/dev/null | grep -qxF "worktree $dir"; then
    cd "$dir" && echo "→ Worktree for '$branch' already exists; cd $dir"
    return 0
  fi
  git worktree add "$dir" "$branch" || return 1
  cd "$dir" && echo "✓ Worktree ready → $dir"
}

# Delete a worktree and its branch. Runs against the current worktree, a
# given path, or — with no argument from the main worktree — a fzf picker:
#   git_worktree_delete            pick a linked worktree with fzf
#   git_worktree_delete <path>     delete the worktree at that path
# A dirty worktree is refused. When the branch is not merged into the main
# worktree's branch, choose: merge it (fast-forward), delete anyway, cancel.
git_worktree_delete() {
  git rev-parse --git-dir >/dev/null 2>&1 || {
    echo "✗ Not inside a git repository" >&2
    return 1
  }
  local main dir; dir="${1:-}"
  main=$(git_worktree_main) || return 1
  if [[ -n "$dir" ]]; then
    dir=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || {
      echo "✗ Not a worktree: $1" >&2
      return 1
    }
  else
    # Inside a linked worktree? Delete it; otherwise pick one with fzf.
    dir=$(git rev-parse --show-toplevel)
    if [[ "$dir" == "$main" ]]; then
      local sel list
      list=$(git worktree list | awk -v main="$main" '$1 != main')
      if [[ -z "$list" ]]; then
        echo "No linked worktrees (create one with gwc <branch>)"
        return 0
      fi
      sel=$(fzf --tmux center --border-label=" git worktree " --style full \
        --preview="git -C {1} status -sb" \
        --header="enter = delete, esc = cancel" <<<"$list") || return 0
      [[ -n "$sel" ]] || return 0
      dir="${sel%% *}"
    fi
  fi
  if [[ "$dir" == "$main" ]]; then
    echo "✗ $dir is the main worktree; run gwd inside a linked worktree or pass its path" >&2
    return 1
  fi

  local branch base
  branch=$(git -C "$dir" branch --show-current)
  if [[ -z "$branch" ]]; then
    echo "✗ Detached HEAD in $dir; no branch to delete" >&2
    return 1
  fi
  base=$(git -C "$main" branch --show-current)
  if [[ -z "$base" ]]; then
    echo "✗ Main worktree is in detached HEAD state; cannot compare branches" >&2
    return 1
  fi
  if [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
    echo "✗ Worktree '$branch' is dirty; commit or stash first" >&2
    return 1
  fi

  # Leave the directory before git removes it.
  if [[ "$(pwd -P)" == "$dir"* ]]; then
    cd "$main" || return 1
  fi

  local force=false
  if git -C "$main" merge-base --is-ancestor "$branch" "$base" 2>/dev/null; then
    echo "• Branch '$branch' is already merged into '$base'"
  else
    echo "! Branch '$branch' is not merged into '$base' ($(git rev-list --count "$base..$branch") unmerged commit(s) would be lost)"
    printf '  [m] merge into %s, [d] delete anyway, [c] cancel: ' "$base"
    local choice
    read -r choice
    case "$choice" in
      m|M)
        if ! git -C "$main" merge --ff-only "$branch"; then
          echo "✗ Cannot fast-forward '$base' to '$branch'; rebase first (nothing deleted)" >&2
          return 1
        fi
        echo "✓ Merged '$branch' into '$base'"
        ;;
      d|D)
        force=true
        echo "! Deleting unmerged branch '$branch'"
        ;;
      *)
        echo "• Cancelled; worktree kept"
        return 0
        ;;
    esac
  fi

  git worktree remove "$dir" || return 1
  if [[ "$force" == true ]]; then
    git branch -D "$branch" || return 1
  else
    git branch -d "$branch" || return 1
  fi
  echo "✓ Removed worktree $dir"
  echo "✓ Deleted branch '$branch'"
}

# Fuzzy find a linked worktree of the current repository and cd into it.
# Entries show "<branch> <path>", with paths relative to the main repo's
# root directory (e.g. ../api-worktree-feat-login); the main worktree is
# excluded. Worktrees outside that directory tree show absolute paths.
git_worktree_cd() {
  git rev-parse --git-dir >/dev/null 2>&1 || {
    echo "✗ Not inside a git repository" >&2
    return 1
  }
  local main list sel dest
  main=$(git_worktree_main) || return 1
  list=$(git worktree list |
    awk -v main="$main" -v parent="$(dirname "$main")" '$1 != main {
      branch = "(detached)"
      if (match($0, /\[[^]]+\]/))
        branch = substr($0, RSTART + 1, RLENGTH - 2)
      p = $1
      if (index(p, parent "/") == 1)
        p = "../" substr(p, length(parent) + 2)
      printf "%-28s %s\n", branch, p
    }')
  if [[ -z "$list" ]]; then
    echo "No linked worktrees (create one with gwc <branch>)"
    return 0
  fi
  sel=$(fzf --tmux center --border-label=" git worktree " --style full \
    --preview="git -C {2} status -sb" <<<"$list") || return 0
  [[ -n "$sel" ]] || return 0
  sel="${sel%%$'\n'*}" # --filter/--multi can emit several lines; keep the best-ranked one
  # Relative entries are anchored to the main repo's root, not $PWD.
  dest="${sel##* }"
  [[ "$dest" == /* ]] || dest="$main/$dest"
  cd "$dest"
}
