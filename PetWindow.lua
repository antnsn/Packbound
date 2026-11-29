-- The Pets window (/pack pets): everything about hunter pets in one place, in Packbound's skin.
--   Abilities  every pet ability with your known ranks; click one for its ranks (pet level,
--              training points, what it does) and the beasts that teach each rank; right-click a
--              rank to mark it learned or not (PetRanks.lua)
--   Families   the 19 families as painted portraits; click one for its diet, role, abilities,
--              trainer skills and where to tame it
--   Tames      notable rare tames by family, your own families first
-- A click on a beast sets a waypoint to where it lives (a dungeon mob: says the zone). The search
-- box filters the open tab by family, ability or beast; "only what my pets can learn" narrows the
-- abilities to your pet's and your stabled pets' families.
-- ns.OpenPets(tab)   ns.PetsFilter(tab, text) -> entries (pure)   ns.PetsGo(beast)   ns.PetsLines() -> shown lines
local _, ns = ...
if ns.disabled then return end

local W, H, HEAD, ROW, COLS = 720, 520, 92, 22, 6
local TABS = { "Abilities", "Families", "Tames" }

local function Has(hay, needle) return hay and hay:lower():find(needle, 1, true) ~= nil end

local function BeastMatches(list, q)
	for _, b in ipairs(list or {}) do if Has(b.name, q) or Has(b.zone, q) then return true end end
	return false
end

-- the entries of a tab that match the search text (plain text, never a pattern)
function ns.PetsFilter(tab, text)
	local q = (text or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local out = {}
	if tab == "abilities" then
		local fams = ns.MyFamilies()
		local mine = ns.db.petsMine and next(fams) ~= nil
		for _, a in ipairs(ns.PET_ABILITIES) do
			local hit = q == "" or Has(a.name, q) or Has(table.concat(a.families or {}, " "), q)
			if not hit then
				for _, r in ipairs(a.ranks or {}) do if BeastMatches(r.learnFrom, q) then hit = true break end end
			end
			if hit and (not mine or #ns.CanLearn(a, fams) > 0) then out[#out + 1] = a end
		end
		table.sort(out, function(x, y) return x.name < y.name end)
	elseif tab == "families" then
		for _, f in ipairs(ns.PET_FAMILIES) do
			if q == "" or Has(f.name, q) or Has(table.concat(f.diet or {}, " "), q)
				or Has(table.concat(f.abilities or {}, " "), q) or BeastMatches(f.tames, q) then
				out[#out + 1] = f
			end
		end
	elseif tab == "tames" then
		local fams = ns.MyFamilies()
		for _, r in ipairs(ns.PET_RARES) do
			if q == "" or Has(r.name, q) or Has(r.zone, q) or Has(r.family, q)
				or Has(table.concat(r.teaches or {}, " "), q) then
				out[#out + 1] = r
			end
		end
		table.sort(out, function(x, y)
			local a, b = fams[x.family] and 0 or 1, fams[y.family] and 0 or 1
			if a ~= b then return a < b end
			if x.family ~= y.family then return (x.family or "") < (y.family or "") end
			return x.name < y.name
		end)
	end
	return out
end

-- a beast's line under a rank or a family: "Ragged Scavenger (2-3), Tirisfal Glades"
local function Where(b)
	return ("%s (%s), %s"):format(b.name, b.level or "?", b.zone or "?")
end

function ns.PetsGo(b)
	if ns.Waypoint(b.mapID, b.x, b.y, b.name) then
		ns.Print(("waypoint: %s, %s (%.1f, %.1f)."):format(b.name, b.zone or "?", b.x, b.y))
	else
		ns.Print(("%s lives in %s (no waypoint there)."):format(b.name, b.zone or "?"))
	end
end

-- the family's portrait: Packbound's painting (content), else the client's family icon
local function Portrait(f)
	local painted = ns.PetPainted and ns.PetPainted(f.name)
	if painted then return ns.PetMoodIcon(2, painted) end
	return "Interface\\Icons\\" .. (f.icon or "INV_Misc_QuestionMark")
end

local win, rows, tiles, search, tabButtons, thumb, mineToggle
local state = { tab = "abilities", text = "", open = {}, family = nil, offset = 0 }
local lines = {}

local function L(t) lines[#lines + 1] = t end

local function BuildLines()
	lines = {}
	local q = state.text
	local C = ns.UI.C
	if state.tab == "abilities" then
		local fams = ns.MyFamilies()
		for _, a in ipairs(ns.PetsFilter("abilities", q)) do
			local known, n = ns.KnownRank(a.name), #(a.ranks or {})
			local fits = ns.CanLearn(a, fams)
			L({ icon = ns.AbilityIcon(a.name), text = a.name, color = C.accent,
				right = (known > 0 and ("rank %d of %d"):format(known, n) or (n > 0 and ("%d ranks"):format(n) or ""))
					.. (#fits > 0 and "" or "  ·  not for your pets"),
				click = function() state.open[a.name] = not state.open[a.name] end })
			if state.open[a.name] then
				L({ indent = 1, text = a.effect or "", color = C.dim })
				L({ indent = 1, text = "Families: " .. table.concat(a.families or {}, ", "), color = C.dim })
				for _, r in ipairs(a.ranks or {}) do
					local has = ns.HasRank(a.name, r.rank)
					L({ indent = 1, text = ("%s Rank %d  ·  pet level %s  ·  %s TP"):format(has and "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t" or "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14|t",
						r.rank or 1, r.level or "?", r.tp or "?"),
						right = r.desc, color = has and C.text or C.dim,
						rclick = function() ns.ToggleRank(a.name, r.rank or 1) end,
						tip = "Right-click: mark this rank learned or not." })
					for _, b in ipairs(r.learnFrom or {}) do
						L({ indent = 2, text = Where(b), right = b.family, color = C.text,
							click = function() ns.PetsGo(b) end, tip = b.mapID and "Click: waypoint" or "In a dungeon: no waypoint" })
					end
					if a.source == "trainer" and #(r.learnFrom or {}) == 0 and r.rank == 1 then
						L({ indent = 2, text = "Taught by a pet trainer in a capital city.", color = C.dim })
					end
				end
			end
		end
	elseif state.tab == "families" and state.family then
		local f = state.family
		L({ icon = Portrait(f), text = f.name, color = C.accent, right = "back to all families",
			click = function() state.family = nil end })
		L({ indent = 1, text = "Role: " .. (f.role or "?") .. "   Diet: " .. table.concat(f.diet or {}, ", "), color = C.text })
		local mod = f.modifiers or {}
		L({ indent = 1, text = ("Health x%s   Armor x%s   Damage x%s"):format(mod.health or "1", mod.armor or "1", mod.damage or "1"), color = C.text })
		L({ indent = 1, text = "Learns in the wild: " .. table.concat(f.abilities or {}, ", "), color = C.text })
		L({ indent = 1, text = "From a pet trainer: " .. table.concat(f.trainer or {}, ", "), color = C.dim })
		L({ text = "Where to tame one", color = C.accent })
		for _, b in ipairs(f.tames or {}) do
			L({ indent = 1, text = Where(b), color = C.text, click = function() ns.PetsGo(b) end,
				tip = b.mapID and "Click: waypoint" or "In a dungeon: no waypoint" })
		end
	elseif state.tab == "tames" then
		local fams, last = ns.MyFamilies(), nil
		for _, r in ipairs(ns.PetsFilter("tames", q)) do
			if r.family ~= last then
				last = r.family
				L({ text = (r.family or "?") .. (fams[r.family] and ("  (" .. fams[r.family] .. ")") or ""), color = C.accent })
			end
			L({ indent = 1, text = Where(r), color = C.text,
				right = r.teaches and ("teaches " .. table.concat(r.teaches, ", ")) or nil,
				click = function() ns.PetsGo(r) end, tip = r.mapID and "Click: waypoint" or "No fixed spot: look for it in the zone" })
		end
	end
	if #lines == 0 and not (state.tab == "families" and not state.family) then
		L({ text = "Nothing matches.", color = C.dim })
	end
end

function ns.PetsLines() return lines end

local function Visible() return math.floor((H - HEAD - 20) / ROW) end

local function Refresh()
	if not (win and win:IsShown()) then return end
	BuildLines()
	for i, b in ipairs(tabButtons) do b.label:SetTextColor(unpack(TABS[i]:lower() == state.tab and { 1, 1, 1 } or ns.UI.C.accent)) end
	mineToggle:SetShown(state.tab == "abilities")
	local grid = state.tab == "families" and not state.family
	-- the family grid
	local fams = grid and ns.PetsFilter("families", state.text) or {}
	for i, t in ipairs(tiles) do
		local f = fams[i]
		t:SetShown(f ~= nil)
		if f then
			t.family = f
			t.icon:SetTexture(Portrait(f))
			t.name:SetText(f.name)
		end
	end
	-- the list
	local vis = Visible()
	state.offset = math.max(0, math.min(state.offset, #lines - vis))
	for i, row in ipairs(rows) do
		local line = not grid and lines[i + state.offset]
		row.line = line or nil
		row:SetShown(line and true or false)
		if line then
			local x = 6 + (line.indent or 0) * 18
			row.icon:SetShown(line.icon ~= nil)
			if line.icon then row.icon:SetTexture(line.icon) end
			row.text:SetPoint("LEFT", x + (line.icon and 22 or 0), 0)
			row.text:SetText(line.text)
			row.text:SetTextColor(unpack(line.color or ns.UI.C.text))
			row.icon:SetPoint("LEFT", x, 0)
			row.right:SetText(line.right or "")
		end
	end
	local total = #lines
	thumb:SetShown(not grid and total > vis)
	if total > vis then
		local track = H - HEAD - 24
		local h = math.max(20, track * vis / total)
		thumb:SetHeight(h)
		thumb:SetPoint("TOPRIGHT", win, "TOPRIGHT", -6, -HEAD - 2 - (track - h) * state.offset / math.max(1, total - vis))
	end
end
ns.OnRanksChanged(Refresh)

local function Build()
	local UI, C = ns.UI, ns.UI.C
	win = CreateFrame("Frame", "PackboundPets", UIParent)
	win:SetSize(W, H)
	win:SetPoint("CENTER")
	win:SetFrameStrata("DIALOG")
	win:SetToplevel(true)
	win:SetClampedToScreen(true)
	win:SetMovable(true)
	win:EnableMouse(true)
	win:RegisterForDrag("LeftButton")
	win:SetScript("OnDragStart", win.StartMoving)
	win:SetScript("OnDragStop", win.StopMovingOrSizing)
	win:Hide()
	tinsert(UISpecialFrames, "PackboundPets")
	UI.Skin(win, "Pets")
	if not UI.Crest(win, 260) then UI.Watermark(win, 260, 0.05):SetPoint("CENTER", 0, -20) end

	local title = UI.Title(win, 18)
	title:SetPoint("TOPLEFT", 16, -14)
	title:SetText("Pets")
	local sub = UI.Font(win, 12, C.dim)
	sub:SetPoint("LEFT", title, "RIGHT", 10, -1)
	sub:SetText("abilities, families and where to tame them")

	tabButtons = {}
	for i, name in ipairs(TABS) do
		local b = UI.Button(win, name, 110, 24)
		b:SetPoint("TOPLEFT", 16 + (i - 1) * 116, -44)
		b:SetScript("OnClick", function() state.tab, state.family, state.offset = name:lower(), nil, 0; Refresh() end)
		tabButtons[i] = b
	end

	search = CreateFrame("EditBox", "PackboundPetsSearch", win)
	search:SetSize(190, 24)
	search:SetPoint("TOPRIGHT", -40, -12)
	search:SetAutoFocus(false)
	search:SetTextInsets(6, 6, 2, 2)
	UI.SetFont(search, "ui", 12)
	search:SetTextColor(unpack(C.text))
	UI.Tex(search, "BACKGROUND", C.button):SetAllPoints()
	UI.Border(search)
	local hint = UI.Font(search, 12, C.dim)
	hint:SetPoint("LEFT", 7, 0)
	hint:SetText("Search")
	search:SetScript("OnTextChanged", function(self)
		state.text = self:GetText() or ""
		hint:SetShown(state.text == "")
		state.offset = 0
		Refresh()
	end)
	search:SetScript("OnEscapePressed", search.ClearFocus)
	search:SetScript("OnEnterPressed", search.ClearFocus)

	mineToggle = CreateFrame("CheckButton", nil, win, "UICheckButtonTemplate")
	mineToggle:SetSize(22, 22)
	mineToggle:SetPoint("TOPLEFT", 370, -45)
	local mt = UI.Font(mineToggle, 12, C.text)
	mt:SetPoint("LEFT", mineToggle, "RIGHT", 2, 0)
	mt:SetText("Only what my pets can learn")
	mineToggle:SetScript("OnClick", function(self) ns.db.petsMine = self:GetChecked() and true or false; state.offset = 0; Refresh() end)

	local line = UI.Tex(win, "ARTWORK", C.border)
	line:SetPoint("TOPLEFT", 12, -HEAD + 12); line:SetPoint("TOPRIGHT", -12, -HEAD + 12); line:SetHeight(1)

	rows = {}
	for i = 1, Visible() do
		local r = CreateFrame("Button", nil, win)
		r:SetHeight(ROW)
		r:SetPoint("TOPLEFT", 12, -HEAD - (i - 1) * ROW)
		r:SetPoint("TOPRIGHT", -18, -HEAD - (i - 1) * ROW)
		r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		UI.Highlight(r, 0.12)
		r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(18, 18)
		r.text = UI.Font(r, 13, C.text); r.text:SetWordWrap(false)
		r.right = UI.Font(r, 12, C.dim); r.right:SetPoint("RIGHT", -6, 0); r.right:SetJustifyH("RIGHT")
		r.right:SetWordWrap(false); r.right:SetWidth(330)
		r:SetScript("OnClick", function(self, button)
			local l = self.line
			if not l then return end
			local fn = button == "RightButton" and l.rclick or l.click
			if fn then fn(); Refresh() end
		end)
		r:SetScript("OnEnter", function(self)
			local l = self.line
			if not (l and (l.tip or l.right)) then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(l.text, 1, 1, 1, 1, true)
			if l.right then GameTooltip:AddLine(l.right, 0.8, 0.8, 0.8, true) end
			if l.tip then GameTooltip:AddLine(l.tip, 0.6, 0.9, 1, true) end
			GameTooltip:Show()
		end)
		r:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rows[i] = r
	end

	tiles = {}
	local tw = math.floor((W - 24) / COLS)
	for i = 1, 24 do
		local t = CreateFrame("Button", nil, win)
		t:SetSize(tw, 100)
		t:SetPoint("TOPLEFT", 12 + ((i - 1) % COLS) * tw, -HEAD - math.floor((i - 1) / COLS) * 104)
		UI.Highlight(t, 0.10)
		t.icon = t:CreateTexture(nil, "ARTWORK"); t.icon:SetSize(64, 64); t.icon:SetPoint("TOP", 0, -6)
		t.name = UI.Font(t, 13, C.accent); t.name:SetPoint("TOP", t.icon, "BOTTOM", 0, -6); t.name:SetJustifyH("CENTER")
		t:SetScript("OnClick", function(self) state.family, state.offset = self.family, 0; Refresh() end)
		t:Hide()
		tiles[i] = t
	end

	thumb = UI.Tex(win, "OVERLAY", C.accent)
	thumb:SetWidth(4)
	win:EnableMouseWheel(true)
	win:SetScript("OnMouseWheel", function(_, delta) state.offset = state.offset - delta * 3; Refresh() end)
	win:SetScript("OnShow", function() mineToggle:SetChecked(ns.db.petsMine); Refresh() end)
end

function ns.OpenPets(tab)
	if tab == "" then tab = nil end
	if not win then Build() end
	if tab then
		for _, t in ipairs(TABS) do if t:lower():find(tab:lower(), 1, true) == 1 then state.tab, state.family = t:lower(), nil end end
	end
	if win:IsShown() and not tab then win:Hide() return end
	win:Show()
	Refresh()
end
