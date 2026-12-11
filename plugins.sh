#!/usr/bin/env bash
# Install the Claude Code plugins I use. Idempotent — safe to re-run.
# Restart Claude Code afterward to load them.
#
# Only plugins that need Claude Code machinery live here. The skill-bearing
# "plugins" (ponytail, tufte-vdqi, humanizer, frontend-design,
# andrej-karpathy-skills) moved to skills-lock.json, installed globally via the
# `skills` CLI into ~/.agents/skills so every agent sees them. This script
# uninstalls their plugin-store copies so Claude Code doesn't see each skill
# twice (plugin store + ~/.claude/skills symlink).
set -euo pipefail

marketplaces=(
  anthropics/claude-plugins-official
)
plugins=(
  pyright-lsp@claude-plugins-official
)

# Migrated to skills-lock.json — remove store copies and their marketplaces.
removed=(
  frontend-design@claude-plugins-official
  andrej-karpathy-skills@karpathy-skills
  ponytail@ponytail
  tufte-vdqi@tufte-vdqi-marketplace
  humanizer@humanizer
)
removed_marketplaces=(
  karpathy-skills
  ponytail
  tufte-vdqi-marketplace
  humanizer
)

for p in "${removed[@]}"; do
  if out="$(claude plugin uninstall "$p" -s user </dev/null 2>&1)"; then
    echo "uninstalled $p (moved to skills-lock.json)"
  else
    echo "$out"
  fi
done
for m in "${removed_marketplaces[@]}"; do
  if out="$(claude plugin marketplace remove "$m" </dev/null 2>&1)"; then
    echo "removed marketplace: $m"
  else
    echo "$out"
  fi
done

for m in "${marketplaces[@]}"; do
  echo "marketplace: $m"
  claude plugin marketplace add "$m" </dev/null || true # already-added is fine
done
echo "updating marketplaces"
claude plugin marketplace update </dev/null
for p in "${plugins[@]}"; do
  echo "install: $p"
  claude plugin install "$p" -s user </dev/null
  echo "update: $p"
  claude plugin update "$p" -s user -y </dev/null
done
