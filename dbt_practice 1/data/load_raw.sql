\set ON_ERROR_STOP on
BEGIN;
SET LOCAL TIME ZONE 'UTC';
CREATE SCHEMA IF NOT EXISTS raw;
-- Stop if either table exists. Never overwrite existing practice data.
CREATE TABLE raw.sales (
    sale_id text, sale_date text, delivery_date text, brand text, model text,
    customer_id text, customer_name text, customer_city text, showroom text,
    manager_id text, manager_name text, payment_type text, trade_in text,
    sale_price text, discount text
);
CREATE TABLE raw.payments (
    payment_id text, sale_id text, payment_date text, amount text,
    payment_kind text, customer_id text, customer_name text, customer_city text,
    showroom text, brand text, model text, loaded_at timestamptz
);
-- Match the named columns in CSV order. Accept comma or semicolon.
DO $load$
DECLARE
    t text;
    file_path text;
    header text;
    sep text;
    cols text[];
    expected text[];
    names text;
    n bigint;
BEGIN
    FOREACH t IN ARRAY ARRAY['sales','payments'] LOOP
        file_path := '/data/' || t || '.csv';
        header := btrim(split_part(pg_read_file(file_path), E'\n', 1), chr(65279) || E'\r');
        sep := CASE WHEN strpos(header, ';') > 0 THEN ';' ELSE ',' END;
        cols := string_to_array(replace(header, '"', ''), sep);
        SELECT array_agg(column_name::text ORDER BY ordinal_position) INTO expected
        FROM information_schema.columns WHERE table_schema = 'raw' AND table_name = t;
        IF t = 'payments' AND NOT ('loaded_at' = ANY(cols)) THEN
            expected := array_remove(expected, 'loaded_at');
        END IF;
        IF cardinality(cols) IS DISTINCT FROM cardinality(expected) OR NOT (cols @> expected) THEN
            RAISE EXCEPTION 'Unexpected header in %: %. Expected columns: %', file_path, header, expected;
        END IF;
        SELECT string_agg(quote_ident(c), ', ' ORDER BY pos) INTO names
        FROM unnest(cols) WITH ORDINALITY AS fields(c,pos);
        EXECUTE format('COPY raw.%I (%s) FROM %L WITH (FORMAT csv, HEADER true, DELIMITER %L, ENCODING ''UTF8'')', t, names, file_path, sep);
        GET DIAGNOSTICS n = ROW_COUNT;
        IF n = 0 THEN RAISE EXCEPTION 'No rows in %', file_path; END IF;
        RAISE NOTICE '% rows loaded into raw.%', n, t;
        IF t = 'payments' AND NOT ('loaded_at' = ANY(cols)) THEN
            UPDATE raw.payments SET loaded_at = (payment_date::date + 1) + time '02:00:00';
        END IF;
    END LOOP;
END
$load$;
SELECT (SELECT count(*) FROM raw.sales) AS sales, (SELECT count(*) FROM raw.payments) AS payments;
COMMIT;
