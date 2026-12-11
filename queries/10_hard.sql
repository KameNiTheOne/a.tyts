WITH category_stats AS (
    SELECT w.category,
           COUNT(so.skin_offer_id)                               AS total_offers,
           COUNT(so.skin_offer_id) FILTER (WHERE so.is_stattrak) AS stattrak_offers,
           ROUND(AVG(so.price_usd), 2)                           AS avg_price_usd,
           SUM(so.price_usd)                                     AS category_total_usd
      FROM weapon AS w
      JOIN skin AS s        ON s.weapon_id = w.weapon_id
      JOIN skin_offer AS so ON so.skin_id = s.skin_id
     WHERE w.category NOT IN ('knife', 'gloves')
     GROUP BY w.category
)
SELECT category,
       total_offers,
       stattrak_offers,
       ROUND(100.0 * stattrak_offers / NULLIF(total_offers, 0), 1) AS stattrak_share_pct,
       avg_price_usd,
       ROUND(
           100.0 * category_total_usd / NULLIF(SUM(category_total_usd) OVER (), 0),
           2
       ) AS market_value_share_pct,
       RANK() OVER (ORDER BY avg_price_usd DESC) AS price_rank
  FROM category_stats
 ORDER BY price_rank ASC, category ASC;