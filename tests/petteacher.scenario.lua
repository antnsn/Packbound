--@moods: new known rod low instance high secret ignore family oneforall rclick combat fight tamed tamefail
-- the teacher card (PetTeacher.lua): a beast in sight that teaches your pet something new
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 883 })
local s = wb.state
s.player.level = m == "low" and 9 or 14
s.pet = { name = "Fang", family = m == "family" and "Turtle" or "Wolf", happiness = 3 }
if m == "rod" then s.bags[15908] = 1 end
if m == "instance" then s.instance = { inside = true, kind = "party", name = "Ragefire Chasm", id = 389 } end
local saved
if m == "known" then saved = { PackboundDB = { petRanks = { ["Tester-Realm"] = { Bite = { [1] = true } } } } } end
if m == "ignore" then saved = { PackboundDB = { teacherIgnore = { Bite = true } } } end
if m == "oneforall" then
	s.addons = { OneForAll = true }
	saved = { OneForAllDB = {} }
end
s.player.name, s.player.realm = "Tester", "Realm"
wb.login(saved and { saved = saved } or nil)
local ns = wb.ns
wb.advance(4)

-- the Ragged Scavenger (npc 1509, a wolf) teaches Bite 1
local beast = { name = "Ragged Scavenger", guid = "Creature-0-0-0-0-1509-00001", level = m == "high" and 20 or 3 }
if m == "family" then
	-- a turtle can't learn Prowl (cats only)
	beast = { name = "Mountain Lion", guid = "Creature-0-0-0-0-2406-00001", level = 3 }
end
if m == "secret" then beast.guid = wb.SECRET end
if m == "combat" then wb.combat(true) end
s.target = beast
wb.fire("PLAYER_TARGET_CHANGED")
local shown = wb.shown("PackboundTeacherFrame")
local card = wb.frame("PackboundTeacherFrame")

if m == "new" then
	wb.check(shown, "a new rank: the card shows")
	wb.expect("title", card.titleText:GetText(), "Ragged Scavenger teaches Bite 1")
	wb.check(card.statusText:GetText():find("Wolf (Fang)", 1, true), "says which pet can learn it")
	wb.expect("TeacherFor", ns.TeacherFor("target").rank, 1)
	s.target = nil
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.check(wb.shown("PackboundTeacherFrame"), "stays up a while after the target is gone")
	wb.advance(31)
	wb.check(not wb.shown("PackboundTeacherFrame"), "and goes after 30 seconds")
elseif m == "rclick" then
	wb.check(shown, "shows first")
	card:GetScript("OnMouseUp")(card, "RightButton")
	wb.check(not wb.shown("PackboundTeacherFrame"), "right-click hides it")
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.check(not wb.shown("PackboundTeacherFrame"), "the same beast again: still quiet")
elseif m == "fight" then
	wb.check(shown, "shows first")
	wb.check(wb.frame("PackboundTeacherTarget"):GetParent() ~= card, "the secure target button is not the card's child (the card hides in combat)")
	wb.combat(true)
	wb.advance(1)
	wb.check(not wb.shown("PackboundTeacherFrame"), "a fight starts: the card goes")
elseif m == "tamed" or m == "tamefail" then
	wb.check(shown, "shows first")
	wb.fire("UNIT_SPELLCAST_CHANNEL_START", "player", "Cast-1", 1515)
	if m == "tamed" then
		s.pet = { name = "Ragged Scavenger", family = "Wolf", happiness = 3 }
		wb.fire("UNIT_PET", "player")
	else
		wb.fire("UNIT_SPELLCAST_CHANNEL_STOP", "player", "Cast-1", 1515)
	end
	wb.fire("PLAYER_TARGET_CHANGED")
	if m == "tamed" then
		wb.expect("the kind just tamed stays quiet", ns.TeacherFor("target"), nil)
	else
		wb.check(ns.TeacherFor("target"), "an interrupted tame: it still teaches")
	end
elseif m == "oneforall" then
	wb.check(not shown, "OneForAll's own alert is on: Packbound stays quiet")
	wb.check(ns.OneForAllAlerts(), "and knows why")
else
	local why = ({ known = "Bite 1 is known", rod = "a Taming Rod in the bags", low = "below level 10",
		instance = "in a dungeon", high = "the beast is above your level", secret = "a secret GUID",
		ignore = "Bite is ignored", family = "no pet of yours can learn it", combat = "in combat" })[m]
	wb.check(not shown, "no card: " .. why)
	wb.expect("TeacherFor: " .. why, ns.TeacherFor("target"), nil)
end
