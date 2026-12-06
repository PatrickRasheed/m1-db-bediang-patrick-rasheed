# TP1 - Staging Vélib'

## Auteur

- Patrick Rasheed Ali

## API choisie

- API : Vélib' Métropole
- URL : https://velib-metropole-opendata.smovengo.cloud/opendata/Velib_Metropole/station_status.json
- Liste : `data.stations`
- Champ identifiant : `station_id`

## Commandes

Appliquer le squelette depuis SQL Developer, connexion `oracle-free-staging` :

```sql
@sql/001_init_staging.sql
```

Installer les dépendances :

```powershell
python -m pip install -r requirements.txt
copy .env.example .env
python -m ingest.velib
```

Le fichier `.env` reste ignoré par Git.

## Frontières des schémas

| Connexion | Requête | Résultat réel |
|---|---|---|
| oracle-free-staging | `SELECT count(*) FROM velib_raw;` | `1691` |
| oracle-free-admin | `SELECT count(*) FROM staging.velib_raw;` | À copier dans SQL Developer |
| oracle-free-integration | `SELECT count(*) FROM staging.velib_raw;` | `ORA-00942: table or view "STAGING"."VELIB_RAW" does not exist` |

La table possède les 8 colonnes attendues :
`ID`, `SOURCE`, `ENDPOINT`, `EXTERNAL_ID`, `INGESTED_AT`, `RUN_ID`, `PAYLOAD`, `PAYLOAD_HASH`.

## Trois lancements

```text
run d290271f-81ef-4822-8066-0bfe9acfedf8 : 1525 insérées, 0 doublons
run 5fd3f2fb-d171-477b-b2d4-184a022a60cd : 84 insérées, 1441 doublons
run 871109c2-7679-464f-a8ae-c0492b2cbfcf : 82 insérées, 1443 doublons
```

Des stations ont changé entre les relances : leur nombre de vélos ou de bornes disponibles
a produit un nouveau `payload_hash`, donc 84 puis 82 nouvelles lignes sont normales.

Requête `GROUP BY run_id` :

```sql
SELECT run_id, count(*) AS lignes, min(ingested_at) AS debut
FROM velib_raw
GROUP BY run_id
ORDER BY debut;
```

Résultat réel :

```text
d290271f-81ef-4822-8066-0bfe9acfedf8 | 1525 | 2026-12-06 20:01:44.747462
5fd3f2fb-d171-477b-b2d4-184a022a60cd |   84 | 2026-12-06 20:02:34.442555
871109c2-7679-464f-a8ae-c0492b2cbfcf |   82 | 2026-12-06 20:02:48.313443
```

Extraction du JSON brut :

```sql
SELECT external_id,
       json_value(payload, '$.num_bikes_available') AS velos,
       ingested_at
FROM velib_raw
WHERE run_id = 'd290271f-81ef-4822-8066-0bfe9acfedf8'
FETCH FIRST 10 ROWS ONLY;
```

Vérification des identifiants :

```sql
SELECT count(*) FROM velib_raw WHERE external_id IS NULL;
```

Résultat réel : `0`.

## Panne simulée

- Avec une URL invalide ou sans réseau, `fetch()` appelle `raise_for_status()` ou lève une
  exception avant tout accès à la base : le script plante.
- Pour ce `run_id`, aucune ligne n'est insérée, car `store()` n'est jamais appelé.
- Demain matin : lire le message d'erreur, tester l'URL dans le navigateur, vérifier la
  connexion réseau, puis relancer. La relance est sûre grâce au hash par station et à la
  contrainte UNIQUE.
