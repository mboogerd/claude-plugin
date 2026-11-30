# Deputy: merge and record

Part of the deputy skill ([SKILL.md](SKILL.md)); read it when its step comes up. "Section n" means the section of that number in whichever deputy file holds it (see SKILL.md, "Read on demand").

## 6. Merge and record

You merge, without asking the human: the merge rules below are the check. A project's main is
guarded by its own ruleset (required checks, no force-push, no deletion), and the ruleset that keeps
pushes on `slice/*` excludes the default branch, so an approved PR with green checks merges with no
bypass; `--admin` is never needed for it, and a merge that GitHub refuses without it is a finding
(a missing check or a ruleset that covers main), not a reason to bypass.
1. Merge only when all hold: the last review's verdict is `VERDICT: approve`, each risk it proposes
   to accept is accepted by you or the human (section 4, "Progress, not a cap"); its user-sim line is
   `ACCEPTED` and its adversary line `HELD`, `BREACHED` with every breach fixed or accepted, or
   `not run (...)` with a reason that holds (check the `boundaries` section's files against
   `gh pr diff <n> --name-only` yourself); the head is the commit that was reviewed; and CI is green
   (`gh pr checks <n>`; still running: `gh pr checks <n> --watch --fail-fast` in the background),
   with a job for each check the slice needs a Mac or hardware for.
   `deputy compares`: compare the slice's pages with their design side by side (screenshots of both);
   each difference is a rule of the spec, just as good, or it goes back as a finding of yours, in an
   answer brief, which counts as a round.
2. CI red: rerun the failed jobs once if the test passed in the slice's own runs; red again, or red
   in a build or lint step, goes to the builder as an answer brief with the job and its lines as
   finding `F<r>.ci`, and the push after it gets one more review round.
3. `gh pr merge <n> --rebase`; a branch with merge commits of main takes `--squash`. Then `git -C "$P" pull --rebase origin main`. A red CI run
   on `main`: a test that fails there and passed on the PR is a flake, and CI opens its `flaky`
   issue; anything else: fix `main` first, with a fix slice next.
4. Move the slice's sketch out of `PLAN.md` to the end of `factory/DONE.md` (read it only when a
   question needs it), with one digest line there (what a person can now do), the builder and the
   rounds, its suite times and its hours in flight. Its decision and friction lines stay in
   `PLAN.md` only while they are open (section 0). Commit it in the plan worktree; it rides in the
   next sketch PR (section 0), never in a PR of its own. Drop the slice from the local state file.
5. An initiative part whose last slice this was: write `done` on its line before it moves (step 4).
   When it was the last part of its story, the story's demo now runs on the real stack: run the
   decompose skill for that initiative in this session (`/decompose <slug>`), which checks the demo,
   records the story done and re-ranks the stories; then come back here. The story's lower parts
   need no such turn: their next layer is ready by your own reading (section 1, the main line).
6. Report to the human: one line per slice, project first, decisions first. Per run, say what moved
   the vision forward and what was upkeep: a run of only upkeep is a finding, not a full factory.
7. Hand over if it is time (section 8).
