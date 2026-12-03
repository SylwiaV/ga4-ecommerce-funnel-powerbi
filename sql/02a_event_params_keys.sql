-- 02a: Jakie klucze są w event_params i w której "kieszeni" leżą?
SELECT
  ep.key,
  COUNT(*)                                AS wystapienia,
  COUNTIF(ep.value.string_value IS NOT NULL) AS tekst,
  COUNTIF(ep.value.int_value    IS NOT NULL) AS liczba_calkowita,
  COUNTIF(ep.value.double_value IS NOT NULL) AS liczba_ulamkowa
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20210131`,
  UNNEST(event_params) AS ep
GROUP BY ep.key
ORDER BY wystapienia DESC;