--@moods: on off toggled feed
-- "The buff key looks after my pet" (petBuffKey): off → the key skips the pet card and goes on to
-- the aspect swap; the card stays and its click still calls the pet
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 883, 982, 6991, 13165, 5118 })
local s = wb.state
s.auras.player = { wb.aura("Aspect of the Hawk", 13165, 3600) }
s.bags[117] = 5
if m == "feed" then s.pet = { name = "Wolf", happiness = 1 } end
local db = { buffKey = "F" }
if m == "off" or m == "feed" then db.petBuffKey = false end
wb.login({ saved = { PackboundDB = db } })
wb.advance(7)
local key = wb.frame("PackboundBuffKey")
local function Macro() return key:GetAttribute("macrotext") end
local CALL, SWAP = "/cast [@pet,dead] Revive Pet; [nopet] Call Pet", "/cast [nocombat] Aspect of the Cheetah"
if m == "on" then
	wb.expect("on by default", wb.ns.db.petBuffKey, true)
	wb.expect("pet missing: the key calls it", Macro(), CALL)
elseif m == "off" then
	wb.expect("off: the key swaps aspects", Macro(), SWAP)
	wb.expect("the pet card still shows", wb.shown("PackboundPetFrame"), true)
	wb.check(T.macroFor("[nopet] Call Pet"), "and a click on it still calls the pet")
	wb.setAuras({}) -- no aspect: the next card is the key's
	wb.advance(1)
	wb.expect("off, no aspect up: the aspect card's cast", Macro(), "/cast [nocombat,@player] Aspect of the Hawk")
elseif m == "toggled" then
	wb.expect("on: the key calls the pet", Macro(), CALL)
	wb.ns.db.petBuffKey = false; wb.ns.Refresh(); wb.advance(1)
	wb.expect("turned off: the aspect swap", Macro(), SWAP)
	wb.ns.db.petBuffKey = true; wb.ns.Refresh(); wb.advance(1)
	wb.expect("turned on again: the pet first", Macro(), CALL)
	wb.setAuras({}) -- pet and aspect both missing: the pet card is still ahead of the aspect card
	wb.advance(1)
	wb.expect("back at its place, before the aspect card", Macro(), CALL)
else
	wb.expect("off, pet hungry: the key doesn't feed", Macro(), SWAP)
	wb.check(T.macroFor("/use item:117"), "a click on the card still feeds")
end
