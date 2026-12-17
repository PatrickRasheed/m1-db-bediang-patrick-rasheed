MERGE INTO integration.commandes target
USING (
    WITH parsed AS (
        SELECT r.*,
               jt.commande_id,
               jt.client_id,
               jt.statut,
               jt.montant,
               jt.updated_at_text
        FROM staging.commandes_raw r
        CROSS JOIN JSON_TABLE(
            r.payload,
            '$'
            COLUMNS (
                commande_id NUMBER PATH '$.id',
                client_id   NUMBER PATH '$.client_id',
                statut      VARCHAR2(30) PATH '$.status',
                montant     NUMBER PATH '$.amount',
                updated_at_text VARCHAR2(50) PATH '$.updated_at'
            )
        ) jt
),
ranked AS (
    SELECT p.*,
           ROW_NUMBER() OVER (
               PARTITION BY commande_id
               ORDER BY updated_at DESC, id DESC
           ) AS rn
    FROM parsed p
)
SELECT commande_id,
       client_id,
       statut,
       montant,
       TO_TIMESTAMP_TZ(updated_at_text, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS updated_at
FROM ranked
WHERE rn = 1
) source
ON (target.commande_id = source.commande_id)
WHEN MATCHED THEN
    UPDATE SET
        target.client_id = source.client_id,
        target.statut = source.statut,
        target.montant = source.montant,
        target.updated_at = source.updated_at
    WHERE target.client_id != source.client_id
       OR target.statut != source.statut
       OR target.montant != source.montant
       OR target.updated_at != source.updated_at
WHEN NOT MATCHED THEN
    INSERT (commande_id, client_id, statut, montant, updated_at)
    VALUES (source.commande_id, source.client_id, source.statut,
            source.montant, source.updated_at);

COMMIT;
