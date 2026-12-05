# Management modes

Scripts live in this skill's `scripts/` folder. `LIB` below means
`bash "<this skill's dir>/scripts/lib.sh"`. Reply to the user in their language, ≤ 4 lines.

---

## `--init` — project profile

Goal: one small file that saves every future run from re-discovering the project.

1. Find the root: `git rev-parse --show-toplevel` (else the current dir). If `.promptify.md`
   exists, read it and refresh it instead of starting over (keep the user's manual edits).
2. Inspect read-only, ≤ 8 tool calls: the manifest(s) (only dependency names + versions and
   scripts), top-level folder layout, `CLAUDE.md`/`AGENTS.md`/`.cursorrules` (headings only),
   test/lint/build/dev commands, one representative file per main layer if needed.
3. Fill `profile-template.md`. Rules:
   - ≤ 40 lines. Facts only — every path and command must exist; nothing you guessed.
   - Unknown but useful → leave a `⟪…⟫` line for the user, or omit the line.
   - Don't copy `CLAUDE.md`/`AGENTS.md` content; reference them.
4. Write `<root>/.promptify.md`, show it in one fenced block, then note:
   - "Created `.promptify.md` — edit it any time; commit it to share with the team."
   - Placeholders left to fill, if any.
5. Stop. Do not generate a prompt in the same run.

---

## `--save <name> [--project]` — save a template

Source: the prompt generated in this same run; with no request, the last prompt
(`LIB last`). If neither exists, say so and stop.

1. **Generalize** it into a template:
   - Keep the structure, constraints, output caps, verification steps — the parts that worked.
   - Replace request-specific details with slots: `{{name}}` required, `{{name?}}` optional.
     Use clear slot names (`{{file}}`, `{{symptom}}`, `{{feature}}`), max ~6 slots.
   - Project facts stay only when saving with `--project`; for global templates, replace them
     with slots or with "per the project's `.promptify.md`".
2. Write it to a temp file in this format:
   ```markdown
   ---
   name: <name>
   description: <one line: when to use it>
   slots: file, symptom, error?
   ---
   <template body with {{slots}}>
   ```
3. `LIB save <name> <tmpfile> [--project]`.
   - Exit code 3 (exists): ask the user once "overwrite @name?"; on yes re-run with `--force`.
   - Project templates go to `<root>/.promptify/prompts/` (commit them to share);
     global ones to `~/.promptify/library/`.
4. If this run also generated a prompt, deliver that prompt as usual first, then add one line:
   "Saved as `@name` — next time: `/promptify @name <details>`."

---

## `@name <details>` — use a template

1. `LIB path <name>`. Exit code 4 → say it doesn't exist and show `LIB list`. Stop.
2. Read the template. Map the user's details onto the slots; use the project profile and
   (cheap) context gathering for slots the details imply but don't state.
3. Required slot still unknown → ask for all of them in **one** question. Optional slots
   with no value → remove the line/phrase cleanly (no empty `{{…}}` left behind).
4. Apply flags (`--ar`, `--lean`, `--for=…`) on top, run the normal self-check, and deliver
   exactly like a normal run (copy + fenced block + short note). Never leave `{{…}}` in output.

---

## `--list` · `--show @name` · `--delete @name`

- `--list` → run `LIB list`, show the output as is, plus: "Use: `/promptify @name <details>`".
- `--show @name` → `LIB path`, show the template in a fenced block.
- `--delete @name` → confirm with the user first (name + scope), then `LIB delete <name>`;
  it moves the file to `~/.promptify/trash/`, so tell them it can be restored from there.
