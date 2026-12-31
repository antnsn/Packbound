-- The aspect card: no aspect up out of combat → click casts the chosen one (Hawk by default; Monkey,
-- Beast or Wild as options).
-- Cheetah and Pack count as travelling and don't nag; the buff key swaps between them and the chosen one.
-- Optional: warn (or remove it) when you target an enemy or a fight starts in Cheetah or the Pack;
-- remove it when you mount or start swimming. Trueshot Aura (trained on Forever) as a buff timer when known.
local _, ns = ...
if ns.disabled then return end
local D = ns.DATA

-- Every fighting aspect. Cheetah and Pack are not choices: they are the travel side of the swap, the
-- combat key would cast them (daze), and the "near enemies" warnings would fire on your own choice.
ns.ASPECT_CHOICES = { "Hawk", "Monkey", "Beast", "Wild" }

local function KnownId(id)
	local ok, k = pcall(IsPlayerSpell, id)
	return ok and not ns.IsSecret(k) and k and true or false
end
-- an aspect by key: learned when its spell or any further rank of it is known
local function Known(key)
	local id = D.aspects[key]
	if not id then return false end
	if KnownId(id) then return true end
	for _, r in ipairs(D.aspectRanks[key] or {}) do if KnownId(r) then return true end end
	return false
end
local function AspectName(key) return ns.SpellName(D.aspects[key]) or ("Aspect of the " .. key) end

-- the aspect to cast: the chosen one when known, else Hawk, else Monkey; nil when none is known
function ns.AspectSpell()
	for _, k in ipairs({ ns.db.aspectChoice, "Hawk", "Monkey" }) do
		if Known(k) then return AspectName(k) end
	end
	return nil
end

-- The buff key's idle cast (LibBound 59): with nothing else to do, swap aspects. In Cheetah or the
-- Pack → your fighting aspect; in any other → Cheetah (or the Pack when chosen and learned).
ns.TRAVEL_CHOICES = { "Cheetah", "Pack" }
local function TravelSpell()
	for _, k in ipairs({ ns.db.travelChoice, "Cheetah" }) do
		if Known(k) then return AspectName(k) end
	end
	return nil
end
ns.TravelAspectSpell = TravelSpell

-- Hidden buffs mean a fight (Forever hides them in combat): then the fighting aspect, never Cheetah.
function ns.buffKeyIdle()
	if not ns.db.aspectSwap or IsMounted() then return nil end
	local buffs, hidden = ns.ReadPlayerBuffs()
	local spell
	if hidden or ns.InCombat() then
		spell = ns.AspectSpell()
		return spell and ("/cast !" .. spell) or nil
	end
	if buffs[AspectName("Cheetah")] or buffs[AspectName("Pack")] then spell = ns.AspectSpell() else spell = TravelSpell() end
	return spell and ("/cast [nocombat] " .. spell) or nil
end

-- In combat the key casts your fighting aspect (LibBound 59); "!" so a press never turns it off.
function ns.buffKeyCombat()
	if not ns.db.aspectSwap then return nil end
	local spell = ns.AspectSpell()
	return spell and ("/cast !" .. spell) or nil
end

local M = {}
ns.modules[#ns.modules + 1] = M
local card, overlay
ns.AddReminder("aspect", "Aspect") -- aspectWhen: when the card may show (LibBound 98)

function M:Update()
	if not card then return end
	if ns.unlocked then card:SetStatus("Click to cast"); card:Show(); card:Glow(false); if not InCombatLockdown() then overlay:Sync(nil) end return end
	local spell = ns.AspectSpell()
	local show = false
	if ns.db.aspect and ns.ShowWhen("aspect") and spell and not ns.InCombat() and not IsMounted() then
		local buffs, hidden = ns.ReadPlayerBuffs()
		if not hidden then
			show = true
			for k in pairs(D.aspects) do if buffs[AspectName(k)] then show = false end end
		end
	end
	if show then
		card:SetTitle("No aspect")
		card:SetStatus("Click for " .. spell, true)
		card:Show(); card:Glow(true)
	else
		card:Glow(false); card:Hide()
	end
	if not InCombatLockdown() then overlay:Sync(show and spell or nil, "player", ns.Help.aspect) end
end

function M:Init()
	card = ns.MakeCard("PackboundAspectFrame")
	card:SetIcon(136076)
	card:SetTitle("No aspect")
	card:SetExplain(ns.Help.aspect)
	ns.MakeMovable(card, "asPoint")
	ns.ApplyPoint(card, "asPoint")
	overlay = ns.CastOverlay(card)
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD",
		"PLAYER_MOUNT_DISPLAY_CHANGED" }) do f:RegisterEvent(e) end
	f:RegisterUnitEvent("UNIT_AURA", "player")
	f:SetScript("OnEvent", function() M:Update() end)
	M:Update()
end

-- Cheetah or the Pack when you target an enemy or a fight starts: a warning, or the aspect is cancelled.
-- The game blocks CancelUnitBuff in combat and hides buffs there, so a fight is judged by what was up
-- just before it. Combat lockdown begins only after PLAYER_REGEN_DISABLED has run, so Remove tries
-- there; when the game already blocks it, it warns instead (the buff key casts your aspect).
ns.TRAVEL_TARGET_CHOICES = { "Off", "Warn", "Remove" }
ns.TRAVEL_COMBAT_CHOICES = { "Off", "Warn", "Remove" }
local TRAVEL = { "Cheetah", "Pack" }
local lastTravel, lastWarn = nil, 0

-- the travel aspect up now, or nil; ok = false while buffs are hidden
local function TravelUp()
	local buffs, hidden = ns.ReadPlayerBuffs()
	if hidden then return nil, false end
	for _, k in ipairs(TRAVEL) do
		local name = AspectName(k)
		if buffs[name] then return name, true end
	end
	return nil, true
end

local function Hostile()
	local ok, can = pcall(UnitCanAttack, "player", "target")
	if not ok or ns.IsSecret(can) or not can then return false end
	local ok2, dead = pcall(UnitIsDeadOrGhost, "target")
	return not (ok2 and not ns.IsSecret(dead) and dead)
end

local function Warn(name)
	local now = GetTime()
	if now - lastWarn < 3 then return end
	lastWarn = now
	local msg = name .. " is still up"
	if RaidNotice_AddMessage and RaidWarningFrame then
		RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo and ChatTypeInfo["RAID_WARNING"] or { r = 1, g = 0.5, b = 0 })
	end
	PlaySound(SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master")
end

-- cancels the named buff out of combat; true when it went
local function Cancel(name)
	if InCombatLockdown() or not CancelUnitBuff then return false end
	for i = 1, 40 do
		local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
		if not ok or not a then return false end
		if ns.Clean(a.name) == name then
			return (pcall(CancelUnitBuff, "player", i))
		end
	end
	return false
end

function ns.TravelTargetCheck()
	local mode = ns.db.travelTarget
	if mode ~= "Warn" and mode ~= "Remove" then return end
	if ns.InCombat() or not Hostile() then return end
	local name = TravelUp()
	if not name then return end
	if mode == "Remove" and Cancel(name) then
		ns.Print(name .. " removed: you targeted an enemy.")
	else
		Warn(name)
	end
end

-- Off when you mount or start swimming (out of combat; both off by default). Swimming has no event:
-- a light ticker looks while a travel aspect was last seen up.
local function OnTaxi() local ok, t = pcall(UnitOnTaxi, "player") return ok and not ns.IsSecret(t) and t end
local function CancelFor(why)
	if InCombatLockdown() or OnTaxi() then return end
	local name = TravelUp()
	if name and Cancel(name) then ns.Print(name .. " removed: " .. why .. ".") end
end
local wasSwimming = false
C_Timer.NewTicker(0.5, function()
	if not ns.db or not ns.db.travelSwim or not lastTravel then wasSwimming = false return end
	local ok, sw = pcall(IsSwimming)
	sw = ok and not ns.IsSecret(sw) and sw and true or false
	if sw and not wasSwimming then CancelFor("you started swimming") end
	wasSwimming = sw
end)

do
	local f = CreateFrame("Frame")
	f:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
	f:RegisterEvent("PLAYER_TARGET_CHANGED")
	f:RegisterEvent("PLAYER_REGEN_DISABLED")
	f:RegisterEvent("PLAYER_ENTERING_WORLD")
	f:RegisterEvent("PLAYER_REGEN_ENABLED")
	f:RegisterUnitEvent("UNIT_AURA", "player")
	f:SetScript("OnEvent", function(_, e)
		if e == "PLAYER_MOUNT_DISPLAY_CHANGED" then
			local ok, m = pcall(IsMounted)
			if ns.db.travelMount and ok and not ns.IsSecret(m) and m then CancelFor("you mounted") end
		elseif e == "UNIT_AURA" or e == "PLAYER_ENTERING_WORLD" or e == "PLAYER_REGEN_ENABLED" then
			local name, ok = TravelUp()
			if ok then lastTravel = name end
		elseif e == "PLAYER_TARGET_CHANGED" then
			ns.TravelTargetCheck()
		elseif lastTravel and (ns.db.travelCombat == "Warn" or ns.db.travelCombat == "Remove") then
			-- PLAYER_REGEN_DISABLED: what was up just before the fight
			if ns.db.travelCombat == "Remove" and not OnTaxi() and Cancel(lastTravel) then
				ns.Print(lastTravel .. " removed: a fight started.")
				lastTravel = nil
			else
				Warn(lastTravel)
			end
		end
	end)
end

local function Trueshot() return ns.BestRank(D.trueshot) end -- the best rank known, or nil
ns.MakeBuffTimer({
	key = "trueshot", point = "taPoint", frameName = "PackboundTrueshotFrame",
	label = "Trueshot Aura", icon = 132329,
	warnTime = { min = 0.5, max = 5, step = 0.5 },
	names = function() return { ns.SpellName(D.trueshot[#D.trueshot]) or "Trueshot Aura" } end, -- every rank has the same name
	active = function() return Trueshot() ~= nil end,
	cast = function() local id = Trueshot() return id and ns.SpellName(id) or nil end,
	-- your own aura: a cast of it means it is up, in a fight too (buffs are hidden there)
	castIDs = D.trueshot, duration = 1800,
	explain = ns.Help.trueshot,
	goneText = "Missing: click to cast",
})
