---
name: my-plan
description: Turn a spec into a plan that runs without the user, with superpowers' writing-plans and the user's preferences. Only when the user asks for it by name.
disable-model-invocation: true
---

Use the `writing-plans` skill for the spec I named. Where its text names a skill `superpowers:X`, use the skill `X`.

My preferences below win over the original.

## Clear the way

This is the last session with me around. Look for everything that could stop the run or make it wait for me:

- Try each tool, login, download, device and network access the way the run will use it. "It should be there" doesn't count. If the run will have no network, cache what it needs now.
- Choices I would care about that the spec leaves open: ask, with your recommendation.
- Actions outside the repo, such as deploying, publishing, deleting data or spending money: get my permission, or plan without them.
- Open entries that touch this work in earlier plans: `<artifacts>/plans/*/leftovers.md`, or `step-999-leftovers.md` in older plans.

Ask everything in one round, then finish the plan without further questions. In an unattended run, choose what serves the spec best and list it at the end.

If the spec has no `## Workflow` section, ask for the settings in the same round: artifacts (`docs`, or `~/ai-docs/<repo-name>`), commit policy (`main branch <name>`, `current branch <name>` or `new branch <name> off <base>`), and what is allowed without asking (default: nothing else).

## Don't build the feature here

Not even as a throwaway prototype, and don't write the plan's tests to try them out. Execution does that. Run an experiment only for a question whose answer changes the tasks, their order or a shared format. Write the question down first, use the least code that answers it, and throw the code away.

## Tasks

- Order: first what needs me, then the work most likely to prove the plan wrong, then the rest by dependency. Avoid dependencies that aren't needed, because a blocked task takes down every task that builds on it.
- The last task without me compares the running result with the spec, requirement by requirement, and fixes what is missing.
- Something to judge by eye or on a real device is one final task for me.
- Mark tasks for me in the heading: `### Task 1: Create the API key (needs user)`. They only come first or last. Leave them out if there is nothing for me to do.
- If the software handles input, files or network requests from outside, name the likely attacks in Review Focus, each with its test. For a local web server, that includes requests from malicious websites (CSRF, DNS rebinding).

## The plan file

Save it to `<artifacts>/plans/YYYY-MM-DD-<feature>/YYYY-MM-DD-<feature>.md`. Keep the original's header, but replace its "For agentic workers" note with these lines directly under the title:

```markdown
> **Do not edit this document after it's written, except the Status line.** It was produced by a planning skill, and other changes need explicit user approval. Once the work is implemented, the code, the tests and the other docs are the source of truth, not this file.

**Status:** open
```

Scripts read the Status line and the `### Task N: title` headings, so keep their form exactly.

Before Global Constraints, add:

- `## Workflow`: copied from the spec word for word.
- `## Decisions`: what was settled while planning, one line each with the reason. Say so if I agreed to something that differs from the spec, because it wins over the spec.
- `## Environment`: commands that you ran and that work (build, test, lint, start the app), and quirks that cost time.

## Handover

Skip the original's execution handoff. The plan always runs with `my-execute`, so don't offer subagents or ask for a method.

Commit the plan on the branch of the commit policy. Create a new branch if the policy says so and it doesn't exist yet. If HEAD is on any other branch, ask before you switch. Don't commit files outside the repo.

Then tell me briefly what you decided that I might have decided differently, what I have to do first, and what will need me at the end. Stop there, and don't start the implementation.
