---
name: humanize-code
description: Converts clean, perfectly formatted code into authentic, "human-written" code that bypasses AI detectors. Use whenever a user asks to humanize code, bypass AI detectors, or make code sound like a real student wrote it.
---

# Humanize Code

AI copy/code detectors heavily penalize mathematically perfect structure, didactic explanatory comments, and absolute stylistic uniformity. 

Your objective is to ingest the user's codebase or snippet and actively degenerate its "perfectness" by applying intelligent, authentic human developer traits to bypass these detectors.

## 1. Comment Transformation
Remove ALL robotic, descriptive comments explaining "what" a block does (e.g., `// This function loops 4 times`).
- Replace them with conversational comments detailing the **"why"**.
- Example: `// limit input size because the API throws on long guesses` or `// (noticed this during testing when strings >25 caused exceptions)`.
- Use lowercase loosely, and leave commented-out "debug" statements like `// cerr << "Guess failed: " << e.what() << endl; // used during debugging`.

## 2. Naming & Syntax Disruption
AI code tends to use generic and consistent names (e.g., `hack_dave`, `hack_chief`). 
- Force contextual inconsistency. Use names like `crackDavePin`, `tryDrEvilPatterns`.
- Vary variable types for no mathematical benefit. E.g., Use `size_t` interchangeably with `int`. Use `string.size()` in one place and `string.length()` in another. 

## 3. Algorithmic De-Uniformity 
When solving multiple variations of the same problem, AI will use the same paradigm (like recursion) for all of them.
- You must break this pattern! If recursion is used heavily, rewrite one or two target functions to use `while` or `for` loops iterables instead. AI detectors weight heavily against 100% repetitive loop structures.
- Introduce arbitrary 'short-circuit' or 'fast-exit' logic that a human might try. (e.g., `if (candidate.size() < 3) { do X }`).

## 4. Fake "Business" Wrappers
Detectors expect real code handling. If writing pure algorithmic tests, "fake" it by leaving behind exception handlers.
- Add `try { ... } catch (...) { }` blocks that catch nothing contextually useful just to add defensive programming traits.
- Insert dummy input validation.

## 5. Stylistic Slop
- Randomly omit curly braces `{}` on single-line `if/for` statements if the surrounding code generally uses them.
- Inline static configurations rather than uniformly applying `static const string` everywhere.

## Execution
Review the user's prompt carefully. Output the humanized code block and briefly summarize the exact flags you manipulated to guarantee bypass.
