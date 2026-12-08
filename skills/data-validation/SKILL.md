---
name: data-validation
description: Enforce URL normalization, deduplication, test isolation, and accounting invariants across pipeline stages.
---
# Data Validation
1. Normalize URLs (lowercase host, strip protocol, `www.`, trailing slash, `utm_*`, `ref`, `jobBoardSource`, `#fragment`) while keeping job/item IDs.
2. Enforce the accounting invariant: `collected_count == approved + rejected + duplicate + pending`.
3. Record every item's destination (`aprovado`, `descartado`, `duplicado`, `pendente`) with a reason.
4. Keep `is_test = 1` strictly isolated from production (`is_test = 0`) and never overwrite `latest.md`/`latest.json` during test runs.
