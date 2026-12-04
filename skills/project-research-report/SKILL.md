---
name: project-research-report
description: Write an academic-style research report (paper-like PDF) about a software project, based on its real code, tests and git history, and save it in that project's docs/ folder. Use when the user asks for a "research report", "research paper", "project report", "write-up", "technical report" or "paper" about their project or repo, or wants to document how a project works and what state it is in, e.g. "make a research report for this project", "write a paper on my repo", "document this project as a report".
---

# Project Research Report

Produce a short paper (usually 6-12 A4 pages) that explains what a project is, how it is designed and built, how it was verified, and what is missing. Every claim comes from the project itself: its code, tests, git history and docs. The output is a PDF in the project's own `docs/` folder.

## 1. Locate the project and its docs folder

- Project root: `git rev-parse --show-toplevel` from the current directory; if that fails, use the current directory and confirm with the user.
- Output folder: `<root>/docs/`. Create it if missing.
- Keep the report out of git unless the user asks to commit it: add `docs/<file>.pdf` (or `docs/` if the folder holds only generated reports) to `<root>/.git/info/exclude`, not `.gitignore`, so the repo itself is not changed. Tell the user you did this.
- File name: `<project>-<topic>-research-report.pdf` in kebab-case, e.g. `shop-api-v1-research-report.pdf`. Never overwrite an existing file; add `-v2`, `-v3` instead.

## 2. Research the project (read, don't guess)

Gather facts in parallel where possible:

1. **Purpose and scope:** README, any docs/ notes, package manifest descriptions.
2. **Stack:** manifests (`package.json`, `Cargo.toml`, `pyproject.toml`, `go.mod`, ...) and lockfile presence.
3. **Structure:** a directory tree two or three levels deep, excluding `node_modules`, `dist`, `.git`, build output.
4. **Core design:** the entry point, data model or schema, the central algorithm or engine, the API surface (routes, CLI commands or exported functions), auth and error handling. Read the actual files; quote short excerpts only.
5. **Verification:** run the project's own type check, linter and tests if it is safe to do so (no network deploys, no DB migrations, no destructive scripts). Record the real numbers: tests passed and failed, errors. If you cannot run them, say so in the report instead of inventing results.
6. **History:** `git log --oneline | wc -l`, first and last commit dates, tags and releases.
7. **Gaps:** TODOs, failing tests, unchecked roadmap items, missing tests, security issues you notice (for example unvalidated outbound requests, secrets in code, missing rate limits).
8. **Related work (optional):** if web search is available and the project is inspired by or competes with a known tool, look up one to three primary sources to compare against. Cite them.

Never include secrets from `.env` files, tokens, private emails or phone numbers in the report. Show variable names only.

## 3. Write the report

Copy `assets/template.html` from this skill's directory to a temporary folder (not inside the project) and fill it in. Keep the template's CSS; it gives the paper look. Use these sections, dropping any that have nothing true to say:

| Section | Content |
|---|---|
| Title, author line | A descriptive title (what was built, not the repo name alone). Author from `git config user.name` unless the user gives another; add project type and month/year. |
| Abstract | 120-180 words: problem, approach, current state, key results, main limitations. |
| 1. Introduction | The problem, why the project exists, its goal for this version. |
| 2. System Design | One subsection per core concept (data model, execution or request flow, integrations, auth, validation and errors). Explain decisions and their reasons. |
| 3. Implementation | Stack table, project structure, then short code listings (5-20 lines, shortened with `...`) each followed by a plain-language explanation. Caption every table and listing. |
| 4. Verification | What was tested and how, with the real results from step 2. A table works well. |
| 5. Limitations and Future Work | Honest list: missing features, known bugs, security gaps, next steps. |
| 6. Conclusion | A short paragraph. |
| References | Numbered: the project repo, libraries' docs, any related work. |

Writing rules:
- Plain, precise sentences. Define each technical term the first time it appears.
- Report what the code does now, not what the README hopes. If they disagree, say so.
- Numbers must be traceable to a command you ran or a file you read.
- Escape `<`, `>` and `&` inside `<pre>` and `<code>` blocks.
- Keep code lines in listings under about 90 characters; break long calls onto indented continuation lines so nothing wraps mid-expression in the PDF.

## 4. Render the PDF

```bash
bash <skill-dir>/scripts/render.sh /tmp/<work>/report.html "<root>/docs/<file>.pdf"
```

The script finds Chrome, Chromium, Edge or Brave and prints the HTML to PDF. If none is installed, tell the user and offer the HTML file instead.

## 5. Check before handing over

- The PDF exists and has a sensible page count (the script prints it on macOS when possible).
- Look at the first page and every page with a code listing or table, rendered to images (macOS: `qlmanage -t -s 1200 -o /tmp <pdf>` for page 1, or PDFKit via `swift` for other pages; elsewhere `pdftoppm -png -r 80 -f <n> -l <n>`). Fix wrapped code lines and overflowing tables, then render again.
- Delete the temporary folder.

Finish with the path to the PDF, its page count, and two or three lines on what the report covers and the most important limitation it records.
