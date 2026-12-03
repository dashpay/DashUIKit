#!/usr/bin/env bash
# Pins the bump rule of next-version.sh on a scratch repository: each case starts
# from a 1.2.3 tag, adds commits with the given subjects and expects a version, or
# nothing. Run from the repository root.
set -euo pipefail

script=$(pwd)/.github/scripts/next-version.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# check EXPECTED SUBJECT...: EXPECTED is the version, or "" for no release.
check() {
  local expected=$1 subject actual
  shift
  rm -rf "$work/repo"
  git init -q "$work/repo"
  (
    cd "$work/repo"
    git -c user.name=t -c user.email=t@t commit -q --allow-empty -m "feat: base"
    git tag 1.2.3
    for subject in "$@"; do
      git -c user.name=t -c user.email=t@t commit -q --allow-empty -m "$subject"
    done
  )
  actual=$(cd "$work/repo" && "$script")
  if [[ $actual != "$expected" ]]; then
    echo "FAIL: $* -> '$actual', expected '$expected'"
    failures=$((failures + 1))
  fi
}

check ""
check "" "ci: bump an action" "test: add a snapshot" "docs: typo" "chore: tidy"
check 1.2.4 "fix(toast): label" "ci: bump"
check 1.2.4 "refactor: move a token"
check 1.3.0 "fix: a" "feat(button): b" "fix: c"
check 1.3.0 "fix: a" "refactor(scroll-view)!: b" "fix: c"
check 1.3.0 "ci!: breaking only in CI still counts"
check 1.3.0 "feat(button)!: b"
check 1.2.4 "fix: bare tag form" "featx: not a type"

if (( failures > 0 )); then
  exit 1
fi
echo "next-version: all cases pass"
