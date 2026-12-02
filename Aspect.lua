-- The aspect card: no aspect up out of combat → click casts the chosen one (Hawk by default).
-- Cheetah and Pack count as travelling and don't nag; the buff key swaps between them and the chosen one. Trueshot Aura (trained on Forever) as a buff timer when known.
local _, ns = ...
if ns.disabled then return end
local D = ns.DATA

ns.ASPECT_CHOICES = { "Hawk", "Monkey", "Wild" }

local function Known(id)
	local ok, k = pcall(IsPlayerSpell, id)
	return ok and not ns.IsSecret(k) and k and true or false
end
local function AspectName(key) return ns.SpellName(D.aspects[key]) or ("Aspect of the " .. key) end

-- the aspect to cast: the chosen one when known, else Hawk, else Monkey; nil when none is known
function ns.AspectSpell()
	for _, k in ipairs({ ns.db.aspectChoice, "Hawk", "Monkey" }) do
		if D.aspects[k] and Known(D.aspects[k]) then return AspectName(k) end
	end
	return nil
end

-- The buff key's idle cast (LibBound 59): with nothing else to do, swap aspects. In Cheetah or the
-- Pack → your fighting aspect; in any other → Cheetah (or the Pack when chosen and learned).
ns.TRAVEL_CHOICES = { "Cheetah", "Pack" }
local function TravelSpell()
	for _, k in ipairs({ ns.db.travelChoice, "Cheetah" }) do
		if D.aspects[k] and Known(D.aspects[k]) then return AspectName(k) end
	end
	return nil
end
ns.TravelAspectSpell = TravelSpell

-- Hidden buffs mean a fight (Forever hides them in combat): then the fighting aspect, never Cheetah.
function ns.buffKeyIdle()
	local mark = ns.AmmoMarkMacro and ns.AmmoMarkMacro() -- first a star on the ammo vendor (Vendor.lua)
	if mark then return mark end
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

function M:Update()
	if not card then return end
	if ns.unlocked then card:SetStatus("Click to cast"); card:Show(); card:Glow(false); if not InCombatLockdown() then overlay:Sync(nil) end return end
	local spell = ns.AspectSpell()
	local show = false
	if ns.db.aspect and spell and not ns.InCombat() and not IsMounted() then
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

local function Trueshot() return ns.BestRank(D.trueshot) end -- the best rank known, or nil
ns.MakeBuffTimer({
	key = "trueshot", point = "taPoint", frameName = "PackboundTrueshotFrame",
	label = "Trueshot Aura", icon = 132329,
	names = function() return { ns.SpellName(D.trueshot[#D.trueshot]) or "Trueshot Aura" } end, -- every rank has the same name
	active = function() return Trueshot() ~= nil end,
	cast = function() local id = Trueshot() return id and ns.SpellName(id) or nil end,
	explain = ns.Help.trueshot,
	goneText = "Missing: click to cast",
})
