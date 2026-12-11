WITH cheapest_t_red AS (
    SELECT DISTINCT ON (w.weapon_id)
           w.weapon_id,
           w.weapon_name,
           w.category,
           w.team_side,
           s.skin_name,
           so.exterior,
           m.marketplace_name,
           so.price_usd
      FROM color AS c
      JOIN skin_color AS sc ON sc.color_id = c.color_id
      JOIN skin AS s        ON s.skin_id = sc.skin_id
      JOIN weapon AS w      ON w.weapon_id = s.weapon_id
      JOIN skin_offer AS so ON so.skin_id = s.skin_id
      JOIN marketplace AS m ON m.marketplace_id = so.marketplace_id
     WHERE c.color_name = 'Red'
       AND w.team_side IN ('T', 'Both')
       AND so.exterior IN ('Factory New', 'Minimal Wear')
       AND NOT so.is_stattrak
       AND NOT so.is_souvenir
     ORDER BY w.weapon_id, so.price_usd ASC, so.skin_offer_id ASC
),
budget_allocation AS (
    SELECT weapon_name,
           category,
           team_side,
           skin_name,
           exterior,
           marketplace_name,
           price_usd,
           SUM(price_usd) OVER (
               ORDER BY price_usd ASC, weapon_name ASC
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ) AS cumulative_usd
      FROM cheapest_t_red
)
SELECT weapon_name,
       category,
       team_side,
       skin_name,
       exterior,
       marketplace_name,
       price_usd,
       cumulative_usd,
       100.00 - cumulative_usd AS budget_left_usd
  FROM budget_allocation
 WHERE cumulative_usd <= 100.00
 ORDER BY cumulative_usd ASC, weapon_name ASC;