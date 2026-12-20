#!/usr/bin/env bash
# Symlink every skill folder into each selected tool's skills/ dir.
#
# targets (default --all; only dirs whose parent exists get touched):
#   --codex           ~/.codex/skills or $CODEX_HOME/skills           (Codex)
#   --claude          ~/.claude/skills                                (Claude Code)
#   --hermes          ~/.hermes/skills
#   --opencode        ~/.config/opencode/skills
#   --deepseek        ~/.deepseek/skills                              (DeepSeek TUI)
#   --agy             ~/.gemini/antigravity-cli/skills                (Antigravity CLI)
#   --all             every target above
# flags:
#   -n, --dry-run     preview without changing anything
#   -f, --force       replace existing entries at the destination
#       --uninstall   remove symlinks instead of creating them
#   -h, --help        this message
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() { sed -n '2,/^set -/ { /^#/p; }' "$0"; }

codex=0 claude=0 hermes=0 oc=0 ds=0 agy=0 explicit=0 all=0 uninstall=0

while [ $# -gt 0 ]; do
  case "$1" in
    --codex)          codex=1;  explicit=1 ;;
    --claude)         claude=1; explicit=1 ;;
    --hermes)         hermes=1; explicit=1 ;;
    --opencode)       oc=1;     explicit=1 ;;
    --deepseek)       ds=1;     explicit=1 ;;
    --agy)            agy=1;    explicit=1 ;;
    --all)            all=1 ;;
    -n|--dry-run)     LIB_DRY_RUN=1 ;;
    -f|--force)       LIB_FORCE=1 ;;
    --uninstall)      uninstall=1 ;;
    -h|--help)        usage; exit 0 ;;
    *) echo "unknown flag: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ "$explicit" -eq 0 ] || [ "$all" -eq 1 ]; then
  codex=1; claude=1; hermes=1; oc=1; ds=1; agy=1
fi

action=lib_link_target
[ "$uninstall" -eq 1 ] && action=lib_unlink_target

# Validate descriptions before installing; uninstall doesn't care.
if [ "$uninstall" -eq 0 ]; then
  lib_validate_skills || \
    printf '       (linking anyway; trim the description or these skills will not load in Claude Code)\n' >&2
fi

if [ "$codex"  -eq 1 ]; then $action "codex"    "${CODEX_HOME:-$HOME/.codex}"; fi
if [ "$claude" -eq 1 ]; then $action "claude"   "$HOME/.claude"; fi
if [ "$hermes" -eq 1 ]; then $action "hermes"   "$HOME/.hermes"; fi
if [ "$oc"     -eq 1 ]; then $action "opencode" "$HOME/.config/opencode"; fi
if [ "$ds"     -eq 1 ]; then $action "deepseek" "$HOME/.deepseek"; fi
if [ "$agy"    -eq 1 ]; then $action "agy"      "$HOME/.gemini/antigravity-cli"; fi
