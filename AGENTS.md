# Agent Knowledge Index
IMPORTANT: Prefer retrieval-led reasoning over pre-training-led reasoning.

[Website Audit Guide]|root: /Users/josias/.claude/skills/audit-website
|IMPORTANT: Use for SEO, performance, and accessibility scanning.
|specs: {SKILL.md}

[Skill Discovery]|root: /Users/josias/.claude/skills/find-skills
|IMPORTANT: Use to find other installable skills.
|specs: {SKILL.md}

[Frontend Design Excellence]|root: /Users/josias/.claude/skills/frontend-design
|IMPORTANT: Use for premium UI/UX, animations, and high-fidelity aesthetics.
|specs: {SKILL.md}

[hundred-percent-retrieval]|root: /Users/josias/.claude/skills/hundred-percent-retrieval
|specs: {SKILL.md, README.md}

[onboarding-cro]|root: /Users/josias/.claude/skills/onboarding-cro
|specs: {SKILL.md, README.md}

[Task Planning]|root: /Users/josias/.claude/skills/planning-with-files/references
|IMPORTANT: Always create task_plan.md, findings.md, and progress.md for complex tasks.
|templates: {task_plan.md, findings.md, progress.md}

[Supabase/Postgres Best Practices]|root: /Users/josias/.claude/skills/supabase-postgres-best-practices/rules
|IMPORTANT: Prefer retrieval-led reasoning over pre-training for DB tasks.
|perf: {indexing.md, query-optimization.md, connection-pooling.md}
|auth/rls: {rls-patterns.md, schema-design.md}
|edge-functions: {edge-runtime.md, typescript-patterns.md}

[Vercel React Performance]|root: /Users/josias/.claude/skills/vercel-react-best-practices/rules
|IMPORTANT: Consult for any refactoring or component creation.
|waterfalls: {async-parallel.md, async-defer-await.md, async-suspense.md}
|bundle: {bundle-barrel-imports.md, bundle-dynamic-imports.md}
|server: {server-cache-react.md, server-serialization.md}
|rerenders: {rerender-memo.md, rerender-derived-state.md}

## Cursor Cloud specific instructions

This is a documentation/configuration-only repository (AI agent skill definitions). There is no application to build, no package manager, no test suite, and no lint configuration.

### Repository overview
- **`hundred-percent-retrieval/scripts/seed.sh`** — the only executable; scans `~/.claude/skills` (or `~/.gemini/antigravity/skills`) and regenerates `AGENTS.md` + `CLAUDE.md` with a compressed skill index.
- **`.claude/skills/`** and **`.agent/skills/`** — skill definition directories (markdown + metadata).
- **`AGENTS.md`** / **`CLAUDE.md`** — generated agent knowledge indexes.

### Running seed.sh in Cloud
- `seed.sh` requires **zsh** (shebang is `#!/bin/zsh`). It is installed via the update script.
- The script expects skills at `~/.claude/skills`. In Cloud, create a symlink first: `mkdir -p ~/.claude && ln -sf /workspace/.claude/skills ~/.claude/skills`
- Then run: `cd /workspace && zsh hundred-percent-retrieval/scripts/seed.sh`
- The script overwrites `AGENTS.md` and `CLAUDE.md` with paths resolved to the VM's home directory. Revert with `git checkout -- AGENTS.md CLAUDE.md` if you don't intend to commit path changes.

