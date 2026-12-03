-- 03_fakty_dzien_kanal_urzadzenie (v2)
-- 1 wiersz = dzień × kanał × urządzenie
-- zakup = purchase z przychodem > 0, każdy numer transakcji liczony raz
WITH zdarzenia AS (
  SELECT
    PARSE_DATE('%Y%m%d', event_date) AS data,
    user_pseudo_id,
    (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'medium') AS medium,
    device.category AS urzadzenie,
    event_name,
    event_timestamp,
    ecommerce.transaction_id AS tid,
    ecommerce.purchase_revenue_in_usd AS przychod
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
zdarzenia_czyste AS (
  SELECT * FROM zdarzenia
  WHERE event_name != 'purchase'
  UNION ALL
  (
    SELECT * FROM zdarzenia
    WHERE event_name = 'purchase' AND przychod > 0
    QUALIFY tid IS NULL OR tid = '(not set)'
         OR ROW_NUMBER() OVER (PARTITION BY tid ORDER BY event_timestamp) = 1
  )
),
sesje AS (
  SELECT
    user_pseudo_id,
    session_id,
    MIN(data) AS data,
    ARRAY_AGG(medium IGNORE NULLS ORDER BY event_timestamp LIMIT 1)[SAFE_OFFSET(0)] AS medium,
    MAX(urzadzenie) AS urzadzenie,
    MAX(IF(event_name = 'view_item', 1, 0))        AS k1_view_item,
    MAX(IF(event_name = 'add_to_cart', 1, 0))      AS k2_add_to_cart,
    MAX(IF(event_name = 'begin_checkout', 1, 0))   AS k3_begin_checkout,
    MAX(IF(event_name = 'add_payment_info', 1, 0)) AS k4_add_payment_info,
    MAX(IF(event_name = 'purchase', 1, 0))         AS k5_purchase,
    COUNTIF(event_name = 'purchase')               AS zamowienia,
    SUM(IF(event_name = 'purchase', przychod, 0))  AS przychod
  FROM zdarzenia_czyste
  WHERE session_id IS NOT NULL
  GROUP BY user_pseudo_id, session_id
)
SELECT
  data,
  CASE
    WHEN medium IS NULL    THEN '(brak danych)'
    WHEN medium = '(none)' THEN 'direct'
    ELSE medium
  END AS kanal,
  urzadzenie,
  COUNT(*)                 AS sesje,
  SUM(k1_view_item)        AS sesje_view_item,
  SUM(k2_add_to_cart)      AS sesje_add_to_cart,
  SUM(k3_begin_checkout)   AS sesje_begin_checkout,
  SUM(k4_add_payment_info) AS sesje_add_payment_info,
  SUM(k5_purchase)         AS sesje_purchase,
  SUM(zamowienia)          AS zamowienia,
  ROUND(SUM(przychod), 2)  AS przychod_usd
FROM sesje
GROUP BY data, kanal, urzadzenie
ORDER BY data, kanal, urzadzenie;