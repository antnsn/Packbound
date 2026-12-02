--@moods: target nameplate starred nowaypoint off merchant pressed retarget
-- after a waypoint to the ammo vendor, the buff key stars it once you can see it (/tm: addons can't mark)
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 13165 })
local s = wb.state
s.pos = { map = 1411, x = 0.50, y = 0.50 }
s.auras.player = { wb.aura("Aspect of the Hawk", 13165, 3600) }
wb.login({ saved = { PackboundDB = { buffKey = "F", aspectSwap = false, ammoMark = m ~= "off" } } })
wb.ns.AMMO_VENDORS = { { npc = 3089, name = "Near Bowyer", map = 1411, x = 0.52, y = 0.48, side = "H", arrows = { 2512 }, bullets = {} } }
wb.ns.VendorsChanged()
if m ~= "nowaypoint" then wb.slash("/pack ammo") end
local unit = m == "nameplate" and "nameplate3" or "target"
local G = wb.G
local guid = "Creature-0-0-0-0-3089-0000000000"
rawset(G, "UnitGUID", function(u) if u == unit or (m == "merchant" and u == "npc") then return guid end end)
rawset(G, "GetRaidTargetIndex", function(u) if m == "starred" and u == unit then return 1 end end)
if m == "merchant" then wb.fire("MERCHANT_SHOW") end
wb.advance(1)
local mt = wb.frame("PackboundBuffKey"):GetAttribute("macrotext")
if m == "pressed" then
	local key = wb.frame("PackboundBuffKey")
	wb.expect("set up to star it", mt, "/tm [@target] 1")
	key:GetScript("PostClick")(key, "LeftButton", true)
	key:GetScript("PostClick")(key, "LeftButton", false)
	wb.advance(0.1)
	wb.expect("after the press: not again (it would take the star off)", key:GetAttribute("macrotext"), "")
elseif m == "retarget" then
	wb.expect("set up to star it", mt, "/tm [@target] 1")
	rawset(G, "UnitGUID", function(u) if u == "target" then return "Creature-0-0-0-0-1234-0000000000" end end)
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.expect("another target: rewritten at once", wb.frame("PackboundBuffKey"):GetAttribute("macrotext"), "")
elseif m == "target" or m == "nameplate" then
	wb.expect("the key stars the vendor (" .. unit .. ")", mt, "/tm [@" .. unit .. "] 1")
else
	wb.expect("no star (" .. m .. ")", mt, "")
end
