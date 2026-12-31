--@moods: trueshot aspect page
-- "Show when" per reminder (LibBound 98): Always, Only in a group, Hide in raid. It gates the card, its
-- warning and what the buff key casts; the Reminders page has a row per reminder.
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local R = dofile(wb.dir .. "/Libs/LibBound/tests/reminders.lua")
local m = wb.mood
local KNOWN = { trueshot = { 19506 }, aspect = { 13165 } }
T.hunter(KNOWN[m] or {})
wb.login()
local ns = wb.ns
wb.advance(7)
if m == "trueshot" then
	R.Card(ns, "trueshot", "PackboundTrueshotFrame", { spell = "Trueshot Aura", key = "PackboundBuffKey" })
elseif m == "aspect" then
	R.Card(ns, "aspect", "PackboundAspectFrame", { spell = "Aspect of the Hawk", key = "PackboundBuffKey", fight = false })
elseif m == "page" then
	R.Rows(ns, { "Aspect", "Trueshot Aura", "Well-Rested", "Well Fed", "Camp Benefits" })
	R.Sliders(ns, { "Trueshot Aura" })
end
