CREATE TABLE github_issues_raw (
    id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source       VARCHAR2(100) NOT NULL,
    endpoint     VARCHAR2(500) NOT NULL,
    external_id  VARCHAR2(200) NOT NULL,
    ingested_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id       VARCHAR2(100) NOT NULL,
    payload      JSON NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,
    CONSTRAINT uq_github_issues_raw UNIQUE (source, external_id, payload_hash)
);

COMMENT ON COLUMN github_issues_raw.id IS 'Identifiant technique de la ligne';
COMMENT ON COLUMN github_issues_raw.source IS 'Nom de la source API';
COMMENT ON COLUMN github_issues_raw.endpoint IS 'URL de la page API appelée';
COMMENT ON COLUMN github_issues_raw.external_id IS 'Identifiant numérique de issue GitHub';
COMMENT ON COLUMN github_issues_raw.ingested_at IS 'Horodatage insertion en base';
COMMENT ON COLUMN github_issues_raw.run_id IS 'Identifiant execution du connecteur';
COMMENT ON COLUMN github_issues_raw.payload IS 'Issue JSON brut renvoyée par GitHub';
COMMENT ON COLUMN github_issues_raw.payload_hash IS 'SHA-256 du payload sérialisé';

CREATE TABLE checkpoints (
    connector_name VARCHAR2(100) PRIMARY KEY,
    cursor_value   VARCHAR2(2000) NOT NULL,
    updated_at     TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL
);

COMMENT ON COLUMN checkpoints.connector_name IS 'Nom logique du connecteur';
COMMENT ON COLUMN checkpoints.cursor_value IS 'URL de la page à demander ensuite';
COMMENT ON COLUMN checkpoints.updated_at IS 'Date de mise à jour du checkpoint';
