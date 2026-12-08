--@moods: mount swim off pack combat
-- Cheetah or the Pack off when you mount or start swimming (out of combat, both off by default)
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 13165, 13163, 5118, 13159 })
local s = wb.state
local pack = m == "pack"
s.auras.player = { wb.aura(pack and "Aspect of the Pack" or "Aspect of the Cheetah", pack and 13159 or 5118, 3600) }
local db = { travelMount = m ~= "off", travelSwim = m ~= "off" }
wb.login({ saved = { PackboundDB = db } })
local cancelled
rawset(wb.G, "CancelUnitBuff", function(_, i)
	if s.inCombat then error("blocked in combat") end
	cancelled = s.auras.player[i] and s.auras.player[i].name
	table.remove(s.auras.player, i)
end)
local swimming = false
rawset(wb.G, "IsSwimming", function() return swimming end)
wb.advance(7)

if m == "combat" then
	wb.combat(true)
	swimming = true
	wb.advance(2)
	wb.expect("in combat: nothing removed", cancelled, nil)
	return
end
if m == "swim" then
	swimming = true
	wb.advance(2)
else
	s.mounted = true
	wb.fire("PLAYER_MOUNT_DISPLAY_CHANGED")
	wb.advance(1)
end
if m == "off" then
	wb.expect("both off: nothing removed", cancelled, nil)
	swimming = true; wb.advance(2)
	wb.expect("both off: swimming removes nothing", cancelled, nil)
else
	local want = pack and "Aspect of the Pack" or "Aspect of the Cheetah"
	wb.expect("removed", cancelled, want)
	wb.check(wb.printed(want .. " removed"), "it says so in chat")
end
