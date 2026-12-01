# Deputy: sketch a slice

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 2. Sketch a slice

A slice is what a product owner asks for: a capability a person can use and see ("Alice runs X
and sees Y", "authorization", "offline sync"). Say what and why, not how: the foreman works out its
consequences for the architecture and cuts the tasks (`foreman`, section 1). Before you sketch, run
the `spec-check` skill on the documents the slice touches: a contradiction left in them comes back
as a question in every round. Note `spec-check <sha>` in `PLAN.md`: the next run checks the diff from there. In `PLAN.md` a sketch holds:
- the story or capability, and 2 to 5 outcomes that a user-sim can check on the real programs;
- the parts it touches (`Touches`: folders, as far as you can tell), and each interface with
  another project or the public that it creates or changes;
- constraints: what it may fake or stub, what it leaves out, decisions already taken;
- for a fix or a flake: what it protects (*guard*, *core* or *polish*);
- `deputy compares` when it changes a page or UI that has a design: you compare it before you merge;
- each outcome that only a Mac or hardware can check, and the CI job that will check it.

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

**A part no subsystem covers.** When a slice's work matches no subsystem's VISION in the project,
do not widen one: propose a new subsystem to the human (questions, rung 3), with a draft VISION (why,
owns, never), the nearest subsystem, and why it does not fit. Sketch no build slice on it until the
human approves. Only the story that needs it waits; tell the decomposer on the part's line.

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
an item is already done. Upkeep runs in its own lane (section 1): while open `upkeep` or `flaky`
issues exist, one upkeep slice per active project is in flight or sketched; its sketch lists issue
numbers, guards and flakes first, then the items in the folders no other slice in flight touches.
Its outcomes are each issue's check, not a story, and it is exempt from the size rule below; the
build team closes an issue it finds already fixed on `main` with the commit that fixed it, and
the PR body lists `Fixes #<n>` for each other one. A fix that guards `main` or unblocks a slice in
flight does not wait for the next upkeep slice. Close an issue nobody will ever fix as `not
planned`, with why: an issue is not a place to keep a wish.

Keep it a sketch: the foreman plans the slice and writes the task briefs.

**A spike slice** answers a question instead of building: when you cannot tell whether a direction
works at all, or which of two to take. Its sketch holds the question, the options, and what answer
would settle it; its outcome is a short write-up in the PR (what was tried, what held, the
recommendation), with throwaway code that is never merged. It gets no review round. You read it, close the PR, take the
answer up the ladder (section 5) and write it where its rung says, and sketch the next slice on it.
A design that would fix something costly to undo (Door C or H) goes the same way, so it is settled
and reported before code depends on it; any other design is the first task of the foreman's plan.
