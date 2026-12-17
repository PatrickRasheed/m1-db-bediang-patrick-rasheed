CREATE TABLE staging.commandes_raw (
    id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    commande_id  NUMBER NOT NULL,
    payload      JSON NOT NULL,
    updated_at   TIMESTAMP WITH TIME ZONE NOT NULL,
    ingested_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id       VARCHAR2(100) NOT NULL,
    payload_hash VARCHAR2(64) NOT NULL,
    CONSTRAINT uq_commandes_raw UNIQUE (commande_id, payload_hash)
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

CREATE TABLE staging.commandes_rejets (
    id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_id      VARCHAR2(100) NOT NULL,
    commande_id VARCHAR2(100),
    payload     CLOB,
    reason      VARCHAR2(1000) NOT NULL,
    rejected_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL
);

COMMENT ON TABLE staging.commandes_raw IS
    'Une ligne Oracle par version d une commande PostgreSQL.';
