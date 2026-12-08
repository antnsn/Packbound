--@moods: ghost
-- Running back as a spirit: no reminder cards (LibBound 67), and they come back once alive.
-- Trueshot Aura is a buff timer: it only shows its card on a change of mode, so it checks SyncLife.
local T = dofile(wb.dir .. "/tests/_hunter.lua")
T.hunter({ 13165, 13163, 5118, 19506 })
local s = wb.state
s.auras.player = {}
wb.login({ saved = { PackboundDB = { aspectChoice = "Hawk" } } })
wb.advance(7)
local function both(label, want)
	wb.expect(label .. ": aspect card", wb.shown("PackboundAspectFrame"), want)
	wb.expect(label .. ": trueshot card", wb.shown("PackboundTrueshotFrame"), want)
end
both("alive, nothing up", true)
s.dead = true
wb.fire("PLAYER_DEAD")
both("dead", false)
wb.fire("PLAYER_ALIVE") -- released: a ghost
wb.setAuras({})
wb.advance(3)
both("ghost", false)
s.dead = false
wb.fire("PLAYER_UNGHOST")
both("alive again", true)
