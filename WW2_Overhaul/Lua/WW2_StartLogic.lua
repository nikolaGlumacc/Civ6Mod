-- September 1939 scenario start.
if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local ALREADY_RAN = false
local STARTER_ARMY_PROPERTY = "WW2_STARTER_ARMY_GRANTED"
local ECONOMY_PROPERTY = "WW2_STARTING_ECONOMY_APPLIED"
local STARTING_GOLD = 500

local TECHS_EXTRA = {
  "TECH_STEAM_POWER", "TECH_SANITATION", "TECH_ECONOMICS", "TECH_RIFLING",
  "TECH_MILITARY_SCIENCE", "TECH_BALLISTICS", "TECH_STEEL", "TECH_REFINING",
  "TECH_ELECTRICITY", "TECH_RADIO", "TECH_REPLACEABLE_PARTS", "TECH_FLIGHT",
  "TECH_CHEMISTRY", "TECH_COMBUSTION",
  "TECH_ADVANCED_BALLISTICS", "TECH_COMBINED_ARMS", "TECH_SYNTHETIC_MATERIALS",
}

local CIVICS_EXTRA = {
  "CIVIC_CIVIL_ENGINEERING", "CIVIC_NATIONALISM", "CIVIC_OPERA_BALLET",
  "CIVIC_NATURAL_HISTORY", "CIVIC_URBANIZATION", "CIVIC_SCORCHED_EARTH",
  "CIVIC_COLONIALISM", "CIVIC_MOBILIZATION", "CIVIC_CONSERVATION",
  "CIVIC_MASS_MEDIA", "CIVIC_IDEOLOGY", "CIVIC_SUFFRAGE",
  "CIVIC_TOTALITARIANISM", "CIVIC_CLASS_STRUGGLE", "CIVIC_CAPITALISM",
}

local STARTING_RESEARCH_NOTIFICATION_TYPES = {}
if NotificationTypes then
  if NotificationTypes.TECH_DISCOVERED then STARTING_RESEARCH_NOTIFICATION_TYPES[NotificationTypes.TECH_DISCOVERED] = true end
  if NotificationTypes.CIVIC_DISCOVERED then STARTING_RESEARCH_NOTIFICATION_TYPES[NotificationTypes.CIVIC_DISCOVERED] = true end
  if NotificationTypes.TECH_BOOST then STARTING_RESEARCH_NOTIFICATION_TYPES[NotificationTypes.TECH_BOOST] = true end
  if NotificationTypes.CIVIC_BOOST then STARTING_RESEARCH_NOTIFICATION_TYPES[NotificationTypes.CIVIC_BOOST] = true end
end
local warnedMissingNotificationApi = false

-- Leaner army = less maintenance; still WW2 flavor
local STARTER_ARMY = {
  { unit = "UNIT_TANK", count = 2 },
  { unit = "UNIT_INFANTRY", count = 3 },
  { unit = "UNIT_ARTILLERY", count = 2 },
  { unit = "UNIT_BUILDER", count = 1 },
  { unit = "UNIT_SETTLER", count = 1 },
}

local function IsSerbianPlayer(player)
  local civilizationType = nil
  local config = PlayerConfigurations[player:GetID()]
  if config then civilizationType = config:GetCivilizationTypeName() end

  return civilizationType == "CIVILIZATION_SERBIA"
    or civilizationType == "CIVILIZATION_STR_SERBIA"
end

local function GetStarterArmy(player)
  local army = {}
  for _, entry in ipairs(STARTER_ARMY) do
    table.insert(army, {
      unit = entry.unit,
      count = entry.count,
    })
  end

  if not IsSerbianPlayer(player) then return army end
  local config = PlayerConfigurations[player:GetID()]
  local leaderType = config and config:GetLeaderTypeName()
  local uniqueUnitByLeader = {
    LEADER_TITO = "UNIT_PARTIZANI",
    LEADER_DRAZA = "UNIT_CHETNIK",
    LEADER_MILOSEVIC = "UNIT_NEVA_M",
    LEADER_DUSAN = "UNIT_ALEMANNIC_GUARD",
  }
  local uniqueUnit = leaderType and uniqueUnitByLeader[leaderType]
  if not uniqueUnit or not GameInfo.Units[uniqueUnit] then return army end

  if leaderType == "LEADER_TITO" then
    for _, entry in ipairs(army) do
      if entry.unit == "UNIT_INFANTRY" then entry.unit = uniqueUnit end
    end
  else
    for _, entry in ipairs(army) do
      if entry.unit == "UNIT_INFANTRY" then
        entry.count = entry.count - 1
        break
      end
    end
    table.insert(army, { unit = uniqueUnit, count = 1 })
  end
  return army
end

local function GrantTech(player, techType)
  local tech = GameInfo.Technologies[techType]
  if not tech then return end
  local techs = player:GetTechs()
  if techs and not techs:HasTech(tech.Index) then
    techs:SetResearchProgress(tech.Index, techs:GetResearchCost(tech.Index))
  end
end

local function GrantCivic(player, civicType)
  local civic = GameInfo.Civics[civicType]
  if not civic then return end
  local culture = player:GetCulture()
  if culture and not culture:HasCivic(civic.Index) then
    culture:SetCulturalProgress(civic.Index, culture:GetCultureCost(civic.Index))
  end
end

local function DismissStartingResearchNotifications(playerID)
  if not NotificationManager or not NotificationManager.GetList
    or not NotificationManager.Find or not NotificationManager.Dismiss then
    if not warnedMissingNotificationApi then
      print("[WW2] Notification API unavailable; starting research notifications cannot be dismissed.")
      warnedMissingNotificationApi = true
    end
    return
  end

  local notificationIDs = NotificationManager.GetList(playerID)
  if not notificationIDs then
    print(string.format("[WW2] Could not read notifications for P%d.", playerID))
    return
  end

  for _, notificationID in ipairs(notificationIDs) do
    local notification = NotificationManager.Find(playerID, notificationID)
    if notification and STARTING_RESEARCH_NOTIFICATION_TYPES[notification:GetType()] then
      NotificationManager.Dismiss(playerID, notificationID)
    end
  end
end

local function ForceGold(player)
  if not player or not player:IsAlive() then return end
  if player:GetProperty(ECONOMY_PROPERTY) == 1 then return end

  local treasury = player:GetTreasury()
  if not treasury then
    print(string.format("[WW2] Treasury unavailable for P%d; starting economy not applied.", player:GetID()))
    return
  end

  local balance = treasury:GetGoldBalance()
  if balance == nil then
    print(string.format("[WW2] Gold balance unavailable for P%d; starting economy not applied.", player:GetID()))
    return
  end
  if balance < STARTING_GOLD then
    treasury:ChangeGoldBalance(STARTING_GOLD - balance)
  end

  if not player.AttachModifierByID then
    print(string.format("[WW2] Modifier API unavailable for P%d; starting income not applied.", player:GetID()))
    return
  end

  player:AttachModifierByID("WW2_START_GOLD_PER_TURN")
  player:AttachModifierByID("WW2_CITY_GOLD")
  player:AttachModifierByID("WW2_UNIT_MAINTENANCE_DISCOUNT")
  player:SetProperty(ECONOMY_PROPERTY, 1)
end

local function CountUnitType(player, unitType)
  local n = 0
  for _, u in player:GetUnits():Members() do
    local info = GameInfo.Units[u:GetType()]
    if info and info.UnitType == unitType then n = n + 1 end
  end
  return n
end

local function GetAnchorPlot(player)
  local cities = player:GetCities()
  if cities then
    local capital = cities:GetCapitalCity()
    if capital then return Map.GetPlot(capital:GetX(), capital:GetY()) end
    for _, city in cities:Members() do return Map.GetPlot(city:GetX(), city:GetY()) end
  end
  for _, unit in player:GetUnits():Members() do return Map.GetPlot(unit:GetX(), unit:GetY()) end
  return nil
end

local function FindNearbyLandPlot(cx, cy, radius)
  for r = 0, (radius or 4) do
    for dx = -r, r do for dy = -r, r do
      if math.abs(dx) == r or math.abs(dy) == r or r == 0 then
        local p = Map.GetPlot(cx + dx, cy + dy)
        if p and not p:IsWater() and not p:IsImpassable() then
          local units = Map.GetUnitsAt(p)
          local occupied = units and units.GetCount and units:GetCount() > 0
          if not occupied then return p end
        end
      end
    end end
  end
  return Map.GetPlot(cx, cy)
end

local function FindNearbyWaterPlot(cx, cy, radius)
  for r = 1, (radius or 5) do
    for dx = -r, r do for dy = -r, r do
      if math.abs(dx) == r or math.abs(dy) == r then
        local p = Map.GetPlot(cx + dx, cy + dy)
        if p and p:IsWater() and not p:IsLake() then
          local units = Map.GetUnitsAt(p)
          local occupied = units and units.GetCount and units:GetCount() > 0
          if not occupied then return p end
        end
      end
    end end
  end
  return nil
end

local function IsNearCoast(cx, cy)
  for dx = -2, 2 do for dy = -2, 2 do
    local p = Map.GetPlot(cx + dx, cy + dy)
    if p and p:IsWater() and not p:IsLake() then return true end
  end end
  return false
end

local function SpawnUnit(playerID, unitType, x, y)
  local unitInfo = GameInfo.Units[unitType]
  if not unitInfo then return nil end
  local unit = nil
  pcall(function()
    if UnitManager and UnitManager.InitUnit then unit = UnitManager.InitUnit(playerID, unitInfo.Index, x, y) end
  end)
  if unit then return unit end
  pcall(function()
    local p = Players[playerID]
    if p and p:GetUnits() and p:GetUnits().Create then unit = p:GetUnits():Create(unitInfo.Index, x, y) end
  end)
  return unit
end

local function KillJunk(player)
  local isSerbian = IsSerbianPlayer(player)
  pcall(function()
    for _, u in player:GetUnits():Members() do
      local info = GameInfo.Units[u:GetType()]
      if info then
        local t = info.UnitType
        if t == "UNIT_SCOUT" or t == "UNIT_SKIRMISHER" or t == "UNIT_WARRIOR" or t == "UNIT_SLINGER" or t == "UNIT_RANGER" or t == "UNIT_CROSSBOWMAN" or (isSerbian and t == "UNIT_INFANTRY") then
          if UnitManager and UnitManager.Kill then UnitManager.Kill(u) else u:Kill() end
        end
      end
    end
  end)
end

local function GiveStarterArmy(player)
  if not player or not player:IsAlive() or not player:IsMajor() then return end
  if player:GetProperty(STARTER_ARMY_PROPERTY) == 1 then return end
  local playerID = player:GetID()
  local anchor = GetAnchorPlot(player)
  if not anchor then return end
  local cx, cy = anchor:GetX(), anchor:GetY()
  KillJunk(player)
  for _, entry in ipairs(GetStarterArmy(player)) do
    local have = CountUnitType(player, entry.unit)
    for i = 1, entry.count - have do
      local plot = FindNearbyLandPlot(cx, cy, 5)
      if plot then SpawnUnit(playerID, entry.unit, plot:GetX(), plot:GetY()) end
    end
  end
  if IsNearCoast(cx, cy) and CountUnitType(player, "UNIT_BATTLESHIP") == 0 then
    local water = FindNearbyWaterPlot(cx, cy, 6)
    if water then
      local navy = GameInfo.Units["UNIT_BATTLESHIP"] and "UNIT_BATTLESHIP" or "UNIT_IRONCLAD"
      SpawnUnit(playerID, navy, water:GetX(), water:GetY())
    end
  end

  local complete = true
  for _, entry in ipairs(GetStarterArmy(player)) do
    if CountUnitType(player, entry.unit) < entry.count then
      complete = false
      break
    end
  end
  if complete then player:SetProperty(STARTER_ARMY_PROPERTY, 1) end
end

local function OnStart()
  if ALREADY_RAN then return end
  ALREADY_RAN = true
  for i = 0, 63 do
    local p = Players[i]
    if p and p:IsMajor() and p:IsAlive() then
      for _, t in ipairs(TECHS_EXTRA) do GrantTech(p, t) end
      for _, c in ipairs(CIVICS_EXTRA) do GrantCivic(p, c) end
      DismissStartingResearchNotifications(p:GetID())
      ForceGold(p)
      GiveStarterArmy(p)
    end
  end
  print("[WW2] September 1939 scenario start initialized.")
end

Events.LoadScreenClose.Add(OnStart)

local function OnPlayerTurn(playerID, isFirst)
  local p = Players[playerID]
  if not p or not p:IsMajor() or not p:IsAlive() then return end
  if isFirst then DismissStartingResearchNotifications(playerID) end
  if p:GetProperty(STARTER_ARMY_PROPERTY) ~= 1 then GiveStarterArmy(p) end
end
Events.PlayerTurnActivated.Add(OnPlayerTurn)

if Events.GameCoreEventPublishComplete then
  local n = 0
  local function later()
    n = n + 1
    if n == 10 then
      for i = 0, 63 do
        local p = Players[i]
        if p and p:IsMajor() and p:IsAlive() then ForceGold(p); GiveStarterArmy(p) end
      end
      Events.GameCoreEventPublishComplete.Remove(later)
    end
  end
  Events.GameCoreEventPublishComplete.Add(later)
end

print("[WW2] Start — balanced income, 25% unit maintenance discount")
