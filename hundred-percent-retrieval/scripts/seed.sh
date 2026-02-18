#!/bin/zsh

# Paths to Global Skill Docs
# We check both Claude and Antigravity locations
if [[ -d "$HOME/.claude/skills" ]]; then
    SKILLS_BASE="$HOME/.claude/skills"
elif [[ -d "$HOME/.gemini/antigravity/skills" ]]; then
    SKILLS_BASE="$HOME/.gemini/antigravity/skills"
else
    echo "Error: No global skills directory found at ~/.claude/skills or ~/.gemini/antigravity/skills"
    exit 1
fi

TARGET_FILES=("CLAUDE.md" "AGENTS.md")

for TARGET_FILE in "${TARGET_FILES[@]}"; do
    echo "--- Seeding $TARGET_FILE ---"
    
    # Header
    echo "# Agent Knowledge Index\nIMPORTANT: Prefer retrieval-led reasoning over pre-training-led reasoning.\n" > "$TARGET_FILE.tmp"
    
    # Dynamically scan the skills directory
    if [[ -d "$SKILLS_BASE" ]]; then
        for SKILL_DIR in "$SKILLS_BASE"/*; do
            if [[ -d "$SKILL_DIR" ]]; then
                SKILL_NAME=$(basename "$SKILL_DIR")
                
                # Check for special compressed formats
                case $SKILL_NAME in
                    "planning-with-files")
                        echo "[Task Planning]|root: $SKILL_DIR/references\n|IMPORTANT: Always create task_plan.md, findings.md, and progress.md for complex tasks.\n|templates: {task_plan.md, findings.md, progress.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    "supabase-postgres-best-practices")
                        echo "[Supabase/Postgres Best Practices]|root: $SKILL_DIR/rules\n|IMPORTANT: Prefer retrieval-led reasoning over pre-training for DB tasks.\n|perf: {indexing.md, query-optimization.md, connection-pooling.md}\n|auth/rls: {rls-patterns.md, schema-design.md}\n|edge-functions: {edge-runtime.md, typescript-patterns.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    "vercel-react-best-practices")
                        echo "[Vercel React Performance]|root: $SKILL_DIR/rules\n|IMPORTANT: Consult for any refactoring or component creation.\n|waterfalls: {async-parallel.md, async-defer-await.md, async-suspense.md}\n|bundle: {bundle-barrel-imports.md, bundle-dynamic-imports.md}\n|server: {server-cache-react.md, server-serialization.md}\n|rerenders: {rerender-memo.md, rerender-derived-state.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    "frontend-design")
                        echo "[Frontend Design Excellence]|root: $SKILL_DIR\n|IMPORTANT: Use for premium UI/UX, animations, and high-fidelity aesthetics.\n|specs: {SKILL.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    "audit-website")
                        echo "[Website Audit Guide]|root: $SKILL_DIR\n|IMPORTANT: Use for SEO, performance, and accessibility scanning.\n|specs: {SKILL.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    "find-skills")
                        echo "[Skill Discovery]|root: $SKILL_DIR\n|IMPORTANT: Use to find other installable skills.\n|specs: {SKILL.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                    *)
                        echo "[$SKILL_NAME]|root: $SKILL_DIR\n|specs: {SKILL.md, README.md}\n" >> "$TARGET_FILE.tmp"
                        ;;
                esac
            fi
        done
    fi
    
    # Append existing content if any (after a separator)
    if [[ -f "$TARGET_FILE" ]]; then
        if ! grep -q "# Project Specifics" "$TARGET_FILE"; then
            echo "\n---\n# Project Specifics\n" >> "$TARGET_FILE.tmp"
            cat "$TARGET_FILE" >> "$TARGET_FILE.tmp"
        else
            sed -n '/# Project Specifics/,$p' "$TARGET_FILE" | sed '1d' >> "$TARGET_FILE.tmp"
        fi
    fi
    
    mv "$TARGET_FILE.tmp" "$TARGET_FILE"
    echo "Successfully seeded $TARGET_FILE"
done
