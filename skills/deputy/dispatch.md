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
(cloud, builder <vendor>)`, the routine id or the Codex task URL. No plan PR. **One watcher for every slice in every project**, with Bash
`run_in_background`: `<collection>/factory/scripts/watch-all.sh <state file> [<max seconds>] [<repo> ...]`
(the collection's copy; the state file in your scratchpad, so it survives your restarts of it). It
returns only on what needs you: a PR opened or closed, a new comment, a head whose subject is
`DELIVERED`, `BLOCKED` or `<id> r<r>: answers`, or a PR's CI going from pending to all done; it
prints one line per such slice. Exit 2 (a repo without its owner) and exit 4 (three passes in a row
with a gh error, printed) mean it sees nothing: fix the call or gh's auth before you rely on it
again. Start it again after each wake; never run a second one beside it.
Give it `600` as `<max seconds>` while a Codex task runs: a Codex review shows only on its task
page, so the watcher is then also your timer (S40 waited up to 30 minutes a round on `1800`; the
human chose 10 minutes, 2026-11-25). A slice it does not list is a slice nobody watches:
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
the text.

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

### 4c. Codex side: the browser pane

The Codex CLI cannot dispatch to the current environments (openai/codex#50182, still open on 0.174.0),
and computer use is not allowed. So Codex goes through the built-in browser pane, signed in to
chatgpt.com as the human, and **never from your own context**: every browser call re-reads your
whole context (2026-11-21 to 12-07: 5,418 browser turns, 1.44B input tokens, a median context of
226k, about 12 turns per dispatch). Hand each Codex web step to the `codex-web` agent of this plugin
(Haiku, browser tools only), with the `Agent` tool. **Pass no `model`**: the agent runs on Haiku,
which is much cheaper than Sonnet and capable enough (the human, 2026-12-07: "it would be great to
use Haiku 5.5. It's a very capable model and _much_ cheaper than Sonnet"). Give it only the job and
its inputs; anything else you want to know, read from the PR or the report's final message.

- **New task** (a build or a review): write the brief to a file in your scratchpad, then ask for
  `new`, the brief file, `env` = the config's `codex_env`, model `GPT-6 Sol`. It answers
  `OK <task url>`; the URL goes on the slice's line.
- **Follow-up** (an answer round to a Codex build, a later review round): `follow-up`, the task URL,
  the brief file.
- **Read** (the timer, rounds.md): `read`, the task URL. It answers `RUNNING`, `DONE` with the final
  message verbatim, `FAILED` or `WITHHELD`.

It answers with an outcome line, a line `model | effort | env` as the page shows them, and a
`hint-drift` line (contract in `agents/codex-web.md`). Check the second line against what you asked:
a task on another model or environment is not the round you dispatched (a review on GPT-6.2 may be
withheld): do not use its result, and send the job again. A `hint-drift` other than `none`
means the Codex page changed: each entry names the step and what worked, so put it into that step of
the agent's hints, dated, as a PR on this plugin, in the same wake (not later: the next run pays for
the old hint again). Keep the old hint beside it unless the entry says it no longer works. The other outcomes (`SIGNED_OUT`, `ENV_MISSING`, `MODEL`, `NOT_SENT`, `STUCK`) map to the
failure modes below. Do not redo its steps yourself in the pane; send the same job once more, and a
second failure is a friction line and that round goes to Claude.
**The model is GPT-6 Sol** (the human, 2026-11-28); the agent sets it on every new task, and you check its report.
**The effort is High.** The composer resets to Light on every new task, and the agent sets High
unless you name another; a report that says Light is not the round you dispatched. (2026-12-09:
S436, a probe, came back on Light with one trivial call run and every question open.)
GPT-6.2 Sol and GPT-6.2 Astra keep OpenAI's standard cyber safeguards even under Daybreak Blue and
withheld a whole review as "This content can't be shown" (watane S162 r2); GPT-6 Sol gets Blue's
reduced refusals and returned the same brief.

Codex pushes and opens or updates the PR itself through its GitHub integration, as the human's
account. That account is an admin, so no ruleset holds it to `slice/*`: only the brief does. After
every Codex round, check where it pushed (`git ls-remote origin`, the PR's head branch); a push to
`main` or another project's branch is a guard breach: stop the slice and tell the human at once.

**Read a Codex result** with the agent's `read` job (a review: its final message), and on
the PR (a build or an answer: the push and the PR it opened or updated). A task that opened a second
PR instead of updating the first: close the new one with a comment pointing at the first, and name
the PR and branch in the next brief again.

**Failure modes.**
- *Signed out* (`/codex/cloud` shows a log-in button or redirects to a log-in page): never type a password or a
  code. Ask the human to sign in in the pane (or to import the chatgpt.com cookie from their own
  browser), put the slice under `Waiting on the human`, and hold its Codex rounds. A slice waiting
  more than a working day for that: run its next round with Claude on both sides, and say so.
- *The environment is missing from the picker*, or lacks this project's repository: do not create
  or edit environments (an account setting). Ask the human to add the repository to `codex_env`,
  and meanwhile build or review that slice with Claude.
- *The pane is hidden*: the agent still works; it reads text, never screenshots.
- *A result withheld* ("This content can't be shown"): check the model first; on GPT-6.2, send the
  same brief once more on GPT-6 Sol.
- *The task fails or stops* (an error on its page, or no change for two timer rounds after it says
  it is done): send the same brief once more as a new task; a second failure is a friction line, and
  that round goes to Claude.
