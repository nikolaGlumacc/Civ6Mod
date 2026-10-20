-- WW2 Overhaul: Army Doctrine Policy Cards
-- Adds 3 mutually-exclusive SLOT_MILITARY doctrine policy cards.
-- The player equips ONE at a time in a Military slot to set their doctrine.
-- This affects ALL units globally: production cost AND combat strength.
--
--  LIGHT  DOCTRINE: -30% unit production cost  / -5  Combat Strength  (fast & cheap, weak)
--  MEDIUM DOCTRINE: no change                                          (baseline, already default)
--  HEAVY  DOCTRINE: +50% unit production cost  / +15 Combat Strength  (slow & expensive, deadly)
--
-- All three require CIVIC_MOBILIZATION (available at start via WW2 grants).
-- They occupy a SLOT_MILITARY slot so they don't compete with economic/diplomatic cards.

--------------------------------------------------------------------
-- 1. Policy types
--------------------------------------------------------------------
INSERT OR IGNORE INTO Types (Type, Kind) VALUES
  ('POLICY_WW2_DOCTRINE_LIGHT',  'KIND_POLICY'),
  ('POLICY_WW2_DOCTRINE_MEDIUM', 'KIND_POLICY'),
  ('POLICY_WW2_DOCTRINE_HEAVY',  'KIND_POLICY');

--------------------------------------------------------------------
-- 2. Policies (SLOT_MILITARY so they appear in the military slot)
--------------------------------------------------------------------
INSERT OR IGNORE INTO Policies (PolicyType, Name, Description, PrereqCivic, GovernmentSlotType) VALUES
  ('POLICY_WW2_DOCTRINE_LIGHT',
   'LOC_POLICY_WW2_DOCTRINE_LIGHT_NAME',
   'LOC_POLICY_WW2_DOCTRINE_LIGHT_DESCRIPTION',
   'CIVIC_MOBILIZATION', 'SLOT_MILITARY'),

  ('POLICY_WW2_DOCTRINE_MEDIUM',
   'LOC_POLICY_WW2_DOCTRINE_MEDIUM_NAME',
   'LOC_POLICY_WW2_DOCTRINE_MEDIUM_DESCRIPTION',
   'CIVIC_MOBILIZATION', 'SLOT_MILITARY'),

  ('POLICY_WW2_DOCTRINE_HEAVY',
   'LOC_POLICY_WW2_DOCTRINE_HEAVY_NAME',
   'LOC_POLICY_WW2_DOCTRINE_HEAVY_DESCRIPTION',
   'CIVIC_MOBILIZATION', 'SLOT_MILITARY');

--------------------------------------------------------------------
-- 3. Modifiers
-- Note: MODIFIER_PLAYER_CITIES_ADJUST_UNIT_PRODUCTION takes a % amount.
-- Negative = cheaper, positive = more expensive.
-- MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH adjusts flat CS.
--------------------------------------------------------------------
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType) VALUES
  -- Light: cheaper production
  ('WW2_DOC_LIGHT_PROD', 'MODIFIER_PLAYER_CITIES_ADJUST_UNIT_PRODUCTION'),
  -- Light: weaker units
  ('WW2_DOC_LIGHT_CS',   'MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH'),

  -- Medium: small production bonus (just slightly better than nothing so it's worth slotting)
  ('WW2_DOC_MEDIUM_PROD','MODIFIER_PLAYER_CITIES_ADJUST_UNIT_PRODUCTION'),
  -- Medium: slight CS bonus
  ('WW2_DOC_MEDIUM_CS',  'MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH'),

  -- Heavy: expensive production
  ('WW2_DOC_HEAVY_PROD', 'MODIFIER_PLAYER_CITIES_ADJUST_UNIT_PRODUCTION'),
  -- Heavy: much stronger units
  ('WW2_DOC_HEAVY_CS',   'MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH');

--------------------------------------------------------------------
-- 4. Modifier arguments
--------------------------------------------------------------------
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES
  -- Light: -30% production cost, -5 CS
  ('WW2_DOC_LIGHT_PROD', 'Amount', '-30'),
  ('WW2_DOC_LIGHT_CS',   'Amount', '-5'),

  -- Medium: +5% prod, +5 CS (small balanced bonus for committing to a doctrine)
  ('WW2_DOC_MEDIUM_PROD','Amount', '5'),
  ('WW2_DOC_MEDIUM_CS',  'Amount', '5'),

  -- Heavy: +50% production cost, +15 CS
  ('WW2_DOC_HEAVY_PROD', 'Amount', '50'),
  ('WW2_DOC_HEAVY_CS',   'Amount', '15');

--------------------------------------------------------------------
-- 5. Link modifiers to policies
--------------------------------------------------------------------
INSERT OR IGNORE INTO PolicyModifiers (PolicyType, ModifierId) VALUES
  ('POLICY_WW2_DOCTRINE_LIGHT',  'WW2_DOC_LIGHT_PROD'),
  ('POLICY_WW2_DOCTRINE_LIGHT',  'WW2_DOC_LIGHT_CS'),
  ('POLICY_WW2_DOCTRINE_MEDIUM', 'WW2_DOC_MEDIUM_PROD'),
  ('POLICY_WW2_DOCTRINE_MEDIUM', 'WW2_DOC_MEDIUM_CS'),
  ('POLICY_WW2_DOCTRINE_HEAVY',  'WW2_DOC_HEAVY_PROD'),
  ('POLICY_WW2_DOCTRINE_HEAVY',  'WW2_DOC_HEAVY_CS');
