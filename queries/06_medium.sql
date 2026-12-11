SELECT m.marketplace_name,
       m.venue_tier,
       COUNT(so.skin_offer_id)                AS offers_count,
       COALESCE(MIN(so.price_usd), 0.00)      AS min_price_usd,
       COALESCE(ROUND(AVG(so.price_usd), 2), 0.00) AS avg_price_usd,
       COALESCE(MAX(so.price_usd), 0.00)      AS max_price_usd
  FROM marketplace AS m
  LEFT JOIN skin_offer AS so ON so.marketplace_id = m.marketplace_id
 GROUP BY m.marketplace_id, m.marketplace_name, m.venue_tier
 ORDER BY offers_count DESC, m.marketplace_name ASC;