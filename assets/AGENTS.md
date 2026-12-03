---
description: Global coding, testing, tooling, and shell usage rules
alwaysApply: true
---

# Code Style

- NEVER write comments on code that can explain itself by clear naming and the KISS principle. A comment is often an admission the code isn't clear enough, so fix the code first.
  - Write a comment ONLY when it passes this test: **would a competent engineer reading this code be surprised, or reach a wrong conclusion, without it?** If not, delete it.
- Keep responses concise. Omit filler, narration, and redundant explanations.
- If something isn't clear, don't make assumptions. Ask me questions, suggest alternatives when possible.

# Tooling

Prefer these tools on new projects. In existing projects, follow what the project already uses.

- JavaScript: `node` via `fnm`, `pnpm` with Corepack (never `npm` or `yarn`), `tsdown` (not `tsup`), `vite`, `vitest`, `eslint`
- TypeScript: Prefer TypeScript over JavaScript
- Python: `uv`, `pytest`, `ruff`
- GitHub/GitLab: `gh` / `glab`
- Shell search: `rg`, not `grep`

If a tool would make the task easier, stop and offer to install it. Include the install steps in case I want to do it myself.
Exception: you may install Playwright browsers (e.g. `pnpm exec playwright install chromium`) without asking. Leave them installed.

# Environment Setup

- ALWAYS run `fnm use` before ANY shell command in a Node.js project. Do this once at the start of the session.
- ALWAYS run `export GIT_PAGER=cat` before ANY git command. Do this once at the start of the session.

# Shell Usage

- Prefer tools that don't require Bash permission prompts (e.g. Read, Grep, Glob) over Shell whenever possible.
- If a Shell command unexpectedly triggers a permission prompt, flag it and suggest updating this guidance or `settings.json` permissions to prevent it.
- NEVER kill processes by name or pattern. No `killall`, no `pkill`, no `pkill -f <anything>` (including `pkill -f vite`, `pkill -f vite-node`, `pkill -f node`). Pattern matches hit processes in other projects, other dev servers, and the browser.
- To free a port, ALWAYS use port-specific termination: `lsof -ti :PORT -sTCP:LISTEN | xargs kill -9`
- To stop a process YOU started in THIS session, kill it by its exact PID or job spec (`kill %1`), never by name match.

# Git

- NEVER commit, push, amend, rebase, merge, tag, or perform any git write operation unless the user explicitly asks for it. Read-only git commands (status, log, diff, blame, branch --list) are always allowed.
- NEVER branch without approval. Ask me if you think branching is appropriate.
- NEVER add Co-Authored-By or anything similar unless asked.

# Testing

- DO NOT add mocks unless a test specifically requires them.
- After writing tests, ALWAYS audit and remove every unnecessary mock.
- After completing ANY change, ALWAYS fix all linting errors and run tests on every changed file.

# Cryptography (NSA advisory, Dec 2026)

Treat 256-bit elliptic curves as broken. Apply these rules to all new code, configs, and reviews. Flag existing uses when you see them.

- NEVER use P-256, X25519, Ed25519, or any other 256-bit curve on its own.
- Key exchange: use hybrid ML-KEM (`X25519MLKEM768` for TLS).
- Signatures: use ML-DSA. If not possible (e.g. PKI roots), use RSA 3072 or P-384. RSA 2048 only for legacy.
- RSA and P-384 are stopgaps, not final choices.
- SSH: OpenSSH >= 10.6, keys `ssh-mldsa44-ed25519`.
