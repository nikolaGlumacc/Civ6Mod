-- European and eastern Mediterranean starts for large YnAMP Europe maps.
-- Unrepresented countries are represented by cities assigned to nearby civs.

if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local RAN = false

-- {name, rx, ry, starting population}; coordinates are normalized map fractions.
local TERRITORY_CITIES = {
  TERRITORY_BRITAIN = {
    {"London", 0.25, 0.62, 8}, {"Birmingham", 0.24, 0.66, 5}, {"Manchester", 0.23, 0.70, 5},
    {"Liverpool", 0.21, 0.66, 4}, {"Cardiff", 0.22, 0.61, 3}, {"Belfast", 0.19, 0.68, 3},
  },
  TERRITORY_FRANCE = {
    {"Paris", 0.32, 0.54, 8}, {"Lille", 0.34, 0.59, 4}, {"Rouen", 0.29, 0.56, 4},
    {"Caen", 0.28, 0.52, 3}, {"Brest", 0.25, 0.49, 3}, {"Bordeaux", 0.29, 0.44, 4},
  },
  TERRITORY_GERMANY = {
    {"Berlin", 0.49, 0.57, 8}, {"Hamburg", 0.46, 0.62, 5}, {"Munich", 0.47, 0.47, 5},
    {"Cologne", 0.41, 0.54, 4}, {"Frankfurt", 0.44, 0.52, 4}, {"Vienna", 0.51, 0.47, 5},
    {"Prague", 0.47, 0.53, 4}, {"Bratislava", 0.52, 0.49, 3}, {"Luxembourg", 0.40, 0.52, 2},
  },
  TERRITORY_ITALY = {
    {"Rome", 0.44, 0.31, 7}, {"Milan", 0.44, 0.45, 5}, {"Naples", 0.46, 0.25, 4},
    {"Venice", 0.46, 0.44, 4}, {"Turin", 0.41, 0.44, 4}, {"Bologna", 0.45, 0.39, 3},
  },
  TERRITORY_SPAIN = {
    {"Madrid", 0.20, 0.35, 7}, {"Barcelona", 0.27, 0.39, 5}, {"Seville", 0.17, 0.29, 4},
    {"Valencia", 0.23, 0.33, 4}, {"Bilbao", 0.23, 0.43, 3}, {"Zaragoza", 0.24, 0.38, 3},
  },
  TERRITORY_PORTUGAL = {
    {"Lisbon", 0.12, 0.31, 6}, {"Porto", 0.13, 0.39, 4}, {"Coimbra", 0.12, 0.35, 3},
  },
  TERRITORY_POLAND = {
    {"Warsaw", 0.58, 0.55, 7}, {"Krakow", 0.56, 0.49, 4}, {"Gdansk", 0.57, 0.63, 4},
    {"Lodz", 0.56, 0.54, 3}, {"Poznan", 0.54, 0.57, 3}, {"Lublin", 0.62, 0.52, 3},
  },
  TERRITORY_HUNGARY = {
    {"Budapest", 0.54, 0.45, 6}, {"Debrecen", 0.58, 0.45, 3}, {"Cluj", 0.57, 0.42, 3},
    {"Timisoara", 0.53, 0.43, 3}, {"Bucharest", 0.61, 0.39, 5},
  },
  TERRITORY_SERBIA = {
    {"Belgrade", 0.55, 0.41, 7}, {"Novi Sad", 0.54, 0.45, 4}, {"Nis", 0.57, 0.37, 3},
    {"Pristina", 0.58, 0.34, 3}, {"Skopje", 0.56, 0.32, 4}, {"Podgorica", 0.53, 0.33, 3},
    {"Shkoder", 0.55, 0.30, 2},
  },
  TERRITORY_YUGOSLAVIA = {
    {"Belgrade", 0.55, 0.41, 7}, {"Zagreb", 0.50, 0.42, 5}, {"Sarajevo", 0.53, 0.39, 4},
    {"Ljubljana", 0.48, 0.44, 3}, {"Split", 0.50, 0.36, 3}, {"Dubrovnik", 0.53, 0.35, 2},
  },
  TERRITORY_GREECE = {
    {"Athens", 0.62, 0.23, 7}, {"Thessaloniki", 0.60, 0.29, 4}, {"Patras", 0.60, 0.20, 3},
    {"Ioannina", 0.58, 0.26, 3}, {"Tirana", 0.57, 0.30, 3}, {"Sofia", 0.62, 0.32, 4},
    {"Heraklion", 0.64, 0.17, 3},
  },
  TERRITORY_GAUL = {
    {"Lyon", 0.38, 0.48, 6}, {"Marseille", 0.40, 0.40, 4}, {"Dijon", 0.39, 0.53, 3},
    {"Grenoble", 0.40, 0.45, 3}, {"Toulouse", 0.34, 0.41, 4},
  },
  TERRITORY_RUSSIA = {
    {"Moscow", 0.84, 0.57, 8}, {"Leningrad", 0.75, 0.69, 6}, {"Minsk", 0.64, 0.56, 4},
    {"Riga", 0.64, 0.67, 3}, {"Tallinn", 0.66, 0.71, 3}, {"Vilnius", 0.62, 0.61, 3},
    {"Helsinki", 0.68, 0.74, 4}, {"Smolensk", 0.76, 0.57, 3}, {"Stalingrad", 0.79, 0.45, 4},
  },
  TERRITORY_SCYTHIA = {
    {"Kyiv", 0.69, 0.50, 6}, {"Odessa", 0.70, 0.44, 4}, {"Kharkiv", 0.74, 0.51, 4},
    {"Sevastopol", 0.72, 0.42, 3}, {"Dnipro", 0.72, 0.47, 3}, {"Donetsk", 0.76, 0.46, 3},
  },
  TERRITORY_NETHERLANDS = {
    {"Amsterdam", 0.39, 0.60, 6}, {"Rotterdam", 0.38, 0.57, 4}, {"Utrecht", 0.40, 0.59, 3},
    {"Brussels", 0.37, 0.54, 4}, {"Antwerp", 0.37, 0.57, 3}, {"Ghent", 0.36, 0.56, 3},
  },
  TERRITORY_BELGIUM = {
    {"Brussels", 0.37, 0.54, 5}, {"Antwerp", 0.37, 0.57, 3}, {"Ghent", 0.36, 0.56, 3},
    {"Liege", 0.39, 0.54, 3},
  },
  TERRITORY_NORWAY = {
    {"Oslo", 0.42, 0.82, 6}, {"Bergen", 0.40, 0.82, 3}, {"Trondheim", 0.42, 0.87, 3},
    {"Tromso", 0.45, 0.93, 2},
  },
  TERRITORY_SWEDEN = {
    {"Stockholm", 0.51, 0.79, 7}, {"Goteborg", 0.46, 0.73, 4}, {"Malmo", 0.48, 0.68, 3},
    {"Uppsala", 0.52, 0.82, 3}, {"Copenhagen", 0.45, 0.66, 4},
  },
  TERRITORY_SCOTLAND = {
    {"Edinburgh", 0.24, 0.76, 5}, {"Glasgow", 0.22, 0.73, 5}, {"Aberdeen", 0.26, 0.79, 3},
    {"Inverness", 0.24, 0.84, 2},
  },
  TERRITORY_FINLAND = {
    {"Helsinki", 0.68, 0.74, 5}, {"Turku", 0.65, 0.73, 3}, {"Tampere", 0.67, 0.77, 3},
    {"Oulu", 0.68, 0.84, 2},
  },
  TERRITORY_DENMARK = {
    {"Copenhagen", 0.45, 0.66, 5}, {"Aarhus", 0.43, 0.67, 3}, {"Odense", 0.44, 0.64, 2},
  },
  TERRITORY_TURKEY = {
    {"Ankara", 0.75, 0.35, 6}, {"Istanbul", 0.69, 0.36, 7}, {"Izmir", 0.67, 0.33, 4},
    {"Adana", 0.75, 0.29, 3}, {"Trabzon", 0.80, 0.37, 3}, {"Bursa", 0.70, 0.33, 3},
  },
  TERRITORY_BYZANTIUM = {
    {"Constantinople", 0.68, 0.36, 7}, {"Edirne", 0.66, 0.38, 3}, {"Thessaloniki", 0.63, 0.30, 4},
    {"Nicaea", 0.70, 0.35, 3}, {"Smyrna", 0.67, 0.32, 4},
  },
  TERRITORY_MACEDON = {
    {"Skopje", 0.59, 0.32, 5}, {"Ohrid", 0.57, 0.29, 3}, {"Bitola", 0.59, 0.28, 3},
  },
  TERRITORY_ROMANIA = {
    {"Bucharest", 0.61, 0.39, 6}, {"Iasi", 0.65, 0.43, 3}, {"Cluj", 0.57, 0.42, 3},
    {"Timisoara", 0.53, 0.43, 3}, {"Constanta", 0.66, 0.38, 3},
  },
  TERRITORY_BULGARIA = {
    {"Sofia", 0.62, 0.32, 5}, {"Plovdiv", 0.63, 0.29, 3}, {"Varna", 0.67, 0.32, 3},
    {"Burgas", 0.66, 0.29, 3},
  },
  TERRITORY_ALBANIA = {
    {"Tirana", 0.57, 0.30, 4}, {"Durres", 0.56, 0.30, 2}, {"Vlore", 0.55, 0.28, 2},
  },
  TERRITORY_AUSTRIA = {
    {"Vienna", 0.51, 0.47, 6}, {"Salzburg", 0.48, 0.46, 3}, {"Graz", 0.52, 0.44, 3},
    {"Innsbruck", 0.46, 0.45, 2},
  },
  TERRITORY_CZECHOSLOVAKIA = {
    {"Prague", 0.47, 0.53, 6}, {"Brno", 0.49, 0.51, 3}, {"Bratislava", 0.52, 0.49, 3},
    {"Kosice", 0.55, 0.50, 3},
  },
  TERRITORY_GEORGIA = {
    {"Tbilisi", 0.88, 0.40, 5}, {"Batumi", 0.84, 0.39, 3}, {"Kutaisi", 0.86, 0.42, 3},
    {"Yerevan", 0.88, 0.35, 3}, {"Baku", 0.92, 0.39, 3},
  },
  TERRITORY_EGYPT = {
    {"Cairo", 0.67, 0.10, 7}, {"Alexandria", 0.65, 0.12, 4}, {"Port Said", 0.69, 0.14, 3},
    {"Luxor", 0.69, 0.06, 3},
  },
  TERRITORY_NUBIA = {
    {"Khartoum", 0.72, 0.03, 5}, {"Omdurman", 0.73, 0.03, 3}, {"Aswan", 0.69, 0.05, 2},
  },
  TERRITORY_PHOENICIA = {
    {"Beirut", 0.76, 0.24, 5}, {"Damascus", 0.78, 0.22, 4}, {"Jerusalem", 0.76, 0.19, 4},
    {"Aleppo", 0.80, 0.27, 3}, {"Amman", 0.77, 0.17, 3},
  },
  TERRITORY_ARABIA = {
    {"Riyadh", 0.84, 0.17, 5}, {"Mecca", 0.81, 0.13, 4}, {"Medina", 0.80, 0.15, 3},
    {"Jeddah", 0.79, 0.13, 3}, {"Dammam", 0.87, 0.18, 3},
  },
  TERRITORY_PERSIA = {
    {"Tehran", 0.90, 0.28, 6}, {"Tabriz", 0.88, 0.35, 4}, {"Isfahan", 0.89, 0.23, 4},
    {"Shiraz", 0.90, 0.20, 3}, {"Mashhad", 0.94, 0.32, 3},
  },
  TERRITORY_BABYLON = {
    {"Baghdad", 0.84, 0.27, 6}, {"Mosul", 0.83, 0.32, 3}, {"Basra", 0.83, 0.20, 3},
    {"Babylon", 0.85, 0.25, 3},
  },
  TERRITORY_SUMERIA = {
    {"Ur", 0.83, 0.18, 4}, {"Uruk", 0.84, 0.20, 3}, {"Eridu", 0.82, 0.17, 2},
  },
}

local CIV_TO_TERR = {
  CIVILIZATION_GERMANY = "TERRITORY_GERMANY",
  CIVILIZATION_ENGLAND = "TERRITORY_BRITAIN",
  CIVILIZATION_SCOTLAND = "TERRITORY_SCOTLAND",
  CIVILIZATION_FRANCE = "TERRITORY_FRANCE",
  CIVILIZATION_GAUL = "TERRITORY_GAUL",
  CIVILIZATION_ROME = "TERRITORY_ITALY",
  CIVILIZATION_SPAIN = "TERRITORY_SPAIN",
  CIVILIZATION_PORTUGAL = "TERRITORY_PORTUGAL",
  CIVILIZATION_RUSSIA = "TERRITORY_RUSSIA",
  CIVILIZATION_SCYTHIA = "TERRITORY_SCYTHIA",
  CIVILIZATION_POLAND = "TERRITORY_POLAND",
  CIVILIZATION_HUNGARY = "TERRITORY_HUNGARY",
  CIVILIZATION_SERBIA = "TERRITORY_SERBIA",
  CIVILIZATION_STR_SERBIA = "TERRITORY_SERBIA",
  CIVILIZATION_WW2_YUGOSLAVIA = "TERRITORY_YUGOSLAVIA",
  CIVILIZATION_MACEDON = "TERRITORY_MACEDON",
  CIVILIZATION_GREECE = "TERRITORY_GREECE",
  CIVILIZATION_BYZANTIUM = "TERRITORY_BYZANTIUM",
  CIVILIZATION_OTTOMAN = "TERRITORY_TURKEY",
  CIVILIZATION_NETHERLANDS = "TERRITORY_NETHERLANDS",
  CIVILIZATION_NORWAY = "TERRITORY_NORWAY",
  CIVILIZATION_SWEDEN = "TERRITORY_SWEDEN",
  CIVILIZATION_GEORGIA = "TERRITORY_GEORGIA",
  CIVILIZATION_EGYPT = "TERRITORY_EGYPT",
  CIVILIZATION_NUBIA = "TERRITORY_NUBIA",
  CIVILIZATION_TURKEY = "TERRITORY_TURKEY",
  CIVILIZATION_ROMANIA = "TERRITORY_ROMANIA",
  CIVILIZATION_BULGARIA = "TERRITORY_BULGARIA",
  CIVILIZATION_ALBANIA = "TERRITORY_ALBANIA",
  CIVILIZATION_AUSTRIA = "TERRITORY_AUSTRIA",
  CIVILIZATION_CZECHOSLOVAKIA = "TERRITORY_CZECHOSLOVAKIA",
  CIVILIZATION_BELGIUM = "TERRITORY_BELGIUM",
  CIVILIZATION_DENMARK = "TERRITORY_DENMARK",
  CIVILIZATION_FINLAND = "TERRITORY_FINLAND",
  CIVILIZATION_PHOENICIA = "TERRITORY_PHOENICIA",
  CIVILIZATION_ARABIA = "TERRITORY_ARABIA",
  CIVILIZATION_PERSIA = "TERRITORY_PERSIA",
  CIVILIZATION_BABYLON = "TERRITORY_BABYLON",
  CIVILIZATION_SUMERIA = "TERRITORY_SUMERIA",
  CIVILIZATION_UKRAINE = "TERRITORY_SCYTHIA",
}

local claimed = {}

local function GridXY(rx, ry)
  local w, h = Map.GetGridSize()
  return math.max(0, math.min(w - 1, math.floor(rx * (w - 1) + 0.5))),
         math.max(0, math.min(h - 1, math.floor(ry * (h - 1) + 0.5)))
end

local function IsGood(plot)
  if not plot or plot:IsWater() or plot:IsImpassable() then return false end
  if plot:IsCity() or plot:IsOwned() then return false end
  local t = GameInfo.Terrains[plot:GetTerrainType()]
  if t and (string.find(t.TerrainType, "SNOW") or string.find(t.TerrainType, "MOUNTAIN")) then
    return false
  end
  return true
end

local function FindNear(tx, ty, radius, cities)
  local best, bestD = nil, 99999
  local w, h = Map.GetGridSize()
  for r = 0, (radius or 12) do
    for dy = -r, r do
      for dx = -r, r do
        local x, y = tx + dx, ty + dy
        if x >= 0 and y >= 0 and x < w and y < h then
          local p = Map.GetPlot(x, y)
          if IsGood(p) and cities:IsValidFoundLocation(x, y) then
            local d = dx * dx + dy * dy
            if d < bestD then bestD = d; best = p end
          end
        end
      end
    end
    if best then return best end
  end
  return nil
end

local function RenameCity(city, name)
  if not city or not name then return end
  if city.SetName then city:SetName(name) end
end

local function TryCreateCity(playerID, x, y)
  local player = Players[playerID]
  local cities = player and player:GetCities()
  if not cities or not cities.Create or not cities.IsValidFoundLocation then
    print(string.format("[WW2 Terr] Cannot create a city for P%d: city creation API is unavailable.", playerID))
    return nil
  end

  if not cities:IsValidFoundLocation(x, y) then
    print(string.format("[WW2 Terr] Invalid city location for P%d at %d,%d.", playerID, x, y))
    return nil
  end

  local city = cities:Create(x, y)
  if not city then
    print(string.format("[WW2 Terr] City creation failed for P%d at %d,%d.", playerID, x, y))
  end
  return city
end

local function SetStartingPopulation(city, population)
  if not city or not population then return end
  local current = city:GetPopulation()
  if current < population then city:ChangePopulation(population - current) end
end

local function InitializeCity(city, name, population)
  RenameCity(city, name)
  SetStartingPopulation(city, population)
end

local function CreateTerritoryCity(playerID, name, rx, ry, population, cities)
  local tx, ty = GridXY(rx, ry)
  local plot = FindNear(tx, ty, 10, cities)
  if not plot then
    print(string.format("[WW2 Terr] No valid location for %s for P%d near %d,%d.", name, playerID, tx, ty))
    return nil
  end

  local city = TryCreateCity(playerID, plot:GetX(), plot:GetY())
  if city then
    InitializeCity(city, name, population)
    print(string.format("[WW2 City] %s at %d,%d for P%d", name, city:GetX(), city:GetY(), playerID))
  end
  return city
end

local function BuildTerritory(player, terrKey)
  local list = TERRITORY_CITIES[terrKey]
  if not list then return end
  local pid = player:GetID()
  local founded = 0
  local capitalPlot = nil
  local cities = player:GetCities()
  if not cities or not cities.Create or not cities.IsValidFoundLocation then
    print(string.format("[WW2 Terr] Cannot build %s for P%d: city APIs are unavailable.", terrKey, pid))
    return
  end

  local existingCapital = cities:GetCapitalCity()
  if existingCapital then
    InitializeCity(existingCapital, list[1][1], list[1][4])
    capitalPlot = Map.GetPlot(existingCapital:GetX(), existingCapital:GetY())
    founded = 1
  end

  for index, entry in ipairs(list) do
    local name, rx, ry, population = entry[1], entry[2], entry[3], entry[4]
    if not (existingCapital and index == 1) then
      local city = CreateTerritoryCity(pid, name, rx, ry, population, cities)
      if city then
        founded = founded + 1
        if not capitalPlot then capitalPlot = Map.GetPlot(city:GetX(), city:GetY()) end
      end
    end
  end

  if capitalPlot then
    for _, u in player:GetUnits():Members() do
      pcall(function() u:SetXY(capitalPlot:GetX(), capitalPlot:GetY()) end)
    end
  end

  print(string.format("[WW2 Terr] %s → P%d (%d cities)", terrKey, pid, founded))
end

local function CivOf(p)
  local cfg = PlayerConfigurations[p:GetID()]
  return cfg and cfg:GetCivilizationTypeName()
end

local function PreferredTerritory(player)
  if player:IsHuman() then
    local sel
    pcall(function() sel = GameConfiguration.GetValue("WW2_TERRITORY") end)
    if sel and sel ~= "TERRITORY_AUTO" and TERRITORY_CITIES[sel] then return sel end
  end
  local civ = CivOf(player)
  if civ and CIV_TO_TERR[civ] then return CIV_TO_TERR[civ] end
  return nil
end

function WW2_RevealAllFog()
  if Game:GetProperty("WW2_FOG_REVEALED") == 1 then return end
  Game:SetProperty("WW2_FOG_REVEALED", 1)
  for pid = 0, 63 do
    local vis = PlayersVisibility[pid]
    if vis then
      for i = 0, Map.GetPlotCount() - 1 do
        pcall(function() vis:ChangeVisibilityCount(i, 1) end)
      end
    end
  end
end

function WW2_ApplyAllTSL()
  claimed = {}
  print("[WW2 Terr] Building predefined European cities...")
  local order = {}
  for i = 0, 63 do
    local p = Players[i]
    if p and p:IsMajor() and p:IsAlive() then table.insert(order, p) end
  end
  table.sort(order, function(a, b)
    local ah, bh = a:IsHuman() and 0 or 1, b:IsHuman() and 0 or 1
    if ah ~= bh then return ah < bh end
    return a:GetID() < b:GetID()
  end)

  for _, p in ipairs(order) do
    local terr = PreferredTerritory(p)
    local civ = CivOf(p) or "?"
    if not terr then
      print("[WW2 Terr] no mapping for " .. civ)
    elseif claimed[terr] then
      print("[WW2 Terr] " .. terr .. " already taken")
    else
      claimed[terr] = p:GetID()
      BuildTerritory(p, terr)
    end
  end
  WW2_RevealAllFog()
  print("[WW2 Terr] Done")
end

local function OnLoad()
  if RAN then return end
  RAN = true
  if Events.GameCoreEventPublishComplete then
    local n = 0
    local function once()
      n = n + 1
      if n >= 4 then
        WW2_ApplyAllTSL()
        Events.GameCoreEventPublishComplete.Remove(once)
      end
    end
    Events.GameCoreEventPublishComplete.Add(once)
  else
    WW2_ApplyAllTSL()
  end
end

Events.LoadScreenClose.Add(OnLoad)
print("[WW2 Terr] pre-settled historical city starts")
