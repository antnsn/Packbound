--@moods: card overlay combat mounted
-- Right-click dismisses a card until it would have hidden by itself (LibBound 62)
local T = dofile(wb.dir .. "/tests/_hunter.lua")
local m = wb.mood
T.hunter({ 13165, 13163 })
local s = wb.state
s.auras.player = {}
wb.login()
wb.advance(7)
local card = wb.frame("PackboundAspectFrame")
wb.check(wb.shown("PackboundAspectFrame"), "no aspect: the card shows")
local overlay = card.overlay
wb.check(overlay ~= nil and overlay:IsShown(), "with its cast overlay")
wb.expect("the right button casts nothing", overlay:GetAttribute("macrotext2"), "")

if m == "overlay" then
	overlay:Click("RightButton")
else
	card.__scripts.OnMouseUp(card, "RightButton")
end
wb.check(not wb.shown("PackboundAspectFrame"), "right-click: the card is gone")
wb.check(not overlay:IsShown(), "and its overlay, so a click there no longer casts")
wb.fire("UNIT_AURA", "player")
wb.advance(2)
wb.check(not wb.shown("PackboundAspectFrame"), "still no aspect: stays dismissed")
card.__scripts.OnMouseUp(card, "LeftButton")
wb.check(card.dismissed, "a left click does not undo it")

if m == "combat" then
	wb.combat(true); wb.advance(1); wb.combat(false); wb.advance(1)
	wb.check(not wb.shown("PackboundAspectFrame"), "a fight in between: still dismissed")
elseif m == "mounted" then
	wb.mount(true); wb.advance(1); wb.mount(false); wb.advance(1)
	wb.check(not wb.shown("PackboundAspectFrame"), "a ride in between: still dismissed")
end

-- fixed: Hawk goes up, then drops again: the card is back
wb.setAuras({ wb.aura("Aspect of the Hawk", 13165, 3600) })
wb.advance(1)
wb.check(not card.dismissed, "the aspect went up: the dismissal is over")
wb.setAuras({})
wb.advance(1)
wb.check(wb.shown("PackboundAspectFrame"), "the next time no aspect is up, the card is back")

-- fixed during a fight: the card hid for the fight, the aspect went up meanwhile
if m == "combat" then
	card.__scripts.OnMouseUp(card, "RightButton")
	wb.check(card.dismissed, "dismissed again")
	wb.combat(true); wb.advance(1)
	s.auras.player = { wb.aura("Aspect of the Hawk", 13165, 3600) }
	wb.combat(false); wb.advance(1)
	wb.fire("UNIT_AURA", "player"); wb.advance(1)
	wb.check(not card.dismissed, "fixed during the fight: the dismissal is over")
	wb.setAuras({}); wb.advance(1)
	wb.check(wb.shown("PackboundAspectFrame"), "and the card comes back the next time")
end

-- a buff timer (Trueshot Aura) remembers its mode: renewed in combat, no second Hide after the fight
if m == "mounted" then
	local f = wb.frame("PackboundTrueshotFrame")
	f:Show(); f:Dismiss()
	wb.check(f.dismissed, "a timer card can be dismissed")
	wb.combat(true); f:Hide(); wb.advance(1); wb.combat(false)
	wb.advance(5)
	wb.check(not f.dismissed, "hidden in the fight and not asked for again: the dismissal is over")
end
