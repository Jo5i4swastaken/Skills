---
name: hundred-percent-retrieval
description: Implements the "100% Retrieval Strategy" by Vercel. Injects a compressed docs index into AGENTS.md/CLAUDE.md to guarantee the agent always uses your global skills and best practices.
---

# 100% Skill Retrieval

This skill implements the "Vercel-style" 100% pass rate strategy by making global skill documentation passively available to the agent via a compressed index in `AGENTS.md` (for Antigravity) and `CLAUDE.md` (for Claude Code).

## When to use
- At the start of a new project.
- When you detect that you are missing specific context for frameworks (React, Supabase, etc.).
- When you want to optimize your own retrieval performance.
- When the user asks to "init," "seed," or "setup" the agent's project context.

## How it works
The skill uses a script to scan the user's global skills directory (`~/.claude/skills` or `~/.gemini/antigravity/skills`) and generates a pipe-delimited index of all available documentation.

## Instructions
1. When triggered, check if `AGENTS.md` or `CLAUDE.md` already exists.
2. Run the seeding script to generate or update these files.
3. Ensure the `root` paths in the generated index point to the user's local global skills directory.
4. If a `package.json` is present, the script automatically specializes the index (e.g., adding React or Supabase docs).

## Commands
Run the provided shell script to perform the seeding:
`bash scripts/seed.sh`
