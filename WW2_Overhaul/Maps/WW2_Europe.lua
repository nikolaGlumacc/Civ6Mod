-- Geographic Europe theatre mask sampled from Natural Earth 1:10m land polygons.
-- Natural Earth data is public domain. The mask covers longitude -16..58, latitude 30..72.
include("MapEnums")
include("MapUtilities")
include("FeatureGenerator")
include("ResourceGenerator")
include("AssignStartingPlots")

local MAP_WIDTH, MAP_HEIGHT = 106, 66
local MIN_LON, MAX_LON = -16, 58
local MIN_LAT, MAX_LAT = 30, 72

-- Each row contains zero-based inclusive x ranges; row 1 is the southern edge.
local LAND_ROWS = {
  "9-49,51-105",
  "9-47,52-63,65-105",
  "9-44,51-58,67-67,72-105",
  "10-44,52-55,73-105",
  "10-39,54-54,73-105",
  "12-38,74-105",
  "13-36,74-105",
  "14-37,69-70,74-105",
  "14-15,21-38,57-57,61-61,71-71,74-105",
  "23-37,74-105",
  "14-16,27-29,31-38,44-44,62-62,65-66,68-71,73-73,75-96,98-105",
  "10-19,42-44,54-56,62-94,100-105",
  "10-21,41-45,53-55,62-92,100-105",
  "10-22,46-46,53-55,59-59,61-92,100-105",
  "10-22,35-36,46-46,52-55,60-92,100-105",
  "10-22,35-36,46-46,52-55,60-93,100-105",
  "10-23,35-36,44-46,48-48,51-54,56-56,59-59,64-94,98-105",
  "11-24,36-36,43-46,51-66,68-75,81-92,101-105",
  "10-26,35-35,40-45,51-62,69-72,83-92,98-98,100-105",
  "10-26,35-36,39-42,50-62,82-91,98-105",
  "10-26,38-42,48-62,81-90,97-105",
  "11-11,21-32,38-41,46-63,80-90,96-105",
  "21-34,36-40,44-63,78-89,95-105",
  "21-40,44-63,71-72,76-89,96-105",
  "22-40,43-64,70-72,77-90,98-105",
  "21-66,69-72,78-92,99-105",
  "20-75,78-94,97-97,99-105",
  "19-105",
  "17-105",
  "18-18,21-105",
  "20-20,23-105",
  "15-15,25-105",
  "16-17,19-19,25-105",
  "19-24,27-105",
  "8-11,16-23,29-105",
  "10-13,17-24,30-105",
  "10-13,16-22,31-105",
  "9-13,19-22,36-105",
  "11-14,18-21,36-36,46-49,51-105",
  "11-13,16-20,35-37,44-44,53-105",
  "16-19,35-36,39-42,53-105",
  "14-17,35-38,41-46,53-105",
  "15-19,35-35,37-37,40-45,54-55,57-105",
  "15-16,40-46,49-49,58-105",
  "13-13,16-17,33-34,39-46,54-55,57-105",
  "18-18,31-36,39-48,55-55,57-105",
  "30-49,59-59,63-105",
  "30-30,32-48,51-51,56-58,64-105",
  "35-52,60-105",
  "34-52,60-105",
  "14-14,34-53,60-105",
  "37-54,60-105",
  "38-38,40-56,61-105",
  "42-58,64-83,87-105",
  "0-1,39-52,58-72,76-78,80-105",
  "0-2,41-53,59-71,80-105",
  "0-1,42-72,81-105",
  "42-70,72-80,86-105",
  "45-81,86-87,91-105",
  "44-80,86-89,93-105",
  "45-45,47-77,85-87,98-99,102-105",
  "45-45,47-47,49-74,92-94",
  "49-53,55-65,67-69",
  "56-58,60-66",
  "59-59,62-62,100-103",
  "97-102",
}

local LAND_INTERVALS = {}
for rowIndex, encoded in ipairs(LAND_ROWS) do
  local intervals = {}
  for first, last in encoded:gmatch("(%d+)%-(%d+)") do
    intervals[#intervals + 1] = { tonumber(first), tonumber(last) }
  end
  LAND_INTERVALS[rowIndex] = intervals
end

function GetMapInitData()
  return {
    Width = MAP_WIDTH,
    Height = MAP_HEIGHT,
    WrapX = false,
    WrapY = false,
  }
end

function GetMapScriptInfo()
  local worldAge, temperature, rainfall, seaLevel, resources = GetCoreMapOptions()
  return {
    Name = "LOC_MAP_WW2_EUROPE_NAME",
    Description = "LOC_MAP_WW2_EUROPE_DESCRIPTION",
    IsAdvancedMap = 0,
    IconIndex = 1,
    SortIndex = 1,
    CustomOptions = { worldAge, temperature, rainfall, seaLevel, resources },
  }
end

local function IsLand(x, y, width, height)
  local sourceX = math.floor(x * (MAP_WIDTH - 1) / math.max(width - 1, 1) + 0.5)
  local sourceY = math.floor(y * (MAP_HEIGHT - 1) / math.max(height - 1, 1) + 0.5)
  local intervals = LAND_INTERVALS[sourceY + 1]
  if not intervals then return false end
  for _, interval in ipairs(intervals) do
    if sourceX >= interval[1] and sourceX <= interval[2] then return true end
  end
  return false
end

local function GridToGeo(x, y, width, height)
  local longitude = MIN_LON + x / math.max(width - 1, 1) * (MAX_LON - MIN_LON)
  local latitude = MIN_LAT + y / math.max(height - 1, 1) * (MAX_LAT - MIN_LAT)
  return longitude, latitude
end

local function InEllipse(longitude, latitude, centerLon, centerLat, radiusLon, radiusLat)
  return ((longitude - centerLon) / radiusLon) ^ 2
       + ((latitude - centerLat) / radiusLat) ^ 2 <= 1
end

local function IsMountain(longitude, latitude)
  return InEllipse(longitude, latitude, 7, 64, 2.8, 8)
      or InEllipse(longitude, latitude, 0, 42.7, 2.2, 0.8)
      or InEllipse(longitude, latitude, 10, 46.5, 5, 1.8)
      or InEllipse(longitude, latitude, 12.5, 42, 1.6, 5.5)
      or InEllipse(longitude, latitude, 23, 47.5, 6, 3.2)
      or InEllipse(longitude, latitude, 19, 43, 4.5, 1.5)
      or InEllipse(longitude, latitude, 43.5, 42.5, 6, 2)
end

local function IsHills(longitude, latitude)
  return InEllipse(longitude, latitude, 7, 64, 5, 9)
      or InEllipse(longitude, latitude, 0, 42.7, 3.4, 1.5)
      or InEllipse(longitude, latitude, 10, 46.5, 7, 3)
      or InEllipse(longitude, latitude, 12.5, 42, 3, 7)
      or InEllipse(longitude, latitude, 23, 47.5, 8, 5)
      or InEllipse(longitude, latitude, 19, 43, 6, 3)
      or InEllipse(longitude, latitude, 43.5, 42.5, 8, 3.5)
end

function GeneratePlotTypes()
  local width, height = Map.GetGridSize()
  local plotTypes = {}

  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local index = y * width + x
      if not IsLand(x, y, width, height) then
        plotTypes[index] = g_PLOT_TYPE_OCEAN
      else
        local longitude, latitude = GridToGeo(x, y, width, height)
        if IsMountain(longitude, latitude) then
          plotTypes[index] = g_PLOT_TYPE_MOUNTAIN
        elseif IsHills(longitude, latitude) then
          plotTypes[index] = g_PLOT_TYPE_HILLS
        else
          plotTypes[index] = g_PLOT_TYPE_LAND
        end
      end
    end
  end

  return plotTypes
end

local function TerrainIndex(terrainType)
  local terrain = GameInfo.Terrains[terrainType]
  return terrain and terrain.Index or nil
end

function GenerateTerrain()
  local width, height = Map.GetGridSize()
  local grass = TerrainIndex("TERRAIN_GRASS")
  local grassMountain = TerrainIndex("TERRAIN_GRASS_MOUNTAIN") or grass
  local plains = TerrainIndex("TERRAIN_PLAINS") or grass
  local desert = TerrainIndex("TERRAIN_DESERT") or plains
  local tundra = TerrainIndex("TERRAIN_TUNDRA") or grass
  local tundraMountain = TerrainIndex("TERRAIN_TUNDRA_MOUNTAIN") or grassMountain
  local snow = TerrainIndex("TERRAIN_SNOW") or tundra
  if not grass then error("[WW2 Europe] TERRAIN_GRASS is unavailable") end

  for y = 0, height - 1 do
    for x = 0, width - 1 do
      local plot = Map.GetPlot(x, y)
      if plot and not plot:IsWater() then
        local longitude, latitude = GridToGeo(x, y, width, height)
        local terrain
        if latitude >= 68 then
          terrain = plot:IsMountain() and tundraMountain or snow
        elseif latitude >= 63 then
          terrain = plot:IsMountain() and tundraMountain or tundra
        elseif latitude < 35 or (latitude < 38 and longitude > 22) then
          terrain = desert
        elseif latitude < 44 or (latitude < 47 and longitude < -4) then
          terrain = plains
        else
          terrain = plot:IsMountain() and grassMountain or grass
        end
        TerrainBuilder.SetTerrainType(plot, terrain)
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
    START_MAX_Y = MAP_HEIGHT - 2,
    IGNORE_LANDMASS = true,
    START_CONFIG = 2,
    MIN_CITY_STATES = 0,
    MAX_CITY_STATES = 0,
  })
end

function GenerateMap()
  local width, height = Map.GetGridSize()
  if not width or width < 1 or not height or height < 1 then
    error("[WW2 Europe] Map grid is unavailable")
  end
  if width ~= MAP_WIDTH or height ~= MAP_HEIGHT then
    error(string.format("[WW2 Europe] Expected %dx%d map, got %dx%d", MAP_WIDTH, MAP_HEIGHT, width, height))
  end

  SetPlotTypes(GeneratePlotTypes())
  GenerateTerrain()
  AreaBuilder.Recalculate()
  TerrainBuilder.AnalyzeChokepoints()
  TerrainBuilder.StampContinents()
  if AddRivers then AddRivers() end

  local featureGenerator = FeatureGenerator.Create({ rainfall = 2 })
  featureGenerator:AddFeatures()
  AreaBuilder.Recalculate()
  ResourceGenerator.Create({ resources = 2 })
  StartPlotSystem()
end
