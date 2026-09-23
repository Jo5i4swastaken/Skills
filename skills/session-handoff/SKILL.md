---
name: session-handoff
description: Use when the user says "session handoff", "wrap up session", "hand off", "handoff summary", "calibrate", or wants a structured end-of-session summary before clearing context. Produces a chat-only handoff covering decisions, shipped changes, key files, running state, verification steps, deferrals, and open questions so a fresh agent can continue seamlessly — then runs a Calibration pass that proposes injectable improvements to the skills and memory used this session (the BIT "Tune" step).
---

# Session Handoff

Produce a repeatable end-of-session summary so the user can `/clear` and start a fresh agent without losing continuity. The next agent should be able to pick up by reading this summary alone.

This is a **context-handoff artifact**, not a status report. The audience is a future instance of you, not a stakeholder.

## When to invoke

User says: "session handoff", "wrap up session", "hand off", "handoff summary", "let's wrap up", "summarize before I clear", or any near-equivalent. Also invoke proactively if the user says they're about to `/clear` without having run it yet.

## How to produce the summary

1. **Review the full conversation**, not just the last few turns. Handoffs miss things when they only summarize recent context.
2. **Pull state from these sources (in order):**
   - Plan files referenced this session (check `~/.claude/plans/` if a plan was mentioned).
   - TodoWrite state — any in-progress or pending tasks.
   - Background processes you started with `run_in_background` — shell IDs are load-bearing for the next agent.
   - Files created or modified this session — you know what you touched; don't grep to re-discover.
   - Memory files written or updated (`~/.claude/projects/<project>/memory/`).
   - Unresolved questions — things you asked the user that never got a clear answer, or things the user asked that got deflected.
3. **Do NOT audit the filesystem.** This is synthesis of what happened in THIS session. No `git log`, no broad `Glob` sweeps. If you didn't touch it this session, it doesn't belong here.
4. **Produce the output in chat** using the template below.
5. **Save to Brain sessions.** After outputting in chat, write the same content to `~/Desktop/Brain/Brain/raw/sessions/YYYY-MM-DD-[project]-[phase].md` where:
   - `YYYY-MM-DD` is today's date
   - `[project]` is the basename of the current working directory
   - `[phase]` is a 1-2 word slug describing what this session was about (e.g. `auth-refactor`, `discovery`, `bug-fix`)
   - Example: `2026-04-30-Skills-session-handoff-update.md`
   Confirm to the user that it was saved and give the path.
6. **Run the Calibration pass (the BIT "Tune" step).** After the handoff body, self-analyze THIS session against the user's feedback and reactions — what he corrected, redirected, praised, or re-did. Emit a bulleted list of concrete, *injectable* improvements to the reusable skill(s) and memory that governed the work, each tagged and each with a one-line **why** tied to something that actually happened this session:
   - `SKILL: <skill-name> — <rule/change to add or edit>`
   - `SHIP: <path> — <reusable asset/snippet/template worth saving>`
   - `MEMORY: <slug> — <durable fact/preference to persist>`
   This is the mechanism by which the creative/video skills (`hyperframes*`, `motion-graphics`, `product-launch-video`, etc.) converge on the user's taste over time. **Propose only** — apply a bullet to a skill or memory file only when the user explicitly says to. If the session did no skill-governed or taste-bearing work, write "none — no reusable skill/taste signal this session".

## Output template — use exactly this structure, every time

```
# Session Handoff — <one-line title of what this session was about>

## Where it started
<2-3 sentences: what the user asked for, key framing or constraints that emerged>

## Decisions locked + what shipped
- <decision or change> — <why, and where it lives (absolute path if a file)>
- ...

## Key files for next session
- `<absolute path>` — <why the next agent should read this first>
- Plan file: `<path>` (if a plan drove the session)
- Memory files touched: `<paths>` (if any)

## Running state
- Background processes: <shell IDs + what they are + how to kill> — or "none"
- Dev servers / ports: <url + port> — or "none"
- Open worktrees / branches: <paths> — or "none"

## Verification — how to confirm things still work
- `<command>` — <expected outcome>
- ...

## Deferred + open questions
- Deferred: <item> — <why pushed to later>
- Open: <question needing the user's input> — <context>

## Calibration — inject back into skills + memory
- SKILL: <skill-name> — <rule/change> — why: <what this session revealed>
- SHIP: <path> — <reusable asset> — why: ...
- MEMORY: <slug> — <fact to persist> — why: ...
- (write "none — no reusable skill/taste signal this session" if nothing)

## Pick up here
<1-2 sentences: the single most likely next action for a fresh agent>
```

## Hard rules

1. **Chat first, then Brain.** Output the handoff in chat, then write the same content to `~/Desktop/Brain/Brain/raw/sessions/`. The handoff body writes nowhere else and never auto-edits memory. The **Calibration** section is the one exception: it *proposes* skill/memory edits inline and you apply them (to `~/.claude/skills/` or the memory dir) only after the user explicitly approves that bullet.
2. **Never invent state.** If a section has nothing to report, write "none" — do not omit the section. Structure stability is the whole point.
3. **Absolute paths always.** The next agent may have a different working directory.
4. **If a plan file drove the session, name it first** in "Key files" so the next agent reads it before anything else.
5. **No emojis, no hype, no "great job" summaries.** Terse and concrete — paths, commands, shell IDs, decisions. Match the tone of a seasoned engineer handing off at end-of-shift.
6. **Background process IDs are critical.** If you started any `run_in_background` shells, their IDs must appear in "Running state" with the kill command — the next agent cannot find them otherwise.

## Anti-patterns — do not do these

- Summarizing the last 3 turns and calling it a handoff.
- Listing files by relative path.
- Skipping the "Running state" section because "nothing is running" — write "none" instead.
- Writing the summary to any location other than `~/Desktop/Brain/Brain/raw/sessions/`.
- Adding a "what went well / what went poorly" retrospective. This isn't a retro. (The Calibration section is not a retro — it is forward-looking, injectable skill/memory edits, not feelings about the session.)
- Recommending next steps beyond the single "Pick up here" line. The next agent decides; you just hand off.
