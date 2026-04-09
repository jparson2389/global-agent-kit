---
name: documentation
description: >-
    Write scannable READMEs, runbooks, and agent-facing instructions with clear
    audience, copy-paste examples, and drift-resistant structure; pairs with discovery
    and release.
---

# Documentation Skill

This skill produces **human- and agent-friendly** docs: **scannable** structure,
**copy-paste** commands, honest **prerequisites**, and **gotchas** that save time. It
follows **Agent Skills** ([agentskills.io](https://agentskills.io/what-are-skills)):
YAML `name`/`description` for **discovery**; full instructions on **activation**;
optional **`references/`** (long-form architecture) or **`assets/`** (screenshots,
diagrams) to keep `SKILL.md` lean while supporting **progressive disclosure**.

## Scope

### In scope

- **README** / **CONTRIBUTING** improvements, **Quick Start**, **Troubleshooting**.
- **Runbooks** for operators (deploy, rollback, **on-call**).
- **API** docs snippets (request/response examples) when aligned with repo reality.
- **Agent** instructions: **rules**, **commands**, **kit** docs—clear **when to use**
  and **outputs**.
- **Changelog** / **release notes** prose when user-facing (coordinate with
  **release**).
- **Doc structure**: headings, short paragraphs, **lists**, **code fences** with working
  examples.

### Out of scope (hand off)

- **Implementing** code → **implementation** skill; docs may **describe** but not
  replace code.
- **Discovering** repo facts from scratch → **discovery** skill supplies **truth** for
  docs.
- **Legal/compliance** sign-off → humans; docs can **flag** unknowns, not certify.
- **Marketing** copy or public blog posts → different process unless user asked.

## Branching: doc type

1. **Onboarding / Quick Start**
    - Goal: **new contributor** runs tests in <15 minutes.
    - Verify: commands **run** from clean clone (or document **exceptions**).

2. **Reference** (API, CLI)
    - Goal: lookup **flags**, **errors**, **limits**; **stable** anchors for links.

3. **Runbook** (ops)
    - Goal: **incident** or **deploy** steps; include **rollback** and **who to
      notify**.

4. **Conceptual** (architecture overview)
    - Goal: mental model; link **ADRs**; avoid **stale** diagrams—**date** them.

5. **Agent / kit** docs
    - Goal: **routing**, **skills**, **constraints**; match **AGENTS.md** / **KIT.md**
      patterns.

Pick one primary type per pass; mixing **Quick Start** with **full architecture** often
confuses readers.

## Evidence ladder (doc quality)

1. **Commands** copied from **actual** README/CI or verified in session—no invented
   flags.
2. **Paths** exist in repo (or marked **future**).
3. **Prerequisites** match **discovery** (language versions, Docker, etc.).
4. **Examples** **minimal** but complete (one happy path).
5. **Troubleshooting** entries tied to **real** errors users hit.
6. **Version** or **last reviewed** note for fast-moving sections.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom              | Likely cause           | Response                                            |
| -------------------- | ---------------------- | --------------------------------------------------- |
| Docs contradict code | Drift                  | Fix doc **or** file issue; cite **source of truth** |
| Wall of text         | No structure           | Add **headings**, **tables**, **toc** if long       |
| Examples don’t run   | Wrong cwd / OS         | State **cwd**; **Windows** vs **Unix** notes        |
| Copy-paste breaks    | Placeholders `<TOKEN>` | Mark placeholders; never real secrets               |
| Stale screenshots    | UI changed             | **Date** screenshots or prefer **text**             |
<!-- prettier-ignore-end -->

## Cross-stack notes

- **CLI docs:** `--help` output is ground truth; **wrap** long lines for readability.
- **HTTP APIs:** show **curl** with **redacted** auth; **version** path (`/v1/...`).
- **Config:** document **env vars** in **table** (name, required, default, purpose).
- **Monorepos:** **per-package** README links from root **index**.
- **i18n:** user-visible strings may need **translation** pipeline—note if out of scope.

## Worked example A — README Quick Start refresh

**Situation:** Contributors fail at `npm install` because Node version unstated.

1. **Discovery:** Read `package.json` **engines**, CI Node version.
2. **Edit:** Add **Prerequisites** with **exact** major/minimum Node; link
   **nvm**/**fnm**.
3. **Quick Start:** `git clone`, `cd`, `npm ci`, `npm test`—each **copy-paste**.
4. **Troubleshooting:** **EACCES**, **wrong Node**—two bullets.
5. **Verify:** Run commands in clean tree or mark **last verified** date.

## Worked example B — Runbook for deploy rollback

**Situation:** Service deploys via Kubernetes; need rollback steps.

1. **Prereqs:** `kubectl` context, **namespace**, **access** level.
2. **Happy path:** apply manifest, **watch** rollout.
3. **Rollback:** `kubectl rollout undo` or **previous** revision number; **verify**
   health.
4. **Escalate:** if **DB** migration—**release** skill coordination; **no** silent undo.

## Worked example C — Agent instruction file

**Situation:** Add rule “always run X before Y.”

1. **When to use** — trigger phrases.
2. **Steps** — numbered, **verification** each.
3. **Output contract** — what the agent must print.
4. **Failure** — what to do if **tool** missing.

Align with **documentation** skill for **scannability**; keep **under** huge prose
blocks.

## Composes-with

- **discovery** — Facts for **prerequisites** and **commands**.
- **release** — Changelog tone, **breaking** sections, **upgrade** paths.
- **implementation** — When docs **code samples** must match **actual** APIs.
- **testing** — Document **how to run tests** accurately.
- **planning** — Large doc initiatives split into **tasks**.

Subagents: **Reviewer** (clarity), **Architect** (diagrams only when accurate).

## Progressive disclosure (Agent Skills)

```text
documentation/
├── SKILL.md
├── references/   # optional: long architecture deep-dives
└── assets/       # optional: images (versioned carefully)
```

## Structure patterns (pick one)

- **Diátaxis**-inspired split: **Tutorial** (learn) vs **How-to** (task) vs
  **Reference** vs **Explanation**—avoid merging all four in one page without headings.
- **Inverted pyramid:** **what/why** first, **details** later.
- **Single screen rule:** first **screenful** answers “can I run this project?”

## Copy-paste hygiene

- Use **exact** commands; avoid `$` prefix in **mixed** copy blocks if it confuses
  Windows users—or show **both**.
- Mark **optional** steps clearly.
- For **secrets**, use **placeholders** and reference **secret manager** name, not
  values.

## Output contract (for doc work)

**Audience:** who this is for.

**Doc type:** onboarding / reference / runbook / agent.

**Files changed:** paths.

**Verified:** commands run (or **not run** + reason).

**Follow-ups:** screenshots, **i18n**, **deeper** reference pages.

## Trigger phrases

- “document this”, “README”, “onboarding”, “how do I”, “runbook”, “changelog prose”,
  “help text”

## Completion checklist

- [ ] **At least one** copy-paste **command** or **path** when the doc is procedural.
- [ ] **Prerequisites** accurate vs repo.
- [ ] **Headings** and **short** sections; **no** 40-line paragraphs.
- [ ] **Drift** risks noted (e.g. “screenshot from 2026-04”).
- [ ] **Secrets** not embedded.

## Skill verification (meta)

- Docs **link** to **real** files or issues where helpful.
- Did not **invent** CLI flags—**verify** against `--help` or code.

## When to pause and ask the user

- **Audience** unclear (internal vs external vs enterprise).
- **Tone** requirements (legal, marketing).
- **Authority** to change **public** site vs repo only.

## Pairing with release

**Release notes** should be **user-visible** outcomes, not commit hashes. Link
**migration** guides for **breaking** changes.

## Accessibility and clarity

- Prefer **plain** language; define **jargon** once.
- For **UI** docs, mention **keyboard** and **screen reader** when relevant—don’t
  **fake** a11y claims without testing.

## Maintenance

- Add **“Last reviewed”** for volatile sections.
- When **deleting** features, **delete** or **archive** docs in same PR—**tombstone**
  sections briefly if needed.

## Doc review checklist (peer or self)

- [ ] **Title** matches content; **first paragraph** states outcome.
- [ ] **Commands** work from **repo root** unless stated otherwise.
- [ ] **Links** are **relative** where possible; **external** links **HTTPS**.
- [ ] **Code blocks** have **language** tags where it helps highlighting.
- [ ] **No** duplicate **content** across pages without **canonical** link (avoid
      drift).

## Diagrams and architecture

- Prefer **mermaid** or **simple** diagrams **in-repo** when viewers support them;
  **PNG/SVG** in **assets/** with **source** note.
- Label **date** and **system** scope (“as of 2026-Q2”); **wrong** diagrams hurt more
  than **none**.

## Internationalization (i18n)

If the product is **translated**, note whether **this** doc is **EN-only** or
**localized**; avoid **embedding** **English** **error** strings as **canonical**
without **message ID** references.

## API documentation specifics

- Show **one** full **request/response** **example**; add **error** table (**code**,
  **meaning**, **retry**?).
- Document **rate limits** and **pagination** when **public**; point to **status** page
  for **incidents**.

## Agent-facing documentation

- **Trigger** phrases and **output** **contract** reduce **ambiguous** runs.
- **Avoid** **overlong** **rules**—split into **skills** or **references/** per Agent
  Skills **progressive disclosure**.

## Pairing with discovery

When **writing** onboarding, **re-run** **discovery** **commands** or **cite** **CI** so
**docs** **match** **automation**—**README** **drift** is a **top** onboarding
**failure** mode.
