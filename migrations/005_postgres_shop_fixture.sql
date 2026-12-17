CREATE TABLE IF NOT EXISTS commandes (
    id integer PRIMARY KEY,
    client_id integer NOT NULL,
    status varchar(30) NOT NULL,
    amount numeric(12,2) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION touch_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = clock_timestamp();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS commandes_updated ON commandes;
CREATE TRIGGER commandes_updated
BEFORE UPDATE ON commandes
FOR EACH ROW
EXECUTE FUNCTION touch_updated_at();

INSERT INTO commandes (id, client_id, status, amount)
SELECT
    g,
    ((g - 1) % 100) + 1,
    CASE (g - 1) % 5
        WHEN 0 THEN 'nouvelle'
        WHEN 1 THEN 'payee'
        WHEN 2 THEN 'expediee'
        WHEN 3 THEN 'livree'
        ELSE 'annulee'
    END,
    (100 + (g % 1000))::numeric
FROM generate_series(1, 2000) g
ON CONFLICT (id) DO NOTHING;

CREATE OR REPLACE FUNCTION simulate_activity()
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    n integer;
BEGIN
    FOR n IN 1..20 LOOP
        UPDATE commandes
        SET amount = amount + 1
        WHERE id = n;
    END LOOP;

    FOR n IN 2001..2005 LOOP
        INSERT INTO commandes (id, client_id, status, amount)
        VALUES (n, ((n - 1) % 100) + 1, 'nouvelle', (100 + n)::numeric)
        ON CONFLICT (id) DO NOTHING;
    END LOOP;
END;
$$;
