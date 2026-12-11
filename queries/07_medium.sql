SELECT w.weapon_name,
       s.skin_name,
       s.rarity,
       COUNT(so.skin_offer_id)               AS offers_count,
       MIN(so.price_usd)                     AS min_price_usd,
       MAX(so.price_usd)                     AS max_price_usd,
       MAX(so.price_usd) - MIN(so.price_usd) AS spread_usd
  FROM skin AS s
  JOIN weapon AS w      ON w.weapon_id = s.weapon_id
  JOIN skin_offer AS so ON so.skin_id = s.skin_id
 WHERE s.rarity IN ('Covert', 'Classified')
 GROUP BY s.skin_id, w.weapon_name, s.skin_name, s.rarity
HAVING COUNT(so.skin_offer_id) >= 20
 ORDER BY spread_usd DESC, w.weapon_name ASC, s.skin_name ASC;