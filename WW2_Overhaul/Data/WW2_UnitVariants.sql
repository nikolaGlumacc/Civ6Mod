-- Per-unit Light / Medium / Heavy production variants (LoadOrder 150: includes Serbia & modded units!)
-- Light  : -20% Production cost (+25% speed), +1 Movement, -8 Combat Strength (scout/flanker)
-- Medium : Default unit stats & cost
-- Heavy  : +30% Production cost (-23% speed), -1 Movement, +10 Combat Strength (assault/defense)

INSERT OR IGNORE INTO Types (Type, Kind) VALUES
('ABILITY_WW2_VARIANT_LIGHT', 'KIND_ABILITY'),
('ABILITY_WW2_VARIANT_HEAVY', 'KIND_ABILITY');

INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
('ABILITY_WW2_VARIANT_LIGHT', 'LOC_WW2_VARIANT_LIGHT_NAME', 'LOC_WW2_VARIANT_LIGHT_DESC', 1),
('ABILITY_WW2_VARIANT_HEAVY', 'LOC_WW2_VARIANT_HEAVY_NAME', 'LOC_WW2_VARIANT_HEAVY_DESC', 1);

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType) VALUES
('WW2_VAR_LIGHT_MOVE', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT'),
('WW2_VAR_LIGHT_CS',   'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH'),
('WW2_VAR_HEAVY_MOVE', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT'),
('WW2_VAR_HEAVY_CS',   'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH');

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES
('WW2_VAR_LIGHT_MOVE', 'Amount', '1'),
('WW2_VAR_LIGHT_CS',   'Amount', '-8'),
('WW2_VAR_HEAVY_MOVE', 'Amount', '-1'),
('WW2_VAR_HEAVY_CS',   'Amount', '10');

INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_WW2_VARIANT_LIGHT', 'WW2_VAR_LIGHT_MOVE'),
('ABILITY_WW2_VARIANT_LIGHT', 'WW2_VAR_LIGHT_CS'),
('ABILITY_WW2_VARIANT_HEAVY', 'WW2_VAR_HEAVY_MOVE'),
('ABILITY_WW2_VARIANT_HEAVY', 'WW2_VAR_HEAVY_CS');

-- Generate per-city per-unit-type Production modifiers for all land combat units
-- (including custom units like Partizani, Chetnik, Almanska Garda).
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'WW2_VAR_LIGHT_PROD_' || UnitType, 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'WW2_VAR_LIGHT_PROD_CANCEL_' || UnitType, 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'WW2_VAR_HEAVY_PROD_' || UnitType, 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'WW2_VAR_HEAVY_PROD_CANCEL_' || UnitType, 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

-- UnitType argument
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_LIGHT_PROD_' || UnitType, 'UnitType', UnitType
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_LIGHT_PROD_CANCEL_' || UnitType, 'UnitType', UnitType
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_HEAVY_PROD_' || UnitType, 'UnitType', UnitType
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_HEAVY_PROD_CANCEL_' || UnitType, 'UnitType', UnitType
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

-- Amount argument: Light = +25% speed (~20% cheaper), Heavy = -23% speed (~30% costlier)
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_LIGHT_PROD_' || UnitType, 'Amount', '25'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_LIGHT_PROD_CANCEL_' || UnitType, 'Amount', '-25'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_HEAVY_PROD_' || UnitType, 'Amount', '-23'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'WW2_VAR_HEAVY_PROD_CANCEL_' || UnitType, 'Amount', '23'
FROM Units WHERE Domain = 'DOMAIN_LAND' AND Combat > 0;
