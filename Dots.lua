-- Your stings and Hunter's Mark on your target, with the time left drawn by the game (LibBound DotWatch).
-- Spell IDs and durations are Classic values, placeholders until checked in game (bead); every known
-- rank is also found by name in your spellbook. Stings: one at a time, one slot.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallDotWatch(ns, {
	{ key = "mark", name = "Hunter's Mark", icon = 132212, duration = 120, ids = { 1130, 14323, 14324, 14325 } },
	{ key = "serpent", group = "sting", groupName = "Stings", name = "Serpent Sting", icon = 132204, duration = 15,
		ids = { 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295 } },
	{ key = "viper", group = "sting", name = "Viper Sting", icon = 132157, duration = 8, ids = { 3034, 14279, 14280 } },
	{ key = "scorpid", group = "sting", name = "Scorpid Sting", icon = 132169, duration = 20,
		ids = { 3043, 14275, 14276, 14277 } },
})
