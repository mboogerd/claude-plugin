# Deputy: sketch a slice

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 2. Sketch a slice

A slice is what a product owner asks for: a capability a person can use and see ("Alice runs X
and sees Y", "authorization", "offline sync"). Say what and why, not how: the foreman works out its
consequences for the architecture and cuts the tasks (`foreman`, section 1). Before you sketch, run
the `spec-check` skill on the documents the slice touches: a contradiction left in them comes back
as a question in every round. Note `spec-check <sha>` in `PLAN.md`: the next run checks the diff from there. In `PLAN.md` a sketch holds:
- the story or capability, and 2 to 5 outcomes that a user-sim can check on the real programs,
  as a numbered list; each outcome cites the requirement ids it delivers (`F-RAT-3`, or `F-PAG-1 to
  3, 8`). The trace reads only numbered outcomes, so a constraint line that says an id is left
  out keeps it untraced, which is what you want;
- the parts it touches (`Touches`: folders, as far as you can tell), and each interface with
  another project or the public that it creates or changes;
- `Board: <place>` when the triage board was read for it ([board.md](board.md), "Pick from it");
- constraints: what it may fake or stub, what it leaves out, decisions already taken;
- for a fix or a flake: what it protects (*guard*, *core* or *polish*);
- `Design: <link>` when it adds or changes anything a person sees (a page, a panel, a dialog, a
  flow), and `deputy compares`: you compare it before you merge (merge.md). Codex cannot read a
  Claude artifact or a chat, and left alone it piles components onto a page with no thought for
  the person using it. So before you hand such a slice out, its design sits in the repository or in
  the slice's GitHub issue, and the link points there: who the user is and what they are trying to
  do; a mockup or reference screens (an artifact's HTML or screenshots, committed or attached); and
  the shared style rules it follows (the project's UI kit or style guide, or the rules written out).
  One outcome is a visual check of the real pages against that design. No design yet: ask the
  human for it (or draft one and have them confirm it) under `Waiting on the human`, and hand the
  slice out only when it is there;
- each outcome that only a Mac or hardware can check, and the CI job that will check it.

**Trace: every requirement gets a place.** `scripts/spec-trace.sh` (SKILL.md, "The chain") lists the
requirements that nothing carries yet. Give each one its place in this order, in the same wake:
1. `changed` or `untraced`, and a sketch or a ready initiative part already covers its area and
   folders: add it to that sketch's outcomes, citing its id. A slice in flight is not re-scoped; the
   next sketch of that lane takes it.
2. It needs another project too (an interface it lacks, a part of a story): run `/decompose` for
   it, as for a new demand; the ledger places it.
3. Else it joins its project's main line at the rank of the highest Priorities outcome its area
   serves: its area's `serves` line names goals, and the vision's Priorities name the outcomes
   those goals build. Sketch it when that rank comes up, together with the other requirements of
   its area that wait, so that the slice is one capability of the right size (below). Until then,
   one open issue per area holds the ids that wait for it ("build <ids>", labelled `requirement`),
   so the next trace counts them as planned and does not list them again.
4. You think it should not be built (no longer wanted, against a Trade-off, too costly for what it
   serves): that is a spec question, never a silent skip. Propose moving it under `Later` or
   retiring it (the `spec-change` skill) to the human; until they answer it stays in the list.
5. `claimed`: a done record cites it and no test does. Old slices did not name ids in tests, and
   a claim can be wrong (ranking's F-SHW-K1, "places swap with a visible motion", was claimed by
   S249 with no motion built). Open one `upkeep` `core` issue per FUNCTIONAL area: "pin <ids>: a
   test names each id it checks; report each id with no behaviour behind it". The upkeep lane takes
   it. An id it reports as not built goes to step 3.

The trace runs with `--issues`, so an open issue labelled `requirement` or `upkeep` that cites an
id counts as planning it: steps 3 and 5 are taken once, not on every wake. Close such an issue when a slice that builds every id it lists merges (`Fixes #<n>`). A slice that
leaves any of its ids unbuilt writes `Refs #<n>` and comments the ids still open on the issue:
`Fixes` closes the whole issue on merge, which twice hid ids nobody had built.

**The first trace of a project** (no `trace <sha>` yet) lists everything its old records never
cited: hundreds of ids in an older project. Do not sketch them all at once. Open the step 5 issue
per area for each `claimed` id, and for the `untraced` ones of an area you can see built in the code
(the page, the interface) too; put the rest through steps 1 to 4. Then record `trace <sha>`.

**Gate scan, at every sketch.** Scan three slices ahead, not just the one you sketch. For the main
line's next three slices (or what is left of its stage, whichever is shorter), read each one's
prerequisite or dependency column in the spec, the open door and decision rows, and the next
sketches. Mark each prerequisite that only the human can provide: a decision, an account or sign-in,
a key, a repository setting, an approval gate (a protected environment, a ruleset), or a release.
Check each against live state (it may already be met). Put every one still open under `Waiting on
the human` now as `Ahead (needed by <slice>, ~<when>)`, with its options and your recommendation, and
ask them in one batch. Do not wait until the slice is sketched. (2026-11-25 to 11-29: five human
gates on watane's main line surfaced one after another, each about a day after the last answer,
and most were already in the spec's door table.)

**Revisit scan, at every sketch.** List the open `revisit` issues of every project the sketch
touches or serves. When the sketch makes one's condition true (it runs turns in parallel, adds a
caller, lifts a limit), the risk is live again: add its fix as an outcome of that sketch, or rule
again on the issue (accept anew, with why) before you hand the slice out.

**A release is never gated on a Mac test.** After each release, a full local Mac test with the real
providers goes under `Waiting on the human` as `After release: Mac test <version>`, marked non-blocking.
Collect its results whenever it has run, and turn each failure into an issue or a fix slice. No slice,
merge or release waits for it (the human, 2026-11-30: it "shouldn't block anything from making further
progress").

A story that needs another project too (a client and the service part it needs) becomes one
slice per project, with the interface between them written the same in both sketches, with its
contract tests. Hand out the provider's slice first, and the consumer's when the provider has merged
or its branch passes the contract tests (section 1, step 3): the consumer builds on the real
dependency. It builds on a fake beside the provider only when its ledger line allows it (decompose,
section 3, Fakes: a need, and contract tests the fake passes); its last task then runs its outcomes
on the real provider (`README`, "Slices that span projects").

**Where the work lands.** Place a slice's work in the project with the charter test of the spec
skills (`spec-change/references/placement.md`, "One test at every level"): among the subsystem
charters, then among the capability charters of the unit that owns it. It is the same test
`decompose` runs between projects, one level down; you never move work to another project (step 2
of "Trace" hands that to `/decompose`). When no charter owns the work, do not widen one: propose a
new subsystem or capability to the human (questions, rung 3), with a draft charter from the
template (`vision.md`), the nearest one, and why it does not fit. Sketch no build slice on it until
the human approves. Only the story that needs it waits; when it is an initiative part, tell the
decomposer on the part's line.

**A story of one project** that the human or `/decompose` hands you has no ledger: it enters `PLAN.md`
as a sketch like any other, ranked by the Priorities outcome it serves. Only a story that needs
another project has an `Initiative part` entry.

A part that the decompose skill marks ready in `<collection>/initiatives/<slug>.md` enters
`PLAN.md` as an entry `Initiative part: <slug> / <part>`, with the ledger's link, the part, its story
and demo, what it builds on, and each contract it is party to with its contract tests, copied verbatim: the ledger is each contract's one home,
and a paraphrase drifts from what the other project builds against. Plan it like any other work.
You must not change the part's scope or one of its contracts on your own, because the other project
builds on it: run the decompose skill for that initiative in this session (`/decompose <slug>`) with
the question, a new demand a team raised, the scope change, or a part that turned out impossible or
no longer needed; it settles it in the ledger, and you
come back here. Write `done`, `impossible: <why>`, `no longer
needed: <why>` or `scope change: <what, why>` on the entry's line as soon as it holds: the
decomposer learns only what that line says.

Size: every slice pays a fixed cost (a build, at least one review round, your dispatches), so small
slices cost the most per line. A slice should be one whole capability, about 1,500 lines of code and
tests or more; a smaller one needs a reason on its line, and a fix that guards `main` or unblocks a
slice in flight is one. The foreman splits it over parallel implementers when it is wide; a plan past
20 tasks comes back to you as a split proposal (`BLOCKED`). A sketch of a few hours' work without
such a reason joins the next sketch instead.

**Upkeep** is small work that is no story (fixes, flakes, follow-ups, test-cost cuts). Each item is
one GitHub issue in the project, labelled `upkeep` and one of `guard`, `core` or `polish` (what it
protects), with the finding's text, file:line and the PR it came from. CI opens the `flaky` ones
itself. Never keep a list of them in `PLAN.md`: an issue closes itself when the PR that fixes it
says `Fixes #<n>`, so the open issues are always what is left, and no slice spends time proving that
an item is already done. Upkeep runs in its own lane (section 1), capped: at most one upkeep slice per three main-line
slices handed out in the project, and at most one in flight; its sketch lists issue numbers, guards
and flakes first, then the items in the folders no other slice in flight touches. Open issues wait
for the cap; a long list of them is no reason to raise it.
Its outcomes are each issue's check, not a story, and it is exempt from the size rule below; the
build team closes an issue it finds already fixed on `main` with the commit that fixed it, and
the PR body lists `Fixes #<n>` for each other one (`Refs #<n>` for one it fixes only in part). A fix for a red `main` that blocks every slice, or
for a security advisory, does not wait for the next upkeep slice and is outside the cap; any other guard waits. Close an issue nobody will ever fix as `not
planned`, with why: an issue is not a place to keep a wish.

Keep it a sketch: the foreman plans the slice and writes the task briefs.

**A spike slice** answers a question instead of building: when you cannot tell whether a direction
works at all, or which of two to take. Its sketch holds the question, the options, and what answer
would settle it; its outcome is a short write-up in the PR (what was tried, what held, the
recommendation), with throwaway code that is never merged. It gets no review round. You read it, close the PR, take the
answer up the ladder (section 5) and write it where its rung says, and sketch the next slice on it.
A design that would fix something costly to undo (Door C or H) goes the same way, so it is settled
before code depends on it; its build slice is sketched at once, unless it departs from a human
answer (questions.md, the security test). Any other design is the first task of the foreman's plan.
