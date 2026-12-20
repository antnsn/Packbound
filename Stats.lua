-- The stats a hunter gears for, per spec, for the panel beside the character sheet (LibBound Stats).
-- tree: the talent tree in the game's order; the tree with the most points picks the preset, the
-- Stats options page can pick another and tick rows on or off. Row ids: lib.STAT_ROWS in LibBound.
local _, ns = ...
if ns.disabled then return end

local function Rows() return { "rhit", "agi", "rcrit", "rap", "int" } end
ns.StatPresets({
	{ key = "bm", name = "Beast Mastery", tree = 1, default = true, rows = Rows() },
	{ key = "mm", name = "Marksmanship", tree = 2, rows = Rows() },
	{ key = "surv", name = "Survival", tree = 3, rows = Rows() },
})
