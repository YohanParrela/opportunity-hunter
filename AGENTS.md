# Repository Guidelines

## Project Structure

- `agents/` contains six OpenBot agent prompts. `skills/` holds reusable instructions in `<skill-name>/SKILL.md`, and `workflows/` contains the daily and weekly `*.workflow.json` definitions.
- `database/schema.sql` initializes SQLite. Keep incremental schema changes in `database/migrations/`.
- `dashboard/index.html` contains the vanilla HTML, CSS, and JavaScript dashboard. `dashboard/dashboard-data.js` supplies demo data. The dashboard preview lives in `docs/screenshots/`.
- `scripts/` holds the feedback validator, `tests/` holds its regression suite, and `examples/` contains a sample feedback export and daily report.

## Build, Test, and Development Commands

Run commands from the repository root with PowerShell 5.1 or later.

- `Start-Process .\dashboard\index.html` opens the static dashboard in your browser. It requires no build step.
- `.\scripts\validate-feedback-json.ps1 -JsonPath .\examples\sample-feedback-export.json` validates and normalizes the sample feedback export.
- `.\tests\test-feedback-validation.ps1` runs the feedback regression suite.
- For workflow runs, follow the OpenBot setup in `README.md`. Initialize SQLite and replace the workflow placeholders in your local OpenBot configuration.

## Coding Style and Naming

Use two-space indentation in PowerShell, workflow JSON, and SQL. Match the surrounding indentation in the dashboard. Use lowercase kebab-case for skill directories and script names, camelCase for JavaScript helpers, and snake_case for persisted fields. Prefix domain tables with `oh_` and number migrations using the existing `001_...sql` pattern.

## Testing Guidelines

Use standalone PowerShell scripts named `tests/test-<feature>.ps1` and throw on failed assertions. The suite checks valid feedback, rejected IDs, and invalid schema versions. For dashboard feedback changes, export a sample in the browser and validate it with the script above. Keep workflow test records marked `is_test = 1` and out of live exports.

## Commits and Pull Requests

Follow the Git history with concise, imperative subjects such as `docs: describe feedback validation`. Existing prefixes include `feat:`, `docs:`, and `chore:`. In pull requests, summarize the change, record the checks you ran, and link related issues when available. Include screenshots for visible dashboard changes using fictional data. Keep credentials, local databases, and personal exports out of commits.
