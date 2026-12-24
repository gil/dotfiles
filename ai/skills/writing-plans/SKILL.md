---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
disable-model-invocation: true
---

# Writing Plans

## Overview

Turn a spec into steps that separate sessions carry out one after another, with nobody there to ask. This session is the last one with the user around, so whatever needs them happens here.

The plan settles what the steps have to agree on. Each executor is a strong engineer who designs and writes the code of its step, with the real repository in front of it. For every detail, ask: **if an executor chose differently and no other step would notice, leave it out.**

| The plan settles | The executor settles |
|---|---|
| The steps, their order, what each one delivers | The design inside a step |
| What later steps need from earlier ones | Names and signatures that no other step uses |
| What is costly to change later: stored data, wire formats, public interfaces | Tests, and how to write them |
| Choices that affect several steps | Everything else |

**Don't build the feature here.** A session that builds everything in order to describe it runs out of context on the way, and leaves the executors nothing to do but copy.

**Announce at start:** "I'm using the writing-plans skill to create the implementation plan."

## Workflow Settings

The `## Workflow` section of the spec holds three settings. Copy them verbatim into the overview and don't ask about them again:

- **Artifacts:** the base directory. The plan goes in `<artifacts>/plans/`.
- **Commit policy:** the branch all commits go to, or `no commits`.
- **Allowed without asking:** what sessions may do on their own besides committing.

If there's no spec, or a setting is missing, ask for it together with the other questions in [Clear the way](#3-clear-the-way):

1. Artifact location: `docs` at the repo root (default), or `~/ai-docs/<repo-name>`
2. Commit policy: main branch, current branch (skip if detached or already on main), or a new branch off the current one (propose a name like `feat/<topic>`)
3. Allowed without asking: nothing else (default), or pushing the branch of the commit policy

Resolve the answers to concrete values (real branch names, real paths), in the same format as the overview template below. `<repo-name>` is the basename of `git rev-parse --show-toplevel`.

## 1. Research

Read the spec, the code it touches, the docs, and any open entries that affect this work in the leftovers of earlier plans (`<artifacts>/plans/*/step-999-leftovers.md`).

Stop when you can draw the steps and name what could go wrong. Keep the facts that took effort to find, with `file:line`. They go into the plan, so that nobody has to find them twice.

If the spec covers several independent subsystems, suggest one plan for each. Every plan should produce working, testable software on its own.

**Experiments.** Some questions can only be answered by running something. Do that when the answer changes the steps, their order or a shared format. Write the question down first, write the least code that answers it, keep the answer and throw the code away. When an experiment starts to look like a step's deliverable, stop: that is the step's job.

## 2. Draw the steps

**Size.** One step is one session: one working set and one deliverable that can be checked on its own.

- Too small wastes sessions. Each one pays for loading the plan and the code again, so work that shares files and concepts belongs together, with its setup, configuration and docs.
- Too large runs out of context. Split where the executor would put down one group of files and pick up another. As a guide, stay below about 1,000 lines of new code and tests.
- Can you title it honestly without joining unrelated things with "and"? "Token issuing and refresh" is one step. "Token issuing and settings page" is two.

**Order.** A run without the user gets as far as its first real problem, so put the problems first:

1. What needs the user.
2. The work most likely to prove this plan wrong. Often that is a thin path through the whole feature.
3. The rest, by dependency. Keep steps independent where it costs nothing, because a blocked step takes every step that builds on it with it.
4. A check of the whole: one session compares the running result with the spec, requirement by requirement. It fixes what is missing, and records every other difference that has no entry in the leftovers yet.
5. The user's own check, if something has to be judged by eye or on a real device.

Mark the first and the last kind `needs user` in the overview. Leave them out if there is nothing for the user to do. Nothing in between may need them. The one exception is a choice between things that have to be built first: put it as early as possible, and tell the user about it at handover.

## 3. Clear the way

Go through the steps one by one and ask: what could stop a session here at 3 a.m., or make it wait for the user?

| What you find | What to do now |
|---|---|
| A choice the user would care about, because the spec leaves it open or has to change | Ask, with your recommendation |
| A choice only an engineer would notice | Leave it to the executor, or settle it under Decisions if it affects several steps |
| A tool, login, download, device, disk space, network access | Try it the way the run will use it: same network, non-interactive shell. "It should be there" doesn't count |
| Something only the user can do | Do it together now. If they'd rather do it later, make it the first step |
| An action outside the repo: push, deploy, publish, delete data, spend money | Get permission, or plan without it |
| Something to judge by eye or on a real device | The last step |

If the run will have no network, or a VPN that breaks downloads, fetch and cache everything the steps need now, and prove that it works from the cache alone.

Ask everything in one round of AskUserQuestion, in several calls if there are more than four questions. "I don't mind" is an answer too: write down that the executor may choose. After this round, finish the plan without further questions.

## 4. Write the plan

A plan is a directory, `<artifacts>/plans/YYYY-MM-DD-<feature-name>/`:

```
docs/plans/2026-07-17-user-auth/
├── step-000-overview.md          what all steps share
├── step-001-<description>.md     the work of one session
├── step-002-<description>.md
└── ...
```

Two more files appear during execution. The executing-plans skill owns them, so never create them here, and never number a real step 999:

- `notes.md`: what one session leaves for the next ones
- `step-999-leftovers.md`: what waits for the user, both choices to confirm and work that is open

Every session reads the spec, the overview, the notes and all step files before it starts. So say everything once, where it belongs, and point to it from elsewhere. Don't repeat the spec: name its section.

A code block may hold a shared format, a shared signature or a command that was hard to find. Function bodies, tests and diffs don't belong in a plan.

### Overview

```markdown
# [Feature Name] Implementation Plan

> **Do not edit this document after it's generated, except to mark progress in a
> checkbox (`- [x]` done, `- [~]` blocked).** It was produced by a planning
> skill. Any other edit — to scope, steps, requirements, or wording — needs
> explicit user approval first. Once the described work is implemented, treat
> this document as possibly out of date: the code, tests, and non-planning docs
> are the source of truth, not this file.

**Goal:** [one sentence]

**Approach:** [how the pieces fit together, in a few sentences]

**Spec:** [path]

Carried out with the executing-plans skill, one step per session.

## Workflow

- **Artifacts:** [copied from the spec, e.g. `docs` (spec: `docs/specs/`, plan: `docs/plans/`)]
- **Commit policy:** [copied from the spec: `main branch <name>`,
  `current branch <name>`, `new branch <name> off <base>`, or `no commits`]
- **Allowed without asking:** [copied from the spec, e.g. push `main` to `origin`, or `nothing else`]

## Decisions

[What was settled while planning, one line each with its reason, and what the
user left to the executor. If the user agreed to something that differs from the
spec, say so: it wins over the spec.]

## Constraints

[Rules for every step, with exact values from the spec: versions, dependency
limits, naming, platforms.]

## Shared between steps

[What several steps have to agree on. Exact where a change would be costly,
such as stored data, wire formats and public interfaces. Otherwise what it has to
make possible.]

## Environment

[Commands that were run and work: build, test, lint, start the app, look at it.
What is cached, what the network allows, and quirks that cost time.]

## Steps

- [ ] `step-001-<description>.md`: [deliverable] (needs user)
- [ ] `step-002-<description>.md`: [deliverable]
- [ ] `step-003-<description>.md`: [deliverable] (after 2)
```

Keep the form of the Steps list exactly. Scripts read it.

### Step files

An example, to show how much detail is right:

```markdown
# Step 3: Sign in with a link

> Only checkboxes change in this file. See `step-000-overview.md`.

**Goal:** A visitor types an e-mail address, gets a link, and is signed in by opening it.
**Builds on:** step 2 (the `users` table)
**Spec:** "Signing in", "Limits"

## Start here

- `src/server/session.ts`: sessions exist, but only for the admin page. `createSession()` assumes a password (line 41).
- `src/mail/send.ts`: in development, mail goes to `tmp/mail/` instead of being sent. Tests can read it there.
- Mail scanners open links before people do, so a `GET` must not use up the link.

## Later steps need

- Step 4: the signed-in user in every request handler
- Step 6: a way to end all sessions of one user

## Done when

- [ ] Opening the link within 15 minutes signs in. Later, or a second time, it shows "link expired" with a button for a new one
- [ ] A link that a scanner opened first still works
- [ ] An unknown address gets the same answer as a known one
- [ ] The sixth request for one address within an hour is refused
- [ ] Seen working in a browser, from the form to the signed-in page

## Not here

Changing the address (step 7).
```

"Done when" is what makes a step safe to leave alone. Each item is something to observe, with values where they matter, that a test, a command or a look at the running app can prove.

## 5. Self-review

Read the plan again with fresh eyes and fix what you find. Do this yourself, without a subagent.

1. **Coverage:** does every requirement of the spec belong to a step?
2. **Nobody to ask:** read each step as its executor. What would you want to ask? Answer it in the plan. If only the user can, ask them now.
3. **Order:** does anything between the first and the last step need the user? Does the riskiest work come early? Is there a dependency that isn't needed?
4. **Done when:** could two people disagree on whether an item is met? Make it sharper.
5. **No code:** is there a function body, a test or a diff? Take it out.
6. **Workflow:** does the section match the spec's, word for word?

## 6. Handover

Commit the plan following the commit policy:

- Artifacts outside the repo, or `no commits`: don't commit it.
- New branch that doesn't exist yet: create it off the base (`git switch -c <name> <base>`), then commit.
- Otherwise: commit on the policy branch. If HEAD is on a different branch, stop and ask before switching.

Then tell the user, briefly:

- whether the plan can run without them now, or what they have to do first
- what you decided that they might have decided differently
- what will need them at the end

You MUST STOP after saving the plan. Don't run any other skill or start with the implementation.
