-- 01: Zdarzenia wg event_name (cały okres próbki)
SELECT
  event_name,
  COUNT(*)                       AS liczba_zdarzen,
  COUNT(DISTINCT user_pseudo_id) AS liczba_uzytkownikow
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY event_name
ORDER BY liczba_zdarzen DESC;