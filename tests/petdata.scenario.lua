-- the pet facts (PetData.lua, generated from OneForAll) and the shared waypoint (Vendor.lua)
local T = dofile(wb.dir .. "/tests/_hunter.lua")
T.hunter({ 883 })
wb.login()
local ns = wb.ns
wb.expect("19 Forever families", #ns.PET_FAMILIES, 19)
local bite
for _, a in ipairs(ns.PET_ABILITIES) do if a.name == "Bite" then bite = a end end
wb.check(bite, "Bite is a pet ability")
wb.expect("Bite has 8 ranks", #bite.ranks, 8)
local scavenger = false
for _, b in ipairs(bite.ranks[1].learnFrom) do if b.npcID == 1509 then scavenger = true end end
wb.check(scavenger, "the Ragged Scavenger teaches Bite 1")
wb.expect("Beast Training spell 17254", ns.PET_TEACH_SPELLS[17254][1] .. " " .. ns.PET_TEACH_SPELLS[17254][2], "Bite 1")
wb.expect("one spell per ability", ns.PET_ABILITY_SPELL.Bite, 17253)
wb.expect("no map: no waypoint, no error", ns.Waypoint(nil, 10, 10, "Kraul Bat"), false)
wb.state.maps[1420] = { name = "Tirisfal Glades", mapType = 3, parent = 1415, instance = 0, left = 0, top = 0, width = 1000, height = 1000 }
wb.expect("a waypoint on a zone map", ns.Waypoint(1420, 36.6, 60.8, "Ragged Scavenger"), true)
wb.expect("percent becomes 0-1", wb.state.waypoint.position.x, 0.366)
