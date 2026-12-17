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

3. `migrations/003_commandes_incremental.sql`
4. `migrations/004_quality_integration_mart.sql`

Les migrations 003 et 004 créent `staging.commandes_raw`,
`staging.commandes_rejets`, `staging.runs`, `integration.commandes` et
`mart.commandes_ventes_quotidiennes`. Les exécuter une fois avec un compte
d’administration autorisé à créer des objets dans ces schémas.

Les droits se donnent depuis le propriétaire de chaque table, pas depuis la
connexion d’ingestion :

- connecté comme `staging`, exécuter `sql/grant_staging_to_integration.sql` ;
- connecté comme `integration`, exécuter `sql/grant_integration_to_mart.sql`.

La transformation d’intégration se lance connecté comme `integration`, puis
la transformation du mart connecté comme `mart`.

Le fixture PostgreSQL reproductible est dans
`migrations/005_postgres_shop_fixture.sql`.
