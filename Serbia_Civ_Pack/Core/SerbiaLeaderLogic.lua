local DUSAN_LEADER = "LEADER_DUSAN"
local TITO_LEADER = "LEADER_TITO"
local CAPTURE_BONUS_PROPERTY = "SERBIA_DUSAN_CAPTURE_BONUS_APPLIED"
local TITO_COMMUNISM_STATE_PROPERTY = "SERBIA_TITO_COMMUNISM_STATE"
local warnedMissingGovernmentApi = false

local function IsDusan(playerID)
  local playerConfig = PlayerConfigurations[playerID]
  return playerConfig and playerConfig:GetLeaderTypeName() == DUSAN_LEADER
end

local function IsTito(playerID)
  local playerConfig = PlayerConfigurations[playerID]
  return playerConfig and playerConfig:GetLeaderTypeName() == TITO_LEADER
end

local function IsCommunistGovernment(player)
  local culture = player:GetCulture()
  if not culture or type(culture.GetCurrentGovernment) ~= "function" then
    if not warnedMissingGovernmentApi then
      print("[Serbia] Current government lookup is unavailable; Tito's government yield modifiers cannot update.")
      warnedMissingGovernmentApi = true
    end
    return false
  end

  local governmentID = culture:GetCurrentGovernment()
  local government = governmentID and GameInfo.Governments[governmentID]
  return government and government.GovernmentType == "GOVERNMENT_COMMUNISM" or false
end

local function AttachTitoModifiers(player, modifierIDs)
  for _, modifierID in ipairs(modifierIDs) do
    if not GameInfo.Modifiers[modifierID] then
      print(string.format("[Serbia] Missing Tito government modifier %s.", modifierID))
      return false
    end
  end

  for _, modifierID in ipairs(modifierIDs) do
    player:AttachModifierByID(modifierID)
  end
  return true
end

local function SyncTitoGovernment(playerID)
  if playerID < 0 or not IsTito(playerID) then
    return
  end

  local player = Players[playerID]
  if not player or not player:IsAlive() then
    return
  end

  local isCommunist = IsCommunistGovernment(player)
  local currentState = isCommunist and 1 or 0
  local previousState = player:GetProperty(TITO_COMMUNISM_STATE_PROPERTY)
  local modifiers
  if previousState == nil then
    if isCommunist then
      modifiers = {"TITO_COMMUNISM_PRODUCTION", "TITO_COMMUNISM_SCIENCE"}
    else
      modifiers = {"TITO_PRE_COMMUNISM_PRODUCTION", "TITO_PRE_COMMUNISM_SCIENCE"}
    end
  elseif previousState ~= currentState then
    if isCommunist then
      modifiers = {
        "TITO_PRE_COMMUNISM_PRODUCTION_CANCEL",
        "TITO_PRE_COMMUNISM_SCIENCE_CANCEL",
        "TITO_COMMUNISM_PRODUCTION",
        "TITO_COMMUNISM_SCIENCE",
      }
    else
      modifiers = {
        "TITO_COMMUNISM_PRODUCTION_CANCEL",
        "TITO_COMMUNISM_SCIENCE_CANCEL",
        "TITO_PRE_COMMUNISM_PRODUCTION",
        "TITO_PRE_COMMUNISM_SCIENCE",
      }
    end
  end

  if modifiers and not AttachTitoModifiers(player, modifiers) then return end
  player:SetProperty(TITO_COMMUNISM_STATE_PROPERTY, currentState)
end

local function GrantCapturedCityBonuses(playerID, cityID)
  local player = Players[playerID]
  local cities = player and player:GetCities()
  local city = cities and cities:FindID(cityID)
  if not city then
    print(string.format("[Serbia] Captured city %d not found for Dusan (P%d).", cityID, playerID))
    return
  end

  if city:GetProperty(CAPTURE_BONUS_PROPERTY) ~= 1 then
    city:AttachModifierByID("DUSAN_CAPTURED_CITY_CULTURE")
    city:AttachModifierByID("DUSAN_CAPTURED_CITY_LOYALTY")
    city:SetProperty(CAPTURE_BONUS_PROPERTY, 1)
  end
end

local function GrantGoldenAgeWildcardSlot(playerID, player)
  local eras = Game.GetEras()
  if not eras:HasGoldenAge(playerID) and not eras:HasHeroicGoldenAge(playerID) then
    return
  end

  local eraIndex = eras:GetCurrentEra()
  local era = GameInfo.Eras[eraIndex]
  if not era then
    print(string.format("[Serbia] Unable to resolve current era for Dusan (P%d).", playerID))
    return
  end

  -- Cap to 1 bonus Wildcard slot per era (does not stack endlessly on multi-city conquests)
  local eraProp = "SERBIA_DUSAN_GA_SLOT_" .. era.EraType
  if player:GetProperty(eraProp) == 1 then
    return
  end

  local modifierID = "DUSAN_GOLDEN_AGE_SLOT_" .. era.EraType
  if not GameInfo.Modifiers[modifierID] then
    print(string.format("[Serbia] Missing wildcard-slot modifier %s.", modifierID))
    return
  end

  player:AttachModifierByID(modifierID)
  player:SetProperty(eraProp, 1)
  print(string.format("[Serbia] Granted Dusan bonus Wildcard slot for %s (P%d).", era.EraType, playerID))
end

local function OnCityConquered(capturerID, ownerID, cityID)
  if capturerID < 0 or not IsDusan(capturerID) then
    return
  end

  local player = Players[capturerID]
  if not player or not player:IsAlive() then
    return
  end

  GrantCapturedCityBonuses(capturerID, cityID)
  GrantGoldenAgeWildcardSlot(capturerID, player)
end

GameEvents.CityConquered.Add(OnCityConquered)
Events.GovernmentChanged.Add(SyncTitoGovernment)
Events.PlayerTurnActivated.Add(SyncTitoGovernment)
print("[Serbia] Tito government yields and Dusan conquest bonuses loaded")
