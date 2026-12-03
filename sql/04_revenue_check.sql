-- 04_kontrola_przychodu
SELECT
  FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', event_date)) AS miesiac,
  COUNT(*)                                               AS zdarzenia_purchase,
  COUNT(DISTINCT ecommerce.transaction_id)               AS unikalne_transakcje,
  COUNTIF(ecommerce.purchase_revenue_in_usd IS NULL)     AS bez_przychodu,
  ROUND(SUM(ecommerce.purchase_revenue_in_usd), 0)       AS przychod_usd,
  ROUND(SUM(event_value_in_usd), 0)                      AS event_value_usd
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
  AND event_name = 'purchase'
GROUP BY miesiac
ORDER BY miesiac;