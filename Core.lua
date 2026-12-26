-- Packbound: the Hunter addon of the Bound family, built on LibBound-1.0 (the shared core).
-- This file sets the addon up; every other file returns at once on a non-hunter (ns.disabled).
local addonName, ns = ...
local Bound = LibStub("LibBound-1.0")

-- Classic IDs; Forever follows Classic content. Checked in game before each release.
ns.DATA = {
	-- usable for a few seconds: Mongoose Bite after the target dodges, Counterattack (talent) after you parry
	mongoose = { 1495, 14269, 14270, 14271 },
	counterattack = { 19306, 1242634, 20909, 20910 }, -- 1242634: Forever's rank 2 (wowhead Forever spellbook)
	callPet = 883, revivePet = 982, feedPet = 6991,
	aspects = {
		Hawk = 13165, Monkey = 13163, Wild = 20043, Beast = 13161, Cheetah = 5118, Pack = 13159,
	},
	-- further ranks (same name): learned when any is known. Beast's are Forever's (level 30 there)
	aspectRanks = { Beast = { 1299445, 1299446, 1299447 }, Wild = { 20190 } },
	-- Trueshot Aura is trained on Forever (a talent in Classic), lowest rank first; 1299346/1299348 are
	-- Forever's ranks 1-2 (wowhead Forever talent and spellbook changes)
	trueshot = { 1299346, 1299348, 19506, 20905, 20906 },
	ammoSlot = 0, rangedSlot = 18,
	-- weapon subclasses that shoot ammo: bows, guns, crossbows
	ammoWeapons = { [2] = true, [3] = true, [18] = true },
}

ns.disabled = Bound:NewAddon(addonName, ns, {
	class = "HUNTER",
	title = "Packbound",
	prefix = "d9a35a",
	db = "PackboundDB",
	slash = { "/pack", "/packbound" },
	commands = {
		ammo = { fn = function() if ns.WaypointToAmmo then ns.WaypointToAmmo() end end,
			help = "set a waypoint to the nearest ammo vendor" },
		pets = { fn = function(arg) if ns.OpenPets then ns.OpenPets(arg) end end,
			help = "open the Pets window: abilities, families, tames (/pack pets tames)" },
		pet = { fn = function() if ns.PetReport then ns.PetReport() end end,
			help = "say what Packbound sees about your pet (happiness, food)" },
	},
	media = "Interface\\AddOns\\Packbound\\Media\\",
	defaults = {
		skin = "wild",
		pet = true, petBuffKey = true, petContent = false, petDied = {}, -- character -> true while the pet is dead -- warn when the pet is only content, not just unhappy
		ptPoint = { "CENTER", "UIParent", "CENTER", -250, 200 },
		petMood = true, pmSize = 32, -- the wolf mood icon (PetMood.lua)
		pmPoint = { "CENTER", "UIParent", "CENTER", -400, 200 },
		petRanks = {}, petRanksImported = {}, petStable = {}, -- character -> known pet ability ranks, OneForAll read, stabled pets (PetRanks.lua)
		teacher = true, teacherSound = false, teacherChat = false, teacherLower = false, -- the teacher card (PetTeacher.lua)
		teacherIgnore = { Cower = true }, -- abilities that never show it
		petsMine = true, -- the Pets window: only abilities my pets can learn
		trPoint = { "CENTER", "UIParent", "CENTER", 0, 200 },
		ammo = true, ammoBags = true, ammoLow = 200, vendors = {}, -- NPC id -> an ammo vendor met in play (Vendor.lua)
		amPoint = { "CENTER", "UIParent", "CENTER", 250, 200 },
		aspect = true, aspectChoice = "Hawk",
		aspectSwap = true, travelChoice = "Cheetah", -- the buff key swaps travel and fighting aspect (Aspect.lua)
		travelTarget = "Off", travelCombat = "Off", travelMount = false, travelSwim = false, -- Cheetah/Pack when you target an enemy: Off/Warn/Remove; when a fight starts: Off/Warn/Remove; off when you mount or swim
		asPoint = { "CENTER", "UIParent", "CENTER", -250, 140 },
		trueshot = true, trueshotMinutes = 1, trueshotSound = false, trueshotIcon = true, trueshotKeep = true,
		taPoint = { "CENTER", "UIParent", "CENTER", 250, 140 },
		wrPoint = { "CENTER", "UIParent", "CENTER", 0, 320 },
		wfPoint = { "CENTER", "UIParent", "CENTER", 0, 260 },
	},
})
