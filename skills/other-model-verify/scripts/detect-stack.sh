#!/usr/bin/env bash
# other-model-verify : detect project stack and print suggested verification commands.
# READ-ONLY. Does NOT execute build/test commands — it only prints suggestions.
# The agent decides which to run and reports the results as evidence.
set -uo pipefail

ROOT="${1:-.}"
cd "$ROOT" 2>/dev/null || { echo "Path not found: $ROOT" >&2; exit 1; }

found=0
say() { printf '%s\n' "$1"; }
hdr() { printf '\n== %s ==\n' "$1"; found=1; }

has_npm_script() { [ -f package.json ] && grep -Eq "\"$1\"[[:space:]]*:" package.json; }
pkg_mgr() {
  if   [ -f pnpm-lock.yaml ]; then echo pnpm
  elif [ -f yarn.lock ];      then echo yarn
  else echo npm; fi
}

echo "Other-Model verify — stack detection for: $(pwd)"

# --- Java / Maven ---
if [ -f pom.xml ]; then
  hdr "Java / Maven (pom.xml)"
  say "mvn -q -DskipTests compile      # fast compile gate"
  say "mvn -q test                     # unit tests"
  say "mvn -q -DskipTests package      # build artifact"
fi

# --- Java/Kotlin / Gradle ---
if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  hdr "Java/Kotlin / Gradle"
  GW="gradle"; [ -x ./gradlew ] && GW="./gradlew"
  say "$GW compileJava                 # compile"
  say "$GW test                        # unit tests"
  say "$GW build                       # build"
fi

# --- Node / Frontend ---
if [ -f package.json ]; then
  PM="$(pkg_mgr)"
  if [ -f project.config.json ] || grep -Eq '"@tarojs/' package.json 2>/dev/null; then
    hdr "Taro / Mini-Program ($PM)"
    has_npm_script "build:weapp" && say "$PM run build:weapp           # build weapp"
    has_npm_script "dev:weapp"   && say "$PM run dev:weapp             # dev build"
  else
    hdr "Node / Frontend ($PM)"
  fi
  has_npm_script "lint"      && say "$PM run lint                  # lint"
  has_npm_script "typecheck" && say "$PM run typecheck             # type check"
  if ! has_npm_script "typecheck" && [ -f tsconfig.json ]; then
    say "npx tsc --noEmit               # type check (tsconfig present, no script)"
  fi
  has_npm_script "test"      && say "$PM test                      # tests"
  has_npm_script "build"     && say "$PM run build                 # build"
fi

# --- Python ---
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f pytest.ini ] || [ -f setup.py ]; then
  hdr "Python"
  say "pytest -q                      # tests (preferred)"
  say "python -m pytest -q            # tests (fallback)"
  if [ -f pyproject.toml ] && grep -q "ruff" pyproject.toml 2>/dev/null; then
    say "ruff check .                   # lint"
  fi
fi

# --- Go ---
if [ -f go.mod ]; then
  hdr "Go (go.mod)"
  say "go build ./...                 # build"
  say "go test ./...                  # tests"
  say "go vet ./...                   # static check"
fi

# --- Rust ---
if [ -f Cargo.toml ]; then
  hdr "Rust (Cargo.toml)"
  say "cargo build                    # build"
  say "cargo test                     # tests"
  say "cargo clippy                   # lint"
fi

# --- .NET ---
if ls ./*.sln >/dev/null 2>&1 || ls ./*.csproj >/dev/null 2>&1; then
  hdr ".NET"
  say "dotnet build                   # build"
  say "dotnet test                    # tests"
fi

# --- Always ---
hdr "Always (any stack)"
say "git status --short              # what changed"
say "git diff                        # review the diff before claiming done"

if [ "$found" -eq 1 ]; then : ; fi
# Note: 'Always' sets found=1, so the no-marker hint below only triggers if cd worked but
# nothing matched AND there is no git — extremely rare; keep a generic nudge instead.
echo
echo "NOTE: commands above are SUGGESTIONS. Run the ones that apply, then report the"
echo "      results as evidence. List any check you could not run as 'unverified'."
