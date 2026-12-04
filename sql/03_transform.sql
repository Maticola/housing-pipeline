INSERT INTO clean.price_index (month, series, statistic, unit, value)
SELECT
    to_date(row_data->>'TLIST(M1)', 'YYYYMM'),
    row_data->>'Type of Residential Property',
    row_data->>'Statistic Label',
    row_data->>'UNIT',
    (row_data->>'VALUE')::numeric
FROM raw.cso_table
WHERE table_code = 'HPM09'
  AND row_data->>'VALUE' <> ''
ON CONFLICT (month, series, statistic)
DO UPDATE SET value = EXCLUDED.value, unit = EXCLUDED.unit;
