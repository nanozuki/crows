#!/usr/bin/env bash
# Claude Code status line: git branch and worktree, model, context usage and
# subscription (rate-limit) usage, all on one line.
input=$(cat)
dir=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")
[ -n "$dir" ] || dir=$PWD

if git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  [ -n "$branch" ] || branch="detached@$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)"

  # The shared .git dir lives in the main working tree, so its parent names the
  # repo even from inside a linked worktree.
  common_dir=$(cd "$dir" && cd "$(git rev-parse --git-common-dir 2>/dev/null)" && pwd -P)
  repo_dir=${common_dir%/*}
  repo=${repo_dir##*/}

  # Claude Code sets this only inside a linked worktree.
  worktree=$(jq -r '.workspace.git_worktree // "main"' <<<"$input")

  line=$(printf '\033[34m⌂ %s\033[0m  \033[35m⧉ %s\033[0m  \033[36m⎇ %s\033[0m' "$repo" "$worktree" "$branch")
else
  line="~${dir#"$HOME"}"; [[ $dir == "$HOME"* ]] || line=$dir
fi

model=$(jq -r '.model.display_name // empty' <<<"$input")
ctx=$(jq -r '.context_window.used_percentage // empty' <<<"$input")
five=$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$input")
week=$(jq -r '.rate_limits.seven_day.used_percentage // empty' <<<"$input")

[ -n "$model" ] && line+=$(printf '  \033[33m%s\033[0m' "$model")
[ -n "$ctx" ] && line+=$(printf '  ctx:%s%%' "$ctx")
[ -n "$five" ] && line+=$(printf ' 5h:%s%%' "$five")
[ -n "$week" ] && line+=$(printf ' 7d:%s%%' "$week")
printf '%s' "$line"
