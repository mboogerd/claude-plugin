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
## Goals
- **V1 Lists.** A household keeps one list.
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
## Goals served
| Goal | How |
|---|---|
| V1 | carries the list |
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
for c in sync peers; do cat > net/$c/VISION.md <<X
# net/$c: charter
## Goals served
| Goal | How |
|---|---|
| V1 | keeps the list in $c |
X
done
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

# Not adopted: the capabilities are guessed from the folders.
git checkout -q -- . && printf 'spec = ["spec/VISION.md", "spec/FUNCTIONAL.md", "spec/TECHNICAL.md"]\n' > factory/config.toml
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
