-- Opportunity Hunter v1.2 — Base SQLite Schema
-- Designed for shared SQLite persistence with strict test/production isolation (is_test).

CREATE TABLE IF NOT EXISTS oh_opportunities (
  id TEXT PRIMARY KEY,
  dedup_key TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('job','news','technology','hackathon','course','open_source','business','freelance')),
  title TEXT NOT NULL,
  organization TEXT,
  normalized_url TEXT NOT NULL UNIQUE,
  url TEXT NOT NULL,
  relevance_score INTEGER NOT NULL CHECK (relevance_score BETWEEN 0 AND 100),
  personalized_score INTEGER CHECK (personalized_score BETWEEN 0 AND 100),
  personalization_factors TEXT,
  technologies TEXT,
  summary TEXT,
  evidence TEXT,
  recommended_action TEXT,
  status TEXT NOT NULL DEFAULT 'new',
  delivery_status TEXT NOT NULL DEFAULT 'pending',
  times_seen INTEGER NOT NULL DEFAULT 1,
  first_execution_id TEXT,
  last_execution_id TEXT,
  discovered_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  is_test INTEGER NOT NULL DEFAULT 0 CHECK (is_test IN (0, 1))
);

CREATE TABLE IF NOT EXISTS oh_executions (
  execution_id TEXT PRIMARY KEY,
  run_mode TEXT NOT NULL CHECK (run_mode IN ('live','test')),
  started_at TEXT NOT NULL,
  finished_at TEXT,
  status TEXT NOT NULL CHECK (status IN ('ok','partial','failed')),
  collected_count INTEGER NOT NULL DEFAULT 0,
  duplicate_count INTEGER NOT NULL DEFAULT 0,
  rejected_count INTEGER NOT NULL DEFAULT 0,
  pending_count INTEGER NOT NULL DEFAULT 0,
  approved_count INTEGER NOT NULL DEFAULT 0,
  new_count INTEGER NOT NULL DEFAULT 0,
  agent_statuses TEXT,
  errors TEXT,
  is_test INTEGER NOT NULL DEFAULT 0 CHECK (is_test IN (0, 1))
);

CREATE TABLE IF NOT EXISTS oh_reports (
  report_id TEXT PRIMARY KEY,
  execution_id TEXT NOT NULL,
  report_type TEXT NOT NULL CHECK (report_type IN ('daily','weekly')),
  created_at TEXT NOT NULL,
  report_path TEXT,
  json_path TEXT,
  delivery_status TEXT NOT NULL DEFAULT 'pending' CHECK (delivery_status IN ('pending','sent','failed','skipped')),
  content_md TEXT NOT NULL,
  summary TEXT,
  is_test INTEGER NOT NULL DEFAULT 0 CHECK (is_test IN (0, 1))
);

CREATE TABLE IF NOT EXISTS oh_sources (
  source_id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  base_url TEXT NOT NULL,
  reliability_tier TEXT DEFAULT 'primary',
  last_checked_at TEXT,
  last_status TEXT
);

CREATE TABLE IF NOT EXISTS oh_market_signals (
  signal_id TEXT PRIMARY KEY,
  opportunity_id TEXT,
  execution_id TEXT NOT NULL,
  pain_summary TEXT NOT NULL,
  evidence_url TEXT NOT NULL,
  evidence_type TEXT NOT NULL CHECK (evidence_type IN ('individual_report','validated_demand','hypothesis')),
  target_audience TEXT,
  solo_dev_fit TEXT,
  created_at TEXT NOT NULL,
  is_test INTEGER NOT NULL DEFAULT 0 CHECK (is_test IN (0, 1))
);

CREATE TABLE IF NOT EXISTS oh_user_preferences (
  pref_key TEXT PRIMARY KEY,
  pref_value TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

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
