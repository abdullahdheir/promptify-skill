# Promptify

اكتب فكرتك بأي شكل (عربي أو إنجليزي) → يكتبلك برومت احترافي → ينسخه للـ clipboard → إنت تلصقه في خانة الشات، تراجعه، وترسله.

Write your idea roughly → get an expert prompt → it lands in your clipboard → paste into the chat input, review, send.

## Usage

```
/promptify صلح زر تسجيل الدخول ما بيشتغل على الموبايل
/promptify add dark mode to the settings page --short
/promptify اكتب مقال عن متجرنا لجمهور غزة --ar
/promptify <paste an existing prompt to improve> --for=gpt
```

| Flag | Effect |
|---|---|
| `--ar` | Prompt in Arabic (default English) |
| `--short` / `--deep` | Compact / fully structured |
| `--for=claude\|gpt\|gemini\|any` | Target model style |
| `--copy` / `--review` / `--run` | Delivery mode for this run |
| `--no-copy` | Don't touch the clipboard |

### You choose what happens after the prompt is written

| Mode | Behaviour |
|---|---|
| `copy` (default) | Copied to the clipboard — paste in the chat input, review, send |
| `review` | Shown here → you approve / edit / cancel → it runs in the same session |
| `run` | Shown and executed right away (falls back to `review` for destructive or outward-facing tasks, or unfilled placeholders) |

```
/promptify add dark mode --run          # this time only
/promptify --mode review                # set your default
```

Precedence: flag → `mode:` in the project's `.promptify.md` → your default (`~/.promptify/config`) → `copy`.

### Project profile — `.promptify.md`

```
/promptify --init
```

Creates a ≤ 40-line profile at the project root: stack, key paths, commands, conventions, what not to touch, and your prompt defaults. Every later run reads this one file instead of exploring the project — faster, cheaper, more accurate. Edit it freely; commit it to share with your team.

### Prompt library — reusable templates

```
/promptify review my checkout PR --save review-pr      # generate + save as a template
/promptify --save fix-bug                              # save the last prompt
/promptify @review-pr payments refactor branch         # reuse: fills the {{slots}}
/promptify --list | --show @review-pr | --delete @review-pr
```

Templates are generalized with `{{slots}}`. Global ones live in `~/.promptify/library/`; add `--project` to save in `<repo>/.promptify/prompts/` and share via git. Deleted templates go to `~/.promptify/trash/`.

What it does: reads your project (stack, files, `CLAUDE.md`/`AGENTS.md`) read-only, asks ≤3 questions only when a gap matters, writes the prompt using the right pattern (feature, bug, refactor, review, UI, SQL, writing, research…), self-checks it, copies it, and **stops** — it never executes the task.

History: every prompt is saved in `~/.promptify/history/`, latest at `~/.promptify/last.md`.

## Install

```bash
git clone https://github.com/abdullahdheir/promptify-skill.git && cd promptify-skill && ./install.sh
```

Symlinks the skill into each tool found: Claude Code, Codex CLI, Gemini CLI, Cursor, Copilot CLI and `~/.agents/skills`. Remove with `./install.sh --uninstall`.

Claude Code as a plugin: `/plugin marketplace add abdullahdheir/promptify-skill` then `/plugin install promptify`.

Tools without Agent Skills support (e.g. Windsurf, ChatGPT): paste `skills/promptify/SKILL.md` as a custom command / workflow / custom instructions.

## Why the clipboard?

No AI CLI or IDE lets a skill write into your chat input box. The clipboard is the one mechanism that works everywhere, and it keeps you in control: you see and edit the prompt before anything is sent.
