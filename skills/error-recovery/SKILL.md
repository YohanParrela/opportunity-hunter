---
name: error-recovery
description: Handle source failures with bounded fallback retries and distinguish source_error, empty, and agent_error.
---
# Error Recovery
1. Limit retries to at most 2 attempts per source; switch to an alternative source on failure.
2. Report status explicitly as `ok`, `empty`, `source_error: <source>`, or `agent_error: <reason>` with `start->end` timestamps.
3. Preserve partial report delivery when one researcher fails; never mark a partial run as fully successful.
