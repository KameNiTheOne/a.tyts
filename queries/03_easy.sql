SELECT rarity,
       COUNT(skin_id)              AS skins_count,
       ROUND(AVG(release_year), 1) AS avg_release_year
  FROM skin
 WHERE release_year >= 2015
 GROUP BY rarity
 ORDER BY skins_count DESC, rarity ASC;