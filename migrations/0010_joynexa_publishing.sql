-- Joynexa Publishing: team and project intake plus internal agreement records.
CREATE TABLE IF NOT EXISTS joynexa_publishing_applications (
 id TEXT PRIMARY KEY,
 owner_id TEXT NOT NULL,
 owner_username TEXT NOT NULL,
 team_name TEXT NOT NULL,
 project_title TEXT NOT NULL,
 project_description TEXT NOT NULL DEFAULT '',
 team_size INTEGER NOT NULL DEFAULT 1,
 portfolio_url TEXT,
 project_build_url TEXT,
 requested_support TEXT NOT NULL DEFAULT 'publishing',
 rights_declaration TEXT NOT NULL DEFAULT 'not_specified',
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','reviewing','accepted','declined','withdrawn')),
 admin_note TEXT,
 created_at TEXT NOT NULL DEFAULT (datetime('now')),
 updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS joynexa_publishing_owner_idx ON joynexa_publishing_applications(owner_id,created_at DESC);
CREATE INDEX IF NOT EXISTS joynexa_publishing_status_idx ON joynexa_publishing_applications(status,created_at);
CREATE TABLE IF NOT EXISTS joynexa_publishing_agreements (
 id TEXT PRIMARY KEY,
 application_id TEXT NOT NULL REFERENCES joynexa_publishing_applications(id),
 title TEXT NOT NULL,
 agreement_type TEXT NOT NULL DEFAULT 'publishing' CHECK(agreement_type IN ('publishing','development','co_development','other')),
 summary TEXT NOT NULL DEFAULT '',
 rights_model TEXT NOT NULL DEFAULT 'to_be_defined',
 term_summary TEXT NOT NULL DEFAULT '',
 document_url TEXT,
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','shared','superseded','closed')),
 created_by TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT (datetime('now')),
 updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS joynexa_publishing_agreements_app_idx ON joynexa_publishing_agreements(application_id,created_at DESC);
