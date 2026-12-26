#!/usr/bin/env bash
# One review round of the current branch's commits (.agents/skills/ship-pr/REVIEW.md):
#
#   scripts/review.sh claude [--base <ref>]   # Claude, as the pr-reviewer agent
#   scripts/review.sh codex  [--base <ref>]   # Codex
#
# The reviewer works in a throwaway detached worktree of HEAD, never in the
# caller's tree: its scratch tests can't reach a commit, and half-done edits
# can't break its runs. Uncommitted changes are not reviewed. The findings
# go to <git common dir>/reviews/ (outside every worktree) and to stdout.
# Exit 3: Codex stopped on its usage limit, so the round did not happen.
set -euo pipefail

# The reviewers' models and efforts live here and nowhere else. `opus` is
# the alias of the latest Opus. REVIEW_CLAUDE_MODEL / REVIEW_CODEX_MODEL
# override them for one run.
CLAUDE_MODEL="${REVIEW_CLAUDE_MODEL:-opus}"
CLAUDE_EFFORT=xhigh
CODEX_MODEL="${REVIEW_CODEX_MODEL:-gpt-6-astra}"
CODEX_EFFORT=xhigh

# Set per project.
DEFAULT_BASE=origin/main
# Installs dependencies in the fresh worktree. Empty: nothing to install.
INSTALL='{{INSTALL}}'
# What the Claude reviewer may run besides reading files and git: the
# project's own test, type-check and build commands, as Claude Code
# permission rules joined by commas. Empty: it reads only.
REVIEWER_RUNS='{{REVIEWER_RUNS}}'

WHO="${1:-}"
case "$WHO" in
  claude | codex) shift ;;
  *)
    echo "usage: scripts/review.sh claude|codex [--base <ref>]" >&2
    exit 2
    ;;
esac
BASE="$DEFAULT_BASE"
while [ $# -gt 0 ]; do
  case "$1" in
    --base)
      BASE="${2:?--base needs a ref}"
      shift 2
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

ROOT="$(git rev-parse --show-toplevel)"
COMMON="$(git rev-parse --path-format=absolute --git-common-dir)"
case "$BASE" in
  origin/*) git -C "$ROOT" fetch -q origin "${BASE#origin/}" ;;
esac
SHA="$(git -C "$ROOT" rev-parse HEAD)"
BRANCH="$(git -C "$ROOT" rev-parse --abbrev-ref HEAD | tr '/' '-')"
if [ -n "$(git -C "$ROOT" status --porcelain --untracked-files=no)" ]; then
  echo "note: uncommitted changes are not part of this review (it reviews $SHA)" >&2
fi

TMP="$(mktemp -d "${TMPDIR:-/tmp}/review.XXXXXX")"
WT="$TMP/tree"
cleanup() {
  git -C "$ROOT" worktree remove --force "$WT" > /dev/null 2>&1 || true
  rm -rf "$TMP"
}
trap cleanup EXIT

git -C "$ROOT" worktree add -q --detach "$WT" "$SHA"
if [ -n "$INSTALL" ] && ! (cd "$WT" && bash -c "$INSTALL") > "$TMP/install.log" 2>&1; then
  tail -n 30 "$TMP/install.log" >&2
  echo "installing dependencies failed in the review worktree" >&2
  exit 1
fi

mkdir -p "$COMMON/reviews"
OUT="$COMMON/reviews/$BRANCH-$WHO-$(date +%Y%m%d-%H%M%S).md"
echo "reviewing $SHA against $BASE with $WHO; findings → $OUT" >&2

STATUS=0
if [ "$WHO" = claude ]; then
  # Edits are accepted inside the throwaway tree only (probe tests); Bash is
  # limited to reading git and running the project's own commands.
  printf '%s\n' \
    "Review the commits of this branch against $BASE: \`git diff $BASE...HEAD\`." \
    "Follow your instructions and end with your findings in the format they give." |
    (cd "$WT" && claude -p --agent pr-reviewer --model "$CLAUDE_MODEL" --effort "$CLAUDE_EFFORT" \
      --permission-mode acceptEdits --no-session-persistence \
      --allowedTools "Read,Grep,Glob,Edit,Write,Bash(git diff:*),Bash(git log:*),Bash(git show:*),Bash(git blame:*),Bash(git grep:*),Bash(git merge-base:*),Bash(ls:*),Bash(rg:*),Bash(grep:*),Bash(wc:*)${REVIEWER_RUNS:+,$REVIEWER_RUNS}") \
      > "$OUT" || STATUS=$?
  if [ "$STATUS" -ne 0 ] || [ ! -s "$OUT" ]; then
    cat "$OUT" >&2
    echo "The Claude review failed (exit $STATUS) or wrote nothing: this round did not happen." >&2
    exit 1
  fi
  cat "$OUT"
  exit 0
fi

# review_model too: a user's review_model would win over model for a review.
(cd "$WT" && "${CODEX_BIN:-codex}" review --base "$BASE" \
  -c "model=\"$CODEX_MODEL\"" -c "review_model=\"$CODEX_MODEL\"" \
  -c "model_reasoning_effort=\"$CODEX_EFFORT\"") > "$OUT" 2>&1 ||
  STATUS=$?
# The findings follow Codex's last `codex` line; everything above is its log,
# which may quote any file of the diff (this one included), so only its end
# can tell a usage limit from a finding about one.
FINDINGS="$(awk '/^codex$/ { findings = ""; next } { findings = findings $0 "\n" } END { printf "%s", findings }' "$OUT")"
LIMIT="^(ERROR:? *)?You've hit your usage limit"
if { [ "$STATUS" -ne 0 ] && tail -n 10 "$OUT" | grep -qiE "$LIMIT"; } ||
  printf '%s\n' "$FINDINGS" | grep -m 1 . | grep -qiE "$LIMIT"; then
  tail -n 5 "$OUT" >&2
  echo "Codex hit its usage limit: this round did not happen and is still owed." >&2
  exit 3
fi
if [ "$STATUS" -ne 0 ]; then
  tail -n 30 "$OUT" >&2
  echo "The Codex review failed (exit $STATUS): this round did not happen." >&2
  exit "$STATUS"
fi
# Its log's header names the model that ran; a different one is no round of this rule.
RAN="$(grep -m 1 '^model:' "$OUT" | sed 's/^model: *//' || true)"
if [ -n "$RAN" ] && [ "$RAN" != "$CODEX_MODEL" ]; then
  echo "Codex ran $RAN, not $CODEX_MODEL: this round does not count." >&2
  exit 1
fi
printf '%s\n' "$FINDINGS"
