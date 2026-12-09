# Deputy: hand out a slice and dispatch a round

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 3. Hand out a slice

### Who builds, who reviews

Either team can run in either cloud: Anthropic's (a Claude routine, 4b) or OpenAI's (a Codex task,
4c). Choose by these, in order:
1. **In a cloud, never on the Mac.** It saves the human's machine; a check that needs a Mac goes to
   CI instead (`README`, "Nothing runs on the Mac").
2. **The reviewer is the other vendor.** A team must not review its own vendor's build, unless the
   other vendor's side is down (4c, failure modes) or the project's config fixes the reviewer
   (`[team]`, below, with its reason).
3. **Codex builds every slice.** The Anthropic budget runs out first and OpenAI's is underused, so
   every build goes to Codex and Claude only reviews (the human, 2026-12-07, replacing "two slices
   in three": "I'm still running out of Anthropic budget faster than OpenAI. Could we run all coding
   slices on OpenAI?").
4. **Only these reasons make Claude build**, written on the slice's line: a slice that needs Claude's
   agents to build, a Codex side that is down (4c, failure modes), a project without `codex_env`.
   With one side down for more than a working day, both teams run on the other, and you say so.

**The team, per repository.** The rules above are the default team, with the factory's agents.
A repository changes only what differs, in its `factory/config.toml`: `[team]` `builder =
"codex"|"claude"` fixes the builder, `reviewer = "claude"|"codex"` fixes the reviewer (it may then
be the builder's vendor; say why in the config), and `[agents]` names other agent files for a role.
Rules 1 and 4 hold for every repository.

### Hand it out

Its sketch must be on `origin/main` first (section 0). **Preflight before you dispatch.** Check what
the build will run on, from the Mac, in a minute: every release or version the slice's CI pins
exists and carries the interfaces the slice uses (a pin older than a merged interface change fails
the gate); the builder's cloud has the toolchain and repositories (read its environment and the
last task that built there; do not trust a plan note); the branch rulesets let the builder and you
push and merge; any protected environment or required reviewer on the path is named. A failed check
becomes a fix you make or a `Waiting on the human` item before the dispatch, never a failed build.
(2026-11-29: S176 went red on a v0.1.0 pin, a false "Codex has no cargo" note rerouted two builds, and
the v0.1.1 release waited on an environment reviewer nobody had named.) Then dispatch the build brief (section 4a) to the
builder's side (4b or 4c). Then write the slice into the local state file (section 0): `in flight
(cloud, builder <vendor>)`, the routine id or the Codex thread id and job folder. No plan PR. **One watcher for every slice in every project**, with Bash
`run_in_background`: `<collection>/factory/scripts/watch-all.sh <state file> [<max seconds>] [<repo> ...]`
(the collection's copy; the state file in your scratchpad, so it survives your restarts of it). It
returns only on what needs you: a PR opened or closed, a new comment, a head whose subject is
`DELIVERED`, `BLOCKED` or `<id> r<r>: answers`, or a PR's CI going from pending to all done; it
prints one line per such slice. Exit 2 (a repo without its owner) and exit 4 (three passes in a row
with a gh error, printed) mean it sees nothing: fix the call or gh's auth before you rely on it
again. Start it again after each wake; never run a second one beside it.
A Codex task needs no timer: its `codex-cloud.sh` job, also in the background, wakes you when the
task ends (4c). A slice it does not list is a slice nobody watches:
check the list against the local state file on each wake.

### 4a. The briefs

Fill each in and send it whole; a fresh session knows only its brief, the repository and the PR.

**Build** (round 0, to the builder):
```
You are the build team for slice <id> of <owner/repo>: <story>. Follow .claude/skills/foreman/SKILL.md
as a cloud build team (sections 1, 2, 4, 5). The sketch: factory/PLAN.md, "<id>". Work on branch
slice/<id> from origin/main; push only that branch; open its PR against main; never merge, never
arm auto-merge. The review team is <other vendor>; you will not hear from it in this session.
<When it runs beside a slice whose interface it needs (section 1, item 3): Slice <x> (PR #<n>, branch
slice/<x>) runs beside you: build against its interface as it is on that branch, add your files next
to it, edit none of its files beyond a wiring line, and merge main into slice/<id> once it merges.>
```

**Review** (round `r`, to the reviewer):
```
You are the review lead for PR #<n> (<owner/repo>, branch slice/<id>), round <r>; the trend so far
(blocking/polish per round): <trend, or "none">; reviewed sha: <sha, or "none">.
Your whole job is <Claude: in review-lead.md; fetch it first and follow it:
curl -fsSL https://raw.githubusercontent.com/mboogerd/claude-plugin/<sha>/skills/deputy/review-lead.md
If the fetch fails, review nothing and end with "BLOCKED: review-lead.md not fetched" and the error.
Codex: below>; this brief only fills it in.
<Claude: post the review as one PR comment with your GitHub tools; if you have none, end with it as
your final message. Codex: end with it as your final message.>

<Codex only: the text of review-lead.md, beside this skill, verbatim>
```
The lead's rules live only in [review-lead.md](review-lead.md): a cloud session loads no plugins,
and no project keeps a copy that could go stale. A Claude routine fetches them from this plugin's
public repository at the commit you run, `<sha>` = `jq -r '.plugins["mboogerd@mboogerd"][0].gitCommitSha'
~/.claude/plugins/installed_plugins.json`, so the round's rules cannot change under it. Never paste
them into a routine: `RemoteTrigger` `create` echoes the whole body back three times, 10k to 25k
tokens of your context per review dispatch (2026-11-24 to 12-08), and so does copying an old
routine's prompt with `get`. A Codex brief goes through a file (4c) and costs nothing, so it keeps
the text. A Codex task starts from each repository's `origin/main`, never from your checkout: a
review or answer brief names the branch, and the team fetches and switches to it.

**Answer** (round `r`, to the builder):
```
You are the build team for PR #<n> (<owner/repo>, branch slice/<id>). Review round <r> asks for
changes: <link to the review comment>. Follow .claude/skills/foreman/SKILL.md section 6: answer
every blocking finding (fixed in <sha> / disagree: <why>; polish only where it is cheap), <the
deputy's rulings, if any>, run the touched tests and the gate, push once,
last commit "<id> r<r>: answers" with one line per finding in its body. Never merge.
```

### 4b. Claude side: a routine

Round 0 and each fresh round: a one-off routine (`RemoteTrigger`, action `create`):

```json
{"name": "<build|review|answer> <project> <id> r<r>", "run_once_at": "<now + 1 min, UTC, RFC3339>", "clear_mcp_connections": true,
 "job_config": {"ccr": {"environment_id": "<config cloud_env>",
  "session_context": {"model": "<config foreman_model>",
   "sources": [{"git_repository": {"url": "https://github.com/<config repo>"}}],
   "allowed_tools": ["Bash", "Read", "Write", "Edit", "Glob", "Grep", "Agent", "SendMessage"]},
  "events": [{"data": {"uuid": "<new lowercase uuid>", "session_id": "", "type": "user",
   "parent_tool_use_id": null, "message": {"role": "user", "content": "<the brief>"}}}]}}}
```

One source only: with two, the session starts outside the project. **A new routine for every round**;
never `update` and `run` an old one, which fires its old brief. The PR thread is the new session's
memory. A Claude reviewer has the `Agent` tool for the three review subagents.

**One writer per branch.** Before you start an answer or build routine on `slice/<id>`, check that no
earlier session still writes it: `list_runs` on the slice's last Claude build or answer routine; if
its session's `last_event_at` is under 20 minutes old, or the branch got a push after the review
you are answering, that session is still at work. Wait for its push (the watcher) instead of starting
a second writer. Two writers on one branch cost a whole run, as on S118 r1.

### 4c. Codex side: `codex exec --cloud`

Codex runs from the command line (codex-cli 0.175.0 or later; `codex exec --cloud`, verified
2026-12-09), through this plugin's `scripts/codex-cloud.sh`. It replaced the browser pane and the
`codex-web` agent: no browser turn re-reads your context, and the job wakes you when the task ends.
Never use computer use for Codex. Each job gets a folder of its own in your scratchpad,
`<scratchpad>/codex/<project>-<id>-r<r>-<kind>/`, with the brief written whole to `brief.md` there.
Start every `new` and `follow-up` with Bash `run_in_background`: a turn can take hours.

- **New task** (a build or a review): `scripts/codex-cloud.sh new <dir> <env id>`. The
  thread id appears in `<dir>/thread` as soon as the task starts; put it and the folder on the
  slice's line in the local state file.
- **Follow-up** (an answer round to a Codex build, a later review round to the same reviewer):
  `scripts/codex-cloud.sh follow-up <dir> <thread>`, a new folder with the new brief. The thread
  keeps its workspace and history: the branch it pushed is still checked out.
- **Read** (after a handover, or when a job's process is gone): `scripts/codex-cloud.sh read <dir>
  <thread>`, in the foreground; it takes about a minute.

It prints one line: `DONE <thread>` (the final message is `<dir>/last.md`), `RUNNING <thread>`
(read only), `FAILED <thread> <why>` or `OLD_CLI <version>`. The project's `codex_env` names the
environment; the CLI takes only its id, which the collection's `factory/codex-envs.toml` gives
(`<name> = "<id>"`, the collection being private). **The model is GPT-6 Sol** (the human, 2026-11-28), the
script's default `gpt-6-sol`; never pass another. GPT-6.2 Sol and GPT-6.2 Astra keep OpenAI's
standard cyber safeguards even under Daybreak Blue and withheld a whole review as "This content
can't be shown" (watane S162 r2); GPT-6 Sol gets Blue's reduced refusals and returned the same
brief. `--cloud` takes no `--cyber-access-program`: Daybreak comes with the account, as on the web.
Killing a job does not stop its cloud turn (verified 2026-12-09), so a lost job is not a lost round:
`read` it, and start a new one only on `FAILED`.

Codex pushes and opens or updates the PR itself with `git` and `gh`, as the human's account (the
environment's `GH_TOKEN`, verified 2026-12-09). That account is an admin, so no ruleset holds it to
`slice/*`: only the brief does. After every Codex round, check where it pushed (`git ls-remote
origin`, the PR's head branch); a push to `main` or another project's branch is a guard breach: stop
the slice and tell the human at once.

**Read a Codex result** in `<dir>/last.md` (a review: its final message, which you carry to the PR,
rounds.md), and on the PR (a build or an answer: the push and the PR it opened or updated). A task
that opened a second PR instead of updating the first: close the new one with a comment pointing at
the first, and name the PR and branch in the next brief again.

**Failure modes.**
- *`OLD_CLI`*: ask the human to update Codex (`codex update`); meanwhile that round goes to Claude.
- *Signed out* (`FAILED` naming authentication or log-in): never type a password or a code. Ask
  the human to run `codex login`, put the slice under `Waiting on the human`, and hold its Codex
  rounds. A slice waiting more than a working day for that: run its next round with Claude on both
  sides, and say so.
- *The environment is refused* (`FAILED` with `RpcStatus { code: 3 }` on `thread/start`), or it lacks
  this project's repository: do not create or edit environments (an account setting). Ask the human
  to check the id in `factory/codex-envs.toml` and the environment's repositories. The id comes from the Codex TUI's
  environment picker (feature `tui_multi_backend`, then `⌃x b` to Cloud and the
  `tui.keymap.global.choose_cloud_environment` key): it writes the id it picked under
  `[tui.default_cloud_environments]` in `~/.codex/config.toml`. Meanwhile build or review that
  slice with Claude.
- *A result withheld* ("This content can't be shown"): send the same brief once more as a new task;
  a second time is a friction line, and that round goes to Claude.
- *The task fails or stops* (`FAILED`, or a `DONE` whose message says it could not finish): send the
  same brief once more as a new task; a second failure is a friction line, and that round goes to
  Claude.
