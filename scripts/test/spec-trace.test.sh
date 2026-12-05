#!/bin/sh
# scripts/test/spec-trace.test.sh: checks spec-trace.sh on a small project made in a temp folder.
# Prints each failed expectation; exits 1 when one fails.
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
P=$(mktemp -d "${TMPDIR:-/tmp}/spec-trace-test.XXXXXX") || exit 2
trap 'rm -rf "$P" "${I:-}"' EXIT
cd "$P" || exit 2
git init -q . && git config user.email t@t && git config user.name t
mkdir -p factory spec tests ledgers
printf '[spec]\nlevels = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\n' > factory/config.toml
cat > spec/FUNCTIONAL.md <<'EOF'
# Functional

## Adding (serves V1)

- **F-ADD-1** Adds an item.
- **F-ADD-2** Removes an item.
- **F-ADD-3** Renames an item.
- **F-ADD-4** Sorts the items.
- **F-ADD-5** Shares the list.
- **F-SHW-K1** The ladder moves.
- **F-SHW-K2** This or that.
- **F-SHW-K3** Per author.

### Later

- **F-ADD-9** Syncs to a watch.

## Showing (serves V1)

- **F-SHO-1** Shows the list.
EOF
cat > factory/DONE.md <<'EOF'
### S1: adding
1. Alice adds and sorts (F-ADD-1, 4) and sees the ladder (F-SHW-K1 to K2).
Constraints: F-ADD-5 is out.
EOF
printf '## Sketched\n### S2\n1. Bob renames (F-ADD-3).\n' > factory/PLAN.md
printf '// F-ADD-1: adding works\n' > tests/add.rs
printf '| story | project | part |\n|---|---|---|\n| s | demo | F-SHO-1 |\n| s | other | F-ADD-2 |\n' > ledgers/x.md
I=$(mktemp "${TMPDIR:-/tmp}/spec-trace-issues.XXXXXX"); printf '7\tLadder motion (F-SHW-K3 not built)\n' > "$I"
git add -A && git commit -qm base
sed -i.bak 's/Sorts the items\./Sorts the items by name./; s/^- \*\*F-SHO-1\*\*.*/&\n- **F-SHO-2** Shows the count./' spec/FUNCTIONAL.md && rm spec/FUNCTIONAL.md.bak

OUT=$(sh "$HERE/spec-trace.sh" --since HEAD --ledgers ledgers --slug demo --issues-file "$I" .)
fail=0
expect() { echo "$OUT" | grep -q -- "$1" || { echo "FAIL: expected a line matching: $1"; fail=1; }; }
expect '^built F-ADD-1 spec/FUNCTIONAL.md:5 tests/add.rs:1$'
expect '^untraced F-ADD-2 '
expect '^planned F-ADD-3 .* factory/PLAN.md:3$'
expect '^changed F-ADD-4 spec/FUNCTIONAL.md:8 changed factory/DONE.md:2$'
expect '^untraced F-ADD-5 '
expect '^claimed F-SHW-K1 '
expect '^claimed F-SHW-K2 '
expect '^planned F-SHW-K3 .* #7$'
expect '^later F-ADD-9 '
expect '^planned F-SHO-1 .* ledgers/x.md:3$'
expect '^untraced F-SHO-2 spec/FUNCTIONAL.md:[0-9]* new$'
expect '^SPEC-TRACE (11 requirements: built 1, planned 3, claimed 2, changed 1, untraced 3, later 1)$'
OPEN=$(sh "$HERE/spec-trace.sh" --open --since HEAD --ledgers ledgers --slug demo --issues-file "$I" . | grep -c -v '^SPEC-TRACE')
[ "$OPEN" = 6 ] || { echo "FAIL: --open printed $OPEN requirements, expected 6"; fail=1; }

# Snake-form ids in test names: one, two joined, and none inside a longer word or without digits.
Q=$(mktemp -d "${TMPDIR:-/tmp}/spec-trace-snake.XXXXXX") || exit 2
mkdir -p "$Q/spec" "$Q/tests" "$Q/factory" && cd "$Q" && git init -q . && git config user.email t@t && git config user.name t
printf '[spec]\nlevels = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\n' > factory/config.toml
printf -- '- **DIST-F-1** Ships.\n- **DIST-F-4** Installs.\n- **DIST-F-17** Signs.\n- **DIST-F-19** Checks.\n- **HOST-F-3** Hosts.\n- **HOST-F-5** Loads.\n' > spec/FUNCTIONAL.md
printf 'fn dist_f_4_installs() {}\nfn dist_f_17_dist_f_19() {}\nfn undist_f_1() {}\nfn dist_f_1x() {}\nfn other_f_5() {}\n// HOST-F-3: hosts\n' > tests/dist.rs
git add -A && git commit -qm snake
OUT2=$(sh "$HERE/spec-trace.sh" .); rm -rf "$Q"
expect2() { echo "$OUT2" | grep -q -- "$1" || { echo "FAIL: expected a line matching: $1"; fail=1; }; }
expect2 '^untraced DIST-F-1 '
expect2 '^built DIST-F-4 .* tests/dist.rs:1$'
expect2 '^built DIST-F-17 .* tests/dist.rs:2$'
expect2 '^built DIST-F-19 .* tests/dist.rs:2$'
expect2 '^built HOST-F-3 .* tests/dist.rs:6$'
expect2 '^untraced HOST-F-5 '
[ $fail = 0 ] && echo "spec-trace.test: PASS" || { echo "$OUT"; echo "$OUT2"; exit 1; }
