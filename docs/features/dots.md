---
title: DoT timers
parent: Features
nav_order: 11
description: Your stings and Hunter's Mark on your target with the time left, as bars drawn by the game.
---

# DoT timers
{: .no_toc }

{: .note }
The game draws these timers, so they keep running in dungeon fights, where Forever hides the target's debuffs from addons. The pulse near the end is the one guess: it counts from your own cast, so it can be a moment early or late after you switch targets.

In combat, with an enemy targeted, Packbound shows Hunter's Mark and your sting on that target with the time left. Serpent, Viper and Scorpid Sting are up one at a time, so they share one slot named **Stings**. It shows the sting you cast last on that target.

## What it shows

- One bar per debuff, in a fixed order, with its icon, name and seconds. A debuff you haven't put on the target is a dim, empty slot: that is the reminder.
- In the last seconds (3 by default) a debuff pulses, so you can refresh it in time.
- Out of combat it stays hidden. `/pack unlock` shows it with sample bars so you can move it. With **Can be minimized** on (DoTs page), a right-click puts it in the dock.

## Your mobs

A second frame lists every mob you have put a DoT on, your current target included: its name, its raid mark and "focus" when it has them, and a bar per DoT counting down from your cast. Your target's block has a thin gold frame and its name lit. A mob leaves the list when it dies, when its last timer runs out, and when the fight ends. It shows six mobs at most, the ones you DoTted first; your target is always among them.

In dungeons Forever hides which mob is which. Packbound then follows each mob by its nameplate, so turn on enemy nameplates (V). A mob whose nameplate leaves the screen can't be followed any more: its bars run out on their own. Without nameplates, Packbound tells you once, and the frame lists only the mobs it can tell apart.

## Settings

On the **DoTs** page in `/pack`:

| Setting | Default | What it does |
|---|---|---|
| Show DoT timers | On | The whole feature. |
| Pulse in the last | 3 s | When the pulse starts; 0 turns it off. |
| Show every mob you DoT | On | The frame with your mobs. |
| Can be minimized | Off | On: a right-click puts the DoT frame or the mobs frame in the dock. Off: a right-click does nothing, and a frame in the dock comes back. |
| One switch per debuff | On | Leave out the ones you don't use. Only debuffs you know have a switch. |

## If something looks wrong

`/pack dots` prints what the timers set up, for a bug report: for each debuff whether the game's slot was added, the filter, whether the game shows it on your target right now, and your last cast. The spell IDs are still being checked in game, so a debuff that never shows is worth reporting.
