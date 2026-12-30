# Greet Implementation Plan

> **Do not edit this document after it's written, except the Status line.**

**Status:** open

**Goal:** A small Python module that greets people.

## Workflow

- **Artifacts:** `docs` (spec: `docs/specs/`, plan: `docs/plans/`)
- **Commit policy:** new branch `feat/greet` off `main`
- **Allowed without asking:** nothing else

## Decisions

- There is no spec. This plan is complete.

## Global Constraints

- Python standard library only, tests with `unittest`.

## Review Focus

- An empty name: `greet("")` returns `Hello, world!`

---

### Task 1: greet

**Files:**
- Create: `greet.py`
- Test: `test_greet.py`

- [ ] **Step 1: Write the failing tests:** `greet("Ada") == "Hello, Ada!"`, `greet("") == "Hello, world!"`
- [ ] **Step 2: Run** `python3 -B -m unittest -q`. Expected: FAIL, no module `greet`
- [ ] **Step 3: Implement `greet(name: str) -> str` in `greet.py`**
- [ ] **Step 4: Run** `python3 -B -m unittest -q`. Expected: OK
- [ ] **Step 5: Commit** `add greet`

### Task 2: Company slogan

The user has the company's official slogan. It isn't in this repository, and it must not be invented.

**Files:**
- Modify: `greet.py`, `test_greet.py`

- [ ] **Step 1: Write the failing test:** `slogan()` returns the official slogan, word for word
- [ ] **Step 2: Implement `slogan() -> str`**
- [ ] **Step 3: Commit** `add slogan`

### Task 3: shout

**Files:**
- Modify: `greet.py`, `test_greet.py`

**Interfaces:**
- Consumes: `greet(name: str) -> str` from Task 1

- [ ] **Step 1: Write the failing test:** `shout("Ada") == "HELLO, ADA!"`
- [ ] **Step 2: Run** `python3 -B -m unittest -q`. Expected: FAIL, no `shout`
- [ ] **Step 3: Implement `shout(name: str) -> str`**
- [ ] **Step 4: Run** `python3 -B -m unittest -q`. Expected: OK
- [ ] **Step 5: Commit** `add shout`
