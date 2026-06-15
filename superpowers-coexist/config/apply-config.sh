#!/usr/bin/env bash
# Safely merge the Superpowers-coexistence config into your Claude Code settings.
#
#   bash apply-config.sh             -> user level  (~/.claude/settings*.json)
#   bash apply-config.sh --project   -> project lvl (./.claude/settings*.json)
#
# What it does (idempotent, backs up before writing):
#   1. settings.json        : adds "EnterPlanMode" to permissions.deny
#   2. settings.local.json  : adds the two Superpowers-Extended hooks
#                             (pre-commit task gate + stop deflection guard),
#                             auto-resolving their real paths from installed plugins.
# Plugins live at user level, so hook paths are resolved from ~/.claude/plugins
# regardless of --project.
set -euo pipefail

SCOPE_DIR="${HOME}/.claude"
[ "${1:-}" = "--project" ] && SCOPE_DIR="$(pwd)/.claude"
PLUGINS_DIR="${HOME}/.claude/plugins"
mkdir -p "$SCOPE_DIR"

SETTINGS="$SCOPE_DIR/settings.json"
LOCAL="$SCOPE_DIR/settings.local.json"

# --- resolve real hook script paths (naming/marketplace dir can vary) ---
find_hook() { find "$PLUGINS_DIR" -path "*hooks/examples/$1" 2>/dev/null | head -n1 || true; }
PRECOMMIT="$(find_hook pre-commit-check-tasks.sh)"
STOPGUARD="$(find_hook stop-deflection-guard.sh)"

# --- 1. permissions.deny -> settings.json ---
SETTINGS="$SETTINGS" python3 <<'PY'
import json, os, time
p = os.environ["SETTINGS"]
data = {}
if os.path.exists(p):
    with open(p) as f:
        try: data = json.load(f)
        except Exception: data = {}
    bak = f"{p}.bak.{int(time.time())}"
    os.replace(p, bak); print(f"  backed up {p} -> {bak}")
deny = data.setdefault("permissions", {}).setdefault("deny", [])
if "EnterPlanMode" not in deny:
    deny.append("EnterPlanMode"); print("  settings.json: added EnterPlanMode to permissions.deny")
else:
    print("  settings.json: EnterPlanMode already denied (no change)")
with open(p, "w") as f:
    json.dump(data, f, indent=2); f.write("\n")
PY

# --- 2. hooks -> settings.local.json ---
if [ -z "$PRECOMMIT" ] && [ -z "$STOPGUARD" ]; then
  echo "  WARN: Superpowers-Extended hooks not found under $PLUGINS_DIR."
  echo "        Install superpowers-extended-cc first, or keep om-verify as your evidence gate."
  echo "        (skipped settings.local.json)"
else
  LOCAL="$LOCAL" PRECOMMIT="$PRECOMMIT" STOPGUARD="$STOPGUARD" python3 <<'PY'
import json, os, time
p = os.environ["LOCAL"]
pre, stop = os.environ.get("PRECOMMIT",""), os.environ.get("STOPGUARD","")
data = {}
if os.path.exists(p):
    with open(p) as f:
        try: data = json.load(f)
        except Exception: data = {}
    bak = f"{p}.bak.{int(time.time())}"
    os.replace(p, bak); print(f"  backed up {p} -> {bak}")
hooks = data.setdefault("hooks", {})

def has_cmd(entries, needle):
    for e in entries:
        for h in e.get("hooks", []):
            if needle and needle in h.get("command", ""):
                return True
    return False

def add(event, matcher, script):
    if not script: return
    lst = hooks.setdefault(event, [])
    if has_cmd(lst, script):
        print(f"  settings.local.json: {event} hook already present (no change)")
        return
    lst.append({"matcher": matcher,
                "hooks": [{"type": "command", "command": f"bash {script}"}]})
    print(f"  settings.local.json: added {event} hook -> {script}")

add("PreToolUse", "Bash", pre)
add("Stop", "", stop)
with open(p, "w") as f:
    json.dump(data, f, indent=2); f.write("\n")
PY
fi

echo "Done. Restart Claude Code to apply."
