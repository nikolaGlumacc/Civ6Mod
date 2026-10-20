-- WW2 Overhaul: Frontend player registrations
-- Registers all WW2-legal civs in the Expansion2 domain
-- so they appear in the Create Game → Civ picker.
-- Serbia Pack leaders (Tito, Draza) are the WW2-era ones;
-- Milosevic is included for completeness.
-- Yugoslavia is also registered as a built-in fallback if Serbia Pack is absent.

-- ============================================================
-- Serbia (from Serbia Civ Pack) — WW2-era leaders only shown
-- ============================================================
-- Note: The Serbia Pack already registers these in Leader_Config.sql.
-- We just make sure the WW2 domain picks them up too.
-- If the Serbia Pack is not installed these rows are harmless (IGNORE).

INSERT OR IGNORE INTO Players
    (Domain, CivilizationType, CivilizationName, CivilizationIcon,
     CivilizationAbilityName, CivilizationAbilityDescription, CivilizationAbilityIcon,
     LeaderType, LeaderName, LeaderIcon,
     LeaderAbilityName, LeaderAbilityDescription, LeaderAbilityIcon)
VALUES
    -- Tito (WW2-era Partisan leader)
    ('Players:Expansion2_Players',
     'CIVILIZATION_SERBIA', 'LOC_CIVILIZATION_SERBIA_NAME', 'ICON_CIVILIZATION_SERBIA',
     'LOC_TRAIT_CIVILIZATION_SERBIA_NAME', 'LOC_TRAIT_CIVILIZATION_SERBIA_DESCRIPTION', 'ICON_CIVILIZATION_SERBIA',
     'LEADER_TITO', 'LOC_LEADER_TITO_NAME', 'ICON_LEADER_TITO',
     'LOC_TRAIT_LEADER_BROTHERHOOD_UNITY_NAME', 'LOC_TRAIT_LEADER_BROTHERHOOD_UNITY_DESCRIPTION', 'ICON_LEADER_TITO'),

    -- Draza (WW2-era Chetnik leader)
    ('Players:Expansion2_Players',
     'CIVILIZATION_SERBIA', 'LOC_CIVILIZATION_SERBIA_NAME', 'ICON_CIVILIZATION_SERBIA',
     'LOC_TRAIT_CIVILIZATION_SERBIA_NAME', 'LOC_TRAIT_CIVILIZATION_SERBIA_DESCRIPTION', 'ICON_CIVILIZATION_SERBIA',
     'LEADER_DRAZA', 'LOC_LEADER_DRAZA_NAME', 'ICON_LEADER_DRAZA',
     'LOC_TRAIT_LEADER_MOUNTAIN_FOX_NAME', 'LOC_TRAIT_LEADER_MOUNTAIN_FOX_DESCRIPTION', 'ICON_LEADER_DRAZA');

-- ============================================================
-- Yugoslavia (built-in WW2 civ — fallback when Pack absent)
-- ============================================================
INSERT OR REPLACE INTO Players
    (Domain, CivilizationType, CivilizationName, CivilizationIcon,
     CivilizationAbilityName, CivilizationAbilityDescription, CivilizationAbilityIcon,
     LeaderType, LeaderName, LeaderIcon,
     LeaderAbilityName, LeaderAbilityDescription, LeaderAbilityIcon)
VALUES
    ('Players:Expansion2_Players',
     'CIVILIZATION_WW2_YUGOSLAVIA',
     'LOC_CIVILIZATION_WW2_YUGOSLAVIA_NAME',
     'ICON_CIVILIZATION_SERBIA',
     'LOC_TRAIT_CIVILIZATION_WW2_YUGOSLAVIA_NAME',
     'LOC_TRAIT_CIVILIZATION_WW2_YUGOSLAVIA_DESCRIPTION',
     'ICON_CIVILIZATION_SERBIA',
     'LEADER_WW2_TITO',
     'LOC_LEADER_WW2_TITO_NAME',
     'ICON_LEADER_TITO',
     'LOC_TRAIT_LEADER_WW2_TITO_NAME',
     'LOC_TRAIT_LEADER_WW2_TITO_DESCRIPTION',
     'ICON_LEADER_TITO');
