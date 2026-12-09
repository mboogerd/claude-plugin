---
name: codex
description: Use when dispatching Codex Cloud tasks, reading their results, or running local codex exec/review from scripts.
---

# Codex from scripts

Cloud tasks verified live on this Mac with `codex-cli 0.175.0` (2026-12-09): new tasks, follow-ups,
a push from the cloud, and a local process killed mid-turn. The local part below was verified on
0.171.0. For the deputy's dispatch, use `scripts/codex-cloud.sh` of this plugin, which wraps all of it.

## Dispatch and collect cloud work

Since 0.175.0 a cloud task is a `codex exec` with `--cloud`; the old `codex cloud` subcommands
(`exec`, `status`, `list`, `diff`, `apply`) are gone.

```sh
codex exec --cloud --env "$ENV_ID" -m gpt-6-sol --json -o last.md - < brief.md > events.jsonl
codex exec resume "$THREAD" --cloud -m gpt-6-sol --json -o last.md - < followup.md > events.jsonl
```

- The command waits until the cloud turn ends and prints its events (`--json`: `thread.started`
  with `thread_id` first, then `item.completed` agent messages, then `turn.completed`); `-o` writes
  the final message. Exit 0 on success. Run it in the background: a turn can take hours.
- Killing the local process does not stop the cloud turn. A `resume` while it still runs fails at
  once with `remote thread already has an active turn`; that is how to tell it is running.
- A follow-up (`exec resume <thread> --cloud`) keeps the thread's workspace and history: the branch
  the task switched to is still checked out.
- Without `--env`, the task runs in an environment Codex makes for the current folder's GitHub
  repository: that repository only, no Rust toolchain. Pass `--env` for anything real.
- `--env` takes the environment's **id**, never its name: a name, an old `ccarenv_...` id or a
  `...~cecfg_...` id fails with `thread/start failed: gRPC failed ... RpcStatus { code: 3 }`. Find the
  id with the TUI's picker: set `tui_multi_backend = true` under `[features]` and a key for
  `tui.keymap.global.choose_cloud_environment` in `~/.codex/config.toml`, start `codex`, press
  `⌃x b` until it shows Cloud, press that key and pick. The TUI then writes the id, of the form
  `<uuid>~asenvcfg_<hex>`, under `[tui.default_cloud_environments."<folder>"]`. Inside a task it shows
  as `CODEX_ENVIRONMENT_ID`, base64-encoded; that form is not accepted by `--env` either.
- `--cloud` refuses `--trust`, `--ephemeral`, `--ignore-rules`, `--thread-source`,
  `--cyber-access-program` and `--output-schema`. Daybreak access comes with the account.
- A `-c` override, `--enable` or `--disable` makes the TUI run without its shared background server;
  the cloud picker needs the setting in `config.toml` instead.
- The task starts at each repository's `origin/main` (there is no `--branch`); it does not see local
  commits. Its checkouts are on a local branch `work`, with `origin` set.
- In the watane environment the task has `GH_TOKEN` for the human's GitHub account: `git push` and
  `gh` work (a probe branch was pushed and deleted, 2026-12-09). Brief it on which branch it may push.

## Local non-interactive execution and review

```sh
codex exec -C "$REPO" -s workspace-write \
  -c sandbox_workspace_write.network_access=true \
  --json -o final.txt "Implement the scoped task and run its checks" </dev/null
codex exec --skip-git-repo-check -s read-only "Analyze this directory" </dev/null
codex review --uncommitted </dev/null
codex review --base main </dev/null
codex review --commit "$SHA" --title "Change title" </dev/null
codex exec --json -o review.txt review --base main </dev/null
```

- Sandbox values: `read-only`, `workspace-write`, `danger-full-access`.
  Workspace-write network access defaults false in the versioned config schema;
  the override above enables it subject to host policy. Network connectivity was
  not probed inside a local generated shell command. `--add-dir DIR` adds writable roots.
  `--dangerously-bypass-approvals-and-sandbox` disables both protections; use only
  when explicitly justified by an externally sandboxed execution environment.
- `exec` is headless; source defaults approval policy to `never`. Explicit sandbox
  and configuration choices make scripts predictable. `--skip-git-repo-check`
  permits execution outside a Git repository; it does not create one.
- Even with a positional prompt, piped stdin is read to EOF and appended as a
  `<stdin>` block. Use `</dev/null` when there is no input; an inherited open pipe
  can otherwise stall. Omitted prompt or `-` reads the prompt from stdin.
- Normal scripted exec stdout is the final message; progress/diagnostics go to stderr.
  `--json` changes stdout to JSONL events: observed `thread.started`, `turn.started`,
  `item.completed` with `item.type="agent_message"` and `item.text`, then
  `turn.completed` with usage. `-o FILE` writes final text separately (verified).
  Check process exit status and error events, not merely whether a file exists.
- `--ephemeral` avoids session persistence; it does not mean no filesystem writes.
- `codex review [OPTIONS] [PROMPT]` is local, non-interactive. Choose ONE of
  `--uncommitted`, `--base BRANCH`, `--commit SHA`, or custom prompt; selectors
  conflict with one another and with a prompt. `--title` requires `--commit`.
  Use `codex exec --json -o FILE review ...` for structured events/final capture.
  Review help/source were checked; a full review run was not performed.

Verification sources: installed `--help` and live runs; for the local part, [local exec](https://github.com/openai/codex/blob/rust-v0.171.0/codex-rs/exec/src/lib.rs), [config schema](https://github.com/openai/codex/blob/rust-v0.171.0/codex-rs/core/config.schema.json).
