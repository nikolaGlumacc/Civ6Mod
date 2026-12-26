if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local MODE_SIMPLE = "SUPPLY_SIMPLE"
local MODE_ROAD_NETWORK = "SUPPLY_ROAD_NETWORK"
local CITY_RANGE = 5
local STATION_RANGE = 5
local DEPOT_RANGE = 9
local BORDER_BUFFER_RANGE = 2  -- tiles outside your own territory still supplied (no dmg right next to borders)

local FRONTLINE_ABILITY = "ABILITY_WW2_SUPPLIED_FRONTLINE"
local FRONTLINE_PROPERTY = "WW2_SUPPLIED_FRONTLINE_ABILITY_APPLIED"
local DEPOT_ABILITY = "ABILITY_WW2_SUPPLY_DEPOT_BUFF"
local DEPOT_PROPERTY = "WW2_SUPPLY_DEPOT_ABILITY_APPLIED"
local warnedMissingAbilityApi = false

local function IsSupplyStation(plot, playerID, stationIndex)
  return stationIndex ~= nil
    and plot:GetOwner() == playerID
    and plot:GetImprovementType() == stationIndex
    and not plot:IsImprovementPillaged()
end

local function CityHasSupplyDepot(city, depotIndex)
  if not city or not depotIndex then return false end
  local buildings = city:GetBuildings()
  return buildings and buildings:HasBuilding(depotIndex) or false
end

local function GetSupplySources(player, stationIndex, depotIndex)
  local sources = {}
  local depotSources = {}
  for _, city in player:GetCities():Members() do
    local plot = Map.GetPlot(city:GetX(), city:GetY())
    if plot then
      local hasDepot = CityHasSupplyDepot(city, depotIndex)
      local range = hasDepot and DEPOT_RANGE or CITY_RANGE
      table.insert(sources, { plot = plot, range = range, isDepot = hasDepot })
      if hasDepot then
        table.insert(depotSources, { plot = plot, range = DEPOT_RANGE })
      end
    end
  end

  if stationIndex then
    local pid = player:GetID()
    for plotIndex = 0, Map.GetPlotCount() - 1 do
      local plot = Map.GetPlotByIndex(plotIndex)
      if plot and IsSupplyStation(plot, pid, stationIndex) then
        table.insert(sources, { plot = plot, range = STATION_RANGE, isDepot = false })
      end
    end
  end
  return sources, depotSources
end

local function BuildRoadSupply(playerID, sources, stationIndex)
  local connected = {}
  local queue = {}
  for _, source in ipairs(sources) do
    local index = source.plot:GetIndex()
    if not connected[index] then
      connected[index] = true
      table.insert(queue, source.plot)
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

  -- Expand supply smoothly: all owned tiles adjacent to connected roads,
  -- plus a BORDER_BUFFER_RANGE-tile ring outside borders so units fighting
  -- right next to your territory do NOT suffer attrition (only deep pushes do!).
  local supplied = {}
  local ringQueue = {}
  for plotIndex in pairs(connected) do
    supplied[plotIndex] = true
    table.insert(ringQueue, { plot = Map.GetPlotByIndex(plotIndex), dist = 0 })
  end

  for head = 1, #ringQueue do
    local entry = ringQueue[head]
    if entry.dist < BORDER_BUFFER_RANGE then
      for direction = 0, directions - 1 do
        local adj = Map.GetAdjacentPlot(entry.plot:GetX(), entry.plot:GetY(), direction)
        if adj and not adj:IsWater() then
          local idx = adj:GetIndex()
          if not supplied[idx] then
            supplied[idx] = true
            table.insert(ringQueue, { plot = adj, dist = entry.dist + 1 })
          end
        end
      end
    end
  end

  -- Also allow units right next to ANY owned territory (border defense / shallow push)
  -- and within Supply Depot regional range to stay supplied.
  return supplied
end

local function IsNearFriendlyTerritory(plot, playerID)
  if plot:GetOwner() == playerID then return true end
  local directions = DirectionTypes.NUM_DIRECTION_TYPES
  for direction = 0, directions - 1 do
    local adj = Map.GetAdjacentPlot(plot:GetX(), plot:GetY(), direction)
    if adj and adj:GetOwner() == playerID then return true end
    if adj then
      for d2 = 0, directions - 1 do
        local adj2 = Map.GetAdjacentPlot(adj:GetX(), adj:GetY(), d2)
        if adj2 and adj2:GetOwner() == playerID then return true end
      end
    end
  end
  return false
end

local function IsInDepotRange(plot, depotSources)
  local idx = plot:GetIndex()
  for _, ds in ipairs(depotSources) do
    if Map.GetPlotDistance(idx, ds.plot:GetIndex()) <= ds.range then
      return true
    end
  end
  return false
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

local function IsSupplied(plot, mode, sources, depotSources, suppliedPlots, playerID)
  -- Inside friendly territory or within 2 tiles of friendly borders = ALWAYS supplied
  if IsNearFriendlyTerritory(plot, playerID) then return true end
  -- Inside a Supply Depot's 9-tile range = ALWAYS supplied
  if IsInDepotRange(plot, depotSources) then return true end

  if mode == MODE_ROAD_NETWORK then
    return suppliedPlots[plot:GetIndex()] == true
  end

  local idx = plot:GetIndex()
  for _, source in ipairs(sources) do
    if Map.GetPlotDistance(idx, source.plot:GetIndex()) <= source.range then
      return true
    end
  end
  return false
end

local function SetUnitAbility(unit, abilityName, propertyName, active)
  local wasActive = unit:GetProperty(propertyName) == 1
  if wasActive == active then return end

  local ability = unit:GetAbility()
  if not ability or not ability.ChangeAbilityCount then
    if not warnedMissingAbilityApi then
      print("[WW2 Supply] Unit ability API unavailable; supply combat bonuses cannot update.")
      warnedMissingAbilityApi = true
    end
    return
  end

  ability:ChangeAbilityCount(abilityName, active and 1 or -1)
  unit:SetProperty(propertyName, active and 1 or 0)
end

local function ClearSupplyBonuses(player)
  for _, unit in player:GetUnits():Members() do
    if IsLandCombatUnit(unit) then
      SetUnitAbility(unit, FRONTLINE_ABILITY, FRONTLINE_PROPERTY, false)
      SetUnitAbility(unit, DEPOT_ABILITY, DEPOT_PROPERTY, false)
    end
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

  local mode = GameConfiguration.GetValue("WW2_SUPPLY_MODE") or MODE_SIMPLE
  if mode ~= MODE_SIMPLE and mode ~= MODE_ROAD_NETWORK then
    ClearSupplyBonuses(player)
    return
  end

  local station = GameInfo.Improvements["IMPROVEMENT_WW2_SUPPLY_STATION"]
  local stationIndex = station and station.Index or nil
  local depot = GameInfo.Buildings["BUILDING_WW2_SUPPLY_DEPOT"]
  local depotIndex = depot and depot.Index or nil

  local sources, depotSources = GetSupplySources(player, stationIndex, depotIndex)
  local atWar = IsAtWar(playerID)
  local suppliedPlots = {}
  if atWar and mode == MODE_ROAD_NETWORK then
    suppliedPlots = BuildRoadSupply(playerID, sources, stationIndex)
  end

  local attrition = mode == MODE_ROAD_NETWORK and 70 or 60
  local unsuppliedCount = 0
  for _, unit in player:GetUnits():Members() do
    if IsLandCombatUnit(unit) then
      local plot = Map.GetPlot(unit:GetX(), unit:GetY())
      local inDepotRange = plot and not plot:IsWater() and IsInDepotRange(plot, depotSources)
      SetUnitAbility(unit, DEPOT_ABILITY, DEPOT_PROPERTY, inDepotRange == true)

      if atWar then
        local supplied = plot and not plot:IsWater()
          and IsSupplied(plot, mode, sources, depotSources, suppliedPlots, playerID)
        local frontline = supplied and IsNearEnemyTerritory(plot, playerID, player:GetDiplomacy())
        SetUnitAbility(unit, FRONTLINE_ABILITY, FRONTLINE_PROPERTY, frontline == true)

        if plot and not plot:IsWater() and not supplied then
          unit:ChangeDamage(attrition)
          unsuppliedCount = unsuppliedCount + 1
        end
      else
        SetUnitAbility(unit, FRONTLINE_ABILITY, FRONTLINE_PROPERTY, false)
      end
    end
  end

  if unsuppliedCount > 0 then
    print(string.format("[WW2 Supply] P%d has %d deep-unsupplied land unit(s) taking %d damage.", playerID, unsuppliedCount, attrition))
  end
end

Events.PlayerTurnActivated.Add(OnPlayerTurnActivated)
print("[WW2 Supply] Regional Supply Depot (9 tiles) + 2-tile border buffer loaded")
