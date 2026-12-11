SELECT weapon_id,
       weapon_name,
       loadout_slot,
       team_side
  FROM weapon
 WHERE category = 'rifle'
   AND team_side IN ('CT', 'Both')
 ORDER BY weapon_name ASC;