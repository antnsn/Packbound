--@moods: mongoose counterattack ranks unknown options painted
-- Mongoose Bite and Counterattack (Procs.lua, LibBound ReactiveWatch): shown while usable
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({})
local s = wb.state
if m ~= "unknown" then
	s.spells[1495] = "Mongoose Bite"
	if m == "ranks" then s.spells[14270] = "Mongoose Bite" end
	s.spells[19306] = "Counterattack"
end
wb.login()
local answer = {}
local asked = {}
wb.G.C_Spell.IsSpellUsable = function(id) asked[#asked + 1] = id; return answer[id] or false, false end
wb.fire("SPELL_UPDATE_USABLE")
wb.advance(2)
local ns = wb.ns
local MB, CA = "PackboundMongooseReact", "PackboundCounterattackReact"
wb.check(not wb.shown(MB) and not wb.shown(CA), "nothing to press yet: hidden")
local function light(id, u) answer[id] = u; wb.fire("SPELL_UPDATE_USABLE"); wb.advance(0.1) end
if m == "mongoose" then
	light(1495, true)
	wb.check(wb.shown(MB) and not wb.shown(CA), "target dodged: Mongoose Bite only")
	light(1495, false)
	wb.check(not wb.shown(MB), "window over: hidden")
elseif m == "counterattack" then
	light(19306, true)
	wb.check(wb.shown(CA) and not wb.shown(MB), "you parried: Counterattack only")
elseif m == "ranks" then
	light(14270, true)
	wb.check(wb.shown(MB), "the highest known rank is the one asked")
elseif m == "unknown" then
	light(1495, true); light(19306, true)
	wb.check(not wb.shown(MB) and not wb.shown(CA), "not learned: hidden")
elseif m == "painted" then
	light(1495, true)
	local mb, ca = ns.reactiveWatches[1], ns.reactiveWatches[2]
	wb.check(mb.painted:IsShown() and not mb.classic:IsShown(), "Mongoose Bite painted by default")
	wb.expect("on the sheet while it plays", mb.paintTex:GetTexture(), ns.MEDIA .. "MongooseBiteLoop")
	light(19306, true)
	wb.check(ca.painted:IsShown() and not ca.classic:IsShown(), "Counterattack painted too")
	wb.expect("its own sheet", ca.paintTex:GetTexture(), ns.MEDIA .. "CounterattackLoop")
elseif m == "options" then
	wb.slash("/pack")
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "Procs" then ns.optionsState.Select(i) end end
	local found = {}
	for _, f in ipairs(wb.frames()) do
		for _, r in ipairs(f.__regions or {}) do
			if r.__text and r:IsVisible() then found[r.__text] = true end
		end
	end
	wb.check(found["Show Mongoose Bite"] and found["Show Counterattack"], "the Procs page has a switch for each")
end
