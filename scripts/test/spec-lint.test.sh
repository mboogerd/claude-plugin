#!/bin/sh
# scripts/test/spec-lint.test.sh: checks spec-lint.sh's capabilities (references/capabilities.md) on a
# small project made in a temp folder. Prints each failed expectation; exits 1 when one fails.
set -u
HERE=$(cd "$(dirname "$0")/.." && pwd)
P=$(mktemp -d "${TMPDIR:-/tmp}/spec-lint-test.XXXXXX") || exit 2
trap 'rm -rf "$P"' EXIT
cd "$P" || exit 2
git init -q . && git config user.email t@t && git config user.name t
mkdir -p factory spec net/sync net/peers net/src
printf '[spec]\nlevels = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\nsubsystems = ["net"]\ncapabilities = ["net/sync", "net/peers"]\n' > factory/config.toml
cat > spec/VISION.md <<'X'
# Vision
A list for a household, unlike a shared spreadsheet.
## Goals
- **V1 Lists.** A household keeps one list.
## Non-goals
- **VB1** Never a shop.
## Success
- A household of three keeps one list for a week.
X
cat > spec/FUNCTIONAL.md <<'X'
# Functional
## Requirements
### 2.1 Lists (serves V1)
- **F-LIST-1** A person adds an item.
X
cat > spec/TECHNICAL.md <<'X'
# Technical
## 1. Parts
Realises: F-LIST-1
X
cat > net/VISION.md <<'X'
# net: vision
net is the one place that carries the list between devices.
## Goals served
| Goal | How |
|---|---|
| V1 | carries the list |
## Responsibilities
- does carrying the list between devices.
## Never
- **net:VB1** Never keeps the list: the store does.
## Success
- An item added on one device shows on the other.
X
cat > net/FUNCTIONAL.md <<'X'
# net: functional
## Capabilities
| Capability | Owns |
|---|---|
| [sync](sync/FUNCTIONAL.md) | the list between devices |
| [peers](peers/FUNCTIONAL.md) | who is a peer |
## Requirements
### 1.1 Shared (serves V1)
- **net:F-NET-1** net answers what it holds.
X
cat > net/TECHNICAL.md <<'X'
# net: technical
## 1. Crate
Realises: net:F-NET-1
See TECHNICAL 3.2 for sync and peers TECHNICAL 4.1.
X
n=2; for c in sync peers; do cat > net/$c/VISION.md <<X
# net $c: vision
The $c capability is the one place that knows $c.
## Goals served
| Goal | How |
|---|---|
| V1 | keeps the list in $c |
## Responsibilities
- knows $c.
## Never
- **net:VB$n** Never keeps the list: the store does.
## Success
- $c holds after a restart.
X
n=3; done
cat > net/sync/FUNCTIONAL.md <<'X'
# net sync: functional
## Requirements
### 1.1 Sync (serves V1, F-LIST-1)
- **net:F-SYNC-1** When a phone joins, net sends it the list.
- **NET-F-7** An older id keeps its form.
X
cat > net/sync/TECHNICAL.md <<'X'
# net sync: technical
## 3. Sync
### 3.2 Order
Realises: net:F-SYNC-1, NET-F-7
Peers are found as TECHNICAL 4.1 says.
X
cat > net/peers/FUNCTIONAL.md <<'X'
# net peers: functional
## Requirements
### 1.1 Peers (serves V1)
- **net:F-PEER-1** net lists its peers.
X
cat > net/peers/TECHNICAL.md <<'X'
# net peers: technical
## 4. Peers
### 4.1 List
Realises: net:F-PEER-1
X
printf '//! The sync loop (TECHNICAL 3.2), its peers (TECHNICAL 4.1).\n' > net/src/sync.rs
mkdir -p .claude/factory wit/deps/other net/wit/deps/x
printf '# e.g. TECHNICAL 6.6\n' > .claude/factory/x.sh
printf '// TECHNICAL 19.4\n' > wit/deps/other/host.wit
printf '// TECHNICAL 19.7\n' > net/wit/deps/x/host.wit
mkdir -p ui-kit/src && printf '// see spec/TECHNICAL.md section 6\n' > ui-kit/src/kit.ts
printf 'vendored = ["ui-kit/**"]\n' >> factory/config.toml
git add -A && git commit -qm base
fail=0
expect() { # expect <pattern> <present|absent> <what>
  if grep -qE "$1" "$P/out"; then [ "$2" = present ] || { echo "FAIL: $3"; fail=1; }
  else [ "$2" = absent ] || { echo "FAIL: $3"; fail=1; }; fi
}
sh "$HERE/spec-lint.sh" "$P" > "$P/out"; st=$?
[ $st = 0 ] || { echo "FAIL: a clean project with capabilities fails:"; cat "$P/out"; fail=1; }
expect 'SPEC-LINT PASS \(0 errors' present "clean project passes with no errors"

# A section numbered in two documents of one unit, a citation of a missing section, a capability that
# its index does not link, and a capability charter that cites no goal.
printf '### 3.2 Again\nRealises: net:F-PEER-1\n' >> net/peers/TECHNICAL.md
printf 'And TECHNICAL 9.9.\n' >> net/sync/TECHNICAL.md
sed -i.bak '/peers\/FUNCTIONAL/d' net/FUNCTIONAL.md && rm net/FUNCTIONAL.md.bak
printf '# net/peers: charter\n## Mission\nThe one place that knows peers.\n' > net/peers/VISION.md
sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect 'ERROR M11 net/peers/TECHNICAL.md:[0-9]+: section 3.2 is numbered in net/sync/TECHNICAL.md' present "M11 duplicate section number"
expect 'ERROR M9 net/sync/TECHNICAL.md:[0-9]+: .*no section 9.9' present "M9 missing section across capabilities"
expect 'ERROR M6 net/FUNCTIONAL.md:1: the index does not link its capability peers' present "M6 index link"
expect 'ERROR M6 net/peers/VISION.md:0: the charter net/peers/VISION.md cites no goal' present "M6 capability charter without goals"
rm net/sync/VISION.md; sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect "ERROR M6 factory/config.toml:1: capability net/sync has no net/sync/VISION.md" present "M6 capability without a charter"
git checkout -q -- net

# A VISION off its template: a section the template lacks, one out of order, a Never line without
# an id, a file path, and a requirement id.
git checkout -q -- .
printf '## Boundaries\n- never this\n## Role\nHolder.\n' >> net/sync/VISION.md
awk '{ print } /^- \*\*net:VB1\*\*/ { print "- Never that: see net/FUNCTIONAL.md and net:F-PEER-1." }' net/VISION.md > net/v && mv net/v net/VISION.md
sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect 'ERROR M13 net/sync/VISION.md:[0-9]+: "boundaries" is not a section of the charter template' present "M13 unknown section"
expect 'ERROR M13 net/sync/VISION.md:[0-9]+: "role" is out of the template order' present "M13 order"
expect 'ERROR M13 net/VISION.md:[0-9]+: a Never line starts with its id' present "M13 Never id"
expect 'ERROR M13 net/VISION.md:[0-9]+: a VISION holds no file path' present "M13 file path"
expect 'ERROR M13 net/VISION.md:[0-9]+: a VISION cites no requirement id' present "M13 requirement id"
sed -i.bak '/^## Success/,$d' spec/VISION.md && rm spec/VISION.md.bak
sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect 'ERROR M13 spec/VISION.md:0: the project VISION has no success section' present "M13 required section"

# A flat project: a capability charter's Never id is bare.
git checkout -q -- . && rm -rf flat && mkdir -p flat && cd flat && git init -q
mkdir -p factory spec/lists
printf '[spec]\nlevels = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\ncapabilities = ["spec/lists"]\n' > factory/config.toml
printf '# Vision\nA list.\n## Goals\n- **V1 Lists.** A household keeps one list.\n## Non-goals\n- **VB1** Never a shop.\n## Success\n- One list.\n' > spec/VISION.md
printf '# Functional\nSee [lists](lists/FUNCTIONAL.md).\n' > spec/FUNCTIONAL.md
printf '# Technical\n## 1. Parts\nRealises: F-LIST-1\n' > spec/TECHNICAL.md
printf '# lists: vision\nThe one place that knows the list.\n## Goals served\n| Goal | How |\n|---|---|\n| V1 | keeps it |\n## Responsibilities\n- knows the list.\n## Never\n- **VB2** Never prices: nobody does.\n## Success\n- It holds.\n' > spec/lists/VISION.md
printf '# lists: functional\n## Requirements\n### 2.1 Lists (serves V1)\n- **F-LIST-1** A person adds an item.\n' > spec/lists/FUNCTIONAL.md
printf '# lists: technical\n## 2. Store\nRealises: F-LIST-1\n' > spec/lists/TECHNICAL.md
git add -A && git commit -qm flat
sh "$HERE/spec-lint.sh" "$P/flat" > "$P/out"
expect 'M13|M2' absent "flat project: a bare VB id on a capability Never line passes"
cd "$P"

# Not adopted: the capabilities are guessed from the folders.
git checkout -q -- . && printf 'spec = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\n' > factory/config.toml && rm -r ui-kit
sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect '^WARN' absent "unadopted project with guessed capabilities has no findings"
expect 'not adopted' present "unadopted note"
# History in a contract: a build status, a date, and an id of the records the config names.
git checkout -q -- . && printf '[spec]\nlevels = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\nsubsystems = ["net"]\ncapabilities = ["net/sync", "net/peers"]\nrecords = "S[0-9]{3}"\n' > factory/config.toml
printf 'Sync was implemented in S443 on 2026-12-01.\n' >> net/sync/TECHNICAL.md
printf 'Peers came with S123.\n' >> net/peers/TECHNICAL.md
sh "$HERE/spec-lint.sh" "$P" > "$P/out"
expect 'ERROR M12 net/sync/TECHNICAL.md:[0-9]+: "implemented in S' present "M12 build status"
expect 'ERROR M12 net/peers/TECHNICAL.md:[0-9]+: "S123" is history' present "M12 configured record id"
exit $fail
