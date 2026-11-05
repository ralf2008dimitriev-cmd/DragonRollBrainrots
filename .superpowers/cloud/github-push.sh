#!/bin/sh
# Puts Dragon Roll Brainrots in a PRIVATE GitHub repo for cloud sessions. Safe to rerun.
# - creates github.com/ralf2008dimitriev-cmd/DragonRollBrainrots (private) once and adds it as "origin"
# - stops unless the repo is private
# - refreshes branch wip-snapshot: a copy of the working tree incl. uncommitted work and .superpowers/
#   (built with a temporary index; your branches, index and working files are not changed)
# - pushes main, garden-plots, map-plaza and wip-snapshot
set -e
GH=/Users/appletest/.local/bin/gh
cd /Users/appletest/RobloxProjects/DragonRollBrainrots
git remote get-url origin >/dev/null 2>&1 || "$GH" repo create DragonRollBrainrots --private --source . --remote origin
"$GH" repo view --json visibility -q .visibility | grep -qx PRIVATE || { echo "repo is not private: stopping"; exit 1; }

# heartbeat: the cloud routine works only once this is 2.5 h old (the local session went quiet)
mkdir -p .superpowers/cloud && date -u +%Y-%m-%dT%H:%M:%SZ > .superpowers/cloud/heartbeat
IDX=$(mktemp -t snapidx)
GIT_INDEX_FILE=$IDX git read-tree HEAD
GIT_INDEX_FILE=$IDX git add -A
GIT_INDEX_FILE=$IDX git add -f .superpowers
GIT_INDEX_FILE=$IDX git rm --cached -q --ignore-unmatch agentdb.rvf agentdb.rvf.lock
# files the cloud owns stay out of the Mac's snapshot, so the cloud's merges of wip-snapshot never conflict on them
GIT_INDEX_FILE=$IDX git rm -r --cached -q --ignore-unmatch .superpowers/sdd/2026-10-30-worlds-plaza/design \
  .superpowers/sdd/2026-10-30-worlds-plaza/progress.md docs/superpowers/plans/2026-10-30-worlds-plaza.md \
  docs/superpowers/specs/2026-10-30-worlds-plaza-design.md .superpowers/cloud/shift-log.md .superpowers/cloud/LOCK
tree=$(GIT_INDEX_FILE=$IDX git write-tree); rm -f "$IDX"
prev=$(git rev-parse -q --verify refs/heads/wip-snapshot || true)
if [ -z "$prev" ] || [ "$(git rev-parse "$prev^{tree}")" != "$tree" ]; then
  parents="-p HEAD"
  if [ -n "$prev" ]; then
    parents="-p $prev"
    git merge-base --is-ancestor HEAD "$prev" || parents="$parents -p HEAD"
  fi
  export GIT_AUTHOR_NAME=appletest GIT_AUTHOR_EMAIL=appletest@Mac.home GIT_COMMITTER_NAME=appletest GIT_COMMITTER_EMAIL=appletest@Mac.home
  commit=$(printf 'wip: snapshot of uncommitted work for cloud sessions\n\nCopy of the working tree; local branches are untouched.\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>\n' | git commit-tree "$tree" $parents)
  git update-ref refs/heads/wip-snapshot "$commit"
fi

git -c credential.helper= -c "credential.helper=!$GH auth git-credential" push -u origin main garden-plots map-plaza wip-snapshot
echo "done: $("$GH" repo view --json url -q .url) (wip-snapshot $(git rev-parse --short wip-snapshot))"
