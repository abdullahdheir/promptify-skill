# Prompt patterns by task type

Pick the closest pattern, drop sections that add nothing, merge when the task is small.
Every pattern caps the answer's length — keep that cap; it is the main token saver.
Sections are shown as XML tags (Claude style); use Markdown headings for other targets.

---

## 1. Feature / implementation
```
<goal>What to build and why (user value) — 1–2 sentences.</goal>
<context>Stack + versions, relevant files/modules, existing pattern to follow (reference file).</context>
<requirements>Numbered behaviours, including edge cases and empty/error/loading states.</requirements>
<constraints>What must not change; conventions; no new dependencies unless needed.</constraints>
<approach>Read the related code first. For a large change, propose a plan before editing.</approach>
<done>Acceptance checklist + tests to add/run + build/lint passes.</done>
<output>≤ 6 bullets: changes, files touched, how it was verified, open questions. No full-file dumps.</output>
```

## 2. Bug fix / debugging
```
<problem>Observed vs expected behaviour. Where and when it happens.</problem>
<reproduce>Steps / URL / command / input that triggers it.</reproduce>
<evidence>Error text and stack trace verbatim; logs; recent change if known.</evidence>
<instructions>Find the root cause before editing; state it in one sentence. Fix the cause,
not the symptom. Add a regression test where practical.</instructions>
<done>Repro no longer fails; related flows still work; the relevant tests pass.</done>
<output>≤ 4 bullets: root cause, fix, files, verification.</output>
```

## 3. Refactor
```
<goal>What to restructure and the reason (readability, duplication, performance, testability).</goal>
<scope>Exact files/modules in scope; everything else is out of scope.</scope>
<invariants>Behaviour and public API stay identical. Tests stay green.</invariants>
<approach>Small, reviewable steps. Run the affected tests after each step.</approach>
<output>Files changed + one line per change. No restating unchanged code.</output>
```

## 4. Code review / audit
```
<target>Diff/branch/files to review.</target>
<focus>Ranked concerns: correctness, security, performance, edge cases, conventions.</focus>
<output>Findings ranked by severity, each with file:line, why it matters, and a concrete fix.
Max ⟪10⟫ findings; skip nitpicks unless asked. Say explicitly if nothing serious was found.</output>
```

## 5. Explain / learn
```
<question>What to understand, and my current level (e.g. "I know React, new to Next.js caching").</question>
<scope>Which code/concept; depth wanted.</scope>
<output>2–3 sentence answer first, then one small example; stop there unless I ask for more. Language: ⟪Arabic/English⟫.</output>
```

## 6. UI / design
```
<goal>Screen/component and its purpose; who uses it.</goal>
<context>Design system / UI library, brand colours, RTL/Arabic needs, platforms (web/mobile).</context>
<requirements>Layout, states (empty/loading/error), responsiveness, accessibility (contrast, focus, labels).</requirements>
<reference>Existing screen to match, or a description of the look and feel.</reference>
<done>Matches existing style; works at 375px and desktop; keyboard accessible.</done>
```

## 7. Data / SQL / analysis
```
<question>The business question to answer.</question>
<data>Tables/columns/files, their meaning, row counts, DB engine + version.</data>
<rules>Definitions (what counts as "active user"), filters, time range, timezone.</rules>
<output>The query + a short explanation + result format (table/chart) + sanity checks.</output>
```

## 8. Writing / content
```
<goal>Piece type and purpose; what the reader should do or feel after reading.</goal>
<audience>Who reads it, their knowledge level, language and dialect.</audience>
<content>Key points/facts to include (verbatim facts, numbers, names).</content>
<style>Tone, length, structure; an example of the voice if available.</style>
<avoid>Claims we can't back, clichés, specific words to avoid.</avoid>
```

## 9. Research / comparison / decision
```
<question>The decision to make and the options considered.</question>
<criteria>Ranked criteria (cost, performance, DX, ecosystem, lock-in…) and hard constraints.</criteria>
<context>Our stack, scale, team size, timeline.</context>
<output>Recommendation in 2 sentences, then one comparison table, then top 3 risks. Cite sources; flag anything uncertain.</output>
```

## 10. Prompt for another AI (image, video, system prompt, agent)
```
<purpose>What the generated prompt will be used for and on which model/tool.</purpose>
<subject>Subject, style, composition, constraints (aspect ratio, length, format).</subject>
<output>Only the final prompt, ready to paste.</output>
```

---

## Short form (`--short` or trivial tasks)
One paragraph: goal + key context + constraint + how to verify / output format.

> Rename `getUserData` to `fetchUserProfile` across `src/` (TypeScript). Update imports and
> tests, change nothing else, then run `npm test` and report the files changed.

## Before → after

**Before:** `make the dashboard faster`

**After:**
> The `/dashboard` page in our Next.js 15 app takes ~4s to load. Find the main causes before
> changing anything: measure with the Network tab / React Profiler and check
> `src/app/dashboard/page.tsx` and its data fetching. Then fix the top 2–3 causes (likely
> candidates: sequential requests, missing caching, large client bundles). Keep the UI and
> data identical. Report: what you measured, what you changed, and the load time before vs after.
