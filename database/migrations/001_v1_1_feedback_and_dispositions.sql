-- Migration 001: v1.1 Feedback, Personalization, and Accounting Dispositions
-- Apply on top of v1.0 schema to enable persistent feedback and full item traceability.

ALTER TABLE oh_opportunities ADD COLUMN personalized_score INTEGER CHECK (personalized_score BETWEEN 0 AND 100);
ALTER TABLE oh_opportunities ADD COLUMN personalization_factors TEXT;

CREATE TABLE IF NOT EXISTS oh_feedback (
  opportunity_id TEXT PRIMARY KEY,
  vote TEXT CHECK (vote IN ('up','down') OR vote IS NULL),
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  is_viewed INTEGER NOT NULL DEFAULT 0 CHECK (is_viewed IN (0, 1)),
  application_status TEXT NOT NULL DEFAULT 'none' CHECK (application_status IN ('none','applied','interview','rejected','offer')),
  comment TEXT DEFAULT '',
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS oh_opportunity_dispositions (
  disposition_id TEXT PRIMARY KEY,
  execution_id TEXT NOT NULL,
  item_id TEXT NOT NULL,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  destination TEXT NOT NULL CHECK (destination IN ('aprovado','descartado','duplicado','pendente')),
  reason TEXT NOT NULL,
  created_at TEXT NOT NULL,
  is_test INTEGER NOT NULL DEFAULT 0 CHECK (is_test IN (0, 1))
);
