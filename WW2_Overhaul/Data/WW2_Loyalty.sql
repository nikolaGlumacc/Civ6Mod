-- Loyalty pressure off for long WW2 wars (RF ages still work)
UPDATE GlobalParameters SET Value = 0 WHERE Name = 'CITIZEN_IDENTITY_PRESSURE_BASE';
UPDATE GlobalParameters SET Value = 0 WHERE Name = 'LOYALTY_PER_TURN_FROM_NEARBY_CITIZEN_PRESSURE_MAX_LOYALTY';
