# Dépôt DB - Vélib'

## Auteur

Bediang Patrick Rasheed

## Migrations

Appliquer dans cet ordre :

1. `migrations/000_create_schemas.sql`
2. `migrations/001_staging_velib_raw.sql`

La migration 001 crée la table `staging.velib_raw` avec ses 8 colonnes
et sa contrainte UNIQUE `(source, external_id, payload_hash)`.
