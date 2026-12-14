# mboogerd's Claude Code plugin

My skills (and later agents), shared across laptops.

## Install

```
claude plugin marketplace add mboogerd/claude-plugin
claude plugin install mboogerd@mboogerd
```

Update after a push: `claude plugin marketplace update mboogerd && claude plugin update mboogerd@mboogerd`.

## Layout

- `skills/`: one folder per skill.
- `scripts/`: `spec-lint.sh` (`scripts/test/spec-lint.test.sh` checks its capabilities) and `spec-quotes.sh`, used by the spec skills, and `spec-trace.sh`, the
  requirement trace the deputy runs on every wake (`scripts/test/spec-trace.test.sh` checks it).
  `codex-cloud.sh` runs the deputy's Codex Cloud tasks (`skills/deputy/dispatch.md`, 4c;
  `scripts/test/codex-cloud.test.sh` checks it). The
  watane-mods factory's `sync.sh` copies `foreman`, the `spec-*` skills and these scripts from a checkout of this repo into
  each project, because cloud sessions load no plugins.
