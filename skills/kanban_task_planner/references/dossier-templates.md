# Dossier Templates

Scaffolds for the project dossier. Read this at Step 2, when creating the dossier.

The dossier lives at an **absolute path outside every worktree**:

```
~/Desktop/Brain/Brain/wiki/projects/<project-slug>/
  ledger.md               ← Manager-owned. Phase → lead → task id → repo → base-ref → branch → status
  task_plan.md            ← the phase map and milestones
  findings.md             ← research, requirements, technical decisions (read-only for Team Leaders)
  handoffs/
    _TEMPLATE.md          ← copy this to write a handoff
    01-<phase-slug>.md    ← written by phase 01's lead when the phase completes
    02-<phase-slug>.md
```

**Why outside the worktree:** every Obra task runs in its own detached-HEAD worktree pinned to
its own base commit. A file written inside worktree A is invisible to worktree B forever, and
untracked files in a worktree are destroyed when it is pruned. An absolute path in the Brain
vault is durable, shared, and resolvable from any repo — which matters because one project can
span several repos.

**Write discipline — this is what prevents parallel phases from clobbering each other:**

| File | Who writes it |
|------|---------------|
| `ledger.md` | Manager only |
| `task_plan.md` | Manager only |
| `findings.md` | Manager only — Team Leaders read it, never append |
| `handoffs/NN-*.md` | Exactly one Team Leader — the owner of phase NN |

A Team Leader writes exactly one file: their own handoff. Cross-phase decisions go in that
handoff's "Decisions made" section, never appended to a shared file.

---

## `ledger.md`

```markdown
# Ledger — <project name>

**Created:** YYYY-MM-DD · **Manager:** kanban_task_planner
**Dossier:** ~/Desktop/Brain/Brain/wiki/projects/<project-slug>/
**Branch prefix:** `<project-slug>`

| # | Phase | Lead | Task ID | Repo | Base ref | Branch | Depends on | Pri | Cx | Auto-review | Status |
|---|-------|------|---------|------|----------|--------|-----------|-----|----|-------------|--------|
| 01 | Review funnel — template | Iván | a1181 | ~/Desktop/CODE/review-funnel-template | `main` | `wl/01-review-template` | — | High | M | commit | backlog |
| 02 | Review funnel — CRM backend | Marco | 3604e | ~/Desktop/CODE/WorkLogicly-CRM | `main` | `wl/02-crm-backend` | — | High | L | commit | backlog |
| 03 | Public review page | Sebastián | 52bf4 | ~/Desktop/CODE/WorkLogicly | `wl/02-crm-backend` | `wl/03-public-page` | 02 | High | M | pr | backlog |
| 04 | Integrate & verify | Raymond | c9f21 | ~/Desktop/CODE/WorkLogicly | `wl/03-public-page` | `wl/04-integrate` | 01, 03 | High | M | pr | backlog |

**Status values:** `backlog` · `in_progress` · `review` · `done` (done = trashed in Obra).

## Merges required

Phases with two or more blockers base off one parent and must merge the others explicitly.

- **04 Integrate & verify** — based on `wl/03-public-page`, must run:
  `git merge wl/01-review-template`
  Conflict owner: Raymond. Escalate if the conflict touches the review-eligibility logic.

## Critical path

01 → 03 → 04
```

Keep the Task ID column empty until the board is built, then fill it in from the
`obra task create` output. The Manager reconciles Status from `obra task list` — Team Leaders
never edit this file.

---

## `handoffs/_TEMPLATE.md`

Write this file into the dossier at Step 2 so Team Leaders have something to copy.

```markdown
---
phase: NN
name: <phase name>
lead: <leader name>
task_id: <obra task id>
status: complete | partial | blocked
date: YYYY-MM-DD
---

# Handoff — Phase NN: <phase name>

## Git
- **Repo:** <absolute repo path>
- **Branch:** `<branch name>`          ← the next phase branches from this
- **Based on:** `<base ref>` @ `<sha>`
- **Head commit:** `<sha>` — `<subject line>`
- **Pushed:** yes / no
- **PR:** #NN <url> — or `none`
- **Merged into:** `none` / `<branch>`

## What I built
- <2–5 bullets. The actual deliverable, not the process.>

## Files touched
- `path/to/file.ts` — what changed and why
- `path/to/other.tsx` — what changed and why

## Decisions made
- <decision> — <rationale>. **Do not undo:** <what would break>

## Known gaps / what I did NOT do
- <explicitly out of scope, or attempted and deferred, and why>

## What the next phase needs to know
- Start from branch `<branch name>` — your card's base-ref is already set to it.
- <interfaces, env vars, migrations run, seed data, API contracts, credentials needed>

## Verification run
- `<command>` → <result>
```

The `## Git` block is the part that closes the loop. A handoff without a real branch name and a
real head-commit SHA does not solve the problem it exists to solve.

---

## `task_plan.md`

```markdown
# Task Plan — <project name>

**Created:** YYYY-MM-DD · **Manager:** kanban_task_planner
**Dossier:** ~/Desktop/Brain/Brain/wiki/projects/<project-slug>/

## Goal

<One paragraph. What does shipped/done mean for the whole project?>

Read `findings.md` for the research behind this plan and `ledger.md` for the live phase status.

## Phase map

| # | Phase | Lead | Repo | Delivers |
|---|-------|------|------|----------|
| 01 | <phase name> | <lead> | <repo> | <the checkpoint deliverable> |

## Phases

### 01 — <phase name> (Lead: <name>)

**Done looks like:** <one sentence>

- [ ] <concrete checklist item>
- [ ] <concrete checklist item>

**In scope:** <bullets>
**Out of scope:** <bullets>

## Open questions

- <question that must be answered before or during a named phase>

## Technical decisions

- <decision> — <rationale>
```

---

## `findings.md`

```markdown
# Findings — <project name>

**Created:** YYYY-MM-DD · Manager-owned. Team Leaders read this; they do not append to it.
Anything a Team Leader discovers goes in their own handoff file.

## Requirements

- <requirement extracted from the CTO's goal, with any constraint attached>

## Repo map

| Repo | Path | Default branch | Role in this project |
|------|------|----------------|---------------------|
| <name> | <absolute path> | `main` | <what lives here> |

## Research

- <finding> — <where it came from: file path, URL, or CTO statement>

## Technical decisions

- <decision> — <rationale, alternatives rejected>

## Gotchas

- <anything that will bite a Team Leader: stale branches, unmerged work, flaky tests>
```

---

## Multi-repo projects

One dossier serves the whole project even when phases live in different repos — that is the
main reason the dossier path is absolute. In that case:

- `findings.md` must carry the **Repo map** table, so every lead knows which repo is which.
- `ledger.md`'s Repo column is load-bearing, not decorative.
- Each `obra task create` uses `--project-path <that phase's repo>`.
- Branch names still share the one project-wide prefix, so `wl/02-crm-backend` in one repo and
  `wl/03-public-page` in another read as one project.
- A dependent phase can only use an upstream branch as its base-ref **if both phases are in the
  same repo**. Across repos, base off that repo's `main` and rely on the handoff to describe the
  contract (API shape, schema, env vars). Note this explicitly in the brief's Inherited Work
  section — the lead must know the upstream code is *not* in their working tree.
