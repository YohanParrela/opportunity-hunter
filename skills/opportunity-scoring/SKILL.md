---
name: opportunity-scoring
description: Score opportunities 0-100 with transparent weights and separate personalized scoring from objective guardrails.
---
# Opportunity Scoring
1. Apply category weights: job (40/25/20/15), business (30/20/20/20/10), news/technology (35/30/20/15), hackathon/course/open_source (30/30/25/15).
2. Score `freelance` on solo delivery fit (35), clear and short scope (30), link and open-status evidence (20), and client fit for remote work from Brazil (15). Treat Brazilian clients as a preference and include viable international leads. Budget size or lack of a published budget does not lower the score.
3. Prioritize items with `relevance_score >= 75`. Keep viable freelance leads below the priority threshold eligible for the report and dashboard.
4. Compute `personalized_score` separately using recurring patterns from `oh_feedback` and `oh_user_preferences`; never override eliminatory guardrails or infer permanent preferences from a single vote.
5. Always provide a human-readable score breakdown and personalization factors.
