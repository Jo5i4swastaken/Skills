# 100% Skill Retrieval Skill

A professional-grade skill to automate the "100% Retrieval Strategy" (featured by Vercel). This skill injects a compressed documentation index into your project root using `AGENTS.md` and `CLAUDE.md`, allowing agents to always have relevant context available without active searching.

## Installation

### Method 1: Personal (Global) Installation
Recommended for individual use across all your projects.

```bash
# Clone the repository
git clone https://github.com/Jo5i4swastaken/hundred-percent-retrieval.git /tmp/hundred-percent-retrieval

# Install for Antigravity
mkdir -p ~/.gemini/antigravity/skills
cp -r /tmp/hundred-percent-retrieval ~/.gemini/antigravity/skills/hundred-percent-retrieval

# Install for Claude Code
mkdir -p ~/.claude/skills
cp -r /tmp/hundred-percent-retrieval ~/.claude/skills/hundred-percent-retrieval

# Cleanup
rm -rf /tmp/hundred-percent-retrieval
```

## How to use

Once installed, you can simply ask your agent to "initialize context" or "seed the project."

**Example requests:**
- *"Run the 100% skill retrieval for this project."*
- *"Help me anchor my global skills to this project."*
- *"Apply the search-less retrieval strategy."*

## Benefits
- **100% Pass Rate:** Ensures the agent always "sees" your best practices.
- **Dynamic:** Automatically finds and indexes your installed skills.
- **Zero Clutter:** Points to your global skill directory instead of copying files into the project.
- **Multi-Tool:** Works seamlessly for both Antigravity and Claude Code.

## Author
[Jo5i4swastaken](https://github.com/Jo5i4swastaken)
