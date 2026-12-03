#!/usr/bin/env bash
# Pins the bump rule of next-version.sh on scratch repositories: each case starts
# from a 1.2.3 tag, adds master commits with the given subjects and expects
# "LAST NEXT", or nothing. Run from the repository root.
set -euo pipefail

script=$(pwd)/.github/scripts/next-version.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

# The developer's own git config (signing, hooks, default branch) stays out.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

# repo: a fresh repository on master with one commit, tagged 1.2.3.
repo() {
  rm -rf "$work/repo"
  git init -q -b master "$work/repo"
  cd "$work/repo"
  git commit -q --allow-empty -m "feat: base"
  git tag 1.2.3
}

commit() {
  git commit -q --allow-empty -m "$1"
}

# merge_pr TITLE BRANCH_SUBJECT...: merges a branch with these commits the way the
# merge button does, with the PR title as the first body line.
merge_pr() {
  local title=$1 subject
  shift
  git checkout -q -b pr
  for subject in "$@"; do
    commit "$subject"
  done
  git checkout -q master
  git merge -q --no-ff pr -m "Merge pull request #1 from dashpay/pr" -m "$title"
  git branch -q -D pr
}

# expect NAME EXPECTED: runs the script in the current repository. Each case runs
# in a subshell and ends with expect, whose status is the case's.
expect() {
  local actual
  actual=$("$script")
  if [[ $actual != "$2" ]]; then
    echo "FAIL: $1 -> '$actual', expected '$2'"
    return 1
  fi
}

# check EXPECTED SUBJECT...: squash commits with these subjects.
check() {
  local expected=$1 subject
  shift
  (
    repo
    for subject in "$@"; do
      commit "$subject"
    done
    expect "$*" "$expected"
  ) || failures=$((failures + 1))
}

check ""
check "" "ci: bump an action" "test: add a snapshot" "docs: typo" "chore: tidy"
check "1.2.3 1.2.4" "fix(toast): label" "ci: bump"
check "1.2.3 1.2.4" "refactor: move a token"
check "1.2.3 1.3.0" "fix: a" "feat(button): b" "fix: c"
check "1.2.3 1.3.0" "fix: a" "refactor(scroll-view)!: b" "fix: c"
check "1.2.3 1.3.0" "ci!: breaking only in CI still counts"
check "1.2.3 1.3.0" "feat(button)!: b"
check "1.2.3 1.2.4" "fix: bare tag form" "featx: not a type"

(
  repo
  merge_pr "fix(toast): label" "wip" "more wip"
  expect "merge: the title releases, not the branch commits" "1.2.3 1.2.4"
) || failures=$((failures + 1))
(
  repo
  merge_pr "ci: tidy" "feat: stray feature commit" "wip!: stray breaking commit"
  expect "merge: branch commits do not bump" ""
) || failures=$((failures + 1))
(
  repo
  commit "fix: a"
  git tag 1.9.0
  commit "fix: b"
  git tag 1.10.0
  commit "fix: c"
  expect "the highest tag is the base" "1.10.0 1.10.1"
) || failures=$((failures + 1))
(
  rm -rf "$work/repo"
  git init -q -b master "$work/repo"
  cd "$work/repo"
  commit "feat: a"
  if "$script" 2> /dev/null; then
    echo "FAIL: no tag -> passed, expected an error"
    exit 1
  fi
) || failures=$((failures + 1))

if (( failures > 0 )); then
  exit 1
fi
echo "next-version: all cases pass"
