#!/bin/sh
# Keeps the code on `main` level with cplieger/animap.
#
# This runs from outside this repository (a scheduled job on the machine that
# holds a credential able to push workflow files) rather than from a workflow,
# because a GITHUB_TOKEN may not create or update anything under
# .github/workflows/ and upstream changes its own workflows regularly. See
# FORK.md.
#
# It is a plain merge, never a rebase: every upstream commit stays in this
# fork's history under its own authorship, so `git log` here is a superset of
# upstream's and nothing upstream wrote is rewritten.
#
# Exit codes: 0 = in sync (merged or already level), 1 = the merge or the push
# failed, 2 = the repository is not in the state this script expects (wrong
# branch, dirty tree).
set -eu

UPSTREAM_URL=${UPSTREAM_URL:-https://github.com/cplieger/animap.git}
REPO=${REPO:-/opt/data/dev/theintrodb/animap}

cd "$REPO"

branch=$(git rev-parse --abbrev-ref HEAD)
if [ "$branch" != "main" ]; then
  echo "refusing to run: on branch '${branch}', not 'main'" >&2
  exit 2
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "refusing to run: working tree is not clean" >&2
  git status --short >&2
  exit 2
fi

# A real remote, not a bare fetch: the pre-push guard here only identity-checks
# commits that are on no remote, so upstream's commits have to be reachable from
# a remote-tracking ref for a mirror merge to be publishable at all.
git remote | grep -qx upstream || git remote add upstream "$UPSTREAM_URL"
git fetch --quiet upstream main
git fetch --quiet --no-tags upstream '+refs/tags/*:refs/tags/*'

target=$(git rev-parse upstream/main)
if git merge-base --is-ancestor "$target" HEAD; then
  echo "main already contains upstream/main at ${target}"
  exit 0
fi

git merge --no-edit -m "chore(sync): merge upstream cplieger/animap@$(git rev-parse --short "$target")" "$target"

# The merge is a claim; this reads it back before the push.
if ! git merge-base --is-ancestor "$target" HEAD; then
  echo "merge did not bring ${target} into main" >&2
  exit 1
fi

git push origin HEAD:main
git push --quiet origin '+refs/tags/*:refs/tags/*' 2>/dev/null || true

echo "main is level with upstream at ${target}"
