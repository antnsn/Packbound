-- The teacher card: a beast you can see (your target, under your mouse, or a nameplate nearby)
-- knows a pet ability rank you haven't learned, and one of your pets (out or stabled) can learn it.
-- Tame it, let your pet use the ability, and you learn it. A click on the card targets the beast,
-- shift-click sets a waypoint to where it lives, right-click hides the card for this beast.
-- Quiet: in combat, below level 10, with a Taming Rod in the bags (the level-10 quest), in a
-- dungeon, for a beast above your level, for an ignored ability, for an ability the pet out has
-- already, for the kind of beast you just tamed, and while OneForAll's own alert is on.
-- ns.TeacherFor(unit) -> { name, npc, beast, ability, rank, known, fits } or nil
-- ns.OneForAllAlerts() -> true while OneForAll is loaded with its teacher alert on
local _, ns = ...
if ns.disabled then return end

local TAME_BEAST = 1515
local HOLD = 30        -- seconds the card stays after the beast is out of sight
local SNOOZE = 900     -- right-click: this beast stays quiet this long
local TAMING_RODS = { 15908, 15911, 15913, 15914, 15915, 15916, 15917, 15919, 15920, 15921, 15922, 15923 }

local function Safe(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, v, w = pcall(fn, ...)
	if not ok or ns.IsSecret(v) then return nil end
	return v, w
end

function ns.OneForAllAlerts()
	if not Safe(C_AddOns.IsAddOnLoaded, "OneForAll") then return false end
	local db = rawget(_G, "OneForAllDB")
	return not (type(db) == "table" and db.petTeachAlerts == false)
end

-- npc ID -> { {ability, rank, beast}, ... }
local index
local function Index()
	if index then return index end
	index = {}
	for _, a in ipairs(ns.PET_ABILITIES) do
		for _, r in ipairs(a.ranks or {}) do
			for _, b in ipairs(r.learnFrom or {}) do
				if b.npcID then
					index[b.npcID] = index[b.npcID] or {}
					table.insert(index[b.npcID], { ability = a, rank = r.rank or 1, beast = b })
				end
			end
		end
	end
	return index
end

local function NpcFromGUID(guid)
	if type(guid) ~= "string" or ns.IsSecret(guid) then return nil end
	local kind, _, _, _, _, id = strsplit("-", guid)
	if kind ~= "Creature" then return nil end
	return tonumber(id)
end

local function HasRod()
	for _, id in ipairs(TAMING_RODS) do
		if (Safe(C_Item.GetItemCount, id) or 0) > 0 then return true end
	end
	return false
end

-- the rank of an ability the pet out has in its spellbook (nil: not there)
local function PetHas(ability)
	if not (C_SpellBook and C_SpellBook.HasPetSpells) then return nil end
	local n = Safe(C_SpellBook.HasPetSpells)
	if not n or n == 0 then return nil end
	local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet or 1
	for i = 1, n do
		local name, sub = Safe(C_SpellBook.GetSpellBookItemName, i, bank)
		if name and ns.AbilityEnglish(name) == ability then
			return tonumber(type(sub) == "string" and sub:match("(%d+)") or "") or 1
		end
	end
	return nil
end

local snoozed, lastTamed = {}, nil
local taming -- { npc, at } while Tame Beast channels: it counts once a pet comes out

function ns.TeacherFor(unit)
	if not ns.db.teacher or ns.OneForAllAlerts() or ns.InCombat() then return nil end
	if (Safe(UnitLevel, "player") or 0) < 10 or Safe(IsInInstance) or HasRod() then return nil end
	if not Safe(UnitExists, unit) or Safe(UnitIsDead, unit) then return nil end
	local npc = NpcFromGUID(Safe(UnitGUID, unit))
	local entries = npc and Index()[npc]
	if not entries or npc == lastTamed then return nil end
	if snoozed[npc] and GetTime() < snoozed[npc] then return nil end
	local level, mine = Safe(UnitLevel, unit), Safe(UnitLevel, "player")
	if level and mine and level > mine then return nil end
	local fams = ns.MyFamilies()
	if not next(fams) then return nil end
	local active = ns.DataFamily(ns.PetFamily and ns.PetFamily())
	local best
	for _, e in ipairs(entries) do
		local name, rank = e.ability.name, e.rank
		local known = ns.KnownRank(name)
		local new = rank > known or (ns.db.teacherLower and not ns.HasRank(name, rank))
		if new and not ns.db.teacherIgnore[name] then
			local fits = ns.CanLearn(e.ability, fams)
			local petRank = #fits > 0 and PetHas(name)
			if #fits > 0 and not (petRank and petRank >= rank) then
				local forActive = active and fams[active] and #ns.CanLearn(e.ability, { [active] = fams[active] }) > 0
				if not best or rank > best.rank or (rank == best.rank and forActive and not best.forActive) then
					best = { npc = npc, beast = e.beast, ability = name, rank = rank, known = known, fits = fits,
						forActive = forActive, name = Safe(UnitName, unit) or e.beast.name }
				end
			end
		end
	end
	return best
end

local M = {}
ns.modules[#ns.modules + 1] = M
local card, button, current, seenAt
local told = {}

local function Hide()
	current = nil
	card:Glow(false); card:Hide()
	if button and not InCombatLockdown() then button:Hide() end
end

local function Show(t)
	local fresh = not current or current.npc ~= t.npc or current.ability ~= t.ability
	current, seenAt = t, GetTime()
	card:SetIcon(ns.AbilityIcon(t.ability))
	card:SetTitle(("%s teaches %s %d"):format(t.name, t.ability, t.rank))
	card:SetStatus(("%s. For %s"):format(t.known > 0 and ("You know rank " .. t.known) or "New for you",
		table.concat(t.fits, ", ")))
	card:Show(); card:Glow(true)
	if button and not InCombatLockdown() then
		button:SetAttribute("macrotext", "/targetexact " .. t.name)
		button:Show()
	end
	if fresh then
		if ns.db.teacherSound then pcall(PlaySound, 8959) end -- the raid warning sound
		if ns.db.teacherChat and not told[t.npc] then
			told[t.npc] = true
			ns.Print(("%s (%s) teaches %s %d."):format(t.name, t.beast.zone or "?", t.ability, t.rank))
		end
	end
end

local function Look(unit)
	if not card then return end
	local t = ns.TeacherFor(unit)
	if t then Show(t) end
end

local function Click(_, mouse)
	if not current then return end
	if mouse == "RightButton" then
		if IsShiftKeyDown() then
			ns.db.teacherIgnore[current.ability] = true
			ns.Print(("%s no longer shows the teacher card (Pet skills page to undo)."):format(current.ability))
		else
			snoozed[current.npc] = GetTime() + SNOOZE
		end
		Hide()
	elseif mouse == "LeftButton" and IsShiftKeyDown() then
		local b = current.beast
		if not ns.Waypoint(b.mapID, b.x, b.y, current.name) then
			ns.Print(("%s: %s (no waypoint here)."):format(current.name, b.zone or "?"))
		end
	end
end

function M:Update()
	if not card then return end
	if ns.unlocked then
		card:SetTitle("Ragged Scavenger teaches Bite 1"); card:SetStatus("New for you. For Wolf (Fang)")
		card:Show(); card:Glow(false)
		return
	end
	if current and (ns.InCombat() or not ns.db.teacher or GetTime() - seenAt > HOLD) then Hide() end
	if not current then card:Hide() end
end

function M:Init()
	card = ns.MakeCard("PackboundTeacherFrame", { width = 320, clickable = true })
	card:SetIcon(132161)
	card:SetTitle("Pet teacher")
	card:SetExplain(ns.Help.teacher)
	ns.MakeMovable(card, "trPoint")
	ns.ApplyPoint(card, "trPoint")
	card:SetScript("OnMouseUp", function(_, mouse) if not ns.unlocked then Click(card, mouse) end end)
	if not InCombatLockdown() then
		-- its own frame on UIParent (a secure child would make the card itself protected, and the card
		-- has to hide when a fight starts); the state driver hides it in combat
		button = CreateFrame("Button", "PackboundTeacherTarget", UIParent, "SecureActionButtonTemplate, SecureHandlerStateTemplate")
		button:SetAllPoints(card)
		button:SetFrameStrata(card:GetFrameStrata())
		button:SetFrameLevel(card:GetFrameLevel() + 5)
		button:SetAttribute("_onstate-packcombat", [[ if newstate == 1 or newstate == "1" then self:Hide() end ]])
		RegisterStateDriver(button, "packcombat", "[combat] 1; 0")
		button:RegisterForClicks("AnyUp")
		button:SetAttribute("type1", "macro")
		button:SetAttribute("shift-type1", "") -- shift-click: the waypoint (OnClick), no targeting
		button:HookScript("OnClick", Click)
		button:SetScript("OnEnter", function() local f = card:GetScript("OnEnter") if f then f(card) end end)
		button:SetScript("OnLeave", function() local f = card:GetScript("OnLeave") if f then f(card) end end)
		button:Hide()
	end
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED",
		"PLAYER_REGEN_DISABLED", "PLAYER_ENTERING_WORLD" }) do pcall(f.RegisterEvent, f, e) end
	pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_CHANNEL_START", "player")
	pcall(f.RegisterUnitEvent, f, "UNIT_PET", "player")
	f:SetScript("OnEvent", function(_, event, a1, _, a3)
		if event == "PLAYER_TARGET_CHANGED" then Look("target")
		elseif event == "UPDATE_MOUSEOVER_UNIT" then Look("mouseover")
		elseif event == "NAME_PLATE_UNIT_ADDED" then if type(a1) == "string" then Look(a1) end
		elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
			if a3 == TAME_BEAST then taming = { npc = NpcFromGUID(Safe(UnitGUID, "target")), at = GetTime() } end
		elseif event == "UNIT_PET" then
			-- Tame Beast channels for 20 seconds; a pet that comes out soon after is the tamed beast
			if taming and GetTime() - taming.at < 30 and Safe(UnitExists, "pet") then lastTamed = taming.npc end
			taming = nil
		end
		M:Update()
	end)
	ns.OnRanksChanged(function()
		if current then
			local t = ns.TeacherFor("target")
			if t then Show(t) else Hide() end
		end
		M:Update()
	end)
	C_Timer.NewTicker(1, function() if current then M:Update() end end)
	M:Update()
end
