WITH p2p_best AS (
    SELECT so.skin_id,
           so.exterior,
           so.is_stattrak,
           so.is_souvenir,
           MIN(so.price_usd) AS best_p2p_usd
      FROM skin_offer AS so
      JOIN marketplace AS m ON m.marketplace_id = so.marketplace_id
     WHERE m.venue_tier IN ('global_p2p_orderbook', 'cn_p2p_exchange')
     GROUP BY so.skin_id, so.exterior, so.is_stattrak, so.is_souvenir
),
steam_prices AS (
    SELECT so.skin_id,
           so.exterior,
           so.is_stattrak,
           so.is_souvenir,
           MIN(so.price_usd) AS steam_usd
      FROM skin_offer AS so
      JOIN marketplace AS m ON m.marketplace_id = so.marketplace_id
     WHERE m.venue_tier = 'community_market'
     GROUP BY so.skin_id, so.exterior, so.is_stattrak, so.is_souvenir
)
SELECT w.weapon_name,
       s.skin_name,
       p.exterior,
       p.is_stattrak,
       p.is_souvenir,
       p.best_p2p_usd,
       st.steam_usd,
       st.steam_usd - p.best_p2p_usd AS discount_usd,
       ROUND(
           100.0 * (st.steam_usd - p.best_p2p_usd) / NULLIF(st.steam_usd, 0),
           2
       ) AS discount_pct
  FROM p2p_best AS p
  JOIN steam_prices AS st
    ON st.skin_id = p.skin_id
   AND st.exterior = p.exterior
   AND st.is_stattrak = p.is_stattrak
   AND st.is_souvenir = p.is_souvenir
  JOIN skin AS s   ON s.skin_id = p.skin_id
  JOIN weapon AS w ON w.weapon_id = s.weapon_id
 WHERE st.steam_usd IS NOT NULL
   AND st.steam_usd > p.best_p2p_usd
 ORDER BY discount_pct DESC, w.weapon_name ASC, s.skin_name ASC, p.exterior ASC;