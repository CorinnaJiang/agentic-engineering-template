#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "Usage: $0 <base-name> <branch1> [branch2 ...]"
  exit 1
fi

BASE_NAME="$1"
shift

for branch in "$@"; do
  dir="../${BASE_NAME}-${branch//\//-}"
  git worktree add "$dir" "$branch"
done
