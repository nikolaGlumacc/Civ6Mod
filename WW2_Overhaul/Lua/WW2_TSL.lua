-- Historical city starts normalized to the embedded September 1939 Europe map.
-- Unrepresented countries are represented by cities assigned to nearby civs.
-- City coordinates are based on Natural Earth populated places and normalized to -16..58E, 30..72N.

if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local RAN = false

-- {name, rx, ry, starting population}; coordinates use the included map's -16..58E, 30..72N extent.
local TERRITORY_CITIES = {
  TERRITORY_BRITAIN = {
    {"London", 0.2146, 0.5120, 8}, {"Birmingham", 0.1902, 0.5352, 5}, {"Manchester", 0.1858, 0.5596, 5},
    {"Liverpool", 0.1768, 0.5576, 4}, {"Cardiff", 0.1726, 0.5119, 3}, {"Belfast", 0.1357, 0.5857, 3},
  },
  TERRITORY_FRANCE = {
    {"Paris", 0.2477, 0.4493, 8}, {"Lille", 0.2578, 0.4917, 4}, {"Rouen", 0.2308, 0.4626, 4},
    {"Caen", 0.2115, 0.4568, 3}, {"Brest", 0.1555, 0.4379, 3}, {"Bordeaux", 0.2081, 0.3536, 4},
  },
  TERRITORY_GERMANY = {
    {"Berlin", 0.3973, 0.5363, 8}, {"Hamburg", 0.3513, 0.5608, 5}, {"Munich", 0.3726, 0.4317, 5},
    {"Cologne", 0.3101, 0.4984, 4}, {"Frankfurt", 0.3334, 0.4786, 4}, {"Luxembourg", 0.2991, 0.4669, 2},
  },
  TERRITORY_ITALY = {
    {"Rome", 0.3849, 0.2833, 7}, {"Milan", 0.3406, 0.3684, 5}, {"Naples", 0.4087, 0.2581, 4},
    {"Venice", 0.3829, 0.3676, 4}, {"Turin", 0.3198, 0.3589, 4}, {"Bologna", 0.3695, 0.3452, 3},
  },
  TERRITORY_SPAIN = {
    {"Madrid", 0.1664, 0.2477, 7}, {"Barcelona", 0.2457, 0.2711, 5}, {"Seville", 0.1354, 0.1763, 4},
    {"Valencia", 0.2108, 0.2259, 4}, {"Bilbao", 0.1766, 0.3155, 3}, {"Zaragoza", 0.2042, 0.2774, 3},
  },
  TERRITORY_PORTUGAL = {
    {"Lisbon", 0.0926, 0.2077, 6}, {"Porto", 0.0997, 0.2655, 4}, {"Coimbra", 0.1025, 0.2429, 3},
  },
  TERRITORY_POLAND = {
    {"Warsaw", 0.5000, 0.5298, 7}, {"Krakow", 0.4859, 0.4777, 4}, {"Gdansk", 0.4681, 0.5800, 4},
    {"Lodz", 0.4790, 0.5185, 3}, {"Poznan", 0.4446, 0.5335, 3}, {"Lublin", 0.5213, 0.5060, 3},
  },
  TERRITORY_HUNGARY = {
    {"Budapest", 0.4741, 0.4167, 6}, {"Debrecen", 0.5085, 0.4174, 3},
    {"Pecs", 0.4626, 0.3826, 3}, {"Szeged", 0.4885, 0.3869, 3},
  },
  TERRITORY_SERBIA = {
    {"Belgrade", 0.4928, 0.3529, 7}, {"Novi Sad", 0.4845, 0.3631, 4}, {"Nis", 0.5122, 0.3174, 3},
    {"Pristina", 0.5022, 0.3016, 3}, {"Skopje", 0.5059, 0.2857, 4}, {"Podgorica", 0.4766, 0.2968, 3},
  },
  TERRITORY_YUGOSLAVIA = {
    {"Belgrade", 0.4928, 0.3529, 7}, {"Zagreb", 0.4324, 0.3762, 5}, {"Sarajevo", 0.4646, 0.3298, 4},
    {"Ljubljana", 0.4124, 0.3823, 3}, {"Split", 0.4388, 0.3219, 3}, {"Dubrovnik", 0.4607, 0.3015, 2},
  },
  TERRITORY_GREECE = {
    {"Athens", 0.5369, 0.1901, 7}, {"Thessaloniki", 0.5254, 0.2547, 4}, {"Patras", 0.5099, 0.1963, 3},
    {"Ioannina", 0.4980, 0.2302, 3}, {"Heraklion", 0.5559, 0.1271, 3},
  },
  TERRITORY_GAUL = {
    {"Lyon", 0.2815, 0.3755, 6}, {"Marseille", 0.2888, 0.3165, 4}, {"Dijon", 0.2842, 0.4126, 3},
    {"Grenoble", 0.2935, 0.3614, 3}, {"Toulouse", 0.2358, 0.3243, 4},
  },
  TERRITORY_RUSSIA = {
    {"Moscow", 0.7245, 0.6132, 8}, {"Leningrad", 0.6261, 0.7127, 6}, {"Minsk", 0.5887, 0.5691, 4},
    {"Riga", 0.5419, 0.6417, 3}, {"Tallinn", 0.5504, 0.7008, 3}, {"Vilnius", 0.5583, 0.5877, 3},
    {"Smolensk", 0.6493, 0.5901, 3}, {"Stalingrad", 0.8176, 0.4454, 4},
  },
  TERRITORY_SCYTHIA = {
    {"Kyiv", 0.6287, 0.4869, 6}, {"Odessa", 0.6312, 0.3927, 4}, {"Kharkiv", 0.7061, 0.4762, 4},
    {"Sevastopol", 0.6693, 0.3480, 3}, {"Dnipro", 0.6892, 0.4400, 3}, {"Donetsk", 0.7274, 0.4286, 3},
  },
  TERRITORY_NETHERLANDS = {
    {"Amsterdam", 0.2826, 0.5322, 6}, {"Rotterdam", 0.2767, 0.5220, 4}, {"Utrecht", 0.2854, 0.5262, 3},
  },
  TERRITORY_BELGIUM = {
    {"Brussels", 0.2747, 0.4961, 5}, {"Antwerp", 0.2757, 0.5052, 3}, {"Ghent", 0.2665, 0.5013, 3},
    {"Liege", 0.2916, 0.4912, 3},
  },
  TERRITORY_NORWAY = {
    {"Oslo", 0.3615, 0.7123, 6}, {"Bergen", 0.2882, 0.7236, 3}, {"Trondheim", 0.3570, 0.7956, 3},
    {"Tromso", 0.4729, 0.9437, 2},
  },
  TERRITORY_SWEDEN = {
    {"Stockholm", 0.4607, 0.6989, 7}, {"Goteborg", 0.3784, 0.6607, 4}, {"Malmo", 0.3923, 0.6091, 3},
    {"Uppsala", 0.4546, 0.7110, 3},
  },
  TERRITORY_SCOTLAND = {
    {"Edinburgh", 0.1727, 0.6178, 5}, {"Glasgow", 0.1587, 0.6161, 5}, {"Aberdeen", 0.1881, 0.6469, 3},
    {"Inverness", 0.1590, 0.6540, 2},
  },
  TERRITORY_FINLAND = {
    {"Helsinki", 0.5531, 0.7185, 5}, {"Turku", 0.5170, 0.7251, 3}, {"Tampere", 0.5372, 0.7500, 3},
    {"Oulu", 0.5604, 0.8333, 2},
  },
  TERRITORY_DENMARK = {
    {"Copenhagen", 0.3861, 0.6113, 5}, {"Aarhus", 0.3542, 0.6228, 3}, {"Odense", 0.3565, 0.6048, 2},
  },
  TERRITORY_TURKEY = {
    {"Ankara", 0.6603, 0.2364, 6}, {"Istanbul", 0.6082, 0.2645, 7}, {"Izmir", 0.5831, 0.2009, 4},
    {"Adana", 0.6935, 0.1666, 3}, {"Trabzon", 0.7530, 0.2614, 3}, {"Bursa", 0.6090, 0.2429, 3},
  },
  TERRITORY_BYZANTIUM = {
    {"Constantinople", 0.6078, 0.2621, 7}, {"Edirne", 0.5753, 0.2779, 3}, {"Thessaloniki", 0.5254, 0.2547, 4},
    {"Nicaea", 0.6178, 0.2483, 3}, {"Smyrna", 0.5830, 0.2006, 4},
  },
  TERRITORY_MACEDON = {
    {"Skopje", 0.5059, 0.2857, 5}, {"Ohrid", 0.4973, 0.2648, 3}, {"Bitola", 0.5046, 0.2628, 3},
  },
  TERRITORY_ROMANIA = {
    {"Bucharest", 0.5689, 0.3437, 6}, {"Iasi", 0.5889, 0.4088, 3}, {"Cluj", 0.5350, 0.3993, 3},
    {"Timisoara", 0.5030, 0.3752, 3}, {"Constanta", 0.6028, 0.3382, 3},
  },
  TERRITORY_BULGARIA = {
    {"Sofia", 0.5313, 0.3020, 5}, {"Plovdiv", 0.5507, 0.2894, 3}, {"Varna", 0.5932, 0.3147, 3},
    {"Burgas", 0.5875, 0.2980, 3},
  },
  TERRITORY_ALBANIA = {
    {"Tirana", 0.4840, 0.2697, 4}, {"Durres", 0.4790, 0.2695, 2}, {"Vlore", 0.4797, 0.2495, 2},
  },
  TERRITORY_AUSTRIA = {
    {"Vienna", 0.4374, 0.4334, 6}, {"Salzburg", 0.3924, 0.4241, 3}, {"Graz", 0.4245, 0.4066, 3},
    {"Innsbruck", 0.3704, 0.4114, 2},
  },
  TERRITORY_CZECHOSLOVAKIA = {
    {"Prague", 0.4117, 0.4782, 6}, {"Brno", 0.4407, 0.4572, 3}, {"Bratislava", 0.4475, 0.4321, 3},
    {"Kosice", 0.5034, 0.4460, 3},
  },
  TERRITORY_GEORGIA = {
    {"Tbilisi", 0.8215, 0.2792, 5}, {"Batumi", 0.7788, 0.2762, 3}, {"Kutaisi", 0.7936, 0.2917, 3},
    {"Yerevan", 0.8177, 0.2425, 3}, {"Baku", 0.8900, 0.2476, 3},
  },
  TERRITORY_EGYPT = {
    {"Cairo", 0.6385, 0.0012, 7}, {"Alexandria", 0.6209, 0.0286, 4}, {"Port Said", 0.6527, 0.0301, 3},
  },
  TERRITORY_PHOENICIA = {
    {"Beirut", 0.6961, 0.0922, 5}, {"Damascus", 0.7067, 0.0834, 4}, {"Jerusalem", 0.6920, 0.0423, 4},
    {"Aleppo", 0.7185, 0.1484, 3}, {"Amman", 0.7018, 0.0465, 3},
  },
  TERRITORY_PERSIA = {
    {"Tehran", 0.9111, 0.1351, 6}, {"Tabriz", 0.8419, 0.1926, 4}, {"Isfahan", 0.9148, 0.0643, 4},
  },
  TERRITORY_BABYLON = {
    {"Baghdad", 0.8161, 0.0795, 6}, {"Mosul", 0.7992, 0.1511, 3}, {"Basra", 0.8623, 0.0123, 3},
    {"Babylon", 0.8165, 0.0605, 3},
  },
  TERRITORY_SUMERIA = {
    {"Ur", 0.8392, 0.0229, 4}, {"Uruk", 0.8369, 0.0314, 3}, {"Eridu", 0.8358, 0.0195, 2},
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
  CIVILIZATION_MACEDON = "TERRITORY_MACEDON",
  CIVILIZATION_GREECE = "TERRITORY_GREECE",
  CIVILIZATION_BYZANTIUM = "TERRITORY_BYZANTIUM",
  CIVILIZATION_OTTOMAN = "TERRITORY_TURKEY",
  CIVILIZATION_NETHERLANDS = "TERRITORY_NETHERLANDS",
  CIVILIZATION_NORWAY = "TERRITORY_NORWAY",
  CIVILIZATION_SWEDEN = "TERRITORY_SWEDEN",
  CIVILIZATION_GEORGIA = "TERRITORY_GEORGIA",
  CIVILIZATION_EGYPT = "TERRITORY_EGYPT",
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
