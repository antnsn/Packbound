--@moods: off warn remove friendly dead hawk combat combatoff secret combatremove combatblocked
-- Cheetah or the Pack when you target an enemy or when a fight starts (warn or remove)
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 13165, 13163, 5118, 13159 })
local s = wb.state
s.auras.player = { wb.aura(m == "hawk" and "Aspect of the Hawk" or "Aspect of the Cheetah", m == "hawk" and 13165 or 5118, 3600) }
local cancelled
local db = { travelTarget = "Warn", travelCombat = "Warn" }
if m == "off" then db.travelTarget, db.travelCombat = "Off", "Off" end
if m == "combatoff" then db.travelCombat = "Off" end
if m == "remove" then db.travelTarget = "Remove" end
if m == "secret" then db.travelTarget = "Remove" end
if m == "combatremove" or m == "combatblocked" then db.travelCombat = "Remove" end
wb.login({ saved = { PackboundDB = db } })
rawset(wb.G, "CancelUnitBuff", function(unit, i)
	if s.inCombat then error("blocked in combat") end
	cancelled = s.auras.player[i] and s.auras.player[i].name
	table.remove(s.auras.player, i)
end)
wb.advance(7)
local function warnings()
	local n = 0
	for _, l in ipairs(wb.log) do if l:find("[raidwarning]", 1, true) and l:find("is still up", 1, true) then n = n + 1 end end
	return n
end

if m == "combatremove" then
	-- the client runs PLAYER_REGEN_DISABLED before combat lockdown begins
	wb.fire("PLAYER_REGEN_DISABLED")
	wb.advance(1)
	wb.expect("a fight starts in Cheetah: it is cancelled", cancelled, "Aspect of the Cheetah")
	wb.check(wb.printed("Aspect of the Cheetah removed: a fight started"), "says so in chat")
	wb.expect("no warning when it went", warnings(), 0)
	return
end

if m == "combat" or m == "combatoff" or m == "secret" or m == "combatblocked" then
	s.secret = true
	wb.combat(true)
	wb.advance(1)
	if m == "combatoff" then
		wb.expect("fight warning off: no warning", warnings(), 0)
	else
		wb.expect("a fight in Cheetah: one warning", warnings(), 1)
		wb.check(wb.printed("Aspect of the Cheetah is still up"), "it names the aspect")
	end
	if m == "combatblocked" then wb.expect("already locked: nothing cancelled", cancelled, nil) end
	if m == "secret" then
		s.target = { name = "Kobold", guid = "Creature-0-0-0-0-6-1", enemy = true }
		wb.fire("PLAYER_TARGET_CHANGED")
		wb.advance(4)
		wb.expect("in combat: nothing cancelled", cancelled, nil)
		wb.expect("and no second warning from the target", warnings(), 1)
	end
	return
end

s.target = { name = "Kobold", guid = "Creature-0-0-0-0-6-1", enemy = m ~= "friendly", dead = m == "dead" }
wb.fire("PLAYER_TARGET_CHANGED")
wb.advance(1)
if m == "warn" then
	wb.expect("enemy targeted in Cheetah: a warning", warnings(), 1)
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.expect("tab-targeting right after: no second warning", warnings(), 1)
	wb.advance(4)
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.expect("a few seconds later: again", warnings(), 2)
elseif m == "remove" then
	wb.expect("enemy targeted: Cheetah cancelled", cancelled, "Aspect of the Cheetah")
	wb.check(wb.printed("Aspect of the Cheetah removed"), "says so in chat")
	wb.expect("no warning when it went", warnings(), 0)
else
	wb.expect(m .. ": no warning", warnings(), 0)
	wb.expect(m .. ": nothing cancelled", cancelled, nil)
end
