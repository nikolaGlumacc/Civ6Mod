-- Safe upgrades: prefer Gathering Storm units and keep anti-air units in their role.

DELETE FROM UnitUpgrades WHERE Unit IN (
  'UNIT_PARTIZANI', 'UNIT_CHETNIK', 'UNIT_ALEMANNIC_GUARD', 'UNIT_NEVA_M'
);

INSERT INTO UnitUpgrades (Unit, UpgradeUnit)
SELECT 'UNIT_PARTIZANI', 'UNIT_MECHANIZED_INFANTRY'
WHERE EXISTS (SELECT 1 FROM Units WHERE UnitType = 'UNIT_MECHANIZED_INFANTRY');

INSERT INTO UnitUpgrades (Unit, UpgradeUnit)
SELECT 'UNIT_CHETNIK', 'UNIT_INFANTRY'
WHERE EXISTS (SELECT 1 FROM Units WHERE UnitType = 'UNIT_INFANTRY');

INSERT INTO UnitUpgrades (Unit, UpgradeUnit)
SELECT 'UNIT_ALEMANNIC_GUARD',
       CASE
         WHEN EXISTS (SELECT 1 FROM Units WHERE UnitType = 'UNIT_CUIRASSIER') THEN 'UNIT_CUIRASSIER'
         ELSE 'UNIT_TANK'
       END
WHERE EXISTS (SELECT 1 FROM Units WHERE UnitType IN ('UNIT_CUIRASSIER', 'UNIT_TANK'));

-- UNIT_NEVA_M replaces UNIT_MOBILE_SAM, which is an end-of-line anti-air support unit (no upgrade).
