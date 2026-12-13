-- Joynexa Publishing: connect approved partner projects to catalog publisher metadata.
ALTER TABLE games ADD COLUMN publisher_name TEXT;
ALTER TABLE games ADD COLUMN publishing_application_id TEXT REFERENCES joynexa_publishing_applications(id);
CREATE INDEX IF NOT EXISTS games_publisher_idx ON games(publisher_name,status);
CREATE INDEX IF NOT EXISTS games_publishing_application_idx ON games(publishing_application_id);
