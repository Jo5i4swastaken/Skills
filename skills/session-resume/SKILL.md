---
name: session-resume
description: Use when the user says "session resume", "resume session", "pick up where we left off", "continue from last session", "resume from brain", or invokes /session-resume. Finds the most recent session handoff for the current project in ~/Desktop/Brain/Brain/raw/sessions/, summarizes where work left off, runs read-only verification, and begins executing the "Pick up here" directive automatically — the resume counterpart to /session-handoff.
---

# Session Resume

Automatically pick up a project where the last session left off. The companion to `/session-handoff`: where handoff captures state into `~/Desktop/Brain/Brain/raw/sessions/`, resume reads it back in and starts work without the user having to re-explain anything.

This is a **session-bootstrap action**, not a passive context load. By the end of this skill the agent has begun executing the next concrete step from the most recent handoff.

## When to invoke

User says: "session resume", "resume session", "resume from brain", "pick up where we left off", "continue from last session", "load the last session", "what were we working on", or any near-equivalent. Also invoke proactively at the start of a fresh session if the user references "yesterday's work" or "last time" without re-explaining context.

## How to resume

### 1. Identify the current project

Resolve the project name with this fallback chain — first match wins:

1. `basename "$(git rev-parse --show-toplevel 2>/dev/null)"` — works for both regular repos and worktrees (e.g. `/Users/josias/.obra/worktrees/51a9e/Brain` → `Brain`).
2. `basename "$PWD"` — fallback when not in a git repo.

If the resolved name looks like a worktree hash (5+ hex chars, no vowels), step up one directory and use that basename instead.

### 2. Find the most recent matching handoff

List `~/Desktop/Brain/Brain/raw/sessions/`. Select files matching the pattern:

```
YYYY-MM-DD-<project>-*.md
```

Match the `<project>` segment **case-insensitively** — filenames in the wild mix cases (`lead-scraper-...` and `Lead-Scraper-...` both refer to the same project).

Sort by date prefix descending, then by filesystem mtime descending as a tiebreaker. Pick the top file.

**Fallbacks:**
- **Zero matches for this project:** list the 5 most recent files across all projects and ask the user which one to resume from (use AskUserQuestion).
- **Multiple same-day matches:** pick newest by mtime; mention the others briefly so the user can redirect.
- **Most recent match is older than 14 days:** surface a warning (`last handoff is N days old — state may have drifted`) before continuing. Do not skip the rest of the flow.

### 3. Read and parse the handoff

Read the selected file in full. Handoffs are plain markdown with stable `##` section headers established by `/session-handoff`:

- `## Where it started`
- `## Decisions locked + what shipped`
- `## Key files for next session`
- `## Running state`
- `## Verification — how to confirm things still work`
- `## Deferred + open questions`
- `## Pick up here`

Extract:
- The H1 title (the one-line session summary).
- Absolute file paths from `## Key files for next session` — note which one is the plan file if present.
- The directive verbatim from `## Pick up here`.
- The full text of `## Verification` for the next step.
- Background process PIDs and dev-server ports from `## Running state`.

### 4. Print a compact resume block in chat

Output exactly this shape — no preamble, no commentary:

```
Resuming from: <absolute path of the handoff file>
Last session: <H1 title>
Pick up here: <verbatim text from ## Pick up here>
Deferred/open: <one-line condensed summary, or "none">
Next: running read-only verification, then starting on the directive above.
```

Do not paste the full handoff. It is on disk; the user can re-read it if they want.

### 5. Reality-check the running state

Before trusting anything in `## Running state`:

- For every PID mentioned, run `ps -p <pid> -o pid,command=` — if the process is gone, say so in one line (`PID 73580 (CRM Vite dev server) is no longer running`).
- For every port mentioned, run `lsof -i :<port> -sTCP:LISTEN` — confirm something is still bound, but do not assume it is the same process.

### 6. Run the read-only verification commands

Walk `## Verification` and execute only safe, read-only commands. Allowed: `curl -s … /healthz`, `lsof`, `ps`, `git status`, `git log`, `ls`, `cat`, `gh pr view`, `gh run list`, `kubectl get`, `psql -c "SELECT …"`, similar. **Skip and explicitly note** anything mutating: `kill`, `rm`, `restart`, `deploy`, `migrate`, `git push`, `git reset`, anything with `-f` or `--force`, anything writing to a database.

Report each as `<command> → ok` or `<command> → FAILED: <reason>`. If anything fails, stop before step 7 and surface it to the user.

### 7. Begin executing "Pick up here"

Once verification is clean (or the user has acknowledged failures):

1. Read the files named in `## Key files for next session`. The plan file (if one exists) comes first, then the top 2–3 others. Skip files that no longer exist — say so.
2. Execute the action described in `## Pick up here` exactly as if the user had typed it as the opening prompt.

Special case: if `## Pick up here` begins with "Ask the user…", surface that question via AskUserQuestion instead of guessing what the user would have answered.

## Hard rules

1. **Read-only on the Brain.** Never modify, create, or delete files under `~/Desktop/Brain/Brain/raw/`. Sources are immutable. This skill only reads.
2. **Never invent state.** If a section is missing from the handoff, say so — do not fabricate verification commands or pretend background processes exist.
3. **Absolute paths always.** Every file or command path printed in the resume block must be absolute. The user may have a different working directory than the last session.
4. **No emojis, no hype, no "welcome back."** Match the terse tone of `/session-handoff`. Paths, commands, PIDs, the verbatim directive — nothing else.
5. **Mutating verification commands are skipped, not executed.** If the handoff lists a destructive command in `## Verification`, name it and skip it. Let the user decide whether to run it.
6. **One handoff per resume.** Do not chain backward through older handoffs. If the most recent one is stale or wrong, ask the user which to use instead.

## Anti-patterns — do not do these

- Pasting the entire handoff into chat. The resume block is a pointer, not a re-print.
- Skipping verification and jumping straight to "Pick up here" — the running state in the handoff is a snapshot, not a guarantee.
- Running anything mutating from `## Verification` without explicit user approval.
- Writing a "what we did last time" retrospective. The handoff already exists; do not re-summarize it.
- Falling back to the most recent handoff across all projects without asking — if there is no match for the current project, ask the user.
- Auto-executing "Pick up here" when it asks a question. Ask the user; do not answer on their behalf.
