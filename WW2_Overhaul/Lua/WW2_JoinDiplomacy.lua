-- Join / Leave / protect as a subject
-- Firetuner:
--   WW2_TryJoinLocal(themID)   -- you join them: keep land, no independent army
--   WW2_TryAbsorbLocal(themID) -- they join you: retain cities as a subordinate
--   WW2_TryLeaveLocal()        -- leave subordination and restore independent bonuses

if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local MASTER_PROPERTY = "WW2_JOINED_UNDER"
local SUBJECT_PROPERTY = "WW2_IS_SUBORDINATE"
local LEFT_PROPERTY = "WW2_LEFT_SUBORDINATION"
local synchronizingWars = false

local function GetCityCount(playerID)
  local p = Players[playerID]
  if not p then return 0 end
  local c = p:GetCities()
  return c and c:GetCount() or 0
end

local function GetMilitaryStrength(playerID)
  local p = Players[playerID]
  if not p then return 0 end
  local units = p:GetUnits()
  if not units then return 0 end
  local n = 0
  for _, u in units:Members() do
    local info = GameInfo.Units[u:GetType()]
    if info and (info.Combat or 0) > 0 then n = n + 1 end
  end
  return n
end

local function IsAtWar(playerID, otherID)
  local player = Players[playerID]
  local diplomacy = player and player:GetDiplomacy()
  return diplomacy and diplomacy:IsAtWarWith(otherID) or false
end

local function DeclareWar(playerID, otherID)
  if playerID == otherID or IsAtWar(playerID, otherID) then return end

  local player = Players[playerID]
  local diplomacy = player and player:GetDiplomacy()
  if not diplomacy or not diplomacy.DeclareWar then
    print(string.format("[WW2 Subjects] Cannot synchronize war: P%d lacks DeclareWar.", playerID))
    return
  end

  local ok, err = pcall(function()
    if WarTypes and WarTypes.FORMAL_WAR then
      diplomacy:DeclareWar(otherID, WarTypes.FORMAL_WAR)
    else
      diplomacy:DeclareWar(otherID)
    end
  end)
  if not ok then
    print(string.format("[WW2 Subjects] Failed to synchronize war P%d -> P%d: %s", playerID, otherID, tostring(err)))
  end
end

local function SynchronizeSubjectWars()
  if synchronizingWars then return end
  synchronizingWars = true

  for subjectID = 0, 63 do
    local subject = Players[subjectID]
    if subject and subject:IsAlive() and subject:GetProperty(SUBJECT_PROPERTY) == 1 then
      local masterID = subject:GetProperty(MASTER_PROPERTY)
      local master = type(masterID) == "number" and Players[masterID] or nil
      if master and master:IsAlive() and masterID ~= subjectID then
        for opponentID = 0, 63 do
          local opponent = Players[opponentID]
          if opponentID ~= subjectID and opponentID ~= masterID and opponent and opponent:IsAlive() then
            local masterAtWar = IsAtWar(masterID, opponentID)
            local subjectAtWar = IsAtWar(subjectID, opponentID)
            if masterAtWar and not subjectAtWar then
              DeclareWar(subjectID, opponentID)
            elseif subjectAtWar and not masterAtWar then
              DeclareWar(masterID, opponentID)
            end
          end
        end
      end
    end
  end

  synchronizingWars = false
end

local function GetRelationshipScore(fromID, toID)
  local p = Players[fromID]
  if not p then return 0 end
  local dip = p:GetDiplomacy()
  if not dip then return 0 end
  if dip.IsAtWarWith and dip:IsAtWarWith(toID) then return -100 end
  local score = 0
  pcall(function()
    if dip.HasAllied and dip:HasAllied(toID) then score = score + 50 end
  end)
  pcall(function()
    if dip.HasDeclaredFriendship and dip:HasDeclaredFriendship(toID) then score = score + 30 end
  end)
  return score
end

local function Power(id)
  return GetCityCount(id) + GetMilitaryStrength(id)
end

function WW2_CanJoinThem(youID, themID)
  if youID == themID then return false, "Same player" end
  local target = Players[themID]
  if not target or not target:IsAlive() then return false, "Target dead" end
  if target:GetProperty(MASTER_PROPERTY) == youID then return false, "They are already your subject" end
  local rel = GetRelationshipScore(themID, youID)
  if rel <= -50 then return false, "Hostile / at war" end
  if Power(themID) < Power(youID) * 0.55 then return false, "They are much weaker" end
  return true, "OK"
end

function WW2_CanTheyJoinYou(youID, themID)
  if youID == themID then return false, "Same player" end
  local target = Players[themID]
  if not target or not target:IsAlive() then return false, "Target dead" end
  if target:GetProperty(SUBJECT_PROPERTY) == 1 then return false, "They are already a subject" end
  local rel = GetRelationshipScore(themID, youID)
  local youStronger = Power(youID) > Power(themID) * 1.35
  if rel > 25 or youStronger then return true, "OK" end
  if rel <= -50 then return false, "Hostile" end
  return false, "Not friendly / not strong enough"
end

local function ApplySubordinate(playerID, masterID)
  local p = Players[playerID]
  if not p then return end
  if p:GetProperty(SUBJECT_PROPERTY) ~= 1 then
    p:AttachModifierByID("WW2_JOIN_NO_UNITS")
    p:AttachModifierByID("WW2_JOIN_BUILD_PROD")
    p:AttachModifierByID("WW2_JOIN_CS_DEF")
  end
  p:SetProperty(MASTER_PROPERTY, masterID)
  p:SetProperty(SUBJECT_PROPERTY, 1)
  p:SetProperty(LEFT_PROPERTY, 0)
end

function WW2_DoJoinThem(youID, themID)
  local ok, reason = WW2_CanJoinThem(youID, themID)
  if not ok then
    print("[WW2] Cannot join them: " .. tostring(reason))
    return false
  end
  ApplySubordinate(youID, themID)
  print("[WW2] Player " .. youID .. " JOINS " .. themID .. " (keep land, no independent army)")
  return true
end

function WW2_DoTheyJoinYou(youID, themID)
  local ok, reason = WW2_CanTheyJoinYou(youID, themID)
  if not ok then
    print("[WW2] They will not join you: " .. tostring(reason))
    return false
  end
  ApplySubordinate(themID, youID)
  print("[WW2] Player " .. themID .. " joined P" .. youID .. " as a subject; their cities remain theirs.")
  return true
end

function WW2_DoLeave(youID)
  local p = Players[youID]
  local under = p and p:GetProperty(MASTER_PROPERTY)
  local isSub = p and p:GetProperty(SUBJECT_PROPERTY)
  if under == nil and isSub ~= 1 then
    print("[WW2] Not currently subordinate")
    return false
  end
  if p then
    p:SetProperty(MASTER_PROPERTY, nil)
    p:SetProperty(SUBJECT_PROPERTY, 0)
    p:SetProperty(LEFT_PROPERTY, 1)
    -- Compensating modifiers cancel subject bonuses that Civ VI cannot detach.
    p:AttachModifierByID("WW2_LEAVE_RESTORE_UNITS")
    p:AttachModifierByID("WW2_LEAVE_RESTORE_BUILDINGS")
    p:AttachModifierByID("WW2_LEAVE_RESTORE_CS")
  end
  print("[WW2] Player " .. youID .. " LEFT subordination (was under " .. tostring(under) .. ") — independent bonuses restored")
  return true
end

function WW2_TryJoinLocal(themID)
  return WW2_DoJoinThem(Game.GetLocalPlayer(), themID)
end

function WW2_TryAbsorbLocal(themID)
  return WW2_DoTheyJoinYou(Game.GetLocalPlayer(), themID)
end

function WW2_TryLeaveLocal()
  return WW2_DoLeave(Game.GetLocalPlayer())
end

local function NotifyResult(playerID, success, message)
  local p = Players[playerID]
  if p then
    p:SetProperty("WW2_SUBJECT_LAST_MSG", message)
  end
  if ExposedMembers and type(ExposedMembers.WW2_Subjects_OnResult) == "function" then
    pcall(function() ExposedMembers.WW2_Subjects_OnResult(success, message) end)
  end
  print("[WW2 Subjects] " .. tostring(message))
end

local function OnSubjectActionRequest(playerID, params)
  if type(params) ~= "table" then return end
  local action = params.Action
  local targetID = params.TargetID
  local success, message = false, "Subject action failed."

  if type(playerID) ~= "number" or not Players[playerID] or not Players[playerID]:IsHuman()
    or GameConfiguration.IsAnyMultiplayer() then
    message = "Subject diplomacy is available in single-player WW2 games only."
  elseif action == "LEAVE" then
    success = WW2_DoLeave(playerID)
    message = success and "You are no longer a subject." or "You are not currently a subject."
  elseif type(targetID) ~= "number" or not Players[targetID] or not Players[targetID]:IsAlive() then
    message = "Choose a living major civilization."
  elseif action == "JOIN" then
    local eligible, reason = WW2_CanJoinThem(playerID, targetID)
    if eligible then
      success = WW2_DoJoinThem(playerID, targetID)
      message = success and "You joined the selected civilization as a subject." or "The request could not be completed."
    else
      message = "Cannot join: " .. tostring(reason)
    end
  elseif action == "INVITE" then
    local eligible, reason = WW2_CanTheyJoinYou(playerID, targetID)
    if eligible then
      success = WW2_DoTheyJoinYou(playerID, targetID)
      message = success and "The selected civilization joined you as a subject." or "The invitation could not be completed."
    else
      message = "They will not join: " .. tostring(reason)
    end
  else
    message = "Unknown subject action."
  end

  NotifyResult(playerID, success, message)
end

-- Official Civ VI UI -> Gameplay bridge via PlayerOperations.EXECUTE_SCRIPT
GameEvents.WW2_SubjectActionRequest.Add(OnSubjectActionRequest)
Events.TurnBegin.Add(SynchronizeSubjectWars)
Events.PlayerTurnActivated.Add(SynchronizeSubjectWars)

print("[WW2] Subject diplomacy panel bridge loaded (single-player only, GameEvents EXECUTE_SCRIPT).")
print("[WW2] Firetuner helpers: WW2_TryJoinLocal(id) | WW2_TryAbsorbLocal(id) | WW2_TryLeaveLocal()")
