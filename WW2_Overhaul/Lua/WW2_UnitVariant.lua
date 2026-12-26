if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then
  return
end

local LIGHT_ABILITY = "ABILITY_WW2_VARIANT_LIGHT"
local HEAVY_ABILITY = "ABILITY_WW2_VARIANT_HEAVY"
local APPLIED_PROPERTY = "WW2_VARIANT_APPLIED"

local function VariantKey(unitType)
  return "WW2_VAR_CFG_" .. unitType
end

local function GetCityVariant(city, unitType)
  local variant = city:GetProperty(VariantKey(unitType))
  if variant == "LIGHT" or variant == "HEAVY" then
    return variant
  end
  return "MEDIUM"
end

local function SendResult(playerID, success, message)
  local player = Players[playerID]
  if player then
    player:SetProperty("WW2_VARIANT_LAST_MSG", message)
  end
  if ExposedMembers and type(ExposedMembers.WW2_Variant_OnResult) == "function" then
    local ok, err = pcall(ExposedMembers.WW2_Variant_OnResult, success, message)
    if not ok then
      print("[WW2 Variant] Could not update the UI status: " .. tostring(err))
    end
  end
  print("[WW2 Variant] " .. tostring(message))
end

local function CancelProductionModifier(city, activeKey)
  local variant, unitType = string.match(activeKey, "^([A-Z]+):(.+)$")
  if variant ~= "LIGHT" and variant ~= "HEAVY" then
    print("[WW2 Variant] Invalid active production modifier key: " .. tostring(activeKey))
    return false
  end

  local prefix = variant == "LIGHT" and "WW2_VAR_LIGHT_PROD_CANCEL_"
    or "WW2_VAR_HEAVY_PROD_CANCEL_"
  local cancelModifier = prefix .. unitType
  if not GameInfo.Modifiers[cancelModifier] then
    print("[WW2 Variant] Missing cancellation modifier " .. cancelModifier)
    return false
  end

  city:AttachModifierByID(cancelModifier)
  return true
end

local function GetCurrentLandUnit(city)
  local queue = city:GetBuildQueue()
  if not queue then
    return nil
  end

  local currentHash = queue:GetCurrentProductionTypeHash()
  local unitInfo = currentHash and GameInfo.Units[currentHash]
  if unitInfo and unitInfo.Domain == "DOMAIN_LAND" and (unitInfo.Combat or 0) > 0 then
    return unitInfo
  end
  return nil
end

local function SyncCityProductionModifier(city)
  local unitInfo = GetCurrentLandUnit(city)
  local desiredKey = "NONE"
  local desiredModifier = nil

  if unitInfo then
    local variant = GetCityVariant(city, unitInfo.UnitType)
    if variant == "LIGHT" or variant == "HEAVY" then
      desiredKey = variant .. ":" .. unitInfo.UnitType
      local prefix = variant == "LIGHT" and "WW2_VAR_LIGHT_PROD_"
        or "WW2_VAR_HEAVY_PROD_"
      desiredModifier = prefix .. unitInfo.UnitType
      if not GameInfo.Modifiers[desiredModifier] then
        print("[WW2 Variant] Missing production modifier " .. desiredModifier)
        return false
      end
    end
  end

  local activeKey = city:GetProperty("WW2_VAR_ACTIVE_MOD") or "NONE"
  if activeKey == desiredKey then
    return true
  end

  if activeKey ~= "NONE" and not CancelProductionModifier(city, activeKey) then
    return false
  end
  if desiredModifier then
    city:AttachModifierByID(desiredModifier)
  end
  city:SetProperty("WW2_VAR_ACTIVE_MOD", desiredKey)
  return true
end

local function ApplyVariantToUnit(unit, variant)
  if unit:GetProperty(APPLIED_PROPERTY) == 1 then
    return false
  end

  if variant == "LIGHT" or variant == "HEAVY" then
    local ability = unit:GetAbility()
    if not ability or not ability.ChangeAbilityCount then
      print("[WW2 Variant] Unit ability API unavailable for unit " .. tostring(unit:GetID()))
      return false
    end
    local abilityType = variant == "LIGHT" and LIGHT_ABILITY or HEAVY_ABILITY
    ability:ChangeAbilityCount(abilityType, 1)
  end

  unit:SetProperty("WW2_UNIT_VARIANT", variant)
  unit:SetProperty(APPLIED_PROPERTY, 1)
  return true
end

local function MarkExistingUnitsAsMedium(player)
  for _, unit in player:GetUnits():Members() do
    if unit:GetProperty(APPLIED_PROPERTY) ~= 1 then
      ApplyVariantToUnit(unit, "MEDIUM")
    end
  end
end

local function FindNewUnit(player, city, unitInfo)
  local closestUnit = nil
  local closestDistance = 2
  for _, unit in player:GetUnits():Members() do
    if unit:GetType() == unitInfo.Index and unit:GetProperty(APPLIED_PROPERTY) ~= 1 then
      local distance = Map.GetPlotDistance(unit:GetX(), unit:GetY(), city:GetX(), city:GetY())
      if distance < closestDistance then
        closestUnit = unit
        closestDistance = distance
      end
    end
  end
  return closestUnit
end

local function OnCityProductionCompleted(playerID, cityID, orderType, unitType)
  local player = Players[playerID]
  local city = player and player:GetCities():FindID(cityID)
  local unitInfo = unitType and GameInfo.Units[unitType]
  if not city or not unitInfo or unitInfo.Domain ~= "DOMAIN_LAND" or (unitInfo.Combat or 0) <= 0 then
    return
  end

  local unit = FindNewUnit(player, city, unitInfo)
  if not unit then
    print(string.format("[WW2 Variant] Could not identify the newly trained %s in %s.",
      unitInfo.UnitType, tostring(city:GetName())))
  else
    local variant = GetCityVariant(city, unitInfo.UnitType)
    if not ApplyVariantToUnit(unit, variant) then
      print(string.format("[WW2 Variant] Failed to apply %s to %s.",
        variant, unitInfo.UnitType))
    end
  end
  SyncCityProductionModifier(city)
end

local function OnCityProductionChanged(playerID, cityID)
  local player = Players[playerID]
  local city = player and player:GetCities():FindID(cityID)
  if city then
    SyncCityProductionModifier(city)
  end
end

local function OnSetUnitVariant(playerID, params)
  if type(params) ~= "table" then
    SendResult(playerID, false, "Invalid unit variant request.")
    return
  end

  local player = Players[playerID]
  if not player or not player:IsHuman() or GameConfiguration.IsAnyMultiplayer() then
    SendResult(playerID, false, "Unit variants are available in single-player WW2 games only.")
    return
  end

  local cityID = params.CityID
  local unitType = params.UnitType
  local variant = params.Variant
  local city = type(cityID) == "number" and player:GetCities():FindID(cityID) or nil
  local unitInfo = type(unitType) == "string" and GameInfo.Units[unitType] or nil
  if not city or not unitInfo or city:GetOwner() ~= playerID then
    SendResult(playerID, false, "Choose one of your cities and a valid land combat unit.")
    return
  end
  if unitInfo.Domain ~= "DOMAIN_LAND" or (unitInfo.Combat or 0) <= 0 then
    SendResult(playerID, false, "Only land combat units can use unit variants.")
    return
  end
  if variant ~= "LIGHT" and variant ~= "MEDIUM" and variant ~= "HEAVY" then
    SendResult(playerID, false, "Choose Light, Medium, or Heavy.")
    return
  end
  if variant == "HEAVY" and (unitInfo.Moves or 0) <= 1 then
    SendResult(playerID, false, "Heavy is unavailable for units with 1 or fewer base movement.")
    return
  end

  local queue = city:GetBuildQueue()
  if not queue then
    SendResult(playerID, false, "The selected city has no production queue.")
    return
  end
  if params.StartBuild and not queue:CanProduce(unitInfo.Hash, true) then
    SendResult(playerID, false, "That unit cannot currently be trained in the selected city.")
    return
  end

  local variantKey = VariantKey(unitInfo.UnitType)
  local previousVariant = city:GetProperty(variantKey) or "MEDIUM"
  city:SetProperty(variantKey, variant)
  if not SyncCityProductionModifier(city) then
    city:SetProperty(variantKey, previousVariant)
    SendResult(playerID, false, "Could not update the city's production modifier; see the Lua log.")
    return
  end

  if params.StartBuild then
    local operationParameters = {}
    operationParameters[CityOperationTypes.PARAM_UNIT_TYPE] = unitInfo.Hash
    CityManager.RequestOperation(city, CityOperationTypes.BUILD, operationParameters)
    SendResult(playerID, true, string.format("Started training %s %s.",
      variant, Locale.Lookup(unitInfo.Name)))
  else
    SendResult(playerID, true, string.format("%s in this city will train as %s.",
      Locale.Lookup(unitInfo.Name), variant))
  end
end

local function OnPlayerTurnActivated(playerID, isFirstTime)
  if not isFirstTime or playerID < 0 then
    return
  end

  local player = Players[playerID]
  if not player or not player:IsAlive() then
    return
  end

  MarkExistingUnitsAsMedium(player)
  for _, city in player:GetCities():Members() do
    SyncCityProductionModifier(city)
  end
end

GameEvents.WW2_SetUnitVariant.Add(OnSetUnitVariant)
Events.CityProductionCompleted.Add(OnCityProductionCompleted)
Events.CityProductionChanged.Add(OnCityProductionChanged)
Events.PlayerTurnActivated.Add(OnPlayerTurnActivated)

print("[WW2 Variant] Single-player Light / Medium / Heavy unit variants loaded.")
