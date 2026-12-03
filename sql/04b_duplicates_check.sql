-- 04b_kontrola_duplikatow
WITH zakupy AS (
  SELECT
    FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', event_date)) AS miesiac,
    ecommerce.transaction_id AS tid,
    ecommerce.purchase_revenue_in_usd AS przychod
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name = 'purchase'
)
SELECT
  miesiac,
  COUNT(*)                                    AS zdarzenia,
  COUNTIF(tid IS NULL OR tid = '(not set)')   AS bez_id,
  COUNTIF(przychod = 0)                       AS przychod_zero,
  COUNTIF(przychod > 0)                       AS zdarzenia_z_przychodem,
  COUNT(DISTINCT IF(przychod > 0, tid, NULL)) AS transakcje_z_przychodem
FROM zakupy
GROUP BY miesiac
ORDER BY miesiac;