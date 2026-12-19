if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local MODE_SIMPLE = "SUPPLY_SIMPLE"
local MODE_ROAD_NETWORK = "SUPPLY_ROAD_NETWORK"
local SIMPLE_RANGE = 5
local FRONTLINE_ABILITY = "ABILITY_WW2_SUPPLIED_FRONTLINE"
local FRONTLINE_PROPERTY = "WW2_SUPPLIED_FRONTLINE_ABILITY_APPLIED"
local warnedMissingAbilityApi = false

local function IsSupplyStation(plot, playerID, stationIndex)
  return stationIndex ~= nil
    and plot:GetOwner() == playerID
    and plot:GetImprovementType() == stationIndex
    and not plot:IsImprovementPillaged()
end

local function GetSupplySources(player, stationIndex)
  local sources = {}
  for _, city in player:GetCities():Members() do
    local plot = Map.GetPlot(city:GetX(), city:GetY())
    if plot then table.insert(sources, plot) end
  end

  if stationIndex then
    for plotIndex = 0, Map.GetPlotCount() - 1 do
      local plot = Map.GetPlotByIndex(plotIndex)
      if plot and IsSupplyStation(plot, player:GetID(), stationIndex) then
        table.insert(sources, plot)
      end
    end
  end
  return sources
end

local function BuildRoadSupply(playerID, sources, stationIndex)
  local connected = {}
  local queue = {}
  for _, source in ipairs(sources) do
    local index = source:GetIndex()
    if not connected[index] then
      connected[index] = true
      table.insert(queue, source)
    end
  end

  local directions = DirectionTypes.NUM_DIRECTION_TYPES
  for head = 1, #queue do
    local plot = queue[head]
    for direction = 0, directions - 1 do
      local adjacent = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
      if adjacent and adjacent:GetOwner() == playerID then
        local isCity = adjacent:IsCity()
        local isStation = IsSupplyStation(adjacent, playerID, stationIndex)
        local hasRoute = adjacent:GetRouteType() ~= -1
        local index = adjacent:GetIndex()
        if (isCity or isStation or hasRoute) and not connected[index] then
          connected[index] = true
          table.insert(queue, adjacent)
        end
      end
    end
  end

  local frontline = {}
  for plotIndex in pairs(connected) do
    frontline[plotIndex] = true
    local plot = Map.GetPlotByIndex(plotIndex)
    for direction = 0, directions - 1 do
      local adjacent = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
      if adjacent and adjacent:GetOwner() == playerID then
        frontline[adjacent:GetIndex()] = true
      end
    end
  end
  return frontline
end

local function IsAtWar(playerID)
  local player = Players[playerID]
  local diplomacy = player and player:GetDiplomacy()
  if not diplomacy then return false end

  for otherID = 0, 63 do
    local other = Players[otherID]
    if otherID ~= playerID and other and other:IsAlive() and diplomacy:IsAtWarWith(otherID) then
      return true
    end
  end
  return false
end

local function IsLandCombatUnit(unit)
  local info = GameInfo.Units[unit:GetType()]
  return info and info.Domain == "DOMAIN_LAND" and (info.Combat or 0) > 0
end

local function IsSupplied(plot, mode, sources, suppliedPlots, playerID)
  if mode == MODE_ROAD_NETWORK then
    return suppliedPlots[plot:GetIndex()] == true
  end

  for _, source in ipairs(sources) do
    if Map.GetPlotDistance(plot:GetIndex(), source:GetIndex()) <= SIMPLE_RANGE then
      return true
    end
  end
  return false
end

local function SetFrontlineBonus(unit, active)
  local wasActive = unit:GetProperty(FRONTLINE_PROPERTY) == 1
  if wasActive == active then return end

  local ability = unit:GetAbility()
  if not ability or not ability.ChangeAbilityCount then
    if not warnedMissingAbilityApi then
      print("[WW2 Supply] Unit ability API unavailable; supplied-frontline combat bonus cannot update.")
      warnedMissingAbilityApi = true
    end
    return
  end

  ability:ChangeAbilityCount(FRONTLINE_ABILITY, active and 1 or -1)
  unit:SetProperty(FRONTLINE_PROPERTY, active and 1 or 0)
end

local function ClearFrontlineBonuses(player)
  for _, unit in player:GetUnits():Members() do
    if IsLandCombatUnit(unit) then SetFrontlineBonus(unit, false) end
  end
end

local function IsNearEnemyTerritory(plot, playerID, diplomacy)
  for direction = 0, DirectionTypes.NUM_DIRECTION_TYPES - 1 do
    local adjacent = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
    if adjacent then
      local ownerID = adjacent:GetOwner()
      if ownerID >= 0 and ownerID ~= playerID and diplomacy:IsAtWarWith(ownerID) then
        return true
      end
    end
  end
  return false
end

local function OnPlayerTurnActivated(playerID, isFirstTime)
  if not isFirstTime or playerID < 0 then return end

  local player = Players[playerID]
  if not player or not player:IsAlive() then return end
  local atWar = IsAtWar(playerID)

  local mode = GameConfiguration.GetValue("WW2_SUPPLY_MODE") or MODE_SIMPLE
  if mode ~= MODE_SIMPLE and mode ~= MODE_ROAD_NETWORK then
    print("[WW2 Supply] Unknown supply mode: " .. tostring(mode))
    ClearFrontlineBonuses(player)
    return
  end

  if not atWar then
    ClearFrontlineBonuses(player)
    return
  end

  local station = GameInfo.Improvements["IMPROVEMENT_WW2_SUPPLY_STATION"]
  local stationIndex = station and station.Index or nil
  local sources = GetSupplySources(player, stationIndex)
  local suppliedPlots = {}
  if mode == MODE_ROAD_NETWORK then
    suppliedPlots = BuildRoadSupply(playerID, sources, stationIndex)
  end

  local attrition = mode == MODE_ROAD_NETWORK and 70 or 60
  local unsuppliedCount = 0
  for _, unit in player:GetUnits():Members() do
    if IsLandCombatUnit(unit) then
      local plot = Map.GetPlot(unit:GetX(), unit:GetY())
      local supplied = plot and not plot:IsWater()
        and IsSupplied(plot, mode, sources, suppliedPlots, playerID)
      local frontline = supplied and IsNearEnemyTerritory(plot, playerID, player:GetDiplomacy())
      SetFrontlineBonus(unit, frontline == true)

      if plot and not plot:IsWater() and not supplied then
        unit:ChangeDamage(attrition)
        unsuppliedCount = unsuppliedCount + 1
      end
    end
  end

  if unsuppliedCount > 0 then
    print(string.format("[WW2 Supply] P%d has %d unsupplied land unit(s) taking %d damage.", playerID, unsuppliedCount, attrition))
  end
end

Events.PlayerTurnActivated.Add(OnPlayerTurnActivated)
print("[WW2 Supply] Simplified and road-network supply modes loaded")
