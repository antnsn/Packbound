-- Known pet ability ranks: which rank of each pet ability (Bite, Claw, Growl ...) this hunter has
-- learned, per character, so the teacher card and the Pets window know what is new. Read from the
-- game, never typed in:
--   1. at login and when the spellbook changes: IsPlayerSpell on every Beast Training spell ID
--      (ignored when the game says yes to nearly all of them: then it doesn't know them)
--   2. a learned-spell event carrying a Beast Training spell ID
--   3. the "You have learned a new ability: ..." chat line, matched with the client's own texts:
--      the linked spell first, then "(Rank N)" in the text, then the spell's subtext; rank 1 only
--      for an ability that has one rank
--   4. once per character, the ranks OneForAll saved (when it is loaded)
--   5. a right-click on a rank in the Pets window (ns.ToggleRank)
-- Only ever adds, except 5. The pet's own spellbook doesn't count: a freshly tamed pet lists
-- abilities the hunter hasn't learned yet.
-- ns.KnownRank(ability) -> highest known rank (0 none)   ns.HasRank(ability, rank) -> bool
-- ns.ToggleRank(ability, rank)   ns.AbilityEnglish(clientName) -> English name or nil
-- ns.MyFamilies() -> { [family] = "Fang" or "Hoot, stabled" }   ns.CanLearn(ability, fams) -> { "Wolf (Fang)", ... }
-- ns.OnRanksChanged(fn): fn() after any change   ns.AbilityIcon(ability) -> texture path
local _, ns = ...
if ns.disabled then return end

local function Safe(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, v, w = pcall(fn, ...)
	if not ok or ns.IsSecret(v) then return nil end
	return v, w
end

local function Me() return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?") end
local function Ranks()
	local all = ns.db.petRanks
	all[Me()] = all[Me()] or {}
	return all[Me()]
end

local listeners = {}
function ns.OnRanksChanged(fn) listeners[#listeners + 1] = fn end
local function Changed() for _, fn in ipairs(listeners) do pcall(fn) end end

local function Add(ability, rank)
	if not (ability and rank and ns.PET_ABILITY_SPELL[ability]) then return false end
	local t = Ranks()
	t[ability] = t[ability] or {}
	if t[ability][rank] then return false end
	t[ability][rank] = true
	return true
end

function ns.KnownRank(ability)
	local best = 0
	for r in pairs(Ranks()[ability] or {}) do if r > best then best = r end end
	return best
end

function ns.HasRank(ability, rank)
	local set = Ranks()[ability]
	return set and set[rank or 1] and true or false
end

function ns.ToggleRank(ability, rank)
	local t = Ranks()
	local set = t[ability] or {}
	set[rank] = (not set[rank]) or nil
	t[ability] = next(set) and set or nil
	Changed()
end

local function RankCount(ability)
	for _, a in ipairs(ns.PET_ABILITIES) do
		if a.name == ability then return #(a.ranks or {}) end
	end
	return 0
end

-- the client's name of an ability (German "Biss") -> the data's English name ("Bite")
local byClient
function ns.AbilityEnglish(name)
	if not name then return nil end
	if ns.PET_ABILITY_SPELL[name] then return name end
	if not byClient then
		byClient = {}
		for en, id in pairs(ns.PET_ABILITY_SPELL) do
			local n = Safe(C_Spell.GetSpellName, id)
			if type(n) == "string" and n ~= "" then byClient[n] = en end
		end
	end
	return byClient[name]
end

-- 1. every rank the game says the hunter knows
local function ScanSpells()
	local hits, all = {}, 0
	for id, e in pairs(ns.PET_TEACH_SPELLS) do
		all = all + 1
		if Safe(IsPlayerSpell, id) then hits[#hits + 1] = e end
	end
	if all == 0 or #hits > all * 0.9 then return end
	local changed = false
	for _, e in ipairs(hits) do if Add(e[1], e[2]) then changed = true end end
	if changed then Changed() end
end
local scanPending
local function ScanSoon()
	if scanPending then return end
	scanPending = true
	C_Timer.After(1, function() scanPending = nil; ScanSpells() end)
end

-- 2. a learned spell by ID
local function NoteSpell(id)
	local e = id and ns.PET_TEACH_SPELLS[id]
	if not e then return false end
	if Add(e[1], e[2]) then Changed() end
	return true
end

-- 3. the chat line
local patterns
local function Patterns()
	if patterns then return patterns end
	patterns = {}
	for _, g in ipairs({ "ERR_LEARN_ABILITY_S", "ERR_LEARN_SPELL_S", "ERR_PET_LEARN_ABILITY_S", "ERR_PET_LEARN_SPELL_S" }) do
		local f = rawget(_G, g)
		if type(f) == "string" and f:find("%s", 1, true) then
			patterns[#patterns + 1] = "^" .. f:gsub("[%(%)%.%[%]%*%+%-%?%^%$]", "%%%0"):gsub("%%s", "(.+)") .. "$"
		end
	end
	return patterns
end

local function NoteMessage(msg)
	if type(msg) ~= "string" or ns.IsSecret(msg) then return end
	for _, pat in ipairs(Patterns()) do
		local what = msg:match(pat)
		if what then
			local id = tonumber(what:match("|Hspell:(%d+)"))
			if NoteSpell(id) then return end
			local plain = what:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H[^|]*|h", ""):gsub("|h", "")
			local name, sub = plain:match("^%[?(.-)%]?%s*%((.-)%)$")
			name = name or plain:match("^%[?(.-)%]?$")
			local en = ns.AbilityEnglish(name)
			if not en then return end
			local rank = sub and tonumber(sub:match("(%d+)"))
			if not rank and id then
				local st = Safe(C_Spell.GetSpellSubtext, id)
				rank = type(st) == "string" and tonumber(st:match("(%d+)")) or nil
			end
			if not rank and RankCount(en) <= 1 then rank = 1 end
			if rank and Add(en, rank) then Changed() end
			return
		end
	end
end

-- 4. OneForAll's saved ranks, once per character
local function ImportOneForAll()
	local done = ns.db.petRanksImported
	if done[Me()] then return end
	if not Safe(C_AddOns.IsAddOnLoaded, "OneForAll") then return end
	local db = rawget(_G, "OneForAllCharDB")
	local old = type(db) == "table" and db.petAbilities
	if type(old) ~= "table" then return end
	for ability, v in pairs(old) do
		local en = ns.AbilityEnglish(ability)
		if type(v) == "number" and v > 0 then
			Add(en, v)
		elseif type(v) == "table" then
			for r, on in pairs(v) do if on and type(r) == "number" then Add(en, r) end end
		end
	end
	done[Me()] = true
	Changed()
end

-- stabled pets: only readable while the stable master's window is open
local function ScanStable()
	if not (C_StableInfo and C_StableInfo.GetStablePetInfo) then return end
	local list = {}
	for i = 1, 10 do
		local info = Safe(C_StableInfo.GetStablePetInfo, i)
		if type(info) == "table" and info.name then
			list[#list + 1] = { name = info.name, level = info.level, family = info.familyName or info.family }
		end
	end
	ns.db.petStable[Me()] = list
	Changed()
end

local ALIAS = { Owl = "Bird of Prey" } -- the client still says Owl
local function Family(f) return f and (ALIAS[f] or f) end
ns.DataFamily = Family -- the client's family name -> the data's

function ns.MyFamilies()
	local fams = {}
	if Safe(UnitExists, "pet") then
		local f = Family(Safe(UnitCreatureFamily, "pet"))
		if f then fams[f] = Safe(UnitName, "pet") or "your pet" end
	end
	for _, p in ipairs(ns.db.petStable[Me()] or {}) do
		local f = Family(p.family)
		if f and not fams[f] then fams[f] = (p.name or "?") .. ", stabled" end
	end
	return fams
end

function ns.CanLearn(ability, fams)
	local out = {}
	for _, f in ipairs(ability.families or {}) do
		if f == "All families" then
			out = {}
			for fam, who in pairs(fams) do out[#out + 1] = fam .. " (" .. who .. ")" end
			table.sort(out)
			return out
		elseif fams[f] then
			out[#out + 1] = f .. " (" .. fams[f] .. ")"
		end
	end
	return out
end

-- an ability's icon (texture path)
function ns.AbilityIcon(ability)
	for _, a in ipairs(ns.PET_ABILITIES) do
		if a.name == ability and a.icon then return "Interface\\Icons\\" .. a.icon end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local M = {}
ns.modules[#ns.modules + 1] = M
function M:Init()
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "LEARNED_SPELL_IN_TAB", "LEARNED_SPELL_IN_SKILL_LINE", "SPELLS_CHANGED", "CHAT_MSG_SYSTEM",
		"PET_STABLE_SHOW", "PET_STABLE_UPDATE", "UNIT_PET" }) do pcall(f.RegisterEvent, f, e) end
	f:SetScript("OnEvent", function(_, event, a1)
		if event == "LEARNED_SPELL_IN_TAB" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
			if not NoteSpell(not ns.IsSecret(a1) and a1 or nil) then ScanSoon() end
		elseif event == "SPELLS_CHANGED" then
			ScanSoon()
		elseif event == "CHAT_MSG_SYSTEM" then
			NoteMessage(a1)
		elseif event == "PET_STABLE_SHOW" or event == "PET_STABLE_UPDATE" then
			ScanStable()
		elseif event == "UNIT_PET" then
			Changed()
		end
	end)
	C_Timer.After(3, function() ImportOneForAll(); ScanSpells() end)
end
