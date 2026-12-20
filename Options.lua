-- Packbound's option pages; LibBound adds Extras and Skin, and builds the window.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

local function PetPage(UI)
	local p = UI.NewPage("Pet & ammo", "Your pet and your arrows or bullets.")
	local W = UI.CONTENT_W
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "pet", "Watch my pet",
		"Call it when it isn't out, revive it when it died, feed it when it's hungry. Click the card.")) + 6)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "petBuffKey", "The buff key looks after my pet",
		"Off: the key skips the pet card and goes on to your aspect. The card stays, to click.",
		function() ns.Refresh() end)) + 6)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "petContent", "Feed it when it's only content too",
		"A happy pet does the most damage.")) + 6)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "petMood", "Show my pet's mood",
		"A wolf: happy, content or unhappy, while your pet is out. Click it to feed your pet. Unlock frames to move it.",
		function() ns.Refresh() end)) + 6)
	p:Add(select(2, UI.Slider(p, p.y, "Mood icon size", "pmSize", 20, 64, 2, " px")) + 10)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "ammo", "Warn when ammo runs low")) + 6)
	p:Add(select(2, UI.Slider(p, p.y, "Ammo: warn at", "ammoLow", 0, 1000, 50, " left")) + 8)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "ammoBags", "Nearest ammo vendor on my bags",
		"While your bags are open, a card on top of them names the nearest ammo vendor. Click it for a waypoint. EllesmereUI bags or the game's own.")) + 6)
end

-- the teacher card and the Pets window (PetTeacher.lua, PetWindow.lua)
local function PetSkillsPage(UI)
	local p = UI.NewPage("Pet skills", "Beasts that teach your pet a new rank, and the Pets window (/pack pets).")
	local W = UI.CONTENT_W
	local open = UI.Button(p, "Open the Pets window", 200, 24)
	open:SetPoint("TOPLEFT", 0, p.y)
	open:SetScript("OnClick", function() ns.OpenPets() end)
	p:Add(34)
	if ns.OneForAllAlerts and ns.OneForAllAlerts() then
		p:Add(UI.Note(p, p.y, "OneForAll already shows pet teachers, so Packbound's card stays off. Turn OneForAll's alert off to use this one.") + 8)
	end
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "teacher", "Show beasts that teach my pet something new",
		"Your target, the beast under your mouse or one nearby, when it knows a rank you haven't learned and one of your pets can learn it.",
		function() ns.Refresh() end)) + 6)
	local third = math.floor(W / 3)
	UI.DBToggle(p, 0, p.y, third, "teacherSound", "Sound")
	UI.DBToggle(p, third, p.y, third, "teacherChat", "Line in chat")
	UI.DBToggle(p, third * 2, p.y, third, "teacherLower", "Lower ranks too")
	p:Add(30)
	p:Add(UI.Note(p, p.y, "Lower ranks too: also a rank below the highest you know, if you never learned it.") + 10)
	p:Add(UI.Section(p, p.y, "Never show the card for") + 4)
	-- only the abilities some beast teaches (the rest come from a pet trainer)
	local names = {}
	for _, a in ipairs(ns.PET_ABILITIES) do
		local taught = false
		for _, r in ipairs(a.ranks or {}) do if r.learnFrom and #r.learnFrom > 0 then taught = true end end
		if taught then names[#names + 1] = a.name end
	end
	table.sort(names)
	for i, name in ipairs(names) do
		UI.Toggle(p, ((i - 1) % 3) * third, p.y, third, name, nil, function() return ns.db.teacherIgnore[name] end,
			function(v) ns.db.teacherIgnore[name] = v or nil end)
		if i % 3 == 0 or i == #names then p:Add(28) end
	end
end

local function AspectPage(UI)
	local p = UI.NewPage("Aspects", "A card when no aspect is up; Cheetah and Pack count as travelling.")
	local W = UI.CONTENT_W
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "aspect", "Warn when no aspect is up")) + 6)
	p:Add(select(2, UI.Cycle(p, p.y, "Aspect to cast", ns.ASPECT_CHOICES,
		function() return ns.db.aspectChoice end,
		function(v) ns.db.aspectChoice = v end,
		function() local s = ns.AspectSpell() return s and ("Now: " .. s) or "No aspect learned yet (Hawk at level 10)." end)) + 10)
	p:Add(UI.Section(p, p.y, "Swap with the buff key") + 2)
	p:Add(select(2, UI.DBToggle(p, 0, p.y, W, "aspectSwap", "The buff key swaps travel and fighting aspect",
		"When it has nothing else to cast: in Cheetah or the Pack it casts your aspect above, otherwise your travel aspect. In combat it always casts your aspect above.")) + 6)
	p:Add(select(2, UI.Cycle(p, p.y, "Travel aspect", ns.TRAVEL_CHOICES,
		function() return ns.db.travelChoice end,
		function(v) ns.db.travelChoice = v end,
		function() local s = ns.TravelAspectSpell() return s and ("Now: " .. s) or "No travel aspect learned yet (Cheetah at level 20)." end)) + 10)
	p:Add(UI.Section(p, p.y, "Cheetah or the Pack") + 2)
	p:Add(select(2, UI.Cycle(p, p.y, "When you target an enemy", ns.TRAVEL_TARGET_CHOICES,
		function() return ns.db.travelTarget end,
		function(v) ns.db.travelTarget = v end,
		function()
			local v = ns.db.travelTarget
			if v == "Warn" then return "Out of combat: a warning on screen, with a sound." end
			if v == "Remove" then return "Out of combat: turns the aspect off." end
			return "Nothing happens."
		end)) + 6)
	p:Add(select(2, UI.Cycle(p, p.y, "When a fight starts", ns.TRAVEL_COMBAT_CHOICES,
		function() return ns.db.travelCombat end,
		function(v) ns.db.travelCombat = v end,
		function()
			local v = ns.db.travelCombat
			if v == "Warn" then return "One warning as it starts; the buff key casts your aspect." end
			if v == "Remove" then return "Turns the aspect off as the fight starts; a warning if the game blocks it." end
			return "Nothing happens."
		end)) + 6)
	local half = math.floor(W / 2)
	UI.DBToggle(p, 0, p.y, half, "travelMount", "Turn off when you mount")
	UI.DBToggle(p, half, p.y, half, "travelSwim", "Turn off when you swim")
	p:Add(42)
	p:Add(UI.Section(p, p.y, "Trueshot Aura") + 2)
	local third = math.floor(W / 3)
	UI.DBToggle(p, 0, p.y, third, "trueshot", "Show")
	UI.DBToggle(p, third, p.y, third, "trueshotSound", "Sound")
	UI.DBToggle(p, third * 2, p.y, third, "trueshotKeep", "When missing", nil, function() ns.UpdateBuffTimers() end)
	p:Add(32)
	p:Add(UI.Note(p, p.y, "A Marksmanship talent: the card only shows once you have it."))
end

local function TravelPage(UI)
	local p = UI.NewPage("Travel", "Aspect of the Cheetah, of the Pack and your Hearthstone beside the game menu (Escape).")
	p:Add(select(2, UI.DBToggle(p, 0, p.y, UI.CONTENT_W, "travel", "Show the travel panel when the game menu opens")) + 8)
end

ns.optionPages[#ns.optionPages + 1] = PetPage
ns.optionPages[#ns.optionPages + 1] = PetSkillsPage
ns.optionPages[#ns.optionPages + 1] = AspectPage
ns.optionPages[#ns.optionPages + 1] = TravelPage
Bound.InstallOptions(ns, { header = "Hunter helper", launcher = "Hunter helper: pet, ammo, aspects." })
