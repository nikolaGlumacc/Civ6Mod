------------------------------------------------------------------------------
-- WW2 Overhaul — Europe Theatre Map
-- Coverage (matching satellite reference):
--   West:  Portugal / Ireland / Morocco
--   East:  Western Russia (Moscow latitude), Caucasus edge, western Syria/Iraq
--   North: Norway / Finland (up to ~71°N)
--   South: Egypt / Libya / Algeria / Tunisia
--   Includes: Turkey (full), Baltic States, Balkans, Greece
--   Excludes: Americas, sub-Saharan Africa, Central Asia
-- Grid: 120 x 76, no wrap
------------------------------------------------------------------------------
include("MapEnums")
include("MapUtilities")
include("MountainsCliffs")
include("RiversLakes")
include("FeatureGenerator")
include("TerrainGenerator")
include("NaturalWonderGenerator")
include("ResourceGenerator")
include("AssignStartingPlots")

local g_iW, g_iH = 120, 76
local g_iFlags = {}

------------------------------------------------------------------------------
function GetMapInitData(MapSize)
  return { Width = g_iW, Height = g_iH, WrapX = false, WrapY = false }
end

function GetMapScriptInfo()
  local world_age, temperature, rainfall, sea_level, resources = GetCoreMapOptions()
  return {
    Name        = "LOC_MAP_WW2_EUROPE_NAME",
    Description = "LOC_MAP_WW2_EUROPE_DESCRIPTION",
    IsAdvancedMap = 0,
    IconIndex   = 1,
    SortIndex   = 5,
    CustomOptions = { world_age, temperature, rainfall, sea_level, resources },
  }
end

------------------------------------------------------------------------------
local function N(x, y)
  return x / (g_iW - 1), y / (g_iH - 1)
end

local function InEllipse(nx, ny, cx, cy, rx, ry)
  local dx = (nx - cx) / rx
  local dy = (ny - cy) / ry
  return dx * dx + dy * dy <= 1.0
end

local function InBox(nx, ny, x0, y0, x1, y1)
  return nx >= x0 and nx <= x1 and ny >= y0 and ny <= y1
end

-- North Africa band (west of Suez — Morocco → Libya → Egypt coast)
local function IsAfrica(x, y)
  local nx, ny = N(x, y)
  return ny < 0.18 and nx > 0.04 and nx < 0.76
end

-- Middle East sliver (Turkey east coast, Syria, Iraq western edge, Israel/Jordan)
local function IsMiddleEast(x, y)
  local nx, ny = N(x, y)
  -- Turkey + Levant band east of Aegean
  if InEllipse(nx, ny, 0.80, 0.30, 0.12, 0.10) then return true end
  -- Syria / Iraq / Jordan / Israel thin strip
  if InBox(nx, ny, 0.76, 0.18, 0.96, 0.32) and ny > 0.16 and ny < 0.32 then return true end
  return false
end

------------------------------------------------------------------------------
local function IsEuropeLand(x, y)
  local nx, ny = N(x, y)

  -- Hard border cutoff
  if nx < 0.01 or nx > 0.99 or ny < 0.01 or ny > 0.99 then return false end

  local land = false

  -- ===== IBERIAN PENINSULA =====
  if InEllipse(nx, ny, 0.12, 0.33, 0.11, 0.13) then land = true end   -- Spain+Portugal
  -- ===== FRANCE + BENELUX =====
  if InEllipse(nx, ny, 0.22, 0.48, 0.13, 0.16) then land = true end
  -- ===== BRITISH ISLES =====
  if InEllipse(nx, ny, 0.16, 0.62, 0.06, 0.11) then land = true end   -- Great Britain
  if InEllipse(nx, ny, 0.10, 0.60, 0.03, 0.06) then land = true end   -- Ireland
  -- ===== CENTRAL EUROPE (Germany, Poland, Czech, Austria, Hungary) =====
  if InEllipse(nx, ny, 0.38, 0.52, 0.16, 0.15) then land = true end
  -- ===== SCANDINAVIA + FINLAND =====
  if InEllipse(nx, ny, 0.32, 0.77, 0.09, 0.18) then land = true end   -- Norway
  if InEllipse(nx, ny, 0.44, 0.80, 0.07, 0.15) then land = true end   -- Sweden
  if InEllipse(nx, ny, 0.52, 0.78, 0.06, 0.14) then land = true end   -- Finland
  -- ===== DENMARK + BALTIC STATES =====
  if InEllipse(nx, ny, 0.34, 0.64, 0.035, 0.045) then land = true end -- Denmark
  if InEllipse(nx, ny, 0.50, 0.66, 0.07, 0.05) then land = true end   -- Estonia/Latvia/Lithuania
  -- ===== ITALY + SICILY + SARDINIA =====
  if InEllipse(nx, ny, 0.32, 0.32, 0.045, 0.13) then land = true end  -- Italy peninsula
  if InEllipse(nx, ny, 0.34, 0.22, 0.03,  0.055) then land = true end -- Sicily
  if InEllipse(nx, ny, 0.24, 0.27, 0.025, 0.04) then land = true end  -- Sardinia
  if InEllipse(nx, ny, 0.20, 0.29, 0.02,  0.03) then land = true end  -- Corsica
  -- ===== BALKANS + GREECE =====
  if InEllipse(nx, ny, 0.44, 0.38, 0.10, 0.12) then land = true end
  if InEllipse(nx, ny, 0.46, 0.26, 0.05, 0.08) then land = true end   -- Greece
  -- ===== EUROPEAN RUSSIA + UKRAINE + BELARUS + BALTIC COAST =====
  if InEllipse(nx, ny, 0.66, 0.60, 0.23, 0.24) then land = true end
  -- ===== TURKEY (ANATOLIA) — included per reference image =====
  if InEllipse(nx, ny, 0.74, 0.33, 0.14, 0.09) then land = true end
  -- ===== MIDDLE EAST SLIVER =====
  if IsMiddleEast(x, y) then land = true end
  -- ===== NORTH AFRICA (Morocco → Egypt coast) =====
  if InEllipse(nx, ny, 0.18, 0.09, 0.16, 0.055) then land = true end
  if InEllipse(nx, ny, 0.38, 0.08, 0.14, 0.045) then land = true end  -- Tunisia/Libya
  if InEllipse(nx, ny, 0.54, 0.09, 0.09, 0.04) then land = true end   -- Libya east
  if InEllipse(nx, ny, 0.68, 0.10, 0.08, 0.04) then land = true end   -- Egypt coast

  -- ===== SEAS (punch holes in land blobs) =====

  -- Mediterranean (broad open water between Europe, Turkey, Africa)
  if InBox(nx, ny, 0.14, 0.14, 0.74, 0.30) then
    local coast =
      InEllipse(nx, ny, 0.32, 0.32, 0.045, 0.13)   -- Italy
      or InEllipse(nx, ny, 0.34, 0.22, 0.03, 0.055) -- Sicily
      or InEllipse(nx, ny, 0.24, 0.27, 0.025, 0.04) -- Sardinia
      or InEllipse(nx, ny, 0.46, 0.26, 0.05, 0.08)  -- Greece
      or InEllipse(nx, ny, 0.12, 0.33, 0.11, 0.13)  -- Iberia south coast
      or InEllipse(nx, ny, 0.44, 0.38, 0.10, 0.12)  -- Balkans
      or InEllipse(nx, ny, 0.18, 0.09, 0.16, 0.055) -- Africa west
      or InEllipse(nx, ny, 0.38, 0.08, 0.14, 0.045) -- Africa mid
      or InEllipse(nx, ny, 0.74, 0.33, 0.14, 0.09)  -- Turkey coast
    if not coast and ny < 0.30 then land = false end
  end

  -- Adriatic
  if InBox(nx, ny, 0.36, 0.30, 0.44, 0.44) and nx > 0.37 and nx < 0.42 then
    land = false
  end

  -- North Sea
  if nx > 0.20 and nx < 0.30 and ny > 0.58 and ny < 0.72 then
    if not InEllipse(nx, ny, 0.16, 0.62, 0.06, 0.11)
       and not InEllipse(nx, ny, 0.22, 0.48, 0.13, 0.16)
       and not InEllipse(nx, ny, 0.34, 0.64, 0.035, 0.045) then
      land = false
    end
  end

  -- Baltic Sea
  if ny > 0.66 and nx > 0.38 and nx < 0.54 then
    if not InEllipse(nx, ny, 0.32, 0.77, 0.09, 0.18)
       and not InEllipse(nx, ny, 0.44, 0.80, 0.07, 0.15)
       and not InEllipse(nx, ny, 0.52, 0.78, 0.06, 0.14)
       and not InEllipse(nx, ny, 0.50, 0.66, 0.07, 0.05)
       and not InEllipse(nx, ny, 0.38, 0.52, 0.16, 0.15) then
      land = false
    end
  end

  -- Black Sea
  if InEllipse(nx, ny, 0.60, 0.40, 0.09, 0.06) then land = false end

  -- Caspian fringe (very edge of map)
  if InEllipse(nx, ny, 0.96, 0.44, 0.04, 0.07) then land = false end

  -- English Channel
  if InBox(nx, ny, 0.16, 0.54, 0.22, 0.60) then land = false end

  -- Bay of Biscay
  if InBox(nx, ny, 0.08, 0.40, 0.16, 0.52) and nx < 0.13 then land = false end

  -- Aegean
  if InEllipse(nx, ny, 0.54, 0.30, 0.06, 0.07) then land = false end

  return land
end

------------------------------------------------------------------------------
local function IsMountain(x, y)
  local nx, ny = N(x, y)
  if InEllipse(nx, ny, 0.15, 0.40, 0.08, 0.025) then return true end  -- Pyrenees
  if InEllipse(nx, ny, 0.30, 0.42, 0.10, 0.04)  then return true end  -- Alps
  if InEllipse(nx, ny, 0.48, 0.48, 0.08, 0.05)  then return true end  -- Carpathians
  if InEllipse(nx, ny, 0.42, 0.36, 0.06, 0.06)  then return true end  -- Dinaric
  if InEllipse(nx, ny, 0.30, 0.80, 0.04, 0.14)  then return true end  -- Norwegian coast
  if InEllipse(nx, ny, 0.34, 0.31, 0.02, 0.10)  then return true end  -- Apennines
  if InEllipse(nx, ny, 0.80, 0.32, 0.06, 0.06)  then return true end  -- Taurus (Turkey)
  if InEllipse(nx, ny, 0.90, 0.36, 0.05, 0.06)  then return true end  -- Pontus (Turkey east)
  -- Africa: almost flat (weak terrain)
  return false
end

local function IsHills(x, y)
  local nx, ny = N(x, y)
  if IsAfrica(x, y) then return false end
  if IsMiddleEast(x, y) then return false end
  if InEllipse(nx, ny, 0.22, 0.44, 0.08, 0.06) then return true end
  if InEllipse(nx, ny, 0.40, 0.52, 0.06, 0.05) then return true end
  if InEllipse(nx, ny, 0.14, 0.32, 0.06, 0.05) then return true end
  if InEllipse(nx, ny, 0.46, 0.32, 0.05, 0.05) then return true end
  if InEllipse(nx, ny, 0.76, 0.38, 0.05, 0.04) then return true end  -- Anatolian plateau
  return false
end

------------------------------------------------------------------------------
function GeneratePlotTypes()
  print("WW2 Europe: GeneratePlotTypes")
  local plotTypes = {}
  for y = 0, g_iH - 1 do
    for x = 0, g_iW - 1 do
      local i = y * g_iW + x
      if not IsEuropeLand(x, y) then
        plotTypes[i] = g_PLOT_TYPE_OCEAN
      elseif IsMountain(x, y) then
        plotTypes[i] = g_PLOT_TYPE_MOUNTAIN
      elseif IsHills(x, y) then
        plotTypes[i] = g_PLOT_TYPE_HILLS
      else
        plotTypes[i] = g_PLOT_TYPE_LAND
      end
    end
  end
  AreaBuilder.Recalculate()
  TerrainBuilder.ClearLandmarks()
  return plotTypes
end

------------------------------------------------------------------------------
function GenerateTerrain()
  print("WW2 Europe: GenerateTerrain")
  for y = 0, g_iH - 1 do
    for x = 0, g_iW - 1 do
      local plot = Map.GetPlot(x, y)
      if plot and not plot:IsWater() then
        local nx, ny = N(x, y)
        local isHill = plot:IsHills()
        local isMtn  = plot:IsMountain()
        local terrain

        if IsAfrica(x, y) or IsMiddleEast(x, y) then
          -- Desert / plains — resource-rich, poor defence
          terrain = (x + y) % 5 == 0 and "TERRAIN_PLAINS" or "TERRAIN_DESERT"
        elseif isMtn then
          terrain = ny > 0.55 and "TERRAIN_TUNDRA_MOUNTAIN" or "TERRAIN_GRASS_MOUNTAIN"
        elseif ny > 0.82 then
          terrain = isHill and "TERRAIN_SNOW_HILLS" or "TERRAIN_SNOW"
        elseif ny > 0.70 then
          terrain = isHill and "TERRAIN_TUNDRA_HILLS" or "TERRAIN_TUNDRA"
        elseif ny < 0.30 then
          terrain = isHill and "TERRAIN_PLAINS_HILLS" or "TERRAIN_PLAINS"
        elseif ny < 0.55 then
          terrain = isHill and "TERRAIN_GRASS_HILLS" or "TERRAIN_GRASS"
        else
          terrain = isHill and "TERRAIN_PLAINS_HILLS" or "TERRAIN_PLAINS"
        end

        local row = GameInfo.Terrains[terrain]
        if row then TerrainBuilder.SetTerrainType(plot, row.Index) end
      end
    end
  end
end

------------------------------------------------------------------------------
-- Extra resources on Africa + Middle East
local function EnrichSouthResources()
  print("WW2 Europe: enriching Africa/Middle East resources")
  local wants = {
    "RESOURCE_OIL", "RESOURCE_NITER", "RESOURCE_ALUMINUM",
    "RESOURCE_IRON", "RESOURCE_COPPER", "RESOURCE_GOLD",
    "RESOURCE_SILVER", "RESOURCE_DIAMONDS", "RESOURCE_INCENSE",
    "RESOURCE_COTTON", "RESOURCE_WINE", "RESOURCE_SUGAR",
  }
  local indices = {}
  for _, name in ipairs(wants) do
    local row = GameInfo.Resources[name]
    if row then table.insert(indices, row.Index) end
  end
  if #indices == 0 then return end

  local placed = 0
  for y = 0, g_iH - 1 do
    for x = 0, g_iW - 1 do
      if IsAfrica(x, y) or IsMiddleEast(x, y) then
        local plot = Map.GetPlot(x, y)
        if plot and not plot:IsWater() and not plot:IsMountain() then
          if ((x * 17 + y * 31) % 4) == 0 then
            local res = indices[((x + y) % #indices) + 1]
            pcall(function()
              if plot:GetResourceType() < 0 then
                ResourceBuilder.SetResourceType(plot, res, 1)
                placed = placed + 1
              end
            end)
          end
        end
      end
    end
  end
  print("[WW2 Europe] South resources placed: " .. tostring(placed))
end

------------------------------------------------------------------------------
-- TSL coordinates (grid 120x76 with the new map bounds)
-- x = 0 (west Portugal) → 119 (eastern edge ~Iraq)
-- y = 0 (south Egypt)   → 75  (north Norway)
local TSL = {
  -- Allied Powers
  CIVILIZATION_ENGLAND      = { x = 19, y = 47 },
  CIVILIZATION_SCOTLAND     = { x = 18, y = 52 },
  CIVILIZATION_FRANCE       = { x = 25, y = 37 },
  CIVILIZATION_RUSSIA       = { x = 74, y = 52 },

  -- Axis Powers
  CIVILIZATION_GERMANY      = { x = 40, y = 42 },
  CIVILIZATION_ROME         = { x = 36, y = 25 },   -- Italy
  CIVILIZATION_JAPAN        = { x = 90, y = 28 },   -- Far east placeholder (Turkey area)

  -- Other European nations
  CIVILIZATION_SPAIN        = { x = 16, y = 26 },
  CIVILIZATION_PORTUGAL     = { x = 10, y = 24 },
  CIVILIZATION_POLAND       = { x = 50, y = 44 },
  CIVILIZATION_HUNGARY      = { x = 48, y = 36 },
  CIVILIZATION_GREECE       = { x = 54, y = 21 },
  CIVILIZATION_NORWAY       = { x = 36, y = 59 },
  CIVILIZATION_SWEDEN       = { x = 44, y = 59 },
  CIVILIZATION_NETHERLANDS  = { x = 31, y = 44 },

  -- Serbia / Yugoslavia
  CIVILIZATION_SERBIA           = { x = 50, y = 31 },
  CIVILIZATION_WW2_YUGOSLAVIA   = { x = 50, y = 31 },

  -- North Africa
  CIVILIZATION_PHOENICIA    = { x = 26, y = 8 },
  CIVILIZATION_EGYPT        = { x = 72, y = 9 },
}

local function IsPassableLand(plot)
  if plot == nil then return false end
  if plot:IsWater() or plot:IsImpassable() then return false end
  local t       = plot:GetTerrainType()
  local terrain = GameInfo.Terrains[t]
  if terrain then
    local n = terrain.TerrainType
    if n == "TERRAIN_SNOW" or n == "TERRAIN_SNOW_HILLS" or n == "TERRAIN_SNOW_MOUNTAIN" then
      return false
    end
  end
  return true
end

-- FindNear: returns the closest passable land plot to (tx,ty).
local function FindNear(tx, ty)
  -- Try exact tile first
  local exact = Map.GetPlot(tx, ty)
  if IsPassableLand(exact) then return exact end
  -- Spiral outward ring by ring
  for r = 1, 15 do
    local best, bestD = nil, 99999
    for dy = -r, r do
      for dx = -r, r do
        if math.abs(dx) == r or math.abs(dy) == r then
          local x, y = tx + dx, ty + dy
          if x >= 0 and y >= 0 and x < g_iW and y < g_iH then
            local p = Map.GetPlot(x, y)
            if IsPassableLand(p) then
              local d = dx * dx + dy * dy
              if d < bestD then bestD = d; best = p end
            end
          end
        end
      end
    end
    if best then return best end
  end
  return nil
end

-- Reposition every major civ to its historical TSL after initial placement.
function WW2_RepositionPriorityCivs()
  for i = 0, PlayerManager.GetWasEverAliveCount() - 1 do
    local p = Players[i]
    if p and p:IsMajor() and p:IsAlive() then
      local cfg = PlayerConfigurations[i]
      local civ = cfg and cfg:GetCivilizationTypeName()
      local tsl = civ and TSL[civ]
      if tsl then
        local target = FindNear(tsl.x, tsl.y)
        if target then
          local tx, ty = target:GetX(), target:GetY()
          for _, unit in p:GetUnits():Members() do
            unit:SetXY(tx, ty)
          end
          -- Log if capital is in the wrong spot
          local cities = p:GetCities()
          if cities then
            local cap = cities:GetCapitalCity()
            if cap and (cap:GetX() ~= tx or cap:GetY() ~= ty) then
              print(string.format("[WW2 Europe] Capital for %s at %d,%d but TSL is %d,%d — units moved",
                civ, cap:GetX(), cap:GetY(), tx, ty))
            end
          end
          print(string.format("[WW2 Europe] TSL %s → %d,%d", civ, tx, ty))
        else
          print(string.format("[WW2 Europe] WARNING: No passable plot found for %s near %d,%d",
            civ, tsl.x, tsl.y))
        end
      end
    end
  end
end

------------------------------------------------------------------------------
function StartPlotSystem()
  print("WW2 Europe: StartPlotSystem")
  local args = {
    MIN_MAJOR_CIV_FERTILITY = 80,
    MIN_MINOR_CIV_FERTILITY = 5,
    MIN_BARBARIAN_FERTILITY  = 1,
    -- Full map height; TSL repositioning corrects all positions afterwards.
    START_MIN_Y  = 4,
    START_MAX_Y  = g_iH - 4,
    IGNORE_LANDMASS = true,
    START_CONFIG = 2,
    MIN_CITY_STATES = 0,
    MAX_CITY_STATES = 0,
  }
  AssignStartingPlots.Create(args)
  WW2_RepositionPriorityCivs()
end

------------------------------------------------------------------------------
function GenerateMap()
  print("Generating WW2 Europe Theatre (Europe + Turkey + N.Africa + Levant)")
  local gridW, gridH = Map.GetGridSize()
  g_iW, g_iH = gridW, gridH
  g_iFlags = TerrainBuilder.GetFractalFlags()

  GeneratePlotTypes()
  GenerateTerrain()

  AreaBuilder.Recalculate()
  TerrainBuilder.AnalyzeChokepoints()
  TerrainBuilder.StampContinents()

  pcall(function()
    MountainsCliffs.AddMountains({
      iW = g_iW, iH = g_iH, iFlags = g_iFlags,
      blendRidge = 5, blendFract = 5, extra = 4,
    })
  end)

  local featuregen = FeatureGenerator.Create({
    rainfall = MapConfiguration.GetValue("rainfall") or 2
  })
  featuregen:AddFeatures()

  pcall(function() NaturalWonderGenerator.Create({ numberToPlace = 4 }) end)

  AreaBuilder.Recalculate()
  TerrainBuilder.AnalyzeChokepoints()

  ResourceGenerator.Create({ resources = MapConfiguration.GetValue("resources") or 2 })
  EnrichSouthResources()

  StartPlotSystem()
  AddGoodies(g_iW, g_iH)
  print("WW2 Europe map done")
end
