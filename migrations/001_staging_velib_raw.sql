CREATE TABLE staging.velib_raw (
    id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source       VARCHAR2(100) NOT NULL,
    endpoint     VARCHAR2(500) NOT NULL,
    external_id  VARCHAR2(200) NOT NULL,
    ingested_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id       VARCHAR2(100) NOT NULL,
    payload      JSON NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,
    CONSTRAINT uq_velib_raw UNIQUE (source, external_id, payload_hash)
);

COMMENT ON COLUMN staging.velib_raw.id IS 'Identifiant technique de la ligne';
COMMENT ON COLUMN staging.velib_raw.source IS 'Nom de la source API';
COMMENT ON COLUMN staging.velib_raw.endpoint IS 'URL appelée sans secret';
COMMENT ON COLUMN staging.velib_raw.external_id IS 'Identifiant station_id';
COMMENT ON COLUMN staging.velib_raw.ingested_at IS 'Horodatage insertion en base';
COMMENT ON COLUMN staging.velib_raw.run_id IS 'Identifiant execution du script';
COMMENT ON COLUMN staging.velib_raw.payload IS 'Objet station JSON brut';
COMMENT ON COLUMN staging.velib_raw.payload_hash IS 'SHA-256 du payload sérialisé';
