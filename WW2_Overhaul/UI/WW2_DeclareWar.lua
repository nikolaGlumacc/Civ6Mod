include("DeclareWarPopup_Expansion2")

local baseOnShow = OnShow

local function IsLocalSubject()
  if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return false end
  local player = Players[Game.GetLocalPlayer()]
  return player and player:GetProperty("WW2_IS_SUBORDINATE") == 1
end

function OnShow(eAttackingPlayer, kDefendingPlayers, eWarType, confirmCallbackFn)
  if eAttackingPlayer == Game.GetLocalPlayer() and IsLocalSubject() then
    baseOnShow(eAttackingPlayer, kDefendingPlayers, eWarType, function()
      print("[WW2] Subjects cannot declare wars independently.")
    end)
    if Controls.Message then
      Controls.Message:SetText("As a subject nation, you cannot declare war independently. Leave subject status first in the WW2 Subjects panel.")
    end
    if Controls.Yes then
      Controls.Yes:RegisterCallback(Mouse.eLClick, function() OnClose() end)
    end
    return
  end
  return baseOnShow(eAttackingPlayer, kDefendingPlayers, eWarType, confirmCallbackFn)
end
