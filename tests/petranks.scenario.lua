--@moods: login guard tab chat client import toggle stable
-- known pet ability ranks (PetRanks.lua): from the game at login, a learned-spell event, the
-- "you have learned" chat line (also in the client's language), OneForAll's saved ranks, a
-- right-click, and the stabled pets' families
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 883 })
local s = wb.state
s.player.level = 14
if m == "login" then
	s.spells[17254], s.spells[17262] = "Bite", "Bite"
elseif m == "guard" then
	-- a client that says yes to every Beast Training spell doesn't know them: store nothing
	local data = assert(loadfile(wb.dir .. "/PetData.lua"))
	local fake = {}
	setfenv(data, setmetatable({}, { __index = _G }))("Packbound", fake)
	for id in pairs(fake.PET_TEACH_SPELLS) do s.spells[id] = "Spell" end
end

local saved
if m == "import" then
	s.addons = { OneForAll = true }
	saved = { OneForAllCharDB = { petAbilities = { Bite = 3, Claw = { [1] = true, [2] = true } } } }
end
wb.login(saved and { saved = saved } or nil)
local function errs()
	rawset(wb.G, "ERR_LEARN_SPELL_S", "You have learned a new spell: %s.")
	rawset(wb.G, "ERR_LEARN_ABILITY_S", "You have learned a new ability: %s.")
	rawset(wb.G, "ERR_PET_LEARN_ABILITY_S", "Your pet has learned a new ability: %s.")
	rawset(wb.G, "ERR_PET_LEARN_SPELL_S", "Your pet has learned a new spell: %s.")
end
errs()
local ns = wb.ns
wb.advance(4) -- the login scan runs after 3 seconds

if m == "login" then
	wb.expect("Bite: the highest rank the game says is known", ns.KnownRank("Bite"), 2)
	wb.expect("Claw unknown", ns.KnownRank("Claw"), 0)
elseif m == "guard" then
	wb.expect("nothing stored when the game says yes to everything", ns.KnownRank("Bite"), 0)
elseif m == "tab" then
	wb.fire("LEARNED_SPELL_IN_TAB", 2980, 1)
	wb.check(ns.HasRank("Claw", 1), "a learned Beast Training spell counts")
elseif m == "chat" then
	wb.fire("CHAT_MSG_SYSTEM", "You have learned a new ability: |cff71d5ff|Hspell:17263|h[Bite]|h|r.")
	wb.check(ns.HasRank("Bite", 3), "the linked spell names ability and rank")
	wb.fire("CHAT_MSG_SYSTEM", "You have learned a new spell: [Growl] (Rank 2).")
	wb.check(ns.HasRank("Growl", 2), "the rank in the text")
	wb.fire("CHAT_MSG_SYSTEM", "You have learned a new spell: [Bite].")
	wb.expect("no rank and Bite has eight: nothing guessed", ns.KnownRank("Bite"), 3)
	wb.fire("CHAT_MSG_SYSTEM", "You have learned a new spell: [Hearthstone].")
	wb.check(not wb.takeErrors()[1], "a spell that is no pet ability: no error")
elseif m == "client" then
	s.spells[17253] = "Biss" -- the German client's name for Bite
	wb.fire("CHAT_MSG_SYSTEM", "You have learned a new ability: [Biss] (Rang 4).")
	wb.check(ns.HasRank("Bite", 4), "the client's own name maps back to Bite")
elseif m == "import" then
	wb.check(ns.HasRank("Bite", 3), "OneForAll's old plain number")
	wb.check(ns.HasRank("Claw", 2) and ns.HasRank("Claw", 1), "OneForAll's rank set")
	ns.ToggleRank("Bite", 3)
	wb.relog()
	wb.advance(4)
	wb.check(not wb.ns.HasRank("Bite", 3), "imported once: a rank turned off stays off")
elseif m == "toggle" then
	ns.ToggleRank("Bite", 3)
	wb.check(ns.HasRank("Bite", 3), "right-click marks a rank")
	ns.ToggleRank("Bite", 3)
	wb.check(not ns.HasRank("Bite", 3), "and unmarks it")
	wb.relog()
	wb.advance(4)
	wb.ns.ToggleRank("Claw", 2)
	wb.relog()
	wb.check(wb.ns.HasRank("Claw", 2), "saved for this character")
elseif m == "stable" then
	s.pet = { name = "Fang", family = "Wolf", happiness = 3 }
	rawset(wb.G, "C_StableInfo", { GetStablePetInfo = function(i)
		if i == 1 then return { name = "Hoot", level = 12, familyName = "Owl" } end
	end })
	wb.fire("PET_STABLE_SHOW")
	local fams = ns.MyFamilies()
	wb.check(fams.Wolf and fams.Wolf:find("Fang", 1, true), "the active pet's family")
	wb.check(fams["Bird of Prey"] and fams["Bird of Prey"]:find("Hoot", 1, true), "Owl is the Bird of Prey family, from the stable")
	local shell
	for _, a in ipairs(ns.PET_ABILITIES) do if a.name == "Growl" then shell = a end end
	wb.expect("Growl: every family of yours", #ns.CanLearn(shell, fams), 2)
end
