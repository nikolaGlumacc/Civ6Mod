-- Historical WW2 AI Timeline Engine
-- Controlled by Advanced Setup checkbox: "Historical Playthrough" (WW2_HISTORICAL_MODE)
-- When enabled, AI nations follow real WW2 dates (Turn 1 = Jan 1939, 1 turn = 1 month):
--   Turn  9 (Sep 1939): Germany invades Poland (1 Sep 1939)
--   Turn 10 (Oct 1939): Britain & France declare war on Germany
--   Turn 12 (Dec 1939): Winter War — USSR invades Finland
--   Turn 16 (Apr 1940): Operation Weserubung — Germany invades Denmark & Norway
--   Turn 17 (May 1940): Battle of France — Germany invades Netherlands, Belgium & France
--   Turn 18 (Jun 1940): Italy joins the Axis against France & Britain
--   Turn 22 (Oct 1940): Greco-Italian War — Italy invades Greece
--   Turn 28 (Apr 1941): Axis invasion of Yugoslavia/Serbia & Greece (6 Apr 1941)
--   Turn 30 (Jun 1941): Operation Barbarossa — Germany, Italy, Hungary & Romania invade USSR (22 Jun 1941)
--   Turn 36 (Dec 1941): Global War — USA (if present) joins the Allies against the Axis
--
-- Respects human players: never forces a human player to declare war against their will;
-- prints a clear historical event message instead. AI nations always act on schedule!

if GameConfiguration.GetValue("RULESET") ~= "RULESET_WW2" then return end

local SETUP_DONE = false

local function IsHistoricalEnabled()
  local val = GameConfiguration.GetValue("WW2_HISTORICAL_MODE")
  if val == nil then return true end
  return val == true or val == 1 or val == "1"
end

local function CivName(pid)
  local cfg = PlayerConfigurations[pid]
  return cfg and cfg:GetCivilizationTypeName() or ""
end

local function FindByCiv(civTypes)
  if type(civTypes) == "string" then civTypes = { civTypes } end
  local matches = {}
  for i = 0, 63 do
    local p = Players[i]
    if p and p:IsMajor() and p:IsAlive() then
      local cn = CivName(i)
      for _, target in ipairs(civTypes) do
        if cn == target then
          table.insert(matches, i)
          break
        end
      end
    end
  end
  return matches
end

local function BoostFriendship(a, b)
  pcall(function()
    local da = Players[a]:GetDiplomacy()
    if not da then return end
    if da.ChangeAccessLevel then da:ChangeAccessLevel(b, 1) end
    if da.SetMet then da:SetMet(b) end
    if da.Meet then da:Meet(b) end
  end)
end

local function TryDeclareWar(attackerID, defenderID, label)
  if not attackerID or not defenderID or attackerID == defenderID then return false end
  local attacker = Players[attackerID]
  local defender = Players[defenderID]
  if not attacker or not defender or not attacker:IsAlive() or not defender:IsAlive() then return false end

  -- Never hijack a human player's diplomacy
  if attacker:IsHuman() then
    print(string.format("[WW2 Historical] %s — skipping auto-DOW because P%d (%s) is human.",
      label, attackerID, CivName(attackerID)))
    return false
  end

  local dip = attacker:GetDiplomacy()
  if not dip then return false end
  if dip.IsAtWarWith and dip:IsAtWarWith(defenderID) then return true end

  local ok = false
  pcall(function()
    if dip.DeclareWar then
      if WarTypes and WarTypes.FORMAL_WAR then
        dip:DeclareWar(defenderID, WarTypes.FORMAL_WAR)
      else
        dip:DeclareWar(defenderID)
      end
      ok = true
    end
  end)
  if not ok then
    pcall(function()
      if DiplomacyManager and DiplomacyManager.RequestWar then
        DiplomacyManager.RequestWar(attackerID, defenderID)
        ok = true
      end
    end)
  end
  print(string.format("[WW2 Historical] %s: %s -> %s (%s)",
    label, CivName(attackerID), CivName(defenderID), tostring(ok)))
  return ok
end

local function PairWar(attackers, defenders, label)
  local any = false
  for _, a in ipairs(attackers) do
    for _, d in ipairs(defenders) do
      if TryDeclareWar(a, d, label) then any = true end
    end
  end
  return any
end

-- Exact historical WW2 timeline (Turn 1 = Jan 1939, 1 turn = 1 month)
local TIMELINE = {
  {
    id = "SEP_1939_POLAND",
    turn = 9,
    label = "1 Sep 1939: Invasion of Poland",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_GERMANY"), FindByCiv("CIVILIZATION_POLAND"), "1 Sep 1939: Invasion of Poland")
    end,
  },
  {
    id = "OCT_1939_ALLIES",
    turn = 10,
    label = "3 Sep 1939: Allies Declare War on Germany",
    run = function()
      PairWar(FindByCiv({ "CIVILIZATION_ENGLAND", "CIVILIZATION_FRANCE" }), FindByCiv("CIVILIZATION_GERMANY"), "Allies enter war")
    end,
  },
  {
    id = "DEC_1939_WINTER_WAR",
    turn = 12,
    label = "Dec 1939: Winter War (USSR vs Finland)",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_RUSSIA"), FindByCiv("CIVILIZATION_FINLAND"), "Winter War")
    end,
  },
  {
    id = "APR_1940_WESERUBUNG",
    turn = 16,
    label = "Apr 1940: Invasion of Denmark & Norway",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_GERMANY"), FindByCiv({ "CIVILIZATION_DENMARK", "CIVILIZATION_NORWAY" }), "Operation Weserubung")
    end,
  },
  {
    id = "MAY_1940_WEST",
    turn = 17,
    label = "May 1940: Invasion of the Low Countries & France",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_GERMANY"), FindByCiv({ "CIVILIZATION_NETHERLANDS", "CIVILIZATION_BELGIUM", "CIVILIZATION_FRANCE" }), "Fall Gelb")
    end,
  },
  {
    id = "JUN_1940_ITALY",
    turn = 18,
    label = "Jun 1940: Italy Joins the Axis",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_ROME"), FindByCiv({ "CIVILIZATION_FRANCE", "CIVILIZATION_ENGLAND" }), "Italy joins Axis")
    end,
  },
  {
    id = "OCT_1940_GREECE",
    turn = 22,
    label = "Oct 1940: Greco-Italian War",
    run = function()
      PairWar(FindByCiv("CIVILIZATION_ROME"), FindByCiv("CIVILIZATION_GREECE"), "Greco-Italian War")
    end,
  },
  {
    id = "APR_1941_YUGOSLAVIA",
    turn = 28,
    label = "6 Apr 1941: Axis Invasion of Yugoslavia (Serbia) & Greece",
    run = function()
      local axis = FindByCiv({ "CIVILIZATION_GERMANY", "CIVILIZATION_ROME", "CIVILIZATION_HUNGARY", "CIVILIZATION_BULGARIA" })
      local balkans = FindByCiv({ "CIVILIZATION_SERBIA", "CIVILIZATION_STR_SERBIA", "CIVILIZATION_GREECE" })
      PairWar(axis, balkans, "6 Apr 1941: Balkan Campaign")
    end,
  },
  {
    id = "JUN_1941_BARBAROSSA",
    turn = 30,
    label = "22 Jun 1941: Operation Barbarossa (Axis vs USSR)",
    run = function()
      local axis = FindByCiv({ "CIVILIZATION_GERMANY", "CIVILIZATION_ROME", "CIVILIZATION_HUNGARY", "CIVILIZATION_ROMANIA" })
      local ussr = FindByCiv("CIVILIZATION_RUSSIA")
      PairWar(axis, ussr, "22 Jun 1941: Operation Barbarossa")
    end,
  },
  {
    id = "DEC_1941_GLOBAL",
    turn = 36,
    label = "Dec 1941: Global War (USA vs Axis)",
    run = function()
      local usa = FindByCiv("CIVILIZATION_AMERICA")
      local axis = FindByCiv({ "CIVILIZATION_GERMANY", "CIVILIZATION_ROME", "CIVILIZATION_JAPAN" })
      PairWar(usa, axis, "Dec 1941: Global War")
    end,
  },
}

local function SetupInitialRelations()
  local ger = FindByCiv("CIVILIZATION_GERMANY")
  local ita = FindByCiv("CIVILIZATION_ROME")
  local hun = FindByCiv("CIVILIZATION_HUNGARY")
  local eng = FindByCiv("CIVILIZATION_ENGLAND")
  local fra = FindByCiv("CIVILIZATION_FRANCE")
  local pol = FindByCiv("CIVILIZATION_POLAND")

  local function pairMeet(aList, bList)
    for _, a in ipairs(aList) do
      for _, b in ipairs(bList) do
        if a ~= b then BoostFriendship(a, b); BoostFriendship(b, a) end
      end
    end
  end

  pairMeet(ger, ita)
  pairMeet(ger, hun)
  pairMeet(ita, hun)
  pairMeet(eng, fra)
  pairMeet(eng, pol)
  pairMeet(fra, pol)

  print("[WW2 Historical] Initial relations set. Historical Playthrough = " .. tostring(IsHistoricalEnabled()))
end

local function ProcessTimeline()
  if not IsHistoricalEnabled() then return end
  local turn = Game.GetCurrentGameTurn()
  for _, evt in ipairs(TIMELINE) do
    local prop = "WW2_HIST_EVT_" .. evt.id
    if turn >= evt.turn and Game:GetProperty(prop) ~= 1 then
      Game:SetProperty(prop, 1)
      print(string.format("[WW2 Historical] Turn %d — %s", turn, evt.label))
      evt.run()
    end
  end
end

local function OnLoad()
  if SETUP_DONE then return end
  SETUP_DONE = true
  if Events.GameCoreEventPublishComplete then
    local n = 0
    local function once()
      n = n + 1
      if n >= 4 then
        SetupInitialRelations()
        Events.GameCoreEventPublishComplete.Remove(once)
      end
    end
    Events.GameCoreEventPublishComplete.Add(once)
  else
    SetupInitialRelations()
  end
end

local function OnTurnBegin()
  ProcessTimeline()
end

Events.LoadScreenClose.Add(OnLoad)
Events.TurnBegin.Add(OnTurnBegin)

print("[WW2 Historical] Timeline engine loaded (toggleable via Historical Playthrough option in setup)")
