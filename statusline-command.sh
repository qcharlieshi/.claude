#!/bin/sh
# Claude Code statusLine — rendered by oh-my-posh's `claude` subcommand
# against the theme at ~/.config/oh-my-posh/claude.omp.json.

input=$(cat)

# Debug: capture the most recent statusline payload for inspection.
printf '%s' "$input" > /tmp/claude-status-last.json

cwd=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // ""')
[ -d "$cwd" ] && cd "$cwd"

# Effort level is a Claude Code harness setting, not in the per-render JSON.
# Read it from settings.json so the segment can render it.
effort=$(jq -r '.effortLevel // empty' "$HOME/.claude/settings.json" 2>/dev/null)
export POSH_CLAUDE_EFFORT="$effort"

printf '%s' "$input" | oh-my-posh claude \
  --config "$HOME/.config/oh-my-posh/claude.omp.json"
