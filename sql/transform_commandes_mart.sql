MERGE INTO mart.commandes_ventes_quotidiennes target
USING (
    SELECT TRUNC(updated_at) AS jour,
           COUNT(*) AS nombre_commandes,
           SUM(montant) AS montant_total,
           SUM(1) AS source_rows
    FROM integration.commandes
    WHERE statut = 'livree'
    GROUP BY TRUNC(updated_at)
) source
ON (target.jour = source.jour)
WHEN MATCHED THEN
    UPDATE SET
        target.nombre_commandes = source.nombre_commandes,
        target.montant_total = source.montant_total,
        target.source_rows = source.source_rows,
        target.recalculated_at = SYSTIMESTAMP
    WHERE target.nombre_commandes != source.nombre_commandes
       OR target.montant_total != source.montant_total
       OR target.source_rows != source.source_rows
WHEN NOT MATCHED THEN
    INSERT (jour, nombre_commandes, montant_total, source_rows)
    VALUES (source.jour, source.nombre_commandes,
            source.montant_total, source.source_rows);

COMMIT;
