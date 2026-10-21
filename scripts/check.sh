#!/bin/sh
# Local validation for `brand-kit` (GOVERNANCE.md section 6.6).
#
# This repository commits no workflows: every check runs on the machine that made
# the change. Run from anywhere:
#
#   scripts/check.sh                  # every check
#   scripts/check.sh index            # only the named checks
#
# Exit code: 0 every check passed, 1 one or more failed, 2 usage error.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

default_checks="json tokens index naming reuse gitleaks"
if [ "$#" -gt 0 ]; then
  checks="$*"
else
  checks="$default_checks"
fi

builder="${BUILDER:-$(cd "$root/.." && pwd)/builder}"

groups="app-icon avatar badge banner favicon icon logo pattern reference social"
loose="ASSETS-INDEX.md BRANDING.md CHANGELOG.md LICENSE SKILL.md brand-tokens.json brand.css browserconfig.xml head-snippet.html site.webmanifest"

failures=""
skips=""

pass() { echo "==> $1: ok"; }
fail() { echo "==> $1: FAILED" >&2; failures="$failures $1"; }
skip() { echo "==> $1: skipped ($2)"; skips="$skips $1"; }

kit_total() {
  total=0
  for dir in $groups; do
    total=$((total + $(find "$dir" -type f | wc -l)))
  done
  for file in $loose; do
    [ -f "$file" ] && total=$((total + 1))
  done
  echo "$total"
}

for check in $checks; do
  case "$check" in
  json)
    status=0
    for file in $(find . \( -name '*.json' -o -name '*.webmanifest' \) -not -path './.git/*' | sort); do
      if python3 -m json.tool "$file" >/dev/null 2>&1; then
        echo "    valid JSON: $file"
      else
        echo "    invalid JSON: $file" >&2
        status=1
      fi
    done
    if [ "$status" -eq 0 ]; then pass json; else fail json; fi
    ;;
  tokens)
    if python3 -c '
import json, sys
with open("brand-tokens.json", encoding="utf-8") as handle:
    tokens = json.load(handle)
missing = [key for key in ("name", "version", "color") if key not in tokens]
if missing:
    sys.exit("brand-tokens.json is missing: " + ", ".join(missing))
if not isinstance(tokens["color"], dict) or not tokens["color"]:
    sys.exit("brand-tokens.json has no colour group")
'; then
      pass tokens
    else
      fail tokens
    fi
    ;;
  index)
    status=0
    # Every directory count printed in BRANDING.md must match the files on disk.
    for dir in $groups; do
      actual=$(find "$dir" -type f | wc -l | tr -d ' ')
      declared=$(sed -n "s/^[├└]── $dir\/ *\([0-9][0-9]*\) files.*/\1/p" BRANDING.md)
      if [ -z "$declared" ]; then
        echo "    BRANDING.md has no count for $dir/" >&2
        status=1
      elif [ "$declared" != "$actual" ]; then
        echo "    BRANDING.md says $dir/ has $declared files; found $actual" >&2
        status=1
      fi
    done
    # The total printed in ASSETS-INDEX.md must match the whole kit.
    actual=$(kit_total)
    declared=$(sed -n 's/^\*\*\([0-9][0-9]*\) files.*/\1/p' ASSETS-INDEX.md)
    if [ -z "$declared" ]; then
      echo "    ASSETS-INDEX.md has no file total" >&2
      status=1
    elif [ "$declared" != "$actual" ]; then
      echo "    ASSETS-INDEX.md says $declared files; found $actual" >&2
      status=1
    fi
    if [ "$status" -eq 0 ]; then pass index; else fail index; fi
    ;;
  naming)
    lint="$builder/target/debug/zarish-naming-lint"
    if [ ! -x "$lint" ]; then
      skip naming "build it with: cargo build -p zarish-naming-lint (in builder)"
    elif "$lint" check --repo "$root" --name brand-kit \
      --config "$builder/policies/naming.toml"; then
      pass naming
    else
      fail naming
    fi
    ;;
  reuse)
    if ! command -v reuse >/dev/null 2>&1; then
      skip reuse "reuse is not installed"
    elif reuse lint; then
      pass reuse
    else
      fail reuse
    fi
    ;;
  gitleaks)
    if ! command -v gitleaks >/dev/null 2>&1; then
      skip gitleaks "gitleaks is not installed"
    elif gitleaks detect --no-git --redact --source .; then
      pass gitleaks
    else
      fail gitleaks
    fi
    ;;
  *)
    echo "unknown check: $check" >&2
    echo "known checks: $default_checks" >&2
    exit 2
    ;;
  esac
done

echo
if [ -n "$skips" ]; then
  echo "skipped:$skips"
fi
if [ -n "$failures" ]; then
  echo "failed:$failures" >&2
  exit 1
fi
echo "all checks passed"
