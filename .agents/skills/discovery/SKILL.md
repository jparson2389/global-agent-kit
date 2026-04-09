---
name: discovery
description: >-
    Map unfamiliar repositories: stack, entry points, build/test commands, conventions,
    and risks; produce a concise report for planning and implementation.
---

# Discovery Skill

This skill answers **“what is this repo and how do we work on it safely?”** without
editing code. It produces a **structured map**: stack, **entry points**,
**build/test/run** commands, **conventions**, and **risks**—so **planning**,
**implementation**, **testing**, and **debugging** do not guess. It follows **Agent
Skills** ([agentskills.io](https://agentskills.io/what-are-skills)): YAML
`name`/`description` enable **discovery** of when to load this skill; full instructions
load on **activation**; optional **`references/`** (architecture notes) or **`assets/`**
(diagrams) can sit beside `SKILL.md` for teams that want deeper, rarely-loaded context.

## Scope

### In scope

- **Inventory** top-level layout, package manifests, CI, Docker, docs.
- Identify **language/runtime** versions and **major frameworks** from config files.
- Find **commands** to install deps, build, test, lint, and run locally.
- Locate **main entry points** (app bootstrap, CLI `main`, server entry).
- Flag **risks**: secrets in repo, migrations, submodules, large generated code,
  monorepo boundaries.

### Out of scope (hand off)

- **Implementing features** → **implementation** skill after discovery output is
  accepted.
- **Deep performance** or **security audit** → **Performance Investigator** / **Security
  Reviewer** subagents.
- **Production operations** (incident, rollback) → **incident-responder** skill.
- **Long-term roadmap** → **planning** skill; discovery supplies **facts**, not strategy
  alone.

## Branching: discovery depth

1. **Greenfield vs brownfield?**
    - **Small repo** → README + one manifest may suffice.
    - **Monorepo** → map **packages**, **tooling** (Nx, Turborepo, Cargo workspace),
      **shared** libs.

2. **Docs vs code as source of truth?**
    - If README **contradicts** CI, prefer **CI** for “what actually runs” and **note
      the drift**.

3. **Need runtime confirmation?**
    - Read-only **dry-run** commands (`--help`, `make -n`) when safe; do not start long
      servers without user intent.

4. **Incomplete or missing docs?**
    - Infer from **configs** and **directory conventions**; label inferences as
      **inferred** with evidence path.

## Evidence ladder (discovery-specific)

Strongest signals first:

1. **README** / **CONTRIBUTING** / **docs/INSTALL**
2. **Manifests**: `package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `Gemfile`,
   `pom.xml`, etc.
3. **CI** workflows (`.github/workflows`, `.gitlab-ci.yml`, `azure-pipelines.yml`)
4. **Docker** (`Dockerfile`, `docker-compose.yml`)
5. **Code entry points**: `src/main.*`, `cmd/`, `apps/web`, framework defaults
6. **Repo-specific** `AGENTS.md`, `KIT.md`, `CLAUDE.md` if present

Weak signal: directory names alone—**confirm** with a file read.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom                               | Likely cause           | Response                                                       |
|---------------------------------------|------------------------|----------------------------------------------------------------|
| Multiple conflicting run instructions | Doc drift              | Note conflict; cite **both** paths; recommend CI as tiebreaker |
| No tests obvious                      | Custom scripts         | Search `scripts/`, `test/`, CI for `pytest`, `jest`, `go test` |
| Huge monorepo                         | Overwhelm              | Pick **one** package relevant to user task; defer rest         |
| Submodules empty                      | Not initialized        | Flag `git submodule update`; do not assume                     |
| Secrets in examples                   | `.env.example` vs real | Warn; never copy real secrets into output                      |
<!-- prettier-ignore-end -->

## Cross-stack notes

- **Node:** `package.json` `scripts`, **lockfile** (`package-lock`, `pnpm-lock`,
  `yarn.lock`); **engines** field.
- **Python:** `pyproject.toml` vs `requirements.txt`; **Poetry** / **uv** /
  **pip-tools**; **virtualenv** hints.
- **Ruby:** `bin/` stubs (`rails`, `rspec`); **Bundler** version from `Gemfile.lock`.
- **Go:** modules, `cmd/` vs `pkg/`; **workspace** file.
- **Rust:** **workspace** members; **cargo** commands.
- **Java / Kotlin:** Gradle/Maven files; **wrapper** scripts.
- **Mobile:** Xcode/Android Studio artifacts; **do not** assume simulators available.

Always state **OS assumptions** when commands are Unix-only (WSL, Git Bash).

## Worked example A — New clone, need to run tests

**Situation:** User says “how do I run tests here?”

1. **Read** README for **Prerequisites** and **Test** section.
2. If missing, open **CI** workflow → extract test **command** and **services**
   (Postgres, Redis).
3. **Summarize:** install step, test command, optional **docker-compose** for
   integration.
4. **Risk:** “Integration tests may require Docker; unit tests only: …” if split exists.

## Worked example B — Monorepo, feature in one app

**Situation:** User works on `apps/checkout` only.

1. **Identify** workspace tool from root manifest.
2. **Find** package-local **scripts** (`apps/checkout/package.json`).
3. **Report** **filtered** commands (`pnpm --filter checkout test` pattern as
   appropriate).
4. **Avoid** suggesting full-repo test unless user asks or CI does.

## Worked example C — README is wrong

**Situation:** README says `npm test` but CI runs `pnpm test --filter ...`.

1. **Document** both; label README as **possibly outdated**.
2. **Recommend** aligning README in follow-up (**documentation** / **implementation**).
3. **Default** suggestion for **local parity with CI**: CI command.

## Composes-with

- **planning** — Turn discovery into **ordered tasks** with owners and verification.
- **implementation** — Safe edits once **paths** and **commands** are known.
- **testing** — Run checks using discovered commands; narrow scope.
- **debugging** — Repro issues using discovered **run** and **env** setup.
- **documentation** — When discovery finds **drift** worth fixing in docs.

Subagents: **Architect** only if discovery reveals **boundary** questions;
**Researcher** if external docs complete the picture.

## Progressive disclosure (Agent Skills)

YAML `description` should say **mapping / onboarding**—not “implement features.”

Optional:

```text
discovery/
├── SKILL.md
├── references/   # optional: ADR index, service map
└── assets/       # optional: architecture png/svg (read-only)
```

## Output contract

**Stack:** Languages, frameworks, key infra (DB, queue) from evidence.

**Entry points:** Files or dirs for app/server/CLI (paths).

**Commands:** Install, build, test, lint, run—with **source** file citations.

**Conventions:** Testing style, formatter, branch naming—**only** if documented or
obvious from configs.

**Risks:** Security, migration, flaky CI, monorepo complexity.

**Next:** Recommended **planning** or **implementation** step for the user’s goal.

## Trigger phrases

- “new repo”, “what is this project”, “how do I run tests”, “entry point”, “onboard”,
  “where does X live”

## Discovery checklist (during pass)

- [ ] Top-level listing **mentally** mapped (apps, packages, infra)
- [ ] At least **one** manifest or lockfile **opened**
- [ ] CI or **local** script **identified** for tests
- [ ] **Drift** between README and CI noted if present
- [ ] **Secrets** pattern checked (`.env.example` vs committed secrets—warn only)

## Completion checklist

- [ ] Output cites **real paths** from repo (not hypothetical)
- [ ] Commands are **copy-pasteable** or clearly **placeholder** with reason
- [ ] User’s **next action** is explicit
- [ ] **Risks** blockers called out (submodules, services, licenses)
- [ ] No **implementation** performed under discovery-only requests

## Skill verification (meta)

- If the user asked “where is X,” the answer includes **how you searched** (grep path,
  doc name) when non-obvious.
- Did not **invent** stack components without file evidence—mark **unknown**.

## Search tactics (read-only)

When docs are thin, use **targeted** exploration:

- **Filename** search: `*config*`, `Dockerfile`, `*.sln`, `vite.config.*`,
  `next.config.*`.
- **Content** search: `test`, `jest`, `pytest`, `go test`, `cargo test` in CI YAML.
- **Entry** clues: `main(`, `Application`, `app.listen`, `Rails.application`,
  `if __name__`.
- **Package manager** files at **root** and in **apps/** subfolders.

Always record **which** search path led to the conclusion—future readers inherit the
map.

## Licensing and dependency hygiene (light touch)

Discovery is not legal advice, but flag when **LICENSE** is missing, **copyleft** may
apply to linking, or **vendor** directories suggest **forked** third-party code. Point
**humans** at compliance review—do not make licensing **claims** with certainty.

## Multi-root and workspace folders

Some editors open **multiple** roots (client + server). When discovery runs in a
**subfolder**:

- State **workspace root** vs **package root** for commands.
- Prefer **per-package** README when present over **only** top-level README.

## Ongoing maintenance signal

If discovery finds **stale** docs, **broken** links, or **wrong** commands, recommend a
**documentation** follow-up with **priority** (onboarding pain vs niche). Do not
silently rewrite docs unless the user asked for edits—this skill defaults to
**report-only**.

## Pairing with planning

Hand **planning** a **Discovery summary** block:

- **Goal** (user task)
- **Facts** (stack, commands, risks)
- **Unknowns** (need user or owner input)

Planning turns facts into **ordered work**; discovery should not silently become a
**roadmap** without explicit user intent.
