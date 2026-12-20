--@moods: presets off
-- the stats panel beside the character sheet (LibBound Stats, tests/stats.lua): each spec shows
-- its rows in order and is never empty, rows are switched on the Stats page, hit reads "x% / cap",
-- the master switch turns it all off, and the text stays inside the box
local T = dofile(wb.dir .. "/tests/_hunter.lua")
T.hunter({ 883, 13165 })
if wb.mood == "off" then
	wb.login({ saved = { PackboundDB = { stats = false } } })
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Off(wb.ns)
else
	wb.login()
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Fake()
	local rows = { "rhit", "agi", "rcrit", "rap", "int" }
	S.Run(wb.ns, {
		{ trees = { 0, 0, 0 }, name = "Beast Mastery", rows = rows }, -- no talent point yet
		{ trees = { 31, 0, 20 }, name = "Beast Mastery", rows = rows },
		{ trees = { 0, 31, 20 }, name = "Marksmanship", rows = rows },
		{ trees = { 5, 10, 36 }, name = "Survival", rows = rows },
	})
end
