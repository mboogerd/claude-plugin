# Deputy: questions

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 5. Questions: decide, deliberate or ask

Answer the build team as the deputy, from the why and what and their intent. A question of how
should reach you only when its Door is C or H: the foreman settles the rest with rungs 1 and 2 in
its slice. The protocol, the record and the human's brief are in [`deliberation.md`](deliberation.md).

**Classify first** (in your head for rung 1, in the record for rungs 2 and 3), by facts: a model's
stated confidence is no signal, since models state 80 to 100% and are overconfident.
- Door H (the human's only): a change to a VISION document at any level (a goal, a boundary, a
  non-goal, a trade-off, the Priorities); a security relaxation that the security test below sends
  to the human; deleting data a person made or that cannot be restored; an act outside the
  repositories (publishing, a message to a person, money, an account); a new or archived project.
  Door C (costly to undo): an interface between parts or projects; a public interface (CLI, API, a
  file a person edits); a format on disk or on the wire; any other change to a security boundary,
  a relaxation that passes the security test included; a dependency hard to leave (a protocol, a
  storage engine, a licence); a FUNCTIONAL change that narrows what a person can do. Door none: the
  rest.
- **The security test**, for any change that weakens, narrows or skips a security check, or edits a
  line of the security section (the config's `boundaries`, "Not protected" lines too). Answer three
  questions, each with the clause or test that shows it; a guess is no answer, so read the security
  section and the code first, and answer yes to a question still open after that:
  1. Live data: can anyone read, write or speak for data a person made, a secret, a key or a
     person's voice, that they could not reach before?
  2. Boundary: does an attacker that the security section names reach an asset it could not reach
     before, or does an asset, attacker or boundary leave that section, or does a "Not protected"
     line widen to cover live data?
  3. Undo: is it hard to undo? A revert does not restore the old check, or what it wrote stays
     behind unmarked (no stamp, no separate space), is read by a peer or through a format, or is
     published. Code on main that no release carries yet is undone by a revert.
  Any yes: Door H, the human decides, once: a human answer that picks an option covers the design
  and the build that follow from it. Only a departure from that option, or a yes its brief did not
  name, goes back to them; never a second "go" on a design that does what they chose. All no: the deputy decides at rung 2, as a Door C issue; the
  `Deputy decisions` line starts `security:` and holds the check relaxed (clause quoted), the three
  answers with their evidence, and `undo: <how>`, so your next report lists it once, first. The
  slice that builds it touches a boundary, so the adversary attacks it (foreman, section 3).
- Fit: the clauses it follows (document and section) and every clause at any level against it.
  Before you write "none against", search each level of the chain for its terms: memory misses clauses.
- Kind: judgement (a trade-off the specs leave open), fact (measurable) or rule (a clause decides it).

**Rung 1, decide alone,** when Door is none, Fit names a clause it follows and none against it (or
Kind is rule), and no record in `factory/decisions/` left the question to the human. Write one line
under `Deputy decisions`: the decision, the clause, `undo: <how>`. Settle a two-way fact by a test
or a probe task, not by argument: an argument about a measurable fact is a guess.
A spec improvement that a review has checked and that is cheap to undo is rung 1 too: it needs no
separate approval from the human; only hard-to-undo choices (Door C or H) go up the ladder (the
human, 2026-11-12).

**Rung 2, deliberate** with Codex (`deliberation.md`) when rung 3 does not apply and any of these
hold: Door is C; Fit has clauses on both sides (two documents disagree, or a cross-axis conflict);
Kind is judgement with two or more viable options that change different documents; the same finding
came back twice, or the lead calls the slice stalled (before that, the reviewer keeps or drops its own finding). A
conclusion that meets the six conditions of a rational conclusion stands: write it under `Deputy
decisions` with its record, put it in the next brief to the sides it concerns, and list a Door C one
first in your next report, so the human can veto it while it is cheap.

**A cross-axis conflict** (say, project TECHNICAL against a subsystem VISION) has no fixed winner, so:
1. quote both clauses; if one is stale or the clash dissolves on a careful reading, fix that one;
2. trace each clause up to the project goal or need it serves, and write both chains in the record;
3. add an option that honours both (another part takes the job, a narrower interface, a later step);
4. deliberate; a conclusion that keeps every VISION clause stands, one that changes one goes to rung 3.

**Rung 3, ask the human,** naming the case, when any of these hold: Door includes H (deliberation may
run first to shape the brief); a deliberation ended without a rational conclusion; Kind is fact,
Door is C, and no probe within one task settles it; an open point of a draft spec blocks a build
slice; a Door C conclusion came from the Claude fallback, not Codex. Do not ask "to be safe": every
needless question spends the human's attention.

While a rung 2 or 3 question is open, the main line keeps moving: the build team builds the
recommended option on the slice's branch, or the option that keeps the others open, so the answer
turns into a merge, not a start. Upkeep fills only lanes the main line cannot use.

**Blocked is a claim, not a state.** "This waits on the human", "this lane is blocked" and "there
is nothing to do" are claims, whoever made them (a team, an earlier deputy, you). Spend on checking
one in proportion to what accepting it costs: nothing for a minute's wait, a quick look after a few
minutes, real research when hours are at stake. Keep the evidence in one GitHub issue per open
claim, labelled `evidence`, in the project that owns the fact (in the collection's repository when
the claim spans projects): the claim, what was checked and how, what is still unknown. Whoever comes
next first checks the thread, which costs less than redoing it, then adds a step of its own as a
comment, so the evidence grows with the wait. Close the issue with its conclusion; `PLAN.md` links
only `#n`. The repositories are public: log only what may be public (no secret, token, personal
data or private conversation, nothing the human called private). On 2026-11-26 two claims relayed
unchecked across three deputies cost hours: S138 "needs a watane release" (CI built watane from a
pinned commit; one line bumps it) and watane step 6 "needs the new repository" (the next slice was a
design slice that needs none).

When a decision changes a fact, the build team writes it into the spec that owns it with the
`spec-change` skill.

**Every question to the human is one GitHub issue labelled `human-gate`**, in the project that owns
it (create the label once), so every session reads one list and none asks twice. Before you ask,
search it: `gh search issues --label human-gate --owner <each owner in projects.toml> --state all
<topic>`. An open issue is already asked: wait, or point the human at it. A closed one is answered:
act on its last comment. Else open one with the brief (the repositories are public: only what may be
public), link it under `Waiting on the human`, and go on. Use `AskUserQuestion` only while the human
is at the keyboard: on a turn their own message started, or one they started this session with.
Never when they said they are away. Whoever receives an answer, in any session, first comments the
human's words on the issue and closes it, then acts; `Human answers` in `PLAN.md` links the closed
issue, and the record's `human:` line names it. 2026-12-06: an approval given to one deputy was asked
again by the sync session twice, because answers lived in session transcripts and unpushed plan
commits.

**A real blocker only the human can clear goes to them at once, with a fix ready.** It counts when
work is held up now, or keeps failing, and only the human can clear it: an account or environment
setting, access, a key or secret, an approval gate, an act outside the repositories. Check the claim
first (above). Then, the same hour, not at the next report:
1. Prepare the fix so the human only has to approve or apply it: the exact setting and value, the
   script line, the command, or a branch or PR that does it.
2. Write the report into the `human-gate` issue: what is blocked and since when, what it has cost so
   far (rounds, hours, red runs), the root cause, the prepared fix, and the options with your
   recommendation and how to undo each.
3. Notify the human with `PushNotification`: one line naming the blocker and the issue link.
Meanwhile keep the lanes moving around it (above). The human, 2026-12-08, on Codex's cloud
environment lacking the app's GUI libraries, flagged by a deputy as a passing question and found by
the sync session after it had cost S428 its CI: "This is the kind of thing that's legitimately
blocking and that requires my attention (asap). I want a fix to be prepared, but I also want a
report and a notification, so that I can be in the loop effectively."
