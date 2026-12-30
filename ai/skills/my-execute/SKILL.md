---
name: my-execute
description: Carry out a plan without asking the user, with superpowers' executing-plans and the user's preferences. Only when the user asks for it by name.
disable-model-invocation: true
---

Use the `executing-plans` skill for the plan I named. Where its text names a skill `superpowers:X`, use the skill `X`. `using-git-worktrees` and `finishing-a-development-branch` aren't installed, because my preferences replace them.

My preferences below win over the original and the skills it names.

## Branch and commits

The plan's `## Workflow` section is my approval to commit, and to create the branch it names. Work on that branch, even if it's the main branch, and don't create a worktree. If HEAD is on a branch that is neither the policy branch nor its base, stop and say so, because I may be working there. If the plan has no such section, create a branch named after the plan.

When you create the ledger, add the line `Start: <commit>` with the current HEAD. That is the MERGE_BASE of the final review.

## Never ask

Decide as the original says. Where it would stop and ask, leave out only that part, record it as open, and go on. The one exception is what "Allowed without asking" covers.

- Before you call something blocked, look for another way: a cached copy, another source, another tool. Hard or long work isn't blocked.
- If a task can't reach its goal, keep what works and passes all tests, undo the rest, and add `Task <N>: blocked — <what would unblock it>` to the ledger. Do the same for tasks that can't be done without it. Then go on with the others.
- Skip tasks marked `needs user` unless I'm in this session and asked for that task. Then do it with me, one thing at a time. When it's done, add `Task <N>: complete (with user)` to the ledger.

Never weaken a check to get past it: no skipped tests, loosened assertions or invented data. If the result has a screen, run it and look at it.

## Leftovers

`leftovers.md`, next to the plan file, is all I get to see of what was decided without me. Record there:

- each choice I would notice, that differs from the spec or the plan, or that is costly to change later
- work that isn't done, including deferred minors that affect someone using the result

Write the entry when it happens, for someone without your context. In doubt, record it. Rulings without any effect on me stay in the ledger. Create the file only when there is an entry.

```markdown
# Leftovers

## To confirm

### [short title] (task N)

- **Question:** what had to be decided
- **Chosen:** what the code does now, and why
- **Instead:** the other options
- **To change it:** which files, and how much work

## Open

### [short title] (task N)

- **What:** the work that isn't done
- **Why:** what stopped it, and what you tried
- **Needs:** what I have to do or provide
- **Where:** files and tests
- **Done when:** how to tell that it's solved
```

## Final review

Do it when every task that isn't marked `needs user` is complete or blocked. Always use a fresh reviewer: `opus` in Claude Code, elsewhere the most capable model you have. Besides what the original gives it, ask it to:

- look for security holes in everything that handles input, files or network requests from outside
- list choices the user would notice that neither the spec nor the leftovers mention

Then add `Reviewed: <commit>` to the ledger. If a later session adds commits, review only what came after that commit.

## Finish

If I limited the number of tasks and unfinished ones remain, commit everything, say what is next, and stop here. The next session goes on from the ledger.

Otherwise:

1. Run all tests and the linter one last time.
2. Set the plan's Status line: `**Status:** done`, or `**Status:** blocked: Task 3, Task 5`. Leave it `open` if only `needs user` tasks remain.
3. Commit it together with the leftovers. Don't commit files outside the repo.
4. Delete the plan's workspace only if the status is `done`.
5. Do what "Allowed without asking" says, such as pushing. Nothing else leaves this machine: no merge, no pull request, no menu. Keep the branch.
6. Report briefly what works, how you know, and the titles of the leftovers. If there are any, point me to `my-decision-review`.
