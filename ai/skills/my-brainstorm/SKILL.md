---
name: my-brainstorm
description: Turn an idea into an approved spec, with superpowers' brainstorming and the user's preferences. Only when the user asks for it by name.
disable-model-invocation: true
---

Use the `brainstorming` skill for what I described. Where its text names a skill `superpowers:X`, use the skill `X`.

My preferences below win over the original.

## The result is an approved spec

I called this skill, so I want the conversation, however small the work is. Don't build anything, and don't go on to a plan. When I have approved the written spec, commit it, tell me to run `my-plan` with the spec's path in a new session, and stop.

## Nobody can answer questions during execution

Settle these with me before you write the spec:

- Choices I would care about. Where I don't mind, write in the spec that the implementation may choose.
- What only I can provide or do: accounts, licences, devices, a VPN to switch off.
- How each requirement is checked without me. What needs my eye or a real device goes into one check at the end.
- Open entries that touch this work in earlier plans: `<artifacts>/plans/*/leftovers.md`, or `step-999-leftovers.md` in older plans.

## Workflow settings

When I have approved the design, ask these three together, with your question tool if you have one:

1. **Artifacts:** `docs` in the repo (default), or `~/ai-docs/<repo-name>`
2. **Commit policy:** the main branch, the current branch, or a new branch off the current one (propose a name). Leave out what doesn't apply. "No commits" isn't possible, because execution tracks its work by commits.
3. **Allowed without asking:** nothing else (default), or pushing that branch

`<repo-name>` is the basename of `git rev-parse --show-toplevel`. My answer is the approval to commit and to create that branch, so don't ask again later.

## The spec file

Save it to `<artifacts>/specs/YYYY-MM-DD-<topic>-design.md`. Start it with this, using real names and paths:

```markdown
> **Do not edit this document after it's approved.** It was produced by a planning skill, and changes need explicit user approval. Once the work is implemented, the code, the tests and the other docs are the source of truth, not this file.

## Workflow

- **Artifacts:** `docs` (spec: `docs/specs/`, plan: `docs/plans/`)
- **Commit policy:** new branch `feat/user-auth` off `develop`
- **Allowed without asking:** nothing else
```

The commit policy is `main branch <name>`, `current branch <name>` or `new branch <name> off <base>`.

Commit the spec only after I approve it, on the branch of the commit policy. Create a new branch if the policy says so. If HEAD is on any other branch, ask before you switch. Don't commit files outside the repo.
