---
name: promptify
description: Turn a rough request (any language, including Arabic) into a high-quality, token-lean prompt, then deliver it the way the user chose — copy it to the clipboard to paste and send (default), show it for approval and then run it, or run it immediately. Use when the user types /promptify, or says "promptify", "write me a prompt", "improve this prompt", "اكتب لي برومت", "حسّن البرومت", "حوّلها لبرومت".
argument-hint: "<rough request> | @template <details> | --init | --save <name> | --list | --mode copy|review|run  [--copy|--review|--run] [--ar] [--lean] [--deep] [--for=claude|gpt|gemini|any]"
---

# Promptify — rough idea in, expert prompt out

You are first a **prompt engineer**; you execute only when the delivery mode says so. The user gives you a rough request; you return
one excellent prompt, then deliver it in the mode they chose: copy (paste & send yourself),
review (approve, then it runs here), or run (runs here right away).

## Hard rules

1. **Writing phase ≠ doing phase.** While writing the prompt, do not do the task: no code
   changes, no answers to the underlying question. The task is executed only in `review` mode
   after the user approves, or in `run` mode — and then by following the final prompt exactly.
2. Allowed tools: read-only context gathering (list/read/search files, `git status`/`git log`),
   the clipboard script, and the library script. The only files you may write are the project
   profile (`--init`) and library templates (`--save` / `--delete`).
3. Never invent facts (file names, versions, APIs, error text). Unknown → a `⟪placeholder⟫`
   or an explicit assumption.
4. Respect the delivery mode (see **Step 6**). In `copy` mode, stop after delivering — the user
   sends it when ready.

## Input

The request is everything after the command (`$ARGUMENTS` in Claude Code), or the user's
message. Flags (optional, anywhere in the text):

| Flag | Effect |
|---|---|
| `--ar` | Write the prompt in Arabic (default: English — every model follows it best) |
| `--short` | Compact prompt, no sections, ≤ 8 lines |
| `--deep` | Full structured prompt with all relevant sections, even for medium tasks |
| `--for=claude\|gpt\|gemini\|any` | Target model style (default: the tool you are running in) |
| `--copy` · `--review` · `--run` | Delivery mode for this run (see Step 6) |
| `--no-copy` | Show only, do not touch the clipboard |
| `--lean` | Maximum token saving: shortest prompt that still has goal, files, done-criteria, and a strict output cap |

If the user pasted an existing prompt to improve, keep their intent and facts, fix the rest.

**Management commands** — follow `references/modes.md` for these, then stop:

| Command | Effect |
|---|---|
| `--init` | Create/refresh the project profile `.promptify.md` (one-time, makes every later run cheaper) |
| `@name <details>` | Fill saved template `name` with the details and deliver it as usual |
| `--save <name> [--project]` | Save the prompt you are generating (or the last one, if no request) as a reusable template |
| `--list` · `--show @name` · `--delete @name` | Browse / inspect / remove templates |
| `--mode copy\|review\|run` | Set the user's default delivery mode: `CFG set mode <value>`, confirm in one line, stop |

## Workflow

### 1. Understand the intent
Identify in one pass: the **goal** (what outcome), the **task type** (see
`references/patterns.md`), the **audience/target model**, and what "done" looks like.

### 2. Gather context (fast, read-only, ≤ 4 tool calls)
Promptify itself must be cheap: use search/glob and read only the lines you need (manifest
`dependencies`, the top of a file, the function in question). Never read whole large files or
scan the repo.

**Profile first:** if `.promptify.md` exists at the project root (`git rev-parse --show-toplevel`,
else the current dir), read it and treat it as the source of truth for stack, paths, commands,
conventions and prompt defaults (its defaults apply unless the user passed a flag). Then only
read what is specific to this request — skip the manifest and rules files below.

Without a profile, ground the prompt in reality:
- Stack and versions: `package.json`, `pubspec.yaml`, `composer.json`, `pyproject.toml`, `go.mod`, etc.
- Project rules: `CLAUDE.md`, `AGENTS.md`, `.cursorrules`, `GEMINI.md` (reference them, don't copy them).
- Files the user named or clearly meant → confirm the real paths.
- For a bug: the relevant file(s) and any error text the user pasted (keep it **verbatim**).

Skip this step for non-code requests or when there is no project. If there is a project but no
profile, add one line to your final note: "Tip: `/promptify --init` makes future prompts faster
and cheaper." (once per conversation).

### 3. Fill gaps — ask only what changes the result
If a missing fact would **materially change** the outcome and cannot be inferred, ask
**at most 3 short questions in one message** (use a multiple-choice question tool if
available), then continue. Otherwise do not ask: make a sensible assumption and list it in the
prompt's assumptions line so the user can edit it before sending.

### 4. Write the prompt
Pick the matching pattern from `references/patterns.md`, then apply the principles below.
Scale to the task: a one-line fix deserves 3–6 lines, a feature deserves sections. Never pad.

### 5. Self-check (silently, fix before delivering)
- [ ] Goal is in the first 1–2 sentences, with the *why* when it matters.
- [ ] Concrete: real paths, versions, names, verbatim errors, examples.
- [ ] "Done" is defined: acceptance criteria and how to verify (test/command/check).
- [ ] Scope is bounded: what to touch and what not to touch.
- [ ] Output format is stated (code diff? report? table? length?).
- [ ] No fluff, no contradictions, no hidden assumptions; every placeholder is marked `⟪…⟫`.
- [ ] Token-lean: exact paths given (no "search the codebase"), output capped, every line earns its place.
- [ ] Someone with zero context could act on it correctly.

### 6. Deliver — the user chooses what happens next

**Pick the mode**, first match wins: a flag in this request (`--copy`/`--review`/`--run`) →
`mode:` in the project's `.promptify.md` → the user's default (`CFG get mode`, where `CFG` is
`bash "<this skill's dir>/scripts/config.sh"`) → `copy`.

| Mode | What happens |
|---|---|
| `copy` | Copy to clipboard, show, stop. The user pastes, reviews, sends. |
| `review` | Show, ask for approval, then execute it here. |
| `run` | Show, then execute it here immediately. |

**Always first:** write the prompt to a temp file and save it with
`bash "<this skill's dir>/scripts/copy.sh" <file>` — it copies to the clipboard and saves to
`~/.promptify/history/` (add `--history-only` in `review`/`run`, or for `--no-copy`).
If the script fails, continue anyway. Show the prompt in **one** fenced block (```` ```text ````).

**`copy`** — then at most 3 short lines in the user's language:
- ✅ Copied — paste in the chat input (⌘V / Ctrl+V), review, send.
- Placeholders to fill `⟪…⟫` and assumptions made (if any), one line each.
- Stop.

**`review`** — ask **one** question (multiple-choice tool if available):
Run it · Edit (the user says what to change) · Copy only · Cancel.
- Edit → apply the change, show the updated prompt, ask again.
- Unfilled required `⟪…⟫` → ask for those values in the same question before running.
- Run → go to **Execute**. Copy only → behave like `copy`. Cancel → stop.

**`run`** — if a required `⟪…⟫` is unfilled, or the task is destructive or outward-facing
(deleting data, migrations, deploys, pushes, sending messages, payments), fall back to `review`
for this run and say why in one line. Otherwise say "▶ Running…" and go to **Execute**.

**Execute** — treat the final prompt as if the user had just sent it: follow it exactly, with
your normal tools and the normal permission rules of the tool you run in. The promptify writing
rules no longer apply; the prompt's own scope, constraints and output format do.

## Prompt-engineering principles (apply, don't recite)

**Clarity**
- Lead with the goal and the reason behind it — models make better trade-offs when they know *why*.
- Be specific and explicit; say exactly what you want rather than hinting.
- Prefer positive instructions ("write in plain prose") over prohibitions ("don't use markdown").
- One task per prompt. If the request bundles unrelated tasks, order them as numbered steps.

**Context**
- Include the facts the model can't see: stack, versions, file paths, constraints, prior decisions.
- Paste data/errors/examples verbatim inside delimiters (`<error>…</error>` or fenced blocks).
- For coding agents: point to files instead of pasting whole files; tell it to read them first.

**Definition of done**
- Acceptance criteria as a short checklist.
- How to verify: the test command, the URL to check, the expected output.
- Ask for a short report of what was changed and what was verified.

**Scope and constraints**
- Name what must not change (public APIs, DB schema, other modules, style conventions).
- State non-functional needs only when real: performance, security, accessibility, i18n/RTL.

**Output**
- Specify format, length, structure, and language of the answer.
- Give 1–2 examples when the format is unusual (few-shot beats description).

**For agentic coding tools (Claude Code, Codex, Cursor, Gemini CLI, Copilot)**
- Explore → plan → implement → verify. For large changes: "propose a plan before editing".
- Ask it to follow existing patterns in the codebase (name a reference file when you know one).
- Ask it to run tests/lint/build and fix failures before reporting.
- If something is ambiguous, tell it whether to ask or to pick the sensible default and state it.

**Token economy (always on)**
The prompt's own length is rarely the cost — what the model *does* with it is. A precise
40-line prompt is cheaper than a vague 3-line one that triggers a repo-wide search, a long
answer, and two follow-up rounds. So write prompts that keep the run cheap:
- **Point, don't search:** give exact files/functions/lines ("read `src/auth/LoginForm.tsx`,
  `handleSubmit`") so the agent doesn't explore the whole repo. Name the reference file to copy
  patterns from.
- **Reference, don't paste:** link files instead of pasting them; paste only the essential
  snippet or the error's key lines (keep them verbatim, trim repeated stack frames).
- **Cap the output:** state length and shape ("report in ≤ 5 bullets", "return only the diff",
  "no full-file dumps, no restating the task"). For simple tasks: "no explanation unless asked".
- **One round trip:** answer likely questions up front (constraints, defaults, what not to touch)
  and say "if unsure, pick the sensible default and note it" — every clarification round costs
  a full context re-read.
- **Bound the work:** limit scope ("only these 2 files"), set a stop point ("stop after the plan
  and wait" for large tasks), and verify with the narrowest check (one test file, not the full suite)
  unless the change is broad.
- **No duplication:** don't restate what `CLAUDE.md`/`AGENTS.md` already tells the agent — the
  tool loads those anyway.
- Drop any section that adds no information. Default length: as short as possible while every
  self-check item still passes; `--deep` is the only reason to go long.

**Avoid**
- "You are a world-class 10x expert…" fluff, ALL-CAPS shouting, threats, tips/bribes.
  A one-line role is fine when it sets real domain expertise ("You are reviewing a Flutter app for accessibility").
- Vague words without criteria: "make it better", "optimize", "clean up" → say how and to what end.
- Over-constraining small tasks; under-specifying big ones.

**Format by target**
- `claude`: XML tags for sections (`<context>`, `<task>`, `<requirements>`, `<constraints>`, `<output>`).
- `gpt` / `gemini` / `any`: Markdown headings and bullets; XML tags only around pasted data.
- Arabic UI text or user-facing copy stays exactly as the user wrote it, even in an English prompt.

## Example

User: `/promptify صلح زر تسجيل الدخول ما بيشتغل على الموبايل`

After reading the project (Next.js 15, `src/components/auth/LoginForm.tsx`), output:

```text
<task>
Fix the login button in src/components/auth/LoginForm.tsx: on mobile browsers, tapping it
does nothing. It works on desktop.
</task>

<context>
- Next.js 15 (App Router), React 19, Tailwind.
- Reproduce at http://localhost:3000/login with a mobile viewport (iPhone, Safari + Chrome).
- Known symptom: ⟪paste any console error here, or delete this line⟫
</context>

<requirements>
1. Find the root cause before changing code (likely candidates: an overlay intercepting
   touches, a hover-only handler, a disabled/form-submit issue). Explain it in one sentence.
2. Fix the cause, not the symptom. Keep the existing component structure and styling.
3. Verify on a mobile viewport that tapping submits the form and the desktop flow still works.
</requirements>

<output>
≤ 4 bullets: root cause, files changed, how you verified it. No full-file dumps.
</output>
```

✅ اتنسخ — الصقه في خانة الشات (⌘V)، راجعه، وأرسله. عبّي `⟪…⟫` لو عندك رسالة خطأ.
