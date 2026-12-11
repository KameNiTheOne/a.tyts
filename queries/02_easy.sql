SELECT skin_offer_id,
       full_market_name,
       exterior,
       price_usd
  FROM skin_offer
 ORDER BY price_usd DESC, skin_offer_id ASC
 LIMIT 5;