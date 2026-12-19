if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local POLICY_FACTIONS = {
  POLICY_WW2_AXIS_ALIGN = "AXIS",
  POLICY_WW2_ALLIES = "ALLIES",
  POLICY_WW2_COMINTERN = "COMINTERN",
}

local propagatingWar = false

local function GetFaction(playerID)
  local player = Players[playerID]
  if not player or not player:IsAlive() then return nil end
  local culture = player:GetCulture()
  if not culture then return nil end

  local selected
  for policyType, faction in pairs(POLICY_FACTIONS) do
    local policy = GameInfo.Policies[policyType]
    if policy and culture:HasPolicy(policy.Index) then
      if selected then
        print(string.format("[WW2 Factions] P%d has multiple faction policies; treating them as neutral.", playerID))
        return nil
      end
      selected = faction
    end
  end
  return selected
end

local function IsAtWar(playerID, otherID)
  local player = Players[playerID]
  local diplomacy = player and player:GetDiplomacy()
  return diplomacy and diplomacy:IsAtWarWith(otherID) or false
end

local function DeclareWar(attackerID, defenderID)
  if attackerID == defenderID or IsAtWar(attackerID, defenderID) then return end

  local player = Players[attackerID]
  local diplomacy = player and player:GetDiplomacy()
  if not diplomacy or not diplomacy.DeclareWar then
    print(string.format("[WW2 Factions] Cannot propagate war: P%d lacks DeclareWar.", attackerID))
    return
  end

  local ok, err = pcall(function()
    if WarTypes and WarTypes.FORMAL_WAR then
      diplomacy:DeclareWar(defenderID, WarTypes.FORMAL_WAR)
    else
      diplomacy:DeclareWar(defenderID)
    end
  end)
  if not ok then
    print(string.format("[WW2 Factions] Failed to propagate war P%d -> P%d: %s", attackerID, defenderID, tostring(err)))
  end
end

local function BringFactionIntoWar(faction, opposingPlayers)
  for playerID = 0, 63 do
    local player = Players[playerID]
    if player and player:IsAlive() and GetFaction(playerID) == faction then
      for _, opponentID in ipairs(opposingPlayers) do
        if GetFaction(opponentID) ~= faction then
          DeclareWar(playerID, opponentID)
        end
      end
    end
  end
end

local function OnPlayerTurnActivated(playerID, isFirstTime)
  if not isFirstTime or playerID < 0 or propagatingWar then return end

  propagatingWar = true
  for attackerID = 0, 63 do
    local attacker = Players[attackerID]
    local faction = attacker and attacker:IsAlive() and GetFaction(attackerID) or nil
    if faction then
      for defenderID = 0, 63 do
        local defender = Players[defenderID]
        if defenderID ~= attackerID and defender and defender:IsAlive() and IsAtWar(attackerID, defenderID) then
          BringFactionIntoWar(faction, {defenderID})
        end
      end
    end
  end
  propagatingWar = false
end

Events.PlayerTurnActivated.Add(OnPlayerTurnActivated)
print("[WW2 Factions] Axis / Allies / Comintern policy blocs loaded (war propagation checked each turn)")
