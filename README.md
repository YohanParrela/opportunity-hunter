# Opportunity Hunter v1.2

> **Multi-agent intelligence platform for discovering career opportunities, technology trends, and SaaS business opportunities.**

[![Version](https://img.shields.io/badge/version-v1.2.0-38bdf8.svg)](https://github.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-22c55e.svg)](LICENSE)
[![Runtime: OpenBot](https://img.shields.io/badge/Runtime-OpenBot-0f172a.svg)](#openbot-setup)

## Overview

**Opportunity Hunter** is a local-first, multi-agent intelligence platform built on top of [OpenBot](https://openbot.ai) (external runtime dependency). Six specialized AI agents collaborate in a parallel workflow to discover, verify, deduplicate, score, audit, and persist high-signal opportunities across four domains:

1. **Career** (internships, junior engineering roles, and paid freelance projects)
2. **Technology** (official stack releases and AI/agent ecosystem news)
3. **Business** (public market pain points and solo-dev SaaS opportunities)
4. **Growth** (hackathons, free certifications, and high-leverage open-source projects)

## The Problem It Solves

Developers and students waste hours every week checking scattered job boards, release notes, forums, and hackathon platforms, often encountering expired links, senior-only roles, duplicate listings, and hype without evidence. Opportunity Hunter automates this radar with **strict guardrails**, **source verification**, **URL deduplication**, and **explainable scoring** so only verified, relevant items reach your daily briefing and dashboard.

## Key Features

- **Parallel Multi-Agent Execution:** Four specialist researchers run concurrently and report start/end timestamps to prove parallelism.
- **Deterministic Deduplication:** URL normalization (stripping `utm_*`, `ref`, trailing slashes) plus SQLite `UNIQUE(normalized_url)` idempotent upserts.
- **Accounting Invariant:** Every collected item has an explicit disposition (`aprovado`, `descartado`, `duplicado`, `pendente`) logged in `oh_opportunity_dispositions`.
- **Explainable Scoring & Safe Personalization:** Objective `relevance_score` (0–100) is kept separate from `personalized_score` (0–100), so feedback refines ranking without overriding hard guardrails.
- **Strict Test/Production Isolation:** `is_test` flag separates synthetic test runs from live production data and dashboard exports.
- **Auto-Updated Local Dashboard:** Dark-mode multi-page UI (`dashboard/index.html`) automatically refreshed after each live run, with validated JSON feedback export/import (`oh_feedback_v1.2`) and sync status badges.
- **Automated Daily & Weekly Schedules:** Daily Radar (08:00) and SQL-backed Weekly Strategic Report (Sunday 18:00, no redundant web scraping).

## Tech Stack

- **Orchestration & Runtime:** OpenBot (external dependency — workflows, shared SQLite, local skills, notifications)
- **LLM Agents:** Gemini-backed specialized agents (6 roles)
- **Persistence:** SQLite (`8` domain tables with constraints and idempotent upserts)
- **Frontend Dashboard:** Vanilla HTML5, CSS3 (Dark Mode), JavaScript (zero external runtime dependencies)
- **Validation & Testing:** PowerShell 5.1+ (`validate-feedback-json.ps1`, reproducible test suite)

## Architecture

### System Topology

```mermaid
flowchart LR
  T["Trigger (Daily 08:00 / Manual)"] --> AP["Atlas: Planning"]
  AP --> S["Scout (Career)"]
  AP --> P["Pulse (Tech)"]
  AP --> M["Midas (Business)"]
  AP --> F["Forge (Growth)"]
  S & P & M & F --> NC["Nexus: Consolidate, Deduplicate, Score & Personalize"]
  NC --> AA["Atlas: Guardrail Audit & 10-Section Report"]
  AA --> NP["Nexus: SQLite Persistence + Auto-Refresh Dashboard"]
  NP --> G{"storage_ok = yes AND new_count > 0"}
  G -->|yes| OUT["Channel Report + Short Notification"]
  G -->|no| SKIP["Skip Notification (Safe Recovery)"]
```

### Parallel Execution Flow

```mermaid
sequenceDiagram
  participant Atlas
  participant Scout
  participant Pulse
  participant Midas
  participant Forge
  participant Nexus

  Atlas->>Scout: mission_brief (parallel)
  Atlas->>Pulse: mission_brief (parallel)
  Atlas->>Midas: mission_brief (parallel)
  Atlas->>Forge: mission_brief (parallel)
  Scout-->>Nexus: career_results + timestamps
  Pulse-->>Nexus: tech_results + timestamps
  Midas-->>Nexus: business_results + timestamps
  Forge-->>Nexus: growth_results + timestamps
  Nexus->>Atlas: ranked_opportunities + disposition_log
  Atlas->>Nexus: approved_opportunities + 10-section report
  Nexus-->>Nexus: SQLite upsert + dashboard-data.js refresh
```

## The Six Agents

| Agent | Domain | Core Responsibilities | Skills |
| :--- | :--- | :--- | :--- |
| **Atlas** | Supervisor | Mission planning, guardrail auditing, error supervision, 10-section executive report | `source-verification`, `opportunity-scoring`, `data-validation`, `error-recovery` |
| **Scout** | Career and Freelance Intelligence | Open internships, junior roles, and paid freelance projects across job boards, marketplaces, and other accessible sources | `source-verification`, `error-recovery` |
| **Pulse** | Tech Intelligence | Official stack releases & AI/agent ecosystem news (last 7 days) | `source-verification` |
| **Midas** | Business Intelligence | Public market pain points, solo-dev SaaS fit, evidence vs. hypothesis | `source-verification` |
| **Forge** | Growth Intelligence | Hackathons, free certifications, open-source repositories | `source-verification` |
| **Nexus** | Data Intelligence | Deduplication, scoring, safe personalization, SQLite persistence, dashboard refresh | `opportunity-scoring`, `data-validation` |

## Database Structure

Full DDL is available in [database/schema.sql](database/schema.sql) and [database/migrations/001_v1_1_feedback_and_dispositions.sql](database/migrations/001_v1_1_feedback_and_dispositions.sql).

- `oh_opportunities`: Deduplicated opportunities (`normalized_url UNIQUE`), objective & personalized scores, `is_test` isolation.
- `oh_executions`: Run telemetry (`collected`, `duplicate`, `rejected`, `pending`, `approved`, `new`, agent statuses).
- `oh_reports`: Daily and weekly Markdown/JSON reports with `delivery_status` (`pending`, `sent`, `failed`, `skipped`).
- `oh_feedback`: Persistent user votes, favorites, viewed flags, application status, and comments (`PRIMARY KEY (opportunity_id)`).
- `oh_opportunity_dispositions`: Item-level accounting trail enforcing `collected == approved + rejected + duplicate + pending`.
- `oh_market_signals`: Structured pain-point evidence (`individual_report`, `validated_demand`, `hypothesis`).
- `oh_user_preferences`: Configurable target stack, profile, location, and exclusions.
- `oh_sources`: Source catalog and reliability tracking.

## Dashboard Preview (Demo Data)

![Opportunity Hunter Dashboard Preview](docs/screenshots/dashboard-overview.svg)

*Screenshot rendered strictly with fictional demonstration data (`dashboard/dashboard-data.js`). No personal data is included.*

## OpenBot Setup

> **External Dependency:** OpenBot is not bundled in this repository. Install OpenBot separately according to its official documentation and license terms.

1. **Create the 6 agents** in OpenBot using the prompts in `agents/`.
2. **Install the 4 reusable skills** from `skills/` onto their respective agents (see table above).
3. **Initialize the SQLite tables** using `database/schema.sql` via OpenBot's shared database tool.
4. **Configure preferences** in `oh_user_preferences` (profile, stack, location, minimum score).
5. **Import workflows** from `workflows/daily-radar.workflow.json` and `workflows/weekly-report.workflow.json`, replacing all `<AGENT_ID_*>`, `<OPENBOT_CHANNEL_ID>`, `<OPENBOT_SHARED_DIR>`, and `<YOUR_TIMEZONE>` placeholders.

For an existing database, take a SQLite backup and run `python database/migrations/002_freelance_category.py PATH_TO_DATABASE` before enabling freelance collection. Refresh the installed agent prompts, scoring skill, and workflow steps with the updated instructions.

## Usage

- **Daily Radar:** Runs automatically at `08:00` (or manually on demand), updating `dashboard/dashboard-data.js` and posting reports when new opportunities are found.
- **Freelance projects:** Scout searches in Portuguese and English across accessible marketplaces, job boards, company sites, and communities. It prioritizes Brazilian clients and short, well-scoped projects while including viable international clients and broader project types. Leads of any budget, including undisclosed budgets, can appear in the daily report and the **Freelas** dashboard tab. Each result includes a verified posting and the next step to apply.
- **Weekly Report:** Aggregates the last 7 days directly from SQLite (`is_test = 0`) every Sunday at `18:00`.
- **Feedback Sync (Validated JSON):**
  1. Mark favorites, votes, or applications in `dashboard/index.html`.
  2. Click **Exportar Feedback (JSON)** to download `oh-feedback-export.json`.
  3. Validate with `scripts/validate-feedback-json.ps1` and upsert into `oh_feedback` using parameterized SQL (`?` placeholders).

### Listing and Proposal Pipeline

Deploy `scripts/opportunity-pipeline.py` to the OpenBot shared project folder. The Scout step needs Python 3.10+ and a signed-in Codex CLI on `PATH`. Scout discovers up to 16 public listing URLs. Jina Reader converts the ads to Markdown. The pipeline reuses recent approvals and rejections while their content is unchanged, and makes at most one GPT-6 Luna (`low`) call per run for the remaining ads. It reports `model_calls`, `cache_hits`, and collection or triage failures. The triage cache sits beside the local output.

```powershell
python .\scripts\opportunity-pipeline.py --input .\listing-urls.json --output .\reports\opportunity-pipeline\manual.json
```

Use a JSON array of direct URLs such as `["https://example.com/project"]` and create the output directory before running. Use `career_results` in Nexus. When you choose an approved listing, pass its URL and the triage report to GPT-6.1 Terra (`medium`) to assess fit and draft one proposal locally. Keep reports and drafts under the ignored `reports/` directory.

```powershell
python .\scripts\opportunity-pipeline.py --draft-from .\reports\opportunity-pipeline\manual.json --listing 'https://example.com/project' --output .\reports\opportunity-pipeline\proposal.json
```

## AI Engineering Concepts Applied

- **Supervisor–Worker Orchestration** with explicit contracts and fan-out/fan-in parallelism.
- **Prompt Injection Defense:** External web content is explicitly treated as untrusted data; no arbitrary SQL execution from browser exports.
- **Guardrails & Epistemic Hygiene:** Mandatory separation between verified evidence and hypotheses; explicit `source_error` vs. `empty` vs. `agent_error` taxonomy.
- **Accounting Invariants & Idempotency:** Zero silent drops and zero duplicate inserts across retries.

## Validation & Test Results

Run the reproducible validation suite:

```powershell
.\tests\test-feedback-validation.ps1
.\tests\test-opportunity-pipeline.ps1
python .\tests\test-freelance-migration.py
```

Verified behaviors in v1.2:
- **JSON Feedback Validator:** Accepts valid `oh_feedback_v1.2` payloads; blocks SQL injection payloads and invalid schemas.
- **Personalization:** Confirmed rank reordering (`#2 -> #1`) with known feedback while keeping objective `relevance_score` untouched.
- **Deduplication:** Confirmed identical upserts keep row count constant (`3 -> 3`) while incrementing `times_seen` (`3 -> 4`).
- **Test/Production Isolation:** Confirmed `0` test records leak into production files or dashboard data.
- **Delivery Failure Recovery:** Confirmed `failed -> sent` recovery in `oh_reports` without duplicating rows.

## Known Limitations

- **Local Browser to SQLite Sync:** Static `file://` pages cannot write directly to SQLite without an external local server. Opportunity Hunter uses validated JSON export/import (`oh_feedback_v1.2`) by design to stay zero-dependency and safe.
- **Token/Cost Telemetry:** Per-node token usage is not yet exposed by OpenBot's workflow run API (never simulated).
- **Vector Search / RAG:** Historical retrieval uses deterministic SQL queries rather than an external vector database.

## Roadmap

- Native bidirectional feedback sync if/when OpenBot exposes an authenticated local UI bridge.
- Per-stage token and latency telemetry once exposed by the runtime API.
- Multi-profile support for tracking multiple career or SaaS niches simultaneously.

---

**Portuguese Documentation:** [docs/README.pt-BR.md](docs/README.pt-BR.md)
