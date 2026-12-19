-- Only Domination victory enabled by default
UPDATE Victories SET EnabledByDefault = 0 WHERE VictoryType != 'VICTORY_DOMINATION';
UPDATE Victories SET EnabledByDefault = 1 WHERE VictoryType = 'VICTORY_DOMINATION';
