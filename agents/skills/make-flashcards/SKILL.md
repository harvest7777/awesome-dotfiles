---
name: make-flashcards
description: Build or revise exam flashcards from course material, a teacher's study guide, and the user's own notes, following the user's established preferences (main idea + one example, no bullet walls, direct questions for anything marked "on the exam", approve-via-table workflow). Use when the user says "make flashcards", "draft questions for the study guide", "add a card", "condense/reorder the cards", or works on the exam flashcard artifact.
---

# Make flashcards

Goal: the fewest, shortest cards that cover everything the exam can ask. The user wants to memorize as little as possible and understand main ideas well enough to connect them across sections on the exam.

## Workflow (always in this order)

1. **Gather.** Read the existing cards for the section, the teacher's study guide, and the user's notes. Find every place the notes say something will (★) or will probably (☆) be on the exam (bold lines, "test question", "probably on the exam", "know this").
2. **Flag missing material first.** For each study guide item, locate its source (slide, reading page, transcript). If any item has no source in the folder, say which one and ask for it **before** drafting anything. Check image-only slides (OCR/render them) before declaring something missing. Never fill a gap from general knowledge silently.
3. **Draft a table, change nothing.** Columns: `# | Study guide item | User's note | Status | Q | A`. Status = kept / rewritten / new / merged / cut. Leave cells blank where there is a gap so it is visible. Put ⚠ flags under the table.
4. **Wait for approve/deny.** Apply only what is approved. "Don't touch anything else" means exactly that.
5. **Build, commit, republish.** Then reply in a line or two.

## Coverage rules

- Every study guide item gets a card; tag its question with ` (study guide)`.
- Every note that says something is on the exam gets a **direct** question asking exactly that (e.g. "know these two plans" → "What were the two plans?" even if each plan also has its own card).
- Merge overlapping cards; propose cutting cards that are on neither the study guide nor the user's exam notes.
- Sections are independent decks (e.g. afrs / ais / asam / chls); do one section at a time when asked.

## Answer style

- **Main idea + one concrete example.** 1–3 short lines. No 5-bullet walls, no nitty-gritty lists, no commentary or fluff.
- Lead with the general statement, then the concrete example. Never leave only a vague "nothing burger" line: if the model is collectivity, say "collectivity" and name the example (Jonquil Savings Club).
- Prefer exact terms and short quotes the teacher uses; when slide wording differs from the reading, use the slide wording.
- Lists the exam literally asks for (e.g. 8 precepts) can be lists, but give a one-line summary card too.
- One-idea definitions stay one line ("Civics = rights and responsibilities of citizens").

## Honesty

- If unsure, don't guess: say so. Anything inferred or not from the materials gets a `flag` (shown as ⚠) saying what is inferred.
- Mark general knowledge vs. course material. Cite source (file + page/slide) in `src`.
- Content from the user's verbal lecture recap is allowed; cite it as "Lecture (your recap)" and flag it.

## Ordering and marks

- When asked, order a section easiest → hardest to memorize (single names/one-line definitions first, multi-part and abstract cards last). Show the order.
- `star:2` = notes literally say on exam (★), `star:1` = probable (☆), `star:0` otherwise.

## The artifact (319 Exam 2 flashcards)

- File: `~/classes/asam319/cultures & civic engagement/exam2-flashcards.html`; artifact slug `9e4d0164-7e9d-4fdb-8657-a89879bcc68b`. Republish with `publish_files` (index.html), `base_version` = latest version id from the last publish or `get_artifact`.
- Card shape: `{id:"<sec>-<slug>", s:"<sec>", star, q, a:[...lines], flag?, src}`.
- **Keep ids stable** for kept/rewritten cards so the user's "missed" marks survive; new ids only for new cards.
- Validate after editing: eval the `CARDS` array with node and print per-section counts.
- Sync design (don't regress): rev-based per-user doc `{missed, view, rev}`; never push local state when the remote doc is missing/null; view state (section, filter, order, index) syncs too; unshuffled view follows deck order.

## Git

- Stage only the flashcard file by path. **Never `git commit -a`**: the repo has unrelated uncommitted work.
- One commit per logical change (rebuild, reorder, condense), matching the repo's imperative style.
