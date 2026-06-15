#!/usr/bin/env bash
# Install Other-Model in coexistence mode alongside Superpowers.
#
# Installs ONLY the trimmed `other-model` core and backs up standalone
# `other-model-review` / `other-model-verify` if they exist, because Superpowers covers
# those phases.
#
#   bash install-coexist.sh             -> user level (~/.claude/skills/)
#   bash install-coexist.sh --project   -> project level (./.claude/skills/)
#   bash install-coexist.sh --dry-run   -> print actions without writing
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash superpowers-coexist/install-coexist.sh [--project] [--dry-run]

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

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/skills/other-model"
if [ "$PROJECT" -eq 1 ]; then
  DEST="$(pwd)/.claude/skills"
else
  DEST="${HOME}/.claude/skills"
fi

STAMP="$(date +%Y%m%d%H%M%S)"

echo "Other-Model Superpowers-coexist installer"
echo "Source: $SRC"
echo "Target: $DEST"
[ "$DRY_RUN" -eq 1 ] && echo "Mode: dry-run (no files will be changed)"
echo

if [ ! -d "$SRC" ]; then
  echo "ERROR: missing source skill: $SRC" >&2
  exit 1
fi

if [ "$DRY_RUN" -eq 0 ]; then
  mkdir -p "$DEST"
fi

for s in other-model-review other-model-verify; do
  dest_dir="$DEST/$s"
  backup_dir="$DEST/$s.bak.$STAMP"
  if [ -d "$dest_dir" ]; then
    echo "Backup redundant standalone skill: $dest_dir -> $backup_dir"
    [ "$DRY_RUN" -eq 0 ] && mv "$dest_dir" "$backup_dir"
  else
    echo "Skip: $s not installed"
  fi
done

core_dest="$DEST/other-model"
core_backup="$DEST/other-model.bak.$STAMP"
if [ -d "$core_dest" ]; then
  echo "Backup existing core: $core_dest -> $core_backup"
  [ "$DRY_RUN" -eq 0 ] && mv "$core_dest" "$core_backup"
else
  echo "Install coexist core: $core_dest"
fi

[ "$DRY_RUN" -eq 0 ] && cp -R "$SRC" "$core_dest"

echo
if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run complete. Re-run without --dry-run to install."
else
  echo "Installed: other-model (tier gate + risk-rollback + high-risk review checklist)"
  echo "Backed up redundant standalone skills if they existed."
  echo "Next: read superpowers-coexist/COEXIST.md and restart your agent."
fi
