---
name: brainstorming
description: "Use this before any creative work - creating features, building components, adding functionality, or modifying behavior. Explores user intent, requirements and design before implementation."
disable-model-invocation: true
---

# Brainstorming Ideas Into Designs

Help turn ideas into fully formed designs and specs through natural collaborative dialogue.

Start by understanding the current project context, then ask questions one at a time to refine the idea. Once you understand what you're building, present the design and get user approval.

<HARD-GATE>
Do NOT invoke any implementation skill, write any code, scaffold any project, or take any implementation action until you have presented a design and the user has approved it. This applies to EVERY project regardless of perceived simplicity.
</HARD-GATE>

## Anti-Pattern: "This Is Too Simple To Need A Design"

Every project goes through this process. A todo list, a single-function utility, a config change — all of them. "Simple" projects are where unexamined assumptions cause the most wasted work. The design can be short (a few sentences for truly simple projects), but you MUST present it and get approval.

## Checklist

You MUST create a task for each of these items and complete them in order:

1. **Explore project context** — check files, docs, recent commits
2. **Ask clarifying questions** — one at a time, understand purpose/constraints/success criteria
3. **Propose 2-3 approaches** — with trade-offs and your recommendation
4. **Present design** — in sections scaled to their complexity, get user approval after each section
5. **Ask workflow settings** — artifact location, commit policy and what may happen without asking (see below)
6. **Write design doc** — save to `<artifacts>/specs/YYYY-MM-DD-<topic>-design.md`
7. **Spec self-review** — quick inline check for placeholders, contradictions, ambiguity, scope (see below)
8. **User reviews written spec** — ask user to review the spec file, then commit it once approved

## Process Flow

```dot
digraph brainstorming {
    "Explore project context" [shape=box];
    "Ask clarifying questions" [shape=box];
    "Propose 2-3 approaches" [shape=box];
    "Present design sections" [shape=box];
    "User approves design?" [shape=diamond];
    "Ask workflow settings" [shape=box];
    "Write design doc" [shape=box];
    "Spec self-review\n(fix inline)" [shape=box];
    "User reviews spec?" [shape=diamond];

    "Explore project context" -> "Ask clarifying questions";
    "Ask clarifying questions" -> "Propose 2-3 approaches";
    "Propose 2-3 approaches" -> "Present design sections";
    "Present design sections" -> "User approves design?";
    "User approves design?" -> "Present design sections" [label="no, revise"];
    "User approves design?" -> "Ask workflow settings" [label="yes"];
    "Ask workflow settings" -> "Write design doc";
    "Write design doc" -> "Spec self-review\n(fix inline)";
    "Spec self-review\n(fix inline)" -> "User reviews spec?";
    "User reviews spec?" -> "Write design doc" [label="changes requested"];
}
```

**The terminal state is the user approving the written spec.** Do NOT invoke frontend-design, mcp-builder, or any other implementation skill.

## The Process

**Understanding the idea:**

- Check out the current project state first (files, docs, recent commits)
- Before asking detailed questions, assess scope: if the request describes multiple independent subsystems (e.g., "build a platform with chat, file storage, billing, and analytics"), flag this immediately. Don't spend questions refining details of a project that needs to be decomposed first.
- If the project is too large for a single spec, help the user decompose into sub-projects: what are the independent pieces, how do they relate, what order should they be built? Then brainstorm the first sub-project through the normal design flow. Each sub-project gets its own spec → plan → implementation cycle.
- For appropriately-scoped projects, ask questions one at a time to refine the idea
- Prefer multiple choice questions when possible, but open-ended is fine too
- Only one question per message - if a topic needs more exploration, break it into multiple questions
- Focus on understanding: purpose, constraints, success criteria

**Exploring approaches:**

- Propose 2-3 different approaches with trade-offs
- Present options conversationally with your recommendation and reasoning
- Lead with your recommended option and explain why

**Presenting the design:**

- Once you believe you understand what you're building, present the design
- Scale each section to its complexity: a few sentences if straightforward, up to 200-300 words if nuanced
- Ask after each section whether it looks right so far
- Cover: architecture, components, data flow, error handling, testing
- Be ready to go back and clarify if something doesn't make sense

**Design for isolation and clarity:**

- Break the system into smaller units that each have one clear purpose, communicate through well-defined interfaces, and can be understood and tested independently
- For each unit, you should be able to answer: what does it do, how do you use it, and what does it depend on?
- Can someone understand what a unit does without reading its internals? Can you change the internals without breaking consumers? If not, the boundaries need work.
- Smaller, well-bounded units are also easier for you to work with - you reason better about code you can hold in context at once, and your edits are more reliable when files are focused. When a file grows large, that's often a signal that it's doing too much.

**Working in existing codebases:**

- Explore the current structure before proposing changes. Follow existing patterns.
- Where existing code has problems that affect the work (e.g., a file that's grown too large, unclear boundaries, tangled responsibilities), include targeted improvements as part of the design - the way a good developer improves code they're working in.
- Don't propose unrelated refactoring. Stay focused on what serves the current goal.

**Designing for a run without the user:**

Once the plan is written, sessions implement it one after another with nobody to ask. What only the user can answer has to come up here, or at the latest while planning:

- Choices they would care about: settle them now. Where they don't mind, write in the spec that the implementation may choose.
- What only they can provide or do: accounts, licences, devices, a VPN to switch off. Ask early, because the design may depend on it.
- How each requirement is judged without them. Whatever needs their eye or a real device goes into one check at the end.
- What earlier plans left open: look for entries that touch this work in `<artifacts>/plans/*/step-999-leftovers.md`.

## After the Design

**Workflow Settings:**

Once the user approves the design, ask these three questions in a single
AskUserQuestion call. The tool lets the user type their own answer instead of
picking an option.

1. **Artifact location**: the base directory for the spec and the plan.
   - `docs` at the repo root (default): spec in `docs/specs/`, plan in `docs/plans/`
   - `~/ai-docs/<repo-name>`: spec in `~/ai-docs/<repo-name>/specs/`, plan in `~/ai-docs/<repo-name>/plans/`
2. **Commit policy**: the branch every commit of this work goes to (spec, plan,
   implementation).
   - Main branch: commit on the repo's main branch (name it, e.g. `master`)
   - Current branch: commit on the branch you're on (name it). Skip this
     option if HEAD is detached or already on the main branch.
   - New branch off the current one: propose a name like `feat/<topic>`
3. **Allowed without asking**: what sessions may do on their own besides
   committing. Whatever isn't listed here waits for the user.
   - Nothing else (default): everything stays on this machine
   - Push: push the branch of the commit policy after each step

Resolve the answers to concrete values (real branch names, real paths).
`<repo-name>` is the basename of `git rev-parse --show-toplevel`. The commit
policy is one of:

- `main branch <name>`
- `current branch <name>`
- `new branch <name> off <base>`
- `no commits` (if the user types that or similar)

Choosing a branch here is the user's approval to commit and to create that
branch. Don't ask again later.

**Documentation:**

- Write the validated design (spec) to `<artifacts>/specs/YYYY-MM-DD-<topic>-design.md`
- Start the spec with the document-status note below, so a future reader knows
  the doc is frozen and may go stale:

  ```markdown
  > **Do not edit this document after it's generated, except to tick a progress
  > checkbox (`- [ ]` → `- [x]`).** It was produced by a planning skill. Any other
  > edit — to scope, requirements, or wording — needs explicit user approval
  > first. Once the described work is implemented, treat this document as possibly
  > out of date: the code, tests, and non-planning docs are the source of truth,
  > not this file.
  ```

- Right after the note, add the workflow settings. Later skills read them from
  here:

  ```markdown
  ## Workflow

  - **Artifacts:** `docs` (spec: `docs/specs/`, plan: `docs/plans/`)
  - **Commit policy:** new branch `feat/user-auth` off `develop`
  - **Allowed without asking:** push `feat/user-auth` to `origin`
  ```

- Don't commit yet. The commit happens after the User Review Gate.

**Spec Self-Review:**
After writing the spec document, look at it with fresh eyes:

1. **Placeholder scan:** Any "TBD", "TODO", incomplete sections, or vague requirements? Fix them.
2. **Internal consistency:** Do any sections contradict each other? Does the architecture match the feature descriptions?
3. **Scope check:** Is this focused enough for a single implementation plan, or does it need decomposition?
4. **Ambiguity check:** Could any requirement be interpreted two different ways? If so, pick one and make it explicit.
5. **Nobody to ask:** What would someone implementing this still have to ask the user? Ask it now, or write down that they may choose.

Fix any issues inline. No need to re-review — just fix and move on.

**User Review Gate:**
After the spec review loop passes, ask the user to review the written spec before proceeding:

> "Spec written to `<path>`. Please review it and let me know if you want to make any changes before we start writing out the implementation plan."

Wait for the user's response. If they request changes, make them and re-run the spec review loop. Only proceed once the user approves.

Once approved, commit the spec following the commit policy:

- Artifacts outside the repo, or `no commits`: don't commit it.
- New branch that doesn't exist yet: create it off the base
  (`git switch -c <name> <base>`), then commit.
- Otherwise: commit on the policy branch. If HEAD is on a different branch,
  stop and ask before switching.

**Implementation:**

- Do NOT invoke any skill or start implementation, you must stop at this point.

## Key Principles

- **One question at a time** - Don't overwhelm with multiple questions
- **Multiple choice preferred** - Easier to answer than open-ended when possible
- **YAGNI ruthlessly** - Remove unnecessary features from all designs
- **Explore alternatives** - Always propose 2-3 approaches before settling
- **Incremental validation** - Present design, get approval before moving on
- **Be flexible** - Go back and clarify when something doesn't make sense
