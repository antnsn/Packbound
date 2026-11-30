-- Abilities that light up when you can use them, in combat too (LibBound ReactiveWatch: the game
-- says whether a spell is usable without hiding it). Mongoose Bite after the target dodges;
-- Counterattack after you parry.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallReactiveWatch(ns, {
	{ key = "mongoose", ranks = ns.DATA.mongoose, name = "Mongoose Bite", cooldown = 5,
		icon = "Interface\\Icons\\Ability_Hunter_SwiftStrike",
		explain = "After your target dodges, Mongoose Bite can be used for a few seconds (melee range). The icon shows while you can press it, dimmed while mana is short.",
		point = { "CENTER", "UIParent", "CENTER", -35, -170 },
		art = { size = 64, file = ns.MEDIA .. "MongooseBite", explain = "A painted axe striking through red streaks: light runs to its edge and the gem glows. Untick for the game's icon.",
			loop = { file = ns.MEDIA .. "MongooseBiteLoop", cols = 16, rows = 8, frames = 96, duration = 4 } } },
	{ key = "counterattack", ranks = ns.DATA.counterattack, name = "Counterattack", cooldown = 5,
		icon = "Interface\\Icons\\Ability_Warrior_Challange",
		explain = "After you parry, Counterattack (talent) can be used for a few seconds. The icon shows while you can press it, dimmed while mana is short.",
		point = { "CENTER", "UIParent", "CENTER", 35, -170 },
		art = { size = 64, file = ns.MEDIA .. "Counterattack", explain = "Painted crossed daggers on a burst of fire (the same as Shadowbound's Riposte): light runs up the blade and sparks fly. Untick for the game's icon.",
			loop = { file = ns.MEDIA .. "CounterattackLoop", cols = 16, rows = 8, frames = 96, duration = 4 } } },
})
