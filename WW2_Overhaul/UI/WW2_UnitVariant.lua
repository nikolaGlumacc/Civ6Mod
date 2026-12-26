local selectedUnitType = nil
local selectedVariant = "MEDIUM"
local selectedCityID = -1

local VARIANTS = {
  { id = "LIGHT", name = "LOC_WW2_VARIANT_LIGHT_NAME", description = "LOC_WW2_VARIANT_LIGHT_DESC" },
  { id = "MEDIUM", name = "LOC_WW2_VARIANT_MEDIUM_NAME", description = "LOC_WW2_VARIANT_MEDIUM_DESC" },
  { id = "HEAVY", name = "LOC_WW2_VARIANT_HEAVY_NAME", description = "LOC_WW2_VARIANT_HEAVY_DESC" },
}

local function IsWW2SinglePlayer()
  return GameConfiguration.GetValue("RULESET") == "RULESET_WW2"
    and not GameConfiguration.IsAnyMultiplayer()
end

local function SetStatus(text)
  Controls.StatusLabel:SetText(text or "")
end

local function GetTargetCity()
  local localPlayerID = Game.GetLocalPlayer()
  local city = UI.GetHeadSelectedCity()
  if city and city:GetOwner() == localPlayerID then
    return city
  end

  local player = Players[localPlayerID]
  if player then
    local capital = player:GetCities():GetCapitalCity()
    if capital then
      return capital
    end
    for _, ownedCity in player:GetCities():Members() do
      return ownedCity
    end
  end
  return nil
end

local function GetVariantOption(variantID)
  for _, option in ipairs(VARIANTS) do
    if option.id == variantID then
      return option
    end
  end
  return nil
end

local function UpdateVariantSelection()
  local option = GetVariantOption(selectedVariant) or GetVariantOption("MEDIUM")
  selectedVariant = option.id
  Controls.VariantPulldown:GetButton():SetText(Locale.Lookup(option.name))
  Controls.StatsLabel:SetText(Locale.Lookup(option.description))
end

local function PopulateVariants(unitInfo, city)
  Controls.VariantPulldown:ClearEntries()
  for _, option in ipairs(VARIANTS) do
    local canUse = option.id ~= "HEAVY" or (unitInfo and (unitInfo.Moves or 0) > 1)
    if canUse then
      local entry = {}
      Controls.VariantPulldown:BuildEntry("VariantEntry", entry)
      entry.Button:SetText(Locale.Lookup(option.name))
      local variantID = option.id
      entry.Button:RegisterCallback(Mouse.eLClick, function()
        selectedVariant = variantID
        UpdateVariantSelection()
      end)
    end
  end
  Controls.VariantPulldown:CalculateInternals()

  if unitInfo and city then
    selectedVariant = city:GetProperty("WW2_VAR_CFG_" .. unitInfo.UnitType) or "MEDIUM"
    if selectedVariant == "HEAVY" and (unitInfo.Moves or 0) <= 1 then
      selectedVariant = "MEDIUM"
    end
  else
    selectedVariant = "MEDIUM"
  end
  UpdateVariantSelection()
end

local function RefreshUnits(city)
  Controls.UnitPulldown:ClearEntries()
  selectedUnitType = nil
  Controls.UnitPulldown:GetButton():LocalizeAndSetText("LOC_WW2_VARIANT_CHOOSE_UNIT")
  PopulateVariants(nil, nil)
  if not city then
    return
  end

  local queue = city:GetBuildQueue()
  for unitInfo in GameInfo.Units() do
    if unitInfo.Domain == "DOMAIN_LAND"
      and (unitInfo.Combat or 0) > 0
      and not unitInfo.MustPurchase
      and queue
      and queue:CanProduce(unitInfo.Hash, true) then
      local selectedUnitInfo = unitInfo
      local unitType = selectedUnitInfo.UnitType
      local label = Locale.Lookup(selectedUnitInfo.Name)
        .. " [" .. Locale.Lookup("LOC_WW2_VARIANT_" ..
          (city:GetProperty("WW2_VAR_CFG_" .. unitType) or "MEDIUM") .. "_NAME") .. "]"
      local entry = {}
      Controls.UnitPulldown:BuildEntry("UnitEntry", entry)
      entry.Button:SetText(label)
      entry.Button:RegisterCallback(Mouse.eLClick, function()
        selectedUnitType = selectedUnitInfo.UnitType
        Controls.UnitPulldown:GetButton():SetText(Locale.Lookup(selectedUnitInfo.Name))
        PopulateVariants(selectedUnitInfo, city)
        SetStatus(Locale.Lookup("LOC_WW2_VARIANT_SELECTED", Locale.Lookup(selectedUnitInfo.Name)))
      end)
    end
  end
  Controls.UnitPulldown:CalculateInternals()
end

local function SendVariant(startBuild)
  if selectedCityID < 0 then
    SetStatus(Locale.Lookup("LOC_WW2_VARIANT_NO_CITY"))
    return
  end
  if not selectedUnitType then
    SetStatus(Locale.Lookup("LOC_WW2_VARIANT_CHOOSE_UNIT"))
    return
  end
  if not PlayerOperations or not PlayerOperations.EXECUTE_SCRIPT then
    SetStatus(Locale.Lookup("LOC_WW2_VARIANT_OPERATION_UNAVAILABLE"))
    return
  end

  UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, {
    OnStart = "WW2_SetUnitVariant",
    CityID = selectedCityID,
    UnitType = selectedUnitType,
    Variant = selectedVariant,
    StartBuild = startBuild == true,
  })
end

local function OnResult(success, message)
  SetStatus(message)
  local city = GetTargetCity()
  if city then
    RefreshUnits(city)
  end
end

local function OnOpen()
  local city = GetTargetCity()
  if city then
    selectedCityID = city:GetID()
    Controls.CityLabel:SetText(Locale.Lookup("LOC_WW2_VARIANT_CITY",
      Locale.Lookup(city:GetName())))
    RefreshUnits(city)
    SetStatus(Locale.Lookup("LOC_WW2_VARIANT_INSTRUCTIONS"))
  else
    selectedCityID = -1
    Controls.CityLabel:SetText(Locale.Lookup("LOC_WW2_VARIANT_NO_CITY"))
    RefreshUnits(nil)
    SetStatus(Locale.Lookup("LOC_WW2_VARIANT_NO_CITY"))
  end
  Controls.Panel:SetHide(false)
end

local function OnClose()
  Controls.Panel:SetHide(true)
end

local function OnInput(inputStruct)
  if inputStruct:GetMessageType() == KeyEvents.KeyUp
    and inputStruct:GetKey() == Keys.VK_ESCAPE
    and not Controls.Panel:IsHidden() then
    OnClose()
    return true
  end
  return false
end

local function Initialize()
  local enabled = IsWW2SinglePlayer()
  ContextPtr:SetHide(not enabled)
  if not enabled then
    return
  end

  Controls.Panel:SetHide(true)
  Controls.OpenButton:RegisterCallback(Mouse.eLClick, OnOpen)
  Controls.CloseButton:RegisterCallback(Mouse.eLClick, OnClose)
  Controls.ApplyButton:RegisterCallback(Mouse.eLClick, function()
    SendVariant(false)
  end)
  Controls.TrainButton:RegisterCallback(Mouse.eLClick, function()
    SendVariant(true)
  end)
  ExposedMembers.WW2_Variant_OnResult = OnResult
  ContextPtr:SetInputHandler(OnInput, true)
end

Initialize()
