--@moods: ellesmere blizzard closed wand off combat
-- the nearest ammo vendor on the open bags: EllesmereUIBags' window or Blizzard's; a click sets the waypoint
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({})
local s = wb.state
s.pos = { map = 1411, x = 0.50, y = 0.50 } -- Durotar
if m == "wand" then s.items[2504].subclassID = 19 end -- not a bow
wb.login({ saved = { PackboundDB = m == "off" and { ammoBags = false } or nil } })
wb.ns.AMMO_VENDORS = { { npc = 1, name = "Near Bowyer", map = 1411, x = 0.52, y = 0.48, side = "H", arrows = { 2512 }, bullets = {} } }
wb.ns.VendorsChanged()
local G = wb.G
local bags = G.CreateFrame("Frame", m == "blizzard" and "ContainerFrame1" or "EUI_MainBagFrame", G.UIParent)
bags:SetSize(400, 300)
bags:SetPoint("CENTER")
bags:Hide()
wb.advance(1)
wb.expect("hidden while the bags are shut", wb.shown("PackboundBagAmmoFrame"), false)
if m ~= "closed" then bags:Show() end
if m == "combat" then wb.combat(true) end
wb.advance(1)
local card = wb.frame("PackboundBagAmmoFrame")
if m == "ellesmere" or m == "blizzard" then
	wb.expect("shown with the " .. m .. " bags", wb.shown("PackboundBagAmmoFrame"), true)
	wb.expect("names the vendor", card.titleText:GetText(), "Ammo: Near Bowyer")
	card:GetScript("OnMouseUp")(card, "LeftButton")
	wb.expect("a click sets the waypoint", wb.state.waypoint and wb.state.waypoint.uiMapID, 1411)
	bags:Hide()
	wb.advance(1)
	wb.expect("gone with the bags", wb.shown("PackboundBagAmmoFrame"), false)
else
	wb.expect("no card (" .. m .. ")", wb.shown("PackboundBagAmmoFrame"), false)
end
