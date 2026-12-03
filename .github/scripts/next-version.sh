#!/usr/bin/env bash
# Prints the next release version for HEAD from the titles of the PRs merged into
# master since the last version tag (Conventional Commits, enforced by the PR title
# check). Only master's own commits are read (--first-parent): a squash commit's
# subject is the PR title, a merge commit carries it as the first body line, and
# the commits inside a merged branch are never read.
#
#   - feat, and any type with a `!` before the colon (refactor(scope)!:), bumps
#     the minor: the library stays on 1.x.y, so a breaking change is a minor too;
#   - fix, perf, refactor, design, revert and backport bump the patch;
#   - the other types (ci, test, docs, chore, build, style, trivial) do not
#     release on their own.
#
# Only a `!` in the title marks a breaking change; a `BREAKING CHANGE:` footer is
# not read, since the title is what the PR title check enforces.
#
# Prints "LAST NEXT" (the last tag, then the version to release), or nothing when
# HEAD has nothing to release. Tags are bare X.Y.Z, without
# a `v`: that is the form Swift Package Manager resolves.
set -euo pipefail

last=$(git tag --merged HEAD --sort=-v:refname | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1 || true)
if [[ -z $last ]]; then
  echo "no X.Y.Z tag reachable from HEAD" >&2
  exit 1
fi

bump="none"
while IFS= read -r commit; do
  if [[ $(git rev-list --parents -n 1 "$commit" | wc -w) -gt 2 ]]; then
    subject=$(git log -1 --format=%b "$commit" | sed -n 1p)
  else
    subject=$(git log -1 --format=%s "$commit")
  fi
  if [[ $subject =~ ^feat(\([^\)]*\))?!?: || $subject =~ ^[a-z]+(\([^\)]*\))?!: ]]; then
    bump="minor"
    break
  elif [[ $bump == none && $subject =~ ^(fix|perf|refactor|design|revert|backport)(\([^\)]*\))?: ]]; then
    bump="patch"
  fi
done < <(git rev-list --first-parent "$last..HEAD")

IFS=. read -r major minor patch <<< "$last"
case $bump in
  minor) echo "$last $major.$((minor + 1)).0" ;;
  patch) echo "$last $major.$minor.$((patch + 1))" ;;
  none) ;;
esac
