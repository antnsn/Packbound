--@moods: hawk cheetah pack nopack off combat secret monkey beast beastrank nobeast trueshot
-- The buff key's idle cast: Hawk → Cheetah (or the Pack), Cheetah/Pack → Hawk
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 13165, 13163, 5118, m ~= "nopack" and 13159 or nil, m == "trueshot" and 19506 or nil })
if m == "beast" then wb.state.spells[13161] = "Aspect of the Beast"; wb.state.known[13161] = nil end
-- only one of Forever's own Beast ids is known
if m == "beastrank" then wb.state.spells[1299446] = "Aspect of the Beast" end
local s = wb.state
s.auras.player = { wb.aura("Aspect of the Hawk", 13165, 3600) }
if m == "cheetah" then s.auras.player = { wb.aura("Aspect of the Cheetah", 5118, 3600) } end
if m == "secret" then s.auras.player = { wb.aura("<restricted>", 1, 3600) } end
if m == "pack" then s.auras.player = { wb.aura("Aspect of the Pack", 13159, 3600) } end
local db = { buffKey = "F" }
if m == "pack" or m == "nopack" then db.travelChoice = "Pack" end
if m == "off" or m == "trueshot" then db.aspectSwap = false end
if m == "monkey" then db.aspectChoice = "Monkey"; s.auras.player = { wb.aura("Aspect of the Cheetah", 5118, 3600) } end
if m == "beast" or m == "beastrank" or m == "nobeast" then db.aspectChoice = "Beast"; s.auras.player = { wb.aura("Aspect of the Cheetah", 5118, 3600) } end
wb.login({ saved = { PackboundDB = db } })
wb.advance(7)
local key = wb.frame("PackboundBuffKey")
local mt = key:GetAttribute("macrotext")
if m == "hawk" then
	wb.expect("hawk up: the key casts Cheetah", mt, "/cast [nocombat] Aspect of the Cheetah")
	wb.setAuras({ wb.aura("Aspect of the Cheetah", 5118, 3600) })
	wb.advance(1)
	wb.expect("and back to Hawk", key:GetAttribute("macrotext"), "/cast [nocombat] Aspect of the Hawk")
elseif m == "cheetah" or m == "pack" then
	wb.expect(m .. " up: the key casts Hawk", mt, "/cast [nocombat] Aspect of the Hawk")
elseif m == "nopack" then
	wb.expect("pack chosen, not learned: Cheetah", mt, "/cast [nocombat] Aspect of the Cheetah")
elseif m == "off" then
	wb.expect("swap off: nothing", mt, "")
elseif m == "combat" then
	wb.setAuras({ wb.aura("Aspect of the Cheetah", 5118, 3600) })
	wb.advance(1)
	wb.combat(true)
	wb.advance(1)
	wb.expect("in combat the key runs a macro", key:GetAttribute("type"), "macro")
	wb.expect("the fighting aspect, never toggled off", key:GetAttribute("macrotext"), "/cast !Aspect of the Hawk")
	wb.combat(false)
	wb.advance(1)
	wb.expect("after the fight: out of Cheetah again", key:GetAttribute("macrotext"), "/cast [nocombat] Aspect of the Hawk")
elseif m == "monkey" then
	wb.expect("survival: Cheetah → Monkey", mt, "/cast [nocombat] Aspect of the Monkey")
	wb.combat(true)
	wb.advance(1)
	wb.expect("and Monkey in combat", key:GetAttribute("macrotext"), "/cast !Aspect of the Monkey")
elseif m == "beast" or m == "beastrank" then
	wb.expect("Cheetah → Beast", mt, "/cast [nocombat] Aspect of the Beast")
	wb.setAuras({ wb.aura("Aspect of the Beast", 13161, 3600) })
	wb.advance(1)
	wb.expect("Beast up: the key casts Cheetah", key:GetAttribute("macrotext"), "/cast [nocombat] Aspect of the Cheetah")
	wb.expect("Beast counts as an aspect: no card", wb.shown("PackboundAspectFrame"), false)
	wb.combat(true)
	wb.advance(1)
	wb.expect("and Beast in combat", key:GetAttribute("macrotext"), "/cast !Aspect of the Beast")
elseif m == "nobeast" then
	wb.expect("Beast chosen, not learned: Hawk", mt, "/cast [nocombat] Aspect of the Hawk")
	wb.combat(true)
	wb.advance(1)
	wb.expect("and Hawk in combat", key:GetAttribute("macrotext"), "/cast !Aspect of the Hawk")
elseif m == "secret" then
	wb.expect("hidden buffs: the fighting aspect", mt, "/cast !Aspect of the Hawk")
end
if m == "trueshot" then
	-- no aspect macro for the fight (swap off): the key casts your own buffs, as in every Bound addon (LibBound 97)
	wb.combat(true)
	wb.advance(1)
	wb.expect("swap off: Trueshot Aura in combat", key:GetAttribute("macrotext"), "/cast [@player] Trueshot Aura")
	wb.expect("as a macro", key:GetAttribute("type"), "macro")
end
if m == "off" then
	wb.combat(true)
	wb.advance(1)
	wb.expect("swap off: the key stays off in combat", key:GetAttribute("type"), "none")
end
