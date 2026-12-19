-- Promotions and Corps/Army formations heavily buffed
-- Goal: 2-star unit or formed unit ≈ two normal units

-- Double small numeric combat bonuses on promotions (safe range)
UPDATE ModifierArguments
SET Value = CAST(CAST(Value AS INTEGER) * 2 AS TEXT)
WHERE Name = 'Amount'
  AND ModifierId IN (SELECT ModifierId FROM UnitPromotionModifiers)
  AND Value GLOB '[0-9]*'
  AND CAST(Value AS INTEGER) BETWEEN 1 AND 15;

-- Corps / Army combat bonuses (real Gathering Storm GlobalParameters; default 10 / 17)
UPDATE GlobalParameters SET Value = '20' WHERE Name = 'COMBAT_CORPS_STRENGTH_MODIFIER';
UPDATE GlobalParameters SET Value = '35' WHERE Name = 'COMBAT_ARMY_STRENGTH_MODIFIER';
