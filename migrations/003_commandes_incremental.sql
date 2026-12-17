CREATE TABLE staging.commandes_raw (
    id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    commande_id  NUMBER NOT NULL,
    payload      JSON NOT NULL,
    updated_at   TIMESTAMP WITH TIME ZONE NOT NULL,
    ingested_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id       VARCHAR2(100) NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,
    CONSTRAINT uq_commandes_raw UNIQUE (commande_id, updated_at, payload_hash)
);

CREATE TABLE staging.runs (
    run_id       VARCHAR2(100) PRIMARY KEY,
    source       VARCHAR2(100) NOT NULL,
    lues         NUMBER DEFAULT 0 NOT NULL,
    inserees     NUMBER DEFAULT 0 NOT NULL,
    doublons     NUMBER DEFAULT 0 NOT NULL,
    rejetees     NUMBER DEFAULT 0 NOT NULL,
    started_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    finished_at  TIMESTAMP WITH TIME ZONE
);

COMMENT ON TABLE staging.commandes_raw IS
    'Une ligne Oracle par version d une commande PostgreSQL.';
