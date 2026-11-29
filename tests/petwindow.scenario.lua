--@moods: open filter mine families tames go rank
-- the Pets window (PetWindow.lua): /pack pets, the three tabs, search, waypoints, right-click ranks
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 883 })
local s = wb.state
s.player.level = 14
s.pet = { name = "Shelly", family = "Turtle", happiness = 3 }
wb.login()
local ns = wb.ns
wb.advance(4)

local function names(list) local t = {} for _, e in ipairs(list) do t[e.name] = true end return t end

if m == "open" then
	wb.slash("/pack pets")
	wb.check(wb.shown("PackboundPets"), "/pack pets opens the window")
	local esc = false
	for _, n in ipairs(wb.G.UISpecialFrames) do if n == "PackboundPets" then esc = true end end
	wb.check(esc, "Escape closes it")
	wb.check(#ns.PetsLines() > 0, "the abilities tab lists something")
	wb.slash("/pack pets")
	wb.check(not wb.shown("PackboundPets"), "a second /pack pets closes it")
	wb.slash("/pack pets tames")
	wb.check(wb.shown("PackboundPets"), "/pack pets tames opens on Tames")
elseif m == "filter" then
	ns.db.petsMine = false
	wb.check(names(ns.PetsFilter("abilities", "bite")).Bite, "search finds Bite")
	wb.check(names(ns.PetsFilter("abilities", "SCAVENGER")).Bite, "and by a beast that teaches it, any case")
	local ok = pcall(ns.PetsFilter, "abilities", "(rare")
	wb.check(ok, "pattern characters in the search: no error")
	wb.expect("nothing for nonsense", #ns.PetsFilter("abilities", "zzzz"), 0)
elseif m == "mine" then
	local got = names(ns.PetsFilter("abilities", ""))
	wb.check(got["Shell Shield"], "a turtle's own ability is listed")
	wb.check(not got.Prowl, "a cat's ability is not (only what my pets can learn)")
	ns.db.petsMine = false
	wb.check(names(ns.PetsFilter("abilities", "")).Prowl, "with the filter off, everything")
elseif m == "families" then
	wb.expect("19 families", #ns.PetsFilter("families", ""), 19)
	wb.check(names(ns.PetsFilter("families", "fruit")).Bat, "search by diet")
elseif m == "tames" then
	wb.check(names(ns.PetsFilter("tames", "humar")).Humar_the_Pridelord == nil and names(ns.PetsFilter("tames", "humar"))["Humar the Pridelord"], "finds Humar the Pridelord")
	local list = ns.PetsFilter("tames", "")
	wb.expect("your own family first", list[1].family, "Turtle")
elseif m == "go" then
	s.maps[1420] = { name = "Tirisfal Glades", mapType = 3, parent = 1415, instance = 0, left = 0, top = 0, width = 1000, height = 1000 }
	ns.PetsGo({ name = "Ragged Scavenger", zone = "Tirisfal Glades", mapID = 1420, x = 36.6, y = 60.8 })
	wb.check(s.waypoint and s.waypoint.uiMapID == 1420, "a beast with a spot: waypoint")
	wb.check(wb.printed("waypoint: Ragged Scavenger"), "and says so")
	ns.PetsGo({ name = "Kraul Bat", zone = "Razorfen Kraul" })
	wb.check(wb.printed("Kraul Bat lives in Razorfen Kraul"), "a dungeon mob: says the zone")
elseif m == "rank" then
	ns.db.petsMine = false
	wb.slash("/pack pets")
	local function find(pred) for _, l in ipairs(ns.PetsLines()) do if pred(l) then return l end end end
	local bite = find(function(l) return l.text == "Bite" end)
	bite.click()
	wb.G.PackboundPets:GetScript("OnShow")() -- redraw
	local r3 = find(function(l) return l.rclick and l.text:find("Rank 3", 1, true) end)
	wb.check(r3, "Bite opens to its ranks")
	r3.rclick()
	wb.check(ns.HasRank("Bite", 3), "right-click on a rank marks it learned")
end
