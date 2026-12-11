SELECT skin_offer_id,
       full_market_name,
       exterior,
       price_usd
  FROM skin_offer
 WHERE exterior = 'Minimal Wear'
   AND price_usd <= 1.00
   AND NOT is_stattrak
   AND NOT is_souvenir
 ORDER BY price_usd ASC, skin_offer_id ASC;