local selectedPlayerID = -1

local function IsWW2Ruleset()
  return GameConfiguration.GetValue("RULESET") == "RULESET_WW2"
    and not GameConfiguration.IsAnyMultiplayer()
end

local function SetStatus(text)
  Controls.StatusLabel:SetText(text or "")
end

local function GetPlayerLabel(playerID)
  local config = PlayerConfigurations[playerID]
  if not config then return tostring(playerID) end
  local civilization = Locale.Lookup(config:GetCivilizationShortDescription())
  local leader = Locale.Lookup(config:GetLeaderName())
  return civilization .. " - " .. leader
end

local function RefreshTargets()
  Controls.TargetPulldown:ClearEntries()
  selectedPlayerID = -1
  Controls.TargetPulldown:GetButton():LocalizeAndSetText("LOC_WW2_SUBJECTS_CHOOSE")

  local localPlayerID = Game.GetLocalPlayer()
  for playerID = 0, 63 do
    local player = Players[playerID]
    if playerID ~= localPlayerID and player and player:IsMajor() and player:IsAlive() then
      local targetID = playerID
      local entry = {}
      Controls.TargetPulldown:BuildEntry("TargetEntry", entry)
      local label = GetPlayerLabel(targetID)
      entry.Button:SetText(label)
      entry.Button:RegisterCallback(Mouse.eLClick, function()
        selectedPlayerID = targetID
        Controls.TargetPulldown:GetButton():SetText(label)
        SetStatus("")
      end)
    end
  end
  Controls.TargetPulldown:CalculateInternals()
end

local function SubmitAction(action)
  if selectedPlayerID < 0 then
    SetStatus(Locale.Lookup("LOC_WW2_SUBJECTS_SELECT_TARGET"))
    return
  end
  local localPlayerID = Game.GetLocalPlayer()
  if not PlayerOperations or not PlayerOperations.EXECUTE_SCRIPT then
    SetStatus("Script operation API unavailable.")
    return
  end
  SetStatus("Sending request...")
  UI.RequestPlayerOperation(localPlayerID, PlayerOperations.EXECUTE_SCRIPT, {
    OnStart = "WW2_SubjectActionRequest",
    Action = action,
    TargetID = selectedPlayerID,
  })
end

local function OnActionResult(success, message)
  SetStatus(message)
  if success then
    RefreshTargets()
    local player = Players[Game.GetLocalPlayer()]
    local isSubject = player and player:GetProperty("WW2_IS_SUBORDINATE") == 1
    Controls.LeaveButton:SetHide(not isSubject)
  end
end

local function OnOpen()
  RefreshTargets()
  local player = Players[Game.GetLocalPlayer()]
  local masterID = player and player:GetProperty("WW2_JOINED_UNDER")
  local isSubject = player and player:GetProperty("WW2_IS_SUBORDINATE") == 1
  Controls.LeaveButton:SetHide(not isSubject)
  if isSubject and masterID ~= nil then
    SetStatus("You are a subject of " .. GetPlayerLabel(masterID) .. ".")
  else
    SetStatus("You are currently independent.")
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
  local enabled = IsWW2Ruleset()
  ContextPtr:SetHide(not enabled)
  if not enabled then return end

  Controls.Panel:SetHide(true)
  Controls.OpenButton:RegisterCallback(Mouse.eLClick, OnOpen)
  Controls.CloseButton:RegisterCallback(Mouse.eLClick, OnClose)
  Controls.JoinButton:RegisterCallback(Mouse.eLClick, function() SubmitAction("JOIN") end)
  Controls.InviteButton:RegisterCallback(Mouse.eLClick, function() SubmitAction("INVITE") end)
  Controls.LeaveButton:RegisterCallback(Mouse.eLClick, function()
    if PlayerOperations and PlayerOperations.EXECUTE_SCRIPT then
      SetStatus("Sending request...")
      UI.RequestPlayerOperation(Game.GetLocalPlayer(), PlayerOperations.EXECUTE_SCRIPT, {
        OnStart = "WW2_SubjectActionRequest",
        Action = "LEAVE",
        TargetID = -1,
      })
    end
  end)
  -- Shared bridge between Gameplay (WW2_JoinDiplomacy.lua) and UI (WW2_Subjects.lua)
  ExposedMembers.WW2_Subjects_OnResult = OnActionResult
  LuaEvents.WW2_SubjectActionResult.Add(OnActionResult)
  ContextPtr:SetInputHandler(OnInput, true)
end

Initialize()
