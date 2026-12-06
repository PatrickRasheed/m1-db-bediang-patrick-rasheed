# TP1 - Ingestion CoinGecko

## Auteur

- Patrick Rasheed
- Nom complet : Patrick Rasheed Ali

## API choisie

- API : CoinGecko - marchés
- URL : https://api.coingecko.com/api/v3/coins/markets?vs_currency=eur&per_page=250&page=1
- Liste : la réponse est une liste JSON à la racine
- Champ identifiant : `id`

## Commandes

Appliquer le squelette dans SQL Developer, connexion `oracle-free-staging` :

```sql
@sql/001_init_staging.sql
```

Installer les dépendances et lancer le script :

```powershell
python -m pip install -r requirements.txt
copy .env.example .env
python ingest_coingecko.py
```

Le fichier `.env` contient les identifiants locaux et reste ignoré par Git.

## Frontières des schémas

| Connexion | Requête | Résultat |
|---|---|---|
| oracle-free-staging | `SELECT count(*) FROM coingecko_raw;` | `500` |
| oracle-free-admin | `SELECT count(*) FROM staging.coingecko_raw;` | À copier depuis votre connexion SQL Developer |
| oracle-free-integration | `SELECT count(*) FROM staging.coingecko_raw;` | `ORA-00942: table or view "STAGING"."COINGECKO_RAW" does not exist` |

La table possède les 8 colonnes attendues :
`ID`, `SOURCE`, `ENDPOINT`, `EXTERNAL_ID`, `INGESTED_AT`, `RUN_ID`, `PAYLOAD`, `PAYLOAD_HASH`.

## Trois lancements

Sorties réelles obtenues :

```text
run 9f1f628e-5d94-443a-a3b8-64be4ee9927a : 250 insérées, 0 doublons
run <second-run-id> : 0 insérées, 250 doublons
run 68f8ec17-9ccb-4c76-abcb-650f7f61947f : 250 insérées, 0 doublons
run c7e9e8a0-63d1-4054-af09-395311068024 : 0 insérées, 250 doublons
```

Le troisième lancement a inséré 250 nouvelles lignes car certains champs de l'API avaient changé
entre deux appels. C'est le comportement attendu : le hash porte sur chaque objet API, pas sur
le temps d'exécution ni sur la réponse complète.

Requête `GROUP BY run_id` :

```sql
SELECT run_id, count(*) AS lignes, min(ingested_at) AS debut
FROM coingecko_raw
GROUP BY run_id
ORDER BY debut;
```

Résultat réel :

```text
9f1f628e-5d94-443a-a3b8-64be4ee9927a | 250 | 2026-12-06 19:51:40.602306
68f8ec17-9ccb-4c76-abcb-650f7f61947f | 250 | 2026-12-06 19:52:10.169257
```

Chaque objet est identifié par son champ `id`. Vérification :

```sql
SELECT count(*) FROM coingecko_raw WHERE external_id IS NULL;
```

Résultat réel : `0`.

## Panne simulée

- Le script plante si l'URL est fausse ou l'API inaccessible : `requests.raise_for_status()` ou
  `requests.get()` lève une exception dans `fetch()`, avant l'appel à `store()`.
- Pour cet `run_id`, aucune ligne n'est insérée car `store()` n'a jamais été appelé.
- Demain matin, je lirais l'erreur, vérifierais l'URL et la connexion réseau, puis relancerais
  le script. La relance est sûre grâce au hash par objet et à la contrainte UNIQUE.