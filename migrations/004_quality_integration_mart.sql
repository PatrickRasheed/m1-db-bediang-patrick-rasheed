CREATE TABLE staging.commandes_rejets (
    id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_id      VARCHAR2(100) NOT NULL,
    commande_id VARCHAR2(100),
    payload     CLOB,
    reason      VARCHAR2(1000) NOT NULL,
    rejected_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL
);

CREATE TABLE integration.commandes (
    commande_id      NUMBER PRIMARY KEY,
    client_id        NUMBER NOT NULL,
    statut           VARCHAR2(30) NOT NULL,
    montant          NUMBER(12,2) NOT NULL,
    updated_at       TIMESTAMP WITH TIME ZONE NOT NULL,
    source_payload   CLOB
);

CREATE UNIQUE INDEX uq_integration_commandes_id
    ON integration.commandes (commande_id);

CREATE TABLE mart.commandes_ventes_quotidiennes (
    jour             DATE PRIMARY KEY,
    nombre_commandes NUMBER NOT NULL,
    montant_total    NUMBER(14,2) NOT NULL,
    source_rows      NUMBER NOT NULL,
    recalculated_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL
);

GRANT SELECT ON staging.commandes_raw TO integration;
GRANT SELECT ON staging.commandes_rejets TO integration;
GRANT SELECT ON integration.commandes TO mart;
