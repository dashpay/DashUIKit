#!/usr/bin/env bash
# Prints the next release version for HEAD from the squashed PR titles since the
# last version tag (Conventional Commits, enforced by the PR title check):
#
#   - feat, and any type with a `!` before the colon (refactor(scope)!:), bumps
#     the minor: the library stays on 1.x.y, so a breaking change is a minor too;
#   - fix, perf, refactor, design, revert and backport bump the patch;
#   - the other types (ci, test, docs, chore, build, style, trivial) do not
#     release on their own.
#
# Prints nothing when HEAD has nothing to release. Tags are bare X.Y.Z, without
# a `v`: that is the form Swift Package Manager resolves.
set -euo pipefail

last=$(git tag --merged HEAD --sort=-v:refname | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1 || true)
if [[ -z $last ]]; then
  echo "no X.Y.Z tag reachable from HEAD" >&2
  exit 1
fi

bump="none"
while IFS= read -r subject; do
  if [[ $subject =~ ^feat(\([^\)]*\))?!?: || $subject =~ ^[a-z]+(\([^\)]*\))?!: ]]; then
    bump="minor"
    break
  elif [[ $bump == none && $subject =~ ^(fix|perf|refactor|design|revert|backport)(\([^\)]*\))?: ]]; then
    bump="patch"
  fi
done < <(git log --format=%s "$last..HEAD")

IFS=. read -r major minor patch <<< "$last"
case $bump in
  minor) echo "$major.$((minor + 1)).0" ;;
  patch) echo "$major.$minor.$((patch + 1))" ;;
  none) ;;
esac
