#!/usr/bin/env bash
# Install the standalone Other-Model skills.
#
#   bash install.sh             -> user level   (~/.claude/skills/)
#   bash install.sh --project   -> project level (./.claude/skills/)
#   bash install.sh --dry-run   -> print actions without writing
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash install.sh [--project] [--dry-run]

Options:
  --project   Install to ./.claude/skills instead of ~/.claude/skills
  --dry-run   Print planned actions without changing files
  -h, --help  Show this help
EOF
}

PROJECT=0
DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --project) PROJECT=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

SRC="$(cd "$(dirname "$0")/skills" && pwd)"
if [ "$PROJECT" -eq 1 ]; then
  DEST="$(pwd)/.claude/skills"
else
  DEST="${HOME}/.claude/skills"
fi

SKILLS=(other-model other-model-review other-model-verify)
STAMP="$(date +%Y%m%d%H%M%S)"

echo "Other-Model standalone installer"
echo "Source: $SRC"
echo "Target: $DEST"
[ "$DRY_RUN" -eq 1 ] && echo "Mode: dry-run (no files will be changed)"
echo

if [ "$DRY_RUN" -eq 0 ]; then
  mkdir -p "$DEST"
fi

for s in "${SKILLS[@]}"; do
  src_dir="$SRC/$s"
  dest_dir="$DEST/$s"
  backup_dir="$DEST/$s.bak.$STAMP"

  if [ ! -d "$src_dir" ]; then
    echo "ERROR: missing source skill: $src_dir" >&2
    exit 1
  fi

  if [ -d "$dest_dir" ]; then
    echo "Backup: $dest_dir -> $backup_dir"
    [ "$DRY_RUN" -eq 0 ] && mv "$dest_dir" "$backup_dir"
  else
    echo "Install: $dest_dir"
  fi

  [ "$DRY_RUN" -eq 0 ] && cp -R "$src_dir" "$dest_dir"
done

if [ "$DRY_RUN" -eq 0 ]; then
  chmod +x "$DEST/other-model-verify/scripts/detect-stack.sh" 2>/dev/null || true
fi

echo
if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run complete. Re-run without --dry-run to install."
else
  echo "Installed skills: ${SKILLS[*]}"
  echo "Restart your agent to pick them up."
fi
