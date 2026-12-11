-- The pet's mood: a small icon, happy, content or unhappy, shown while a living hunter pet is out.
-- Each of the 17 Classic pet families has its own painting by Marius (Media/Pet<Family><Mood>.tga);
-- a family it doesn't know shows the wolf. Its tooltip says the mood; a click feeds the pet a food
-- from the bags it eats. The icon is its own secure button (not a card overlay, so the buff key
-- never feeds the pet through it): Lua shows, hides and moves it out of combat only; in combat
-- only the picture changes. Settings: petMood, pmSize, pmPoint.
local _, ns = ...
if ns.disabled then return end
local D = ns.DATA

local MOOD = { [1] = "Unhappy", [2] = "Content", [3] = "Happy" }
-- the families Marius painted (UnitCreatureFamily, English client): Media/Pet<Family><Mood>.tga,
-- the family without spaces ("Carrion Bird" -> PetCarrionBird). Anything else (another client
-- language, a family Forever adds) wears the wolf.
local PAINTED = {}
for _, f in ipairs({ "Bat", "Bear", "Boar", "Carrion Bird", "Cat", "Crab", "Crocolisk", "Gorilla", "Hyena",
	"Owl", "Raptor", "Scorpid", "Spider", "Tallstrider", "Turtle", "Wind Serpent", "Wolf" }) do
	PAINTED[f] = "Pet" .. f:gsub(" ", "")
end
local DEFAULT = "PetWolf"
local WORD = { [1] = "Unhappy", [2] = "Content", [3] = "Happy" }
local MEANS = {
	[1] = "It does less damage and may run away. Feed it.",
	[2] = "Feed it to make it happy: a happy pet does the most damage.",
	[3] = "It does the most damage.",
}

function ns.PetFamily()
	local ok, f = pcall(UnitCreatureFamily, "pet")
	if not ok or ns.IsSecret(f) or type(f) ~= "string" then return nil end
	return f
end

-- the PetMoodIcon family key of a data family ("Bird of Prey" is the client's Owl), or nil when
-- Marius hasn't painted it (Core Hound, Fox)
function ns.PetPainted(family)
	local f = family == "Bird of Prey" and "Owl" or family
	return PAINTED[f or ""] and f or nil
end

-- the painting for the pet's family and mood (1..3): its own, else the wolf
function ns.PetMoodIcon(happy, family)
	local prefix = PAINTED[family or ns.PetFamily() or ""] or DEFAULT
	return MOOD[happy] and (ns.MEDIA .. prefix .. MOOD[happy]) or nil
end

local M = {}
ns.modules[#ns.modules + 1] = M
local btn, tex

local function PetOut()
	local ok, exists = pcall(UnitExists, "pet")
	if not ok or ns.IsSecret(exists) or not exists then return false end
	local ok2, dead = pcall(UnitIsDead, "pet")
	return not (ok2 and not ns.IsSecret(dead) and dead)
end

function M:Update()
	if not btn then return end
	local combat = InCombatLockdown()
	if not combat then btn:SetSize(ns.db.pmSize, ns.db.pmSize) end
	local function Paint(happy) tex:SetTexture(ns.PetMoodIcon(happy)) end
	if ns.unlocked then
		Paint(3)
		if not combat then btn:SetAttribute("type1", nil); btn:Show() end
		return
	end
	local happy = ns.db.petMood and PetOut() and ns.PetHappiness()
	if happy and MOOD[happy] then Paint(happy) end
	btn.happy = happy or nil
	if combat then return end -- a secure button: shown, hidden and set up out of combat only
	if not happy or not MOOD[happy] then btn:Hide(); return end
	local food = ns.PetFood()
	local okK, known = pcall(IsPlayerSpell, D.feedPet)
	-- not learned yet: no click (the macro's /use would eat the food yourself)
	local feed = okK and not ns.IsSecret(known) and known and ns.SpellName(D.feedPet) or nil
	if food and feed then
		btn:SetAttribute("type1", "macro")
		btn:SetAttribute("macrotext1", ("/cast %s\n/use item:%d"):format(feed, food))
	else
		btn:SetAttribute("type1", nil)
	end
	btn.food = food
	btn:Show()
end

function M:Init()
	btn = CreateFrame("Button", "PackboundPetMoodFrame", UIParent, "SecureActionButtonTemplate")
	btn:RegisterForClicks("AnyDown", "AnyUp")
	btn.clickable = true -- keeps the mouse after /pack move (LibBound disables it on non-clickable movers)
	btn:SetSize(ns.db.pmSize, ns.db.pmSize)
	btn:SetFrameStrata("MEDIUM")
	tex = btn:CreateTexture(nil, "ARTWORK")
	btn.tex = tex
	tex:SetAllPoints()
	btn:Hide()
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		local h = self.happy
		GameTooltip:SetText(h and ("Your pet is " .. WORD[h]:lower()) or "Your pet's mood")
		if h and ns.db.explain then GameTooltip:AddLine(MEANS[h], 1, 1, 1, true) end
		if self.food then
			local ok, name = pcall(C_Item.GetItemNameByID, self.food)
			name = ok and not ns.IsSecret(name) and name or "food"
			GameTooltip:AddLine("Click to feed it " .. name .. " (out of combat)", 0.6, 0.9, 1)
		elseif h then
			GameTooltip:AddLine("No food it eats in your bags", 0.6, 0.6, 0.6)
		end
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	ns.MakeMovable(btn, "pmPoint")
	LibStub("LibBound-1.0").RightClickDismiss(ns, btn, btn) -- left-click feeds, right-click hides (LibBound 77)
	ns.ApplyPoint(btn, "pmPoint")
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "UNIT_PET", "PET_UI_UPDATE", "PLAYER_REGEN_ENABLED", "UNIT_HAPPINESS",
		"BAG_UPDATE_DELAYED", "PLAYER_ENTERING_WORLD" }) do
		pcall(f.RegisterEvent, f, e)
	end
	f:SetScript("OnEvent", function() M:Update() end)
	C_Timer.NewTicker(2, function() M:Update() end) -- happiness has no reliable event everywhere
	M:Update()
end
