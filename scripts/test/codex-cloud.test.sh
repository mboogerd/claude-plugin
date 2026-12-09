#!/bin/sh
# scripts/test/codex-cloud.test.sh: checks codex-cloud.sh against a fake codex in a temp folder.
# Prints each failed expectation; exits 1 when one fails.
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/codex-cloud-test.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
fails=0
fail() { echo "FAIL: $*"; fails=$((fails + 1)); }

# The fake codex: FAKE_VERSION, FAKE_MODE (ok | active | error | turnfailed); logs its argv and stdin.
cat > "$T/codex" <<'EOF'
#!/bin/sh
if [ "$1" = "--version" ]; then echo "codex-cli ${FAKE_VERSION:-0.175.0}"; exit 0; fi
printf '%s\n' "$*" > "$FAKE_LOG.args"
cat > "$FAKE_LOG.stdin"
echo "error log with account id" > error.log
out=""; prev=""
for a in "$@"; do [ "$prev" = "-o" ] && out=$a; prev=$a; done
echo "Reading additional input from stdin..." >&2
case "${FAKE_MODE:-ok}" in
  ok) echo '{"type":"thread.started","thread_id":"th-1"}'; echo '{"type":"turn.completed"}'
      printf 'final words\n' > "$out" ;;
  active) echo "Error: remote thread already has an active turn" >&2; exit 1 ;;
  error) echo "Error: thread/start failed: gRPC failed; RpcStatus { code: 3 }" >&2; exit 1 ;;
  turnfailed) echo '{"type":"thread.started","thread_id":"th-2"}'
      echo '{"type":"turn.failed","error":{"message":"boom"}}'; printf 'partial\n' > "$out" ;;
esac
EOF
chmod +x "$T/codex"
export CODEX="$T/codex" FAKE_LOG="$T/log"
run() { "$HERE/codex-cloud.sh" "$@"; }

# new: brief on stdin, env and default model passed, thread recorded, DONE, error.log removed.
mkdir -p "$T/j1" && printf 'the brief\n' > "$T/j1/brief.md"
out=$(run new "$T/j1" env-123); rc=$?
[ "$out" = "DONE th-1" ] && [ $rc -eq 0 ] || fail "new: got '$out' rc $rc"
[ "$(cat "$T/j1/thread" 2>/dev/null)" = "th-1" ] || fail "new: thread file"
[ "$(cat "$T/j1/last.md" 2>/dev/null)" = "final words" ] || fail "new: last.md"
grep -q -- "exec --skip-git-repo-check --cloud --env env-123 -m gpt-6-sol --json -o last.md -" "$T/log.args" || fail "new: args $(cat "$T/log.args")"
[ "$(cat "$T/log.stdin")" = "the brief" ] || fail "new: brief not on stdin"
[ ! -e "$T/j1/error.log" ] || fail "new: error.log left behind"

# follow-up: resume with the thread and a chosen model.
mkdir -p "$T/j2" && printf 'answer this\n' > "$T/j2/brief.md"
out=$(run follow-up "$T/j2" th-9 gpt-6.2-sol); rc=$?
[ $rc -eq 0 ] && [ "$out" = "DONE th-9" ] || fail "follow-up: got '$out' rc $rc"
grep -q -- "exec resume --skip-git-repo-check th-9 --cloud -m gpt-6.2-sol --json -o last.md -" "$T/log.args" || fail "follow-up: args"

# read: a turn still running is RUNNING, exit 0.
out=$(FAKE_MODE=active run read "$T/j3" th-9); rc=$?
[ "$out" = "RUNNING th-9" ] && [ $rc -eq 0 ] || fail "read active: got '$out' rc $rc"

# an error is FAILED with codex's last error line, exit 1.
mkdir -p "$T/j4" && printf 'b\n' > "$T/j4/brief.md"
out=$(FAKE_MODE=error run new "$T/j4" env-x); rc=$?
case "$out" in "FAILED - Error: thread/start failed"*) ;; *) fail "error: got '$out'" ;; esac
[ $rc -eq 1 ] || fail "error: rc $rc"

# a failed turn is FAILED even with a final message.
mkdir -p "$T/j5" && printf 'b\n' > "$T/j5/brief.md"
out=$(FAKE_MODE=turnfailed run new "$T/j5" env-x); rc=$?
case "$out" in "FAILED th-2 "*) ;; *) fail "turn.failed: got '$out'" ;; esac

# an old CLI is refused before anything runs.
rm -f "$T/log.args"
out=$(FAKE_VERSION=0.171.0 run new "$T/j1" env-123); rc=$?
[ "$out" = "OLD_CLI 0.171.0" ] && [ $rc -eq 1 ] || fail "old cli: got '$out' rc $rc"
[ ! -e "$T/log.args" ] || fail "old cli: codex was run"

[ $fails -eq 0 ] && echo "codex-cloud.test.sh: all passed"
[ $fails -eq 0 ]
