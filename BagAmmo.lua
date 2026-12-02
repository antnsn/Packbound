-- The ammo vendor on the bags: while the bags are open (EllesmereUIBags or Blizzard's), a card on
-- top of them names the nearest ammo vendor; a click sets a waypoint (as /pack ammo). Only with a
-- bow, gun or crossbow equipped, and not in combat. It looks for an open bag window a few times a
-- second instead of hooking the bag frames: no hooks on another addon's or the game's windows.
local _, ns = ...
if ns.disabled then return end

-- EllesmereUIBags first (it hides Blizzard's), then Blizzard's combined bags, then the backpack
local HOSTS = { "EUI_MainBagFrame", "ContainerFrameCombinedBags", "ContainerFrame1" }

local function OpenBags()
	for _, name in ipairs(HOSTS) do
		local f = rawget(_G, name)
		if type(f) == "table" and type(f.IsVisible) == "function" then
			local ok, shown = pcall(f.IsVisible, f)
			if ok and shown == true then return f end
		end
	end
	return nil
end

local M = {}
ns.modules[#ns.modules + 1] = M
local card, host, refreshed = nil, nil, 0

local function Fill()
	local r = ns.AmmoTravelRow()
	card:SetIcon(r.icon)
	card:SetTitle(r.label)
	card:SetStatus(r.click and (r.sub .. " (click: waypoint)") or r.sub)
	refreshed = GetTime()
end

function M:Update()
	if not card then return end
	local h = ns.db.ammoBags and not ns.unlocked and not ns.InCombat() and ns.UsesAmmo() and OpenBags() or nil
	if not h then
		card:Hide()
		host = nil
		return
	end
	if h ~= host then
		host = h
		card:ClearAllPoints()
		card:SetPoint("BOTTOMRIGHT", h, "TOPRIGHT", 0, 4)
		local okS, strata = pcall(h.GetFrameStrata, h)
		local okL, level = pcall(h.GetFrameLevel, h)
		if okS and type(strata) == "string" then card:SetFrameStrata(strata) end
		if okL and type(level) == "number" then card:SetFrameLevel(level + 10) end
		Fill()
	elseif GetTime() - refreshed > 3 then
		Fill() -- the nearest vendor changes as you walk
	end
	card:Show()
end

function M:Init()
	card = ns.MakeCard("PackboundBagAmmoFrame", { width = 280, clickable = true })
	card:SetClampedToScreen(true)
	card:SetExplain(ns.Help.ammoVendor)
	card:SetScript("OnMouseUp", function(_, button)
		if button == "LeftButton" and card:IsShown() then ns.WaypointToAmmo() end
	end)
	C_Timer.NewTicker(0.25, function() M:Update() end)
	M:Update()
end
