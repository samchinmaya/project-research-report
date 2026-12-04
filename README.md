# project-research-report

A Claude Code skill that writes a **research report about your software project**: a short, paper-style PDF (abstract, design, implementation, verification, limitations, references) built from the project's real code, tests and git history.

The PDF is saved in the project's own `docs/` folder and kept out of git by default.

## What you get

- **Facts, not guesses:** Claude reads the README, manifests, schema, entry point and core logic, and runs your type check and tests to report real numbers.
- **Honest limitations:** failing tests, missing features and security gaps go in the report.
- **Paper layout:** A4, serif type, captioned tables and code listings, numbered references.
- **No secrets:** only variable names from `.env` files, never values.

## Where it comes from

This skill is the workflow I used to write the research report for my [n8n clone](https://github.com/samchinmaya/n8n), a workflow automation engine built with Bun, Elysia and PostgreSQL: a 10-page paper covering its design, implementation, verification and known limitations. I packaged the same steps and paper layout here so any project can get one.

**Example:** [`examples/n8n-research-report.pdf`](examples/n8n-research-report.pdf) is a 6-page report this skill generated for the n8n clone at its [v0.1.0 release](https://github.com/samchinmaya/n8n/releases/tag/v0.1.0): design, code listings, 11 passing tests, an engine timing probe that shows quadratic growth, and the limitations it found (silently skipped branches, an open webhook, SSRF risk in the HTTP node).

## Install

In Claude Code:

```
/plugin marketplace add samchinmaya/project-research-report
/plugin install project-research-report@project-research-report
```

Or copy the skill by hand:

```bash
git clone https://github.com/samchinmaya/project-research-report
cp -R project-research-report/skills/project-research-report ~/.claude/skills/
```

## Use

Open Claude Code in any project and ask:

> make a research report for this project

or "write a paper on this repo", "technical report for v1", and so on. Claude researches the project, writes the report and tells you where the PDF is, e.g. `docs/my-app-v1-research-report.pdf`.

## Requirements

- Claude Code
- Google Chrome, Chromium, Microsoft Edge or Brave (used headless to print the PDF). Without one, you get the HTML file to print yourself.
- macOS, Linux or Windows (Git Bash / WSL)

## How it works

| File | Purpose |
|---|---|
| `skills/project-research-report/SKILL.md` | The steps Claude follows: find `docs/`, research, write, render, check |
| `skills/project-research-report/assets/template.html` | The paper layout and section skeleton |
| `skills/project-research-report/scripts/render.sh` | Finds a Chromium browser and prints the HTML to PDF |

## License

MIT
