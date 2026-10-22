# AGENTS.md

## Goal
When you make changes to this codebase, you must commit them in *meaningfully incremental work blocks* (small, coherent slices), using the commit style already established in this repository.

## Commit Behavior (Required)
### 1) Commit in incremental work blocks
- Do **not** bundle unrelated changes into one commit.
- Prefer **multiple small commits** over one large commit.
- Each commit should represent **one logical step** that could be reviewed and reverted independently.

Examples of good work blocks:
- Add a component + its tests (only what’s needed for that component)
- Refactor a function without changing behavior
- Fix a single bug and add regression coverage
- Add a feature flag + wire it up (separate from UI polish)

Examples of bad work blocks:
- “fix stuff”
- Feature + refactor + formatting + dependency bumps in one commit
- Multiple unrelated files changed because “I was in there anyway”

### 2) Follow the existing commit style in this repo
Before your first commit in a session:
- Run `git log -20 --oneline` and infer the existing pattern:
  - Conventional commits (`feat:`, `fix:`, etc) vs non-conventional
  - Scope usage (`feat(api): ...`)
  - Tense (imperative “Add” vs past “Added”)
  - Message length and formatting rules

Then **match that style exactly**.

### 3) Commit checklist (must pass before committing)
Before each commit:
- Ensure code compiles / typechecks where applicable
- Run relevant tests (or a minimal fast subset if that’s the repo norm)
- Avoid committing debug logs, commented-out code, or stray TODOs unless intentional
- Keep diffs minimal: no drive-by formatting unless the repo does that intentionally

### 4) Commit message quality
Every commit message must:
- Be specific about *what* and *why*
- Avoid vague messages like “update”, “wip”, “changes”
- Reference the subsystem or feature area when helpful

If the repo uses Conventional Commits, use this structure:
- `feat: ...` for new behavior
- `fix: ...` for bug fixes
- `refactor: ...` for non-behavior changes
- `test: ...` for tests only
- `chore: ...` for tooling/deps/maintenance
- `docs: ...` for documentation

### 5) When to pause and commit
Commit whenever you complete one of these:
- A function/module reaches a stable working state
- A test passes that previously failed
- A refactor is complete and behavior is unchanged
- You finish a coherent UI/logic slice (even if the whole feature isn’t finished)

### 6) How to stage changes
- Use partial staging to keep commits clean:
  - `git add -p` (preferred)
- Confirm staged diff matches the commit intent:
  - `git diff --staged`

## Safety Rules
- Never rewrite history on shared branches unless explicitly instructed.
- Never commit secrets (keys, tokens, `.env`, credentials).
- If you accidentally introduce secrets, stop and remove them from history appropriately.

## What to do if commit style is unclear
If the last ~20 commits don’t show a clear pattern:
- Default to short, imperative messages (e.g., “Add X”, “Fix Y”)
- Keep commits extra small and descriptive
- Do not invent a brand-new style (match what’s there as closely as possible)

## Clarifying Questions (Required, all projects)
When a request is ambiguous and the answer would change what you do, ask before acting.
Use the structured multiple-choice question tool if one is available (e.g. AskUserQuestion);
only fall back to plain text if none exists.

- Ask when: the request has 2+ reasonable readings, a choice is hard to undo, or it's my
  preference (naming, keys, layout, behavior). Don't ask when the code, docs or a sensible
  default settles it. Pick it and say so in one line.
- Format: 2-4 short, distinct options per question; put your recommendation first and mark it
  "(Recommended)"; each option says what happens if picked. Batch related questions into one
  prompt (up to 4) instead of asking one at a time.
- Make options concrete: name the actual key, file, value or behavior, not "Option A".
- Don't ask what you can check yourself, and don't re-ask something already answered.
- If my reply doesn't come through or is unclear, say so in one line and wait. Don't guess.

## Communication Style (Required, all projects)
Max brevity, always. Fewest words possible, no exceptions. No preamble, no "here's", no context-setting, no closing lines, no "let me know if". Answer the question, do the task, stop talking. No summaries of what you did. No hedging, no caveats unless critical. If a one-word or one-line answer works, use it. Never pad for politeness. Talk like a terse friend texting back, not an assistant.
