# .promptify.md template

Fill only the lines you can back with facts; delete the rest. Keep it ≤ 40 lines.

```markdown
# Promptify profile — <project name>
<!-- Read by /promptify. Facts only. Edit freely; commit to share with the team. -->

## Stack
- <framework + version>, <language + version>, <UI lib>, <DB/ORM>, <state mgmt>
- Platforms: <web | iOS | Android | API> · Locales: <ar (RTL), en>

## Map
- <path/>: <what lives here>
- <path/>: <what lives here>
- Reference implementations: <path to a clean example of a page/component/endpoint>

## Commands
- dev: `<cmd>` · test: `<cmd>` · single test: `<cmd> <file>` · lint: `<cmd>` · build: `<cmd>`

## Conventions
- <naming, file structure, error handling, i18n rule…> (full rules: CLAUDE.md / AGENTS.md)

## Don't touch
- <generated files, migrations already applied, vendored code, public API contracts…>

## Prompt defaults
- language: en · target: any · style: lean
- mode: copy   <!-- copy | review | run: what happens after the prompt is written -->
- output cap: <e.g. "≤ 5 bullets, no full-file dumps">
```
