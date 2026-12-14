# Dépôt DB - Vélib'

## Auteur

Bediang Patrick Rasheed

## Migrations

Appliquer dans cet ordre :

1. `migrations/000_create_schemas.sql`
2. `migrations/001_staging_velib_raw.sql`

La migration 001 crée la table `staging.velib_raw` avec ses 8 colonnes
et sa contrainte UNIQUE `(source, external_id, payload_hash)`.

La migration 002 crée les tables `staging.github_issues_raw` et `staging.checkpoints`
pour le connecteur paginé GitHub. Exécuter cette migration depuis la connexion
`oracle-free-staging` après la migration 001.
