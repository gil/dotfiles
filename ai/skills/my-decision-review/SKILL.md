---
name: my-decision-review
description: Use after or during the execution of a plan, to go through what its sessions decided on their own or left open. Only when the user asks for it by name.
disable-model-invocation: true
---

# Decision Review

## Overview

Sessions that execute a plan don't ask the user anything. They write what they chose, and what they couldn't do, to `leftovers.md` in the plan directory. Here the user goes through it: they confirm, change or unblock, and you carry that out.

This should cost them one reply. So check everything first, then put all they need into one message, without sending them to files.

**Announce at start:** "I'm using the my-decision-review skill to go through what was decided without you."

## The plan's files

- **Plan:** `<name>/<name>.md`, with a `**Status:**` line, the Workflow and Decisions sections, and `### Task N` headings.
- **Leftovers:** `leftovers.md`, next to the plan.
- **Ledger:** `.superpowers/sdd/<name>/progress.md` in the repo, with what the sessions noted. It only exists while the status isn't `done`.

## 1. Check the entries

Take the plan the user named. If they named none, take every plan that has a `leftovers.md`, in `docs/plans/` and in `~/ai-docs/<repo-name>/plans/`. Read the leftovers, the plan, the spec it names and the ledger.

An entry was written in the middle of the work. It's a claim, not a fact, so check each one before you show it:

- **Is it still true?** Look at the code. If a later task settled it, drop it and mention that in one line.
- **Does the code do what it says?** The user decides about what the code does now. If that can be seen, run it and look, or take a screenshot.
- **Is it really blocked?** Repeat the smallest real part of what failed, such as pulling one image instead of building everything. Also look for another way: a cached copy, another source, another tool. Leave out what needs the user's permission.
- **What does changing it really take?** Follow the change to its end: is the data it needs stored anywhere, what else uses it, and what would still be missing afterwards? The user shouldn't learn that after they have agreed.
- **What would you have chosen?** You see it with fresh eyes and with the later tasks in place. Say so if you disagree.

Then look for choices without an entry, where they are cheap to find: see what changed since the plan was written in dependencies, configuration, stored formats, public interfaces and docs, and compare it with the spec. Leave out what makes no difference to the user, such as how the code is written.

What you find yourself is a claim too, and nobody has reviewed it. Before you recommend a change because of it, look for what speaks against it: other places that do the same thing, or a reason why it was done this way. One comment or one line of code isn't enough.

The user is waiting for the list, and the work was reviewed and tested when it was built. So check only what they have to decide on, prefer reading code over running it, and don't start anything that takes more than a few minutes.

## 2. Show everything in one message

If nothing is left to decide, say so in a few lines, remove the settled entries as in part 3, and stop.

Otherwise, number the entries in one sequence, so that the answer can be as short as "all fine, except 3". Write for someone who hasn't read the code: say what they get, not which function does it.

1. **Needs you:** what isn't done, why, and what you need from them. Name the tasks it blocks.
2. **Can be done now:** open work that turned out not to be blocked. You do it after their answer.
3. **I'd change:** choices you disagree with, and why.
4. **Decided without you:** the other choices, the most important first.

For each choice, give what was chosen and why, the alternative, and your recommendation. For each change, also say what it takes and what it won't solve. A table works well. If there are more than about ten entries, give the minor ones one line each. Mark the ones you found yourself, and the ones you couldn't check.

End with: "For everything you don't mention, I'll follow my recommendation." That way "all fine" has one meaning. What needs the user stays open until they answer it.

Don't use a question tool for this. It shows a few questions at a time, and most answers will be "fine".

## 3. Carry out the answer

- **Kept:** remove the entry. If someone who reads the project later should know about it, put it in the project's docs first.
- **Changed:** make the change, and check what later tasks built on the old choice. One commit each, together with the removal of the entry. If something turns out to be different from what you told the user, don't change it. Keep the entry, and tell them at the end.
- **No longer blocked:** do the work. If whole tasks were blocked, delete their `Task <N>: blocked` lines from the ledger, add what changed to the plan or the ledger, and set the status to `open`.
- **Too big for this session:** add it to the plan as a new task, in the format of the others, and set the status to `open`. The user's answer is the approval for that edit. If the ledger is gone, the next run would do every task again, so recreate it first: `scripts/sdd-workspace <plan>` of the `subagent-driven-development` skill, run with bash, prints its folder. Write to `progress.md` there:

  ```
  # SDD ledger — plan: <plan>
  Start: <current HEAD>
  Task <N>: complete (earlier run)
  ```

  with one `Task` line for each finished task.

Delete the leftovers file once it's empty. Commit and push as the plan's Workflow section allows.

Finish with what changed, and say whether the run has to be started again.

## While a run is still going on

Two sessions that change the same working tree get in each other's way. If the status is `open`, ask whether a run is going on. If it is, only read and show the list. Don't run, change or commit anything. To change something right away, the user has to stop the run first.
