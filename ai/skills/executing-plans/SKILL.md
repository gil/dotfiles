---
name: executing-plans
description: Use when you have a written implementation plan to execute in a separate session
disable-model-invocation: true
---

# Executing Plans

## Overview

Carry out one step of a plan: understand it, design it, build it, prove it and commit it. The plan says what has to be true at the end. How to get there is up to you.

Work without asking. The user settled their part while planning, and is probably not there. [When something is undecided](#when-something-is-undecided) says what to do instead.

Plans live in `<artifacts>/plans/YYYY-MM-DD-<feature-name>/`, one file per step.

**Announce at start:** "I'm using the executing-plans skill to implement this plan."

## 1. Load the whole picture

Read:

1. `step-000-overview.md`, and the spec it names
2. `notes.md`, if it exists: what earlier sessions found and changed
3. all step files: yours closely, the others to see where the work is going
4. `step-999-leftovers.md`, if it exists

Where they disagree, the overview's Decisions win over the spec, the notes win over the plan, and the code shows what really exists.

Your step is the one the user named, or the first `- [ ]` in the overview's Steps list. Run one step per session unless the user asks for more.

- **It's marked `needs user`:** go through it with them, one thing at a time, and check that each one worked. In an unattended run, change nothing, say what the user has to do, and stop.
- **Some of its boxes are ticked:** an earlier session was interrupted. Look at `git log` and `git status`, and go on from there.
- **No step is `- [ ]`:** there is nothing left to execute. If there are leftovers, tell the user to run the reviewing-decisions skill.

## 2. Investigate and design

Read the code your step touches, and the code that calls it. Check that the facts under "Start here" still hold, because earlier steps may have changed them. Then choose a design and turn it into todos.

## 3. Build

- **Test first.** Take an item from "Done when", write a test that fails for the right reason, and make it pass. Tick the item when it's proven.
- **The plan is a map, not a fence.** Change any file your goal needs, including code from earlier steps. If the plan is wrong about how to do something, do it right and say so in the notes. Leave the goals of other steps to them.
- **Keep the agreements.** Other steps rely on "Shared between steps" and "Later steps need". If one of these has to change, update the code that uses it and write it in the notes.
- **Look at the result.** If it has a screen, run the app and look. Passing tests don't show whether it looks right.
- **Never weaken a check to get past it.** No skipped tests, loosened assertions, invented data or disabled verification.
- **After three fixes that didn't work,** stop fixing and question the assumption behind them.

## 4. Get it reviewed

You are the wrong person to find the mistakes in code you just wrote. When everything passes, start one subagent as reviewer and wait for its report. Skip this only if the step changed no code. Don't explain your design to it. Give it only:

- the paths of the spec, the overview, the notes and the step file
- where the change is: everything since the commit you started from, including uncommitted and new files
- its task: find bugs, "Done when" items that aren't really met, and contradictions with the spec or with "Shared between steps". Report each with `file:line` and how to trigger it. Also list choices that the user would notice, but that neither the spec nor `step-999-leftovers.md` mentions. Change nothing.

Check each finding yourself, with a failing test where possible, and fix the real ones.

## 5. Wrap up

1. Lint is clean and all tests pass. Every "Done when" item is ticked, or an entry under *Open* says why it can't be done here.
2. Add to `notes.md` what a later session would get wrong without it: an agreement that changed, a fact the plan has wrong, a trap. Not what you did, because git has that. If there is nothing, write nothing.
3. Check that `step-999-leftovers.md` has an entry for every choice the user would want to know about, and for everything that isn't done.
4. Tick the step in the overview. That means no session can do more for it now, even if an entry is open.
5. Commit all of this with the last part of the code. See [Committing](#committing).
6. Report briefly: what works now and how you know, and the titles of the new leftovers. The report scrolls away, so nothing may be only there.
7. If no step is `- [ ]` any more and there are leftovers, tell the user to run the reviewing-decisions skill.

Then stop.

## When something is undecided

Don't ask and don't wait. Look in the spec, the overview, the notes and the code first. If they don't answer it:

| Situation | What to do |
|---|---|
| It stays inside the repo | Choose what serves the spec's goal best, and go on. Between equals, take the one that is easier to change later. Add it to the leftovers under *To confirm* if the user would want to know |
| It acts outside the repo, and "Allowed without asking" doesn't cover it | Leave it out, and add it under *Open* |
| It can't be done here: no access, no device, needs a person | Look for another way first: a cached copy, another source, another tool. Then do everything around it, and add the rest under *Open*, with what you tried |
| It would overrule something the user decided | Don't. Treat it as something that can't be done here |

What stays inside the repo can still be changed later. So no choice there is a reason to stop, however important it is.

The user would want to know about a choice if one of these is true:

- they would notice it when using the result
- it differs from the spec or from the overview's Decisions
- it's costly to change later: stored data, a protocol, a public interface, a new dependency

In doubt, record it. An extra entry costs them a few seconds, and a missing one is never found. Write the entry when you choose, not at the end.

### If that blocks the whole step

Hard, long or boring work isn't blocked, and neither is something you haven't tried. A wrong blocker also takes out every step that builds on this one. If the step really can't reach its goal:

1. Keep what works on its own and passes all tests, and undo your other changes. The next session needs a clean tree.
2. In the overview, mark the step `- [~]`, and also every step that can't be done without it.
3. Write one entry under *Open* that names all of them and what would unblock them.
4. Commit, report and stop. The next session takes the first step that is still `- [ ]`, so the rest of the plan goes on.

## Leftovers

`step-999-leftovers.md` is all the user gets to see of what was decided without them. The reviewing-decisions skill goes through it with them later. Write each entry for someone without your context, the most important first.

```markdown
# Leftovers

## To confirm

### [short title] (step N)

- **Question:** what had to be decided
- **Chosen:** what the code does now, and why
- **Instead:** the other options
- **To change it:** which files, and how much work

## Open

### [short title] (step N)

- **What:** the work that isn't done
- **Why:** what stopped it, and what you tried
- **Needs:** what the user has to do or provide
- **Where:** files and tests
- **Done when:** how to tell that it's solved
```

## Committing

Commit as you work, at sensible points within the step. Don't commit bookkeeping on its own (ticked boxes, notes, leftovers) unless the step changed nothing else: keep the last part of the code uncommitted until wrap-up, and commit them together under a message that describes the work.

The user chose the commit policy in the overview's Workflow section, so commit without asking:

- `no commits`: leave the changes for the user.
- `new branch <name> off <base>`: create it if it doesn't exist yet (`git switch -c <name> <base>`).
- `main branch <name>` is their consent to work on it.
- Artifacts outside the repo: commit only the implementation, never plan files.

Before the first commit, check that HEAD is on the policy branch. If it isn't, stop and say so, because the user may be working there.

After the last commit, do what "Allowed without asking" says, such as pushing. Nothing else leaves this machine.

## Older Plans

A step file with numbered actions and complete code comes from an earlier version of the writing-plans skill. These files are long, so read only the overview and your own step. Use its code, but fix what is wrong with it: you are its reviewer, so skip section 4. Tick the actions as you go, and ignore separate commits for the check-off. Everything else here applies, and wins over what the plan says about asking, stopping and leftovers. If it has no Workflow section, ask for the commit policy before you start.
