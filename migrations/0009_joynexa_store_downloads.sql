-- Joynexa Store: metadata for downloadable PC games and storefront presentation.
ALTER TABLE games ADD COLUMN delivery_mode TEXT NOT NULL DEFAULT 'web'
 CHECK (delivery_mode IN ('web','download','hybrid','external'));
ALTER TABLE games ADD COLUMN platform TEXT NOT NULL DEFAULT 'web';
ALTER TABLE games ADD COLUMN download_url TEXT;
ALTER TABLE games ADD COLUMN release_version TEXT;
ALTER TABLE games ADD COLUMN file_size_bytes INTEGER;
ALTER TABLE games ADD COLUMN price_cents INTEGER NOT NULL DEFAULT 0;
ALTER TABLE games ADD COLUMN screenshots_json TEXT NOT NULL DEFAULT '[]';
ALTER TABLE games ADD COLUMN system_requirements_json TEXT NOT NULL DEFAULT '{}';
ALTER TABLE games ADD COLUMN age_rating TEXT;
ALTER TABLE games ADD COLUMN updated_at TEXT;
CREATE INDEX IF NOT EXISTS games_delivery_mode_idx ON games(status, delivery_mode);
