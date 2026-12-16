# Deputy: rounds

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 4. Rounds

A round is one review and its answer. Round `r` starts when the builder pushes (round 1: the PR
opens) and ends when the builder pushes its answers to review `r`.

| The watcher shows (per slice) | You do |
|---|---|
| a PR opened (or `nopr` with a `DELIVERED` commit: open the PR yourself, `gh pr create --head slice/<id> --body-file <its body>`) | dispatch review brief, round 1, to the reviewer's side |
| a new head with subject `<id> r<r>: answers` | wait for CI on that head to finish; all green: dispatch review brief, round `r+1`; a red job: it goes to the builder as finding `F<r>.ci` (section 6, item 2), no review yet |
| a comment ending `VERDICT: changes (n)` | weigh the round (below), then dispatch answer brief, round `r`, to the builder's side |
| a comment ending `VERDICT: approve` | its polish as `upkeep` issues (below), then section 6 |
| a head with subject `BLOCKED <id>` | answer it (section 5), then a build brief "continue from branch `slice/<id>`; the answer: ..." |
| a `codex-cloud.sh` job ended (its background task's notice) | `DONE`: carry a review's `last.md` to the PR as below, or check a build's or answer's push; `FAILED`: the failure modes of 4c |
| CI all done on a delivered PR whose review is not yet out | dispatch review round 1 if all green; a red job goes to the builder as a finding |
| nothing else changed | start the watcher again |

**Carry a result to the PR.** A Codex review ends in its job's `last.md` (4c), not on the PR; a Claude reviewer
without GitHub tools ends in its run log (`RemoteTrigger` `list_runs`, then `get_run_log`). Post it
verbatim: `gh pr comment <n> --body-file <file>`, headed `Review r<r> by <vendor> (<Codex thread id or
session link>)`. Change nothing in it; the review is the reviewer's, you are the mail.

**Progress, not a cap.** The goal is many features that work, not few that are perfect: a round is
worth it only while it removes defects that matter for the vision. There is no fixed number of
rounds. The review lead triages its agents' findings ([review-lead.md](review-lead.md)) and ends each review with
the trend and its call: `another round`, `merge` (what is left is polish or accepted) or `stalled`.
You weigh that call against the vision and functional spec, which you know better than the lead:
- **Impact times likelihood.** Blocking means the slice's story fails on a plausible path, or a
  promised boundary falls to an attacker the spec names; a failure that needs two or more unusual
  events together, or is of the same kind as a limit already accepted, is an accepted risk unless
  the vision promises otherwise. Hold the lead to this; regrade a finding that breaks it.
- **Polish** (wording, docs, cosmetics, nice-to-haves) never holds a merge. Open one `upkeep`
  `polish` issue per polish finding when you merge, or none when it is not worth an issue (say so
  in one line); the builder may fix it on the way if it is cheap.
- **Accepted** findings: the lead proposes to accept a finding as a risk when fixing it costs more
  than it is worth for the vision. It must do so at once when the spec already puts the finding out
  of scope (an attacker or case its "Not protected" or non-goals name, unless one the boundary does
  protect against can reach it too), and when a finding class comes back after one fix and the
  vision does not promise it. Security and boundary findings are never polish, but they can be
  accepted: you accept an out-of-scope one yourself (the spec already decided it); any other only
  when the vision does not promise it and the security test (section 5) passes, else it goes to
  the human. Each accepted risk gets one line where its spec records what is not
  protected or not done, and once under `New accepted risks` in your report to the human.
  **A risk accepted until something happens** ("revisit when X", "until X") also gets one open
  `upkeep` issue labelled `revisit` (create the label if the repository lacks it): the condition X
  in its title, the spec line and the PR it came from in its body. A spec line is read by nobody
  when X comes true; an open issue is read by the gate scan (sketch.md). Close it when the risk is
  fixed or the condition is dropped. (2026-12-13: S499 R3 was accepted "until triage runs turns in
  parallel"; triage S538 did that two days later, nothing tracked the trigger, and S544 met the
  bug in review. The human, 2026-12-16.)
- **Stalled**: the blocking count is not falling, the same finding came back twice, or blocking
  findings sit in the same file or mechanism two rounds running, or in code the last answer added
  (count areas, not only findings). Rule on it as a question (section 5) in the next brief to both
  sides, or stop the slice and tell the human.
- **Rulings narrow, they do not build.** When you rule on a recurring or stalled finding, first
  accept a limit or narrow the requirement to the spec's literal words. Ask for a new mechanism
  only when the vision or functional spec promises the behaviour, and then name the outcome, not
  the design: how is the build team's. A new module or state that appears in an answer round is a
  warning for the next review, not a fix.
- **Cut early, yourself.** When one part of a slice is stalled, cut it by round 3: rule the minimal
  version against the spec's literal words (what it keeps, what becomes a known limit), send it to
  the builder as the next answer's ruling, and merge on approval as usual. Record the cut on the
  slice's line, put the dropped part in an `upkeep` issue or the next slice's sketch, and list it once
  under `Cuts` in your report; the human may veto it, and the undo is that follow-up slice. Do not
  wait for the human: a cut held overnight costs a night. Ask first (section 5) only when the cut
  drops something a vision document promises or relaxes a security check that the security test
  (section 5) sends to the human.
- **Waiting is no reason for a round.** A slice that waits on another (a provider, a merge) gets
  no round because "it waits anyway": every round costs agents and the human's reading. Leave it
  approved-pending or held, and spend the rounds on the next slice.
- **Check-in from round 4.** Before you dispatch review round 4 or later, add one line to the
  slice's entry in the local state file: why one more round is still worth it (the trend, what is left, its
  severity). If you cannot write that line, the slice is stalled.

Each round line on the slice (`r<r>: <blocking>/<polish> findings, <dispatched at>`) keeps the trend.

A reviewer that broke its format (no `VERDICT:` line, or a verdict that disagrees with its own open
findings) gets the same round once more with "your review must end with one VERDICT line"; twice
broken counts as a round.
