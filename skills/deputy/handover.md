# Deputy: hand over, take over

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 8. Hand over to a fresh deputy

Every wake re-reads your whole context, so a long-lived deputy costs more per wake than a slice's work:
deputy-3 ran 22 hours to a median of 490k tokens per call, 765M tokens in all. But a handover costs
too: a fresh deputy re-reads the plan, the specs and every wait. The old trigger, three merged slices,
fired about every 3 hours at 14 slices a day, while the deputies' context sat under 200k (five
handovers on 2026-11-28/29). The human changed it (2026-11-29). **On every wake**, before anything
else, check your context with `get_usage` (`session_id` "self"). Hand over when it is over 300k
tokens, or as a backstop when you have run 12 hours. The number of merges does not count. If either
holds, finish only the step in hand (a merge, a dispatch) and hand over now; do not wait for the next
merge:
0. Scan the front matter of the decision records since the last handover (`deliberation.md`,
   section 7): a `trigger` and `docs` pair seen three times, or a human veto of a rung 2 conclusion,
   becomes a proposal to the human for a spec rule or a ladder change, since it marks a missing rule.
1. Write `## Deputy handover` at the top of each project's local state file (section 0), with no
   commit and no PR: for each slice in flight, its id, builder and
   reviewer, the routine ids, Codex task URLs or session id, PR, round, and what you wait on; questions you sent and their state; each message you received and did not finish acting on,
   verbatim, with its sender's `local_...` id; what you decided but
   did not yet write down. A wait that is a claim (section 5, "Blocked is a claim") names its
   evidence issue `#n`, not only its conclusion. Commit what piled up in the plan worktree (section
   0), but do not push it: the next deputy sends it with the next sketch.
2. Wake the next deputy of the rotation. Three standing top-level Desktop sessions titled
   **Deputy Rock**, **Deputy Paper** and **Deputy Scissors** take turns, in that order (Scissors
   hands to Rock). The human made
   them once; none started another, so no session gets a note on another's turns. Find the next one
   by its title (`list_sessions`). It still holds its transcript from its last turn as deputy, so
   first have it clear itself: send it one message (`SendMessage`, `to` its `local_...` id)
   `Clear yourself: you are the next deputy, after <your title>.` Then wait, checking with
   `get_session` about once a minute for up to 15 minutes, until it is idle with no queued message.
   Only then send the second message: `Invoke the deputy skill (/deputy <project>): you take over
   from <your title>; read '## Deputy handover' in ~/.claude/deputy/<project>.md first.` Do not send both at once:
   a clear is dropped when a message is already waiting. If it is still busy after 15 minutes, send
   the second message anyway; it takes over with its old context. You cannot clear it yourself:
   `clear_session` refuses a session you did not start. Say "invoke the deputy skill" in words: a slash command in
   another session's message does not run as a skill. Never `start_session` (refused on an automated turn, and its child would send you
   a note on every turn: deputy-6, 2026-11-25, lost a night to it) and never `claude --bg` (no
   browser pane, no routine scope: deputy-4, 2026-11-25).
3. Stop your background watchers (`TaskStop`), tell the human in one line which session now runs the
   factory, and end your turn. **Do not clear yourself.** The human keeps the last three deputies'
   transcripts readable in the app (2026-11-26): the next deputy of the rotation after the one you
   woke clears you when it hands over to you. If you are woken again before then, your context is out
   of date, so act on nothing yourself. If the message is the human's or another session's and not
   one of the rotation's own two handover messages, forward it verbatim with `SendMessage` to the
   deputy you handed over to, headed `Forwarded from <sender title> (<sender local_... id>):`, and
   reply to the sender `Handed over to <title>; forwarded your message there.` Never ask the sender
   to resend: the sender is often another session that must then chase the rotation, and on
   2026-12-01 a decision the human had approved went through three deputies before one read it.
   The deputy you forward to forwards it on in the same way if it too has handed over.

Taking over (a message from the previous deputy of the rotation, usually into an empty context):
first get the latest plugin. A clear does not reload plugins, and a slash command such as
`/reload-plugins` does not run from your own output, so update on disk and read the new text yourself:
`claude plugin marketplace update mboogerd && claude plugin update mboogerd@mboogerd`, then read
`installPath` for `mboogerd@mboogerd` in `~/.claude/plugins/installed_plugins.json`. If it differs
from the base directory this skill loaded from, read `<installPath>/skills/deputy/SKILL.md` and follow
that text instead of this one from here on, and read every other file of this plugin from
`<installPath>` too (`deliberation.md`, and the `SKILL.md` of any of its skills you invoke). The
standing sessions never restart, so this is the only way they get a new version. Then read
`## Deputy handover` in each project's local state file and take over every wait it lists: look at each listed slice's PR, CI and Codex
task page as they are now and act on what changed, since your watcher's first run only records a
baseline. Treat each inherited blocker as a claim: check its evidence issue, and add your step there
when the wait is long. Then start the one watcher (`watch-all.sh`, a fresh state file) and delete the section from the
local file. No commit, no PR.
