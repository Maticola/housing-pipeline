SELECT 'null_values' AS check_name, COUNT(*) AS failures
FROM clean.price_index WHERE value IS NULL

UNION ALL
SELECT 'raw_vs_clean_row_diff',
       ABS((SELECT COUNT(*) FROM raw.cso_table
            WHERE table_code = 'HPM09' AND row_data->>'VALUE' <> '')
         - (SELECT COUNT(*) FROM clean.price_index))

UNION ALL
SELECT 'stale_data',
       CASE WHEN MAX(month) < current_date - INTERVAL '6 months' THEN 1 ELSE 0 END
FROM clean.price_index

UNION ALL
SELECT 'series_with_missing_months', COUNT(*) FROM (
    SELECT series, statistic
    FROM clean.price_index
    GROUP BY series, statistic
    HAVING COUNT(*) <>
        EXTRACT(YEAR  FROM age(MAX(month), MIN(month))) * 12
      + EXTRACT(MONTH FROM age(MAX(month), MIN(month))) + 1
) gaps;
