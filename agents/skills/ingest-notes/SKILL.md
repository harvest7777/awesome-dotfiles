---
name: ingest-notes
description: Parse course material (lecture slides, lab manuals, textbook chapters) from PDFs so you can answer questions about it with accurate citations. Use when the user says "parse my notes", "read the lecture slides", "look at week N material", "ingest this chapter", or hands over course PDFs/PPTX before asking questions. Text extraction alone is not enough - this covers catching content that exists only inside images.
---

# Ingest course notes

Goal: read every piece of content in a set of course PDFs, including text baked into images, then confirm coverage to the user with specific references before they start asking questions.

The core principle: **text extraction first because it is cheap, image reading second because it is expensive, and prove the gap between them rather than assuming it.**

## 0. Format

PDF is strongly preferred. Native page rendering shows text, layout, images, and diagrams together.

If handed a `.pptx`, ask for a PDF export. Unzipping the XML gets you the text boxes but loses every diagram, photo, and image-baked caption - which is exactly the content this skill exists to catch.

## 1. Locate and recon before reading

```bash
ls -la <dir>
find <root> -ipath "*<week/topic>*" -maxdepth 4
```

Then get page counts and sizes for every file:

```bash
# macOS
for f in *.pdf; do echo "=== $f"; ls -la "$f" | awk '{print $5" bytes"}'; mdls -name kMDItemNumberOfPages "$f"; done
```

Page count decides strategy. A 7-page handout can be read whole; a 62-page deck cannot be read as images without burning enormous context.

A large file size against a low page count is an early hint the file is image-heavy.

## 2. Confirm what tooling exists

```bash
which pdftotext mutool qpdf
python3 -c "import pypdf; print('pypdf ok')" 2>/dev/null || echo "no python pdf lib"
```

Do not assume `pdftotext` is installed. On macOS it usually comes from poppler via Homebrew.

## 3. Bulk text extraction

Extract everything into the scratchpad - never into the user's repo:

```bash
S=<scratchpad>
for f in *.pdf; do pdftotext -layout "$f" "$S/${f%.pdf}.txt"; echo "$f -> $(wc -c < "$S/${f%.pdf}.txt") chars"; done
```

`-layout` preserves table columns and indentation, which matters for data tables and outline hierarchies.

**Compute chars-per-page. This ratio is the gap signal:**

| chars/page | reading |
|---|---|
| > 1500 | text-heavy prose, extraction is probably complete |
| 400 - 1500 | normal slides, spot-check anyway |
| < 400 | image-heavy, assume content is missing until proven otherwise |

A 62-page deck yielding 26K chars is ~420/page - borderline. A 73-page deck yielding 23K chars is ~315/page - suspect.

## 4. Read the extracted text

Read the dumps in full. Build the picture of what each file covers.

## 5. Prove the gap - do not assume it

Find pages whose extracted text is a title with no body. `pdftotext` emits a form feed (`\f`) at each page break, so you can number pages:

```bash
pdftotext -layout file.pdf - | awk 'BEGIN{p=1} /\f/{p++} /<pattern>/{gsub(/^ +| +$/,"");print p": "$0}'
```

Useful patterns: slide titles ending in `(1 of 6)`, headings with no following bullets, or labels that promise a value but show none (`Mass of empty cup #1:`, `Figure 1.9`, `Comparing X and Y`).

Then **visually Read one flagged page as a spot check** and compare against the extraction. If the page has text the dump does not, the gap is confirmed and every similar page needs image reading.

Do not skip this. It is the difference between "images may be missing" and knowing exactly which pages are blank to you.

## 6. Read the flagged pages as images

Use the Read tool with `pages`. **Ranges only** - see gotchas.

Prioritize:
- diagrams and flowcharts (process cycles, hierarchies, pathways)
- comparison tables rendered as graphics
- photographs of instrument readouts, gauges, scales - lab data often lives only here
- figure captions and labeled anatomy
- anything the text dump showed as a bare title

## 7. Report coverage

State what each file is, then prove you read it with **specific references**: module numbers, page numbers, slide titles, named examples, actual data values. Generic summaries do not demonstrate coverage.

Then state explicitly:
- what content was recovered from images that text extraction missed
- what pages remain unread and why
- any contradictions or errors between sources

Surfacing a typo or a conflict between the outline and the deck is high-value - it is usually exactly what trips the user up later.

## Gotchas

- **Comma-separated page lists silently fail.** `pages: "14,30,36"` returns only page 14, with no error. Use ranges (`"12-17"`) or single pages, one call each.
- **20 pages max per Read request**, and `pages` is required for PDFs over 10 pages.
- **Scratchpad only** for extractions. Never write `.txt` dumps into the user's repo.
- **Course PDFs are usually copyrighted.** Pearson decks carry an explicit no-redistribution notice. Do not commit them to git without asking.
- **Photographs of scale/meter readouts are invisible to text extraction.** In lab manuals the entire dataset can live in slide photos while the manual has only blank tables.
- **Instructor outlines contain typos.** Cross-check against the deck and textbook rather than trusting one source.

## Answering questions afterward

Once ingested, for every answer:

- **Cite the specific source** - module number, slide title, page. Quote the defining line where it settles the question.
- **Explain why the distractors fail**, and name the trap. Distractors are usually the correct definition of a neighboring term.
- **Cross-reference sources** when they cover the same concept differently, and flag it when they disagree.
- **Carry forward** concepts that set up later questions in a multi-part scenario.
