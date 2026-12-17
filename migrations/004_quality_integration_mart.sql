CREATE TABLE integration.commandes (
    commande_id      NUMBER PRIMARY KEY,
    client_id        NUMBER NOT NULL,
    statut           VARCHAR2(30) NOT NULL,
    montant          NUMBER(12,2) NOT NULL,
    updated_at       TIMESTAMP WITH TIME ZONE NOT NULL,
    source_payload   CLOB
);

CREATE TABLE mart.commandes_ventes_quotidiennes (
    jour             DATE PRIMARY KEY,
    nombre_commandes NUMBER NOT NULL,
    montant_total    NUMBER(14,2) NOT NULL,
    source_rows      NUMBER NOT NULL,
    recalculated_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL
);
