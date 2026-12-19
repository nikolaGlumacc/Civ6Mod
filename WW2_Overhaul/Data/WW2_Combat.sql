-- Stronger wars: more damage to districts, stronger navy & air, adjusted healing
-- Unit production costs are NOT increased.

-- Districts take more damage when wounded
UPDATE GlobalParameters SET Value = 25 WHERE Name = 'COMBAT_WOUNDED_DISTRICT_DAMAGE_MULTIPLIER';

-- Navy stronger
UPDATE Units SET Combat = Combat + 5 WHERE Domain = 'DOMAIN_SEA' AND Combat > 0;
UPDATE Units SET RangedCombat = RangedCombat + 5 WHERE Domain = 'DOMAIN_SEA' AND RangedCombat > 0;
UPDATE Units SET Bombard = Bombard + 5 WHERE Domain = 'DOMAIN_SEA' AND Bombard > 0;

-- Air stronger
UPDATE Units SET Combat = Combat + 5 WHERE Domain = 'DOMAIN_AIR' AND Combat > 0;
UPDATE Units SET RangedCombat = RangedCombat + 8 WHERE Domain = 'DOMAIN_AIR' AND RangedCombat > 0;
UPDATE Units SET Bombard = Bombard + 8 WHERE Domain = 'DOMAIN_AIR' AND Bombard > 0;

-- Healing: slower in enemy territory (front lines and supply matter)
UPDATE GlobalParameters SET Value = 5 WHERE Name = 'COMBAT_HEAL_LAND_ENEMY';
UPDATE GlobalParameters SET Value = 10 WHERE Name = 'COMBAT_HEAL_LAND_NEUTRAL';
UPDATE GlobalParameters SET Value = 15 WHERE Name = 'COMBAT_HEAL_LAND_FRIENDLY';
