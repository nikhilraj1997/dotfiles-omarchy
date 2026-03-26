# ~/.config/zsh/functions/worktrees.zsh

ga() {
  if [[ -z $1 ]]; then
    echo "Usage: ga [branch name]"
    return 1
  fi

  local branch="$1"
  local base="${PWD:t}"
  local path="../${base}--${branch}"

  git worktree add -b "$branch" "$path"
  mise trust "$path"
  cd "$path" || return
}

gd() {
  # If gum exists, ask; if not, just proceed
  if command -v gum &> /dev/null; then
    gum confirm "Remove worktree and branch?" || return 1
  else
    echo "Removing worktree and branch (gum not installed: no confirmation)."
  fi

  local cwd base branch root

  cwd="$PWD"
  local worktree="${cwd:t}"

  root="${worktree%%--*}"
  branch="${worktree#*--}"

  if [[ $root != "$worktree" ]]; then
    cd "../$root" || return
    git worktree remove "$cwd" --force || return 1
    git branch -D "$branch"
  fi
}
