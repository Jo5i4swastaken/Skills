#!/usr/bin/env bash
# verify-phase.sh — the chain-advance gate for the Kanban Task Planner.
#
# Run this BEFORE `obra task trash` on a finished phase. Trashing a phase auto-starts the
# next one, cutting its worktree from this phase's branch tip. Every failure below is a
# failure the next phase would inherit silently.
#
# Obra has no pre-trash hook, so this is run by hand (or by the Manager) at the gate.
#
# Usage:
#   verify-phase.sh --repo <abs repo path> --branch <phase branch> --handoff <abs handoff file>
#                   [--next-base-ref <ref the NEXT phase is cut from>]
#
# Exit 0 = safe to trash. Exit 1 = do not trash; the message says what to fix.

set -uo pipefail

REPO="" BRANCH="" HANDOFF="" NEXT_BASE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --repo)          REPO="$2"; shift 2 ;;
    --branch)        BRANCH="$2"; shift 2 ;;
    --handoff)       HANDOFF="$2"; shift 2 ;;
    --next-base-ref) NEXT_BASE="$2"; shift 2 ;;
    -h|--help)       sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

for req in REPO BRANCH HANDOFF; do
  if [ -z "${!req}" ]; then
    echo "missing --$(echo "$req" | tr '[:upper:]' '[:lower:]')" >&2; exit 2
  fi
done

FAIL=0
pass() { printf '  \033[32mOK\033[0m   %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; FAIL=1; }

echo "Chain-advance gate — branch $BRANCH"

# 1. Handoff file exists and is not just the untouched template.
if [ ! -f "$HANDOFF" ]; then
  fail "handoff missing: $HANDOFF — the phase is not done, do NOT trash"
else
  if grep -qE '<(phase name|lead|branch|sha|abbrev)>|\[NN\]|_TEMPLATE' "$HANDOFF"; then
    fail "handoff still contains template placeholders: $HANDOFF"
  else
    pass "handoff written: $(basename "$HANDOFF")"
  fi
fi

# 2. Branch ref actually resolves. This is the #1 historical data-loss mode:
#    the lead committed on a detached HEAD and never ran `git switch -c`.
if ! git -C "$REPO" rev-parse --verify --quiet "refs/heads/$BRANCH" >/dev/null; then
  fail "branch '$BRANCH' does not resolve in $REPO"
  echo "       RECOVERY: find the phase worktree under ~/.obra/worktrees/, then from it run:"
  echo "         git branch $BRANCH HEAD"
  echo "       Do this BEFORE the worktree is pruned or the commits are unreachable."
else
  TIP="$(git -C "$REPO" rev-parse --short "$BRANCH")"
  pass "branch resolves at $TIP"

  # 3. Branch tip must be an authored commit, not an Obra checkpoint snapshot.
  #    Checkpoints do not carry the phase's real work forward.
  SUBJ="$(git -C "$REPO" log -1 --format=%s "$BRANCH")"
  case "$SUBJ" in
    "kanban checkpoint task:"*|"kanban-checkpoint task:"*)
      fail "branch tip is a checkpoint commit, not authored work: $SUBJ"
      echo "       The lead never made a real final commit. The next phase would miss the work." ;;
    *) pass "tip is an authored commit: ${SUBJ:0:60}" ;;
  esac

  # 4. The SHA the handoff claims must actually be on this branch.
  CLAIMED="$(grep -oE '\b[0-9a-f]{7,40}\b' "$HANDOFF" 2>/dev/null \
             | while read -r c; do
                 git -C "$REPO" cat-file -e "${c}^{commit}" 2>/dev/null && echo "$c" && break
               done)"
  if [ -z "$CLAIMED" ]; then
    fail "handoff names no commit SHA that exists in $REPO"
  elif git -C "$REPO" merge-base --is-ancestor "$CLAIMED" "$BRANCH" 2>/dev/null; then
    pass "handoff SHA $CLAIMED is an ancestor of $BRANCH"
  else
    fail "handoff SHA $CLAIMED is NOT on branch $BRANCH — the handoff describes different work"
  fi
fi

# 5. The next phase's base-ref must already resolve, or it fails the moment it auto-starts.
if [ -n "$NEXT_BASE" ]; then
  if git -C "$REPO" rev-parse --verify --quiet "$NEXT_BASE" >/dev/null; then
    pass "next phase base-ref '$NEXT_BASE' resolves"
  else
    fail "next phase base-ref '$NEXT_BASE' does not resolve — it will fail to start"
  fi
fi

# 6. No lingering uncommitted work in this phase's worktree.
WT="$(git -C "$REPO" worktree list --porcelain 2>/dev/null \
      | awk -v b="refs/heads/$BRANCH" '/^worktree /{w=$2} /^branch /{if($2==b) print w}')"
if [ -n "$WT" ] && [ -d "$WT" ]; then
  if [ -n "$(git -C "$WT" status --porcelain 2>/dev/null)" ]; then
    fail "worktree $WT has uncommitted changes — they die when it is pruned"
  else
    pass "phase worktree is clean"
  fi
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "PASS — safe to run: obra task trash --task-id <id> --project-path $REPO"
  exit 0
fi
echo "BLOCKED — do not trash this phase until the failures above are fixed."
exit 1
