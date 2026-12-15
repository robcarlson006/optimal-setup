#!/usr/bin/env bash
# Copy to <repo>/.claude/hooks/verify-on-stop.sh. Use it for unattended or long runs.
# When Claude tries to stop, it runs the repo's verify command. On failure, exit 2 sends
# the errors back to Claude so it keeps working instead of stopping.
set -u
input=$(cat)
# Don't loop forever: if this stop was already triggered by this hook, let it stop.
if printf '%s' "$input" | grep -q '"stop_hook_active": *true'; then exit 0; fi

VERIFY_CMD="${VERIFY_CMD:-./scripts/verify}"   # set per repo, e.g. "pnpm typecheck && pnpm test"
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
if ! out=$(bash -c "$VERIFY_CMD" 2>&1); then
  printf 'Verify failed (%s). Fix this before finishing:\n%s\n' "$VERIFY_CMD" "$(printf '%s' "$out" | tail -40)" >&2
  exit 2
fi
exit 0
