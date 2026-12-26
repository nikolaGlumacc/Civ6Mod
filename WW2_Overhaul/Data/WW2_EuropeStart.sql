-- WW2 Overhaul: Europe-oriented start biases + Serbia/Yugoslavia readiness
-- True pixel-perfect TSL needs YnAMP + a Europe map. Without that we:
--  1) Bias Serbia / Yugoslavia toward hills & temperate land (Balkan-like)
--  2) Prefer Continents + Large via ConfigurationUpdates (see WW2_Ruleset.xml)
--  3) Lua polar-start rescue if someone still lands on ice/snow

-- Serbia (from Serbia_Civ_Pack) — reinforce highland / temperate bias
INSERT OR IGNORE INTO StartBiasTerrains (CivilizationType, TerrainType, Tier) VALUES
('CIVILIZATION_SERBIA', 'TERRAIN_GRASS_HILLS', 1),
('CIVILIZATION_SERBIA', 'TERRAIN_PLAINS_HILLS', 1),
('CIVILIZATION_SERBIA', 'TERRAIN_GRASS', 2),
('CIVILIZATION_SERBIA', 'TERRAIN_PLAINS', 3);

-- Avoid snow/tundra starts when possible (Tier high = less preferred; game uses low Tier = stronger)
-- StartBias is "prefer"; polar avoidance is handled in Lua rescue.
