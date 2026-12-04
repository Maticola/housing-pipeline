CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS clean;

CREATE TABLE IF NOT EXISTS raw.cso_table (
    id         BIGSERIAL PRIMARY KEY,
    table_code TEXT NOT NULL,
    fetched_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_data   JSONB NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_raw_cso_table_code ON raw.cso_table (table_code);
