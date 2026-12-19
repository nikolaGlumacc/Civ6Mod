------------------------------------------------------------------------------
-- WW2 Europe dense mask. FIXED 100x60.
------------------------------------------------------------------------------
include("MapEnums")
include("MapUtilities")
include("FeatureGenerator")
include("ResourceGenerator")
include("AssignStartingPlots")

local g_iW, g_iH = 100, 60

function GetMapInitData(MapSize)
  return { Width = 100, Height = 60, WrapX = false, WrapY = false }
end

function GetMapScriptInfo()
  local world_age, temperature, rainfall, sea_level, resources = GetCoreMapOptions()
  return {
    Name = "LOC_MAP_WW2_EUROPE_NAME",
    Description = "LOC_MAP_WW2_EUROPE_DESCRIPTION",
    IsAdvancedMap = 0, IconIndex = 1, SortIndex = 1,
    CustomOptions = { world_age, temperature, rainfall, sea_level, resources },
  }
end

local LAND_POLYGONS = {
  {{0.28,0.42},{0.30,0.52},{0.32,0.59},{0.36,0.65},{0.41,0.68},{0.45,0.66},{0.49,0.70},{0.53,0.67},{0.57,0.70},{0.64,0.72},{0.72,0.74},{0.81,0.73},{0.86,0.68},{0.88,0.62},{0.86,0.55},{0.82,0.50},{0.78,0.47},{0.74,0.44},{0.70,0.40},{0.67,0.37},{0.62,0.39},{0.59,0.37},{0.55,0.40},{0.51,0.39},{0.49,0.43},{0.46,0.43},{0.43,0.39},{0.39,0.40},{0.35,0.38},{0.31,0.41}},
  {{0.38,0.66},{0.38,0.74},{0.40,0.81},{0.40,0.87},{0.43,0.94},{0.46,0.99},{0.50,0.96},{0.52,0.90},{0.52,0.84},{0.55,0.79},{0.58,0.75},{0.56,0.71},{0.52,0.68},{0.48,0.69},{0.45,0.66},{0.42,0.64}},
  {{0.55,0.72},{0.56,0.83},{0.60,0.90},{0.64,0.89},{0.67,0.83},{0.66,0.77},{0.63,0.72},{0.59,0.70}},
  {{0.11,0.30},{0.13,0.40},{0.18,0.45},{0.25,0.44},{0.30,0.39},{0.29,0.32},{0.24,0.27},{0.17,0.27}},
  {{0.22,0.55},{0.24,0.57},{0.27,0.63},{0.27,0.69},{0.26,0.75},{0.27,0.79},{0.24,0.81},{0.22,0.77},{0.23,0.70},{0.22,0.65},{0.20,0.61}},
  {{0.17,0.59},{0.20,0.59},{0.21,0.65},{0.19,0.68},{0.17,0.64}},
  {{0.39,0.41},{0.44,0.42},{0.46,0.39},{0.45,0.35},{0.46,0.31},{0.49,0.27},{0.47,0.23},{0.44,0.26},{0.42,0.32},{0.40,0.37}},
  {{0.54,0.39},{0.58,0.38},{0.61,0.35},{0.62,0.31},{0.64,0.28},{0.63,0.23},{0.61,0.20},{0.59,0.24},{0.58,0.29},{0.55,0.32}},
  {{0.65,0.37},{0.72,0.40},{0.80,0.38},{0.83,0.35},{0.78,0.32},{0.72,0.34},{0.67,0.33}},
  {{0.14,0.82},{0.16,0.86},{0.19,0.85},{0.18,0.81},{0.16,0.79}},
  {{0.47,0.20},{0.49,0.21},{0.50,0.19},{0.48,0.17}},
  {{0.36,0.34},{0.38,0.36},{0.39,0.33},{0.37,0.31}},
  {{0.35,0.28},{0.37,0.31},{0.38,0.28},{0.36,0.25}},
  {{0.62,0.18},{0.65,0.19},{0.66,0.17},{0.63,0.16}},
  {{0.79,0.25},{0.82,0.26},{0.83,0.24},{0.80,0.23}},
}

local function Sample(x, y, width, height)
  local nx = x / math.max(width - 1, 1)
  local ny = y / math.max(height - 1, 1)
  for _, polygon in ipairs(LAND_POLYGONS) do
    local inside = false
    local previous = #polygon
    for current = 1, #polygon do
      local x1, y1 = polygon[current][1], polygon[current][2]
      local x2, y2 = polygon[previous][1], polygon[previous][2]
      if (y1 > ny) ~= (y2 > ny) and nx < (x2 - x1) * (ny - y1) / (y2 - y1) + x1 then
        inside = not inside
      end
      previous = current
    end
    if inside then return 1 end
  end
  return 0
end

local function ell(nx, ny, cx, cy, rx, ry)
  return ((nx - cx) / rx)^2 + ((ny - cy) / ry)^2 <= 1
end

local function IsMountain(x, y, width, height)
  local nx, ny = x / math.max(width - 1, 1), y / math.max(height - 1, 1)
  return ell(nx, ny, 0.30, 0.40, 0.05, 0.025)
      or ell(nx, ny, 0.43, 0.46, 0.07, 0.03)
      or ell(nx, ny, 0.59, 0.46, 0.05, 0.045)
      or ell(nx, ny, 0.44, 0.33, 0.02, 0.07)
      or ell(nx, ny, 0.42, 0.81, 0.025, 0.11)
      or ell(nx, ny, 0.56, 0.38, 0.04, 0.02)
end

local function IsHills(x, y, width, height)
  local nx, ny = x / math.max(width - 1, 1), y / math.max(height - 1, 1)
  return ell(nx, ny, 0.30, 0.40, 0.08, 0.05)
      or ell(nx, ny, 0.43, 0.46, 0.10, 0.06)
      or ell(nx, ny, 0.59, 0.46, 0.08, 0.07)
      or ell(nx, ny, 0.44, 0.33, 0.05, 0.09)
      or ell(nx, ny, 0.42, 0.81, 0.04, 0.13)
      or ell(nx, ny, 0.56, 0.38, 0.06, 0.04)
end

function GeneratePlotTypes()
  local width, height = Map.GetGridSize()
  g_iW, g_iH = width, height
  local plotTypes = {}

  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local index = y * width + x
      if Sample(x, y, width, height) == 0 then
        plotTypes[index] = g_PLOT_TYPE_OCEAN
      elseif IsMountain(x, y, width, height) then
        plotTypes[index] = g_PLOT_TYPE_MOUNTAIN
      elseif IsHills(x, y, width, height) then
        plotTypes[index] = g_PLOT_TYPE_HILLS
      else
        plotTypes[index] = g_PLOT_TYPE_LAND
      end
    end
  end

  return plotTypes
end

local function T(name)
  local r = GameInfo.Terrains[name]
  return r and r.Index or nil
end

function GenerateTerrain()
  local width, height = Map.GetGridSize()
  g_iW, g_iH = width, height
  local grass = T("TERRAIN_GRASS")
  local grassM = T("TERRAIN_GRASS_MOUNTAIN")
  local plains = T("TERRAIN_PLAINS")
  local desert = T("TERRAIN_DESERT")
  local tundra = T("TERRAIN_TUNDRA")
  local tundraM = T("TERRAIN_TUNDRA_MOUNTAIN")
  local snow = T("TERRAIN_SNOW")
  if not grass then error("[WW2 Europe] TERRAIN_GRASS is unavailable") end

  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local plot = Map.GetPlot(x, y)
      if plot then
        local ny = y / math.max(height - 1, 1)
        if not plot:IsWater() then
          local terrain
          if plot:IsMountain() then
            terrain = ny > 0.70 and (tundraM or grassM) or (grassM or grass)
          elseif ny < 0.14 then
            terrain = desert or plains or grass
          elseif ny > 0.88 then
            terrain = snow or tundra or grass
          elseif ny > 0.78 then
            terrain = tundra or grass
          elseif ny < 0.32 then
            terrain = plains or grass
          else
            terrain = grass
          end
          TerrainBuilder.SetTerrainType(plot, terrain)
        end
      end
    end
  end
end

function StartPlotSystem()
  AssignStartingPlots.Create({
    MIN_MAJOR_CIV_FERTILITY = 15,
    MIN_MINOR_CIV_FERTILITY = 5,
    MIN_BARBARIAN_FERTILITY = 1,
    START_MIN_Y = 2,
    START_MAX_Y = g_iH - 2,
    IGNORE_LANDMASS = true,
    START_CONFIG = 2,
    MIN_CITY_STATES = 0,
    MAX_CITY_STATES = 0,
  })
end

function GenerateMap()
  local width, height = Map.GetGridSize()
  if not width or width < 1 then
    error("[WW2 Europe] Map grid is unavailable")
  end
  g_iW, g_iH = width, height
  print("[WW2 Europe] generating " .. width .. "x" .. height)

  SetPlotTypes(GeneratePlotTypes())
  GenerateTerrain()

  local coast = T("TERRAIN_COAST")
  if coast then
    for y = 0, height - 1 do
      for x = 0, width - 1 do
        local plot = Map.GetPlot(x, y)
        if plot and plot:IsWater() then
          for dy = -1, 1 do for dx = -1, 1 do
            if not (dx == 0 and dy == 0) then
              local n = Map.GetPlot(x + dx, y + dy)
              if n and not n:IsWater() then TerrainBuilder.SetTerrainType(plot, coast) end
            end
          end end
        end
      end
    end
  end

  AreaBuilder.Recalculate()
  TerrainBuilder.AnalyzeChokepoints()
  TerrainBuilder.StampContinents()
  local featureGenerator = FeatureGenerator.Create({ rainfall = 2 })
  featureGenerator:AddFeatures()
  AreaBuilder.Recalculate()
  ResourceGenerator.Create({ resources = 2 })
  StartPlotSystem()
  print("[WW2 Europe] done")
end
