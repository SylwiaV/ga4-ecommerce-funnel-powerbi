-- 02b: Lejek wg kanału (medium) na poziomie sesji
WITH zdarzenia AS (          -- krok 1: wyciągnij z plecaka sesję i kanał
  SELECT
    user_pseudo_id,
    (SELECT value.int_value    FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS sesja_id,
    (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'medium')        AS medium,
    event_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sesje AS (                   -- krok 2: jedna sesja = jeden wiersz z flagami 0/1
  SELECT
    user_pseudo_id,
    sesja_id,
    IFNULL(MAX(medium), '(brak)')                AS kanal,
    MAX(IF(event_name = 'view_item', 1, 0))      AS produkt,
    MAX(IF(event_name = 'add_to_cart', 1, 0))    AS koszyk,
    MAX(IF(event_name = 'begin_checkout', 1, 0)) AS checkout,
    MAX(IF(event_name = 'purchase', 1, 0))       AS zakup
  FROM zdarzenia
  WHERE sesja_id IS NOT NULL
  GROUP BY user_pseudo_id, sesja_id
)
SELECT                       -- krok 3: zsumuj sesje wg kanału
  kanal,
  COUNT(*)      AS sesje,
  SUM(produkt)  AS z_produktem,
  SUM(koszyk)   AS z_koszykiem,
  SUM(checkout) AS z_checkoutem,
  SUM(zakup)    AS z_zakupem,
  ROUND(100 * SAFE_DIVIDE(SUM(zakup), COUNT(*)), 2) AS konwersja_proc
FROM sesje
GROUP BY kanal
ORDER BY sesje DESC;