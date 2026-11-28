--@moods: happy content unhappy off nopet nofood cat
-- the pet's mood icon (PetMood.lua): the wolf for its happiness while a living pet is out; a click
-- feeds it a food from the bags; the pet card shows the same wolf when it asks for food
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 883, 982, 6991 })
local s = wb.state
local happy = ({ happy = 3, content = 2, unhappy = 1, off = 3, nofood = 1, cat = 1 })[m]
if happy then s.pet = { name = "Wolf", happiness = happy } end
if m == "nofood" then s.items[117].petFood = false end
s.bags[117] = 5
wb.login({ saved = { PackboundDB = { petMood = m ~= "off" } } })
-- the stand-in client knows no pet families: a wolf, or a cat
rawset(wb.G, "UnitCreatureFamily", function(u) return u == "pet" and s.pet and (m == "cat" and "Cat" or "Wolf") or nil end)
wb.advance(3)
local icon = wb.frame("PackboundPetMoodFrame")
local MEDIA = "Interface\\AddOns\\Packbound\\Media\\"
if m == "off" then
	wb.expect("off: no mood icon", wb.shown("PackboundPetMoodFrame"), false)
elseif m == "nopet" then
	wb.expect("no pet: no mood icon", wb.shown("PackboundPetMoodFrame"), false)
elseif m == "cat" then
	wb.expect("a cat: the mood icon shows", wb.shown("PackboundPetMoodFrame"), true)
	wb.expect("a cat wears the cat", icon.tex:GetTexture(), MEDIA .. "PetCatUnhappy")
	wb.expect("on the feed card too", wb.frame("PackboundPetFrame").icon:GetTexture(), MEDIA .. "PetCatUnhappy")
else
	local want = ({ happy = "PetWolfHappy", content = "PetWolfContent", unhappy = "PetWolfUnhappy", nofood = "PetWolfUnhappy" })[m]
	wb.expect("the mood icon shows", wb.shown("PackboundPetMoodFrame"), true)
	local tex = icon.tex
	wb.expect("with the " .. want .. " wolf", tex:GetTexture(), MEDIA .. want)
	if m == "nofood" then
		wb.expect("no food: no click", icon:GetAttribute("type1"), nil)
	else
		wb.expect("a click feeds it", icon:GetAttribute("macrotext1"), "/cast Feed Pet\n/use item:117")
	end
	if m == "unhappy" or m == "nofood" then
		local card = wb.frame("PackboundPetFrame")
		wb.expect("the feed card wears the same wolf", card.icon:GetTexture(), MEDIA .. want)
	end
	if m == "happy" then
		s.pet = nil
		wb.fire("UNIT_PET", "player")
		wb.advance(3)
		wb.expect("pet gone: icon gone", wb.shown("PackboundPetMoodFrame"), false)
	end
end
