SELECT w.weapon_name,
       s.skin_name,
       so.exterior,
       so.is_stattrak,
       m.marketplace_name,
       so.price_usd
  FROM color AS c
  JOIN skin_color AS sc ON sc.color_id = c.color_id
  JOIN skin AS s        ON s.skin_id = sc.skin_id
  JOIN weapon AS w      ON w.weapon_id = s.weapon_id
  JOIN skin_offer AS so ON so.skin_id = s.skin_id
  JOIN marketplace AS m ON m.marketplace_id = so.marketplace_id
 WHERE c.color_name = 'Green'
   AND so.price_usd BETWEEN 50 AND 70
   AND NOT so.is_stattrak
 ORDER BY so.price_usd ASC, w.weapon_name ASC, s.skin_name ASC;