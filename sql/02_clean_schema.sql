CREATE TABLE IF NOT EXISTS clean.price_index (
    month     DATE NOT NULL,
    series    TEXT NOT NULL,
    statistic TEXT NOT NULL,
    unit      TEXT,
    value     NUMERIC,
    PRIMARY KEY (month, series, statistic)
);
