---
title: Reminders
parent: Features
nav_order: 13
description: Per buff, when its reminder may show (always, only in a group, not in a raid) and how early it warns.
---

# Reminders

Some buffs you only care about in a group, others not in a raid, where someone else gives them. The page **Reminders** in `/pack` has one row per reminder that says when it may show.

## Show when

| Choice | Alone | In a party | In a raid |
| --- | --- | --- | --- |
| Always (default) | Yes | Yes | Yes |
| Only in a group | No | Yes | Yes |
| Hide in raid | Yes | Yes | No |

The rows: **Aspect**, **Trueshot Aura**, **Well-Rested**, **Well Fed**, **Camp Benefits**.

While a reminder may not show, it is quiet: no card, no warning, and the [buff key](buff-key.html) doesn't cast it, in a fight neither. It comes back the moment you join or leave a group, or the party becomes a raid.

**Aspect** is the "No aspect" card. The buff key's swap between Cheetah and your fighting aspect, and its aspect cast in a fight, have a switch of their own on the **Aspects** page and keep working.

## Warn with time left

Below the rows: a slider for Trueshot Aura: how long before it runs out the warning and the countdown card come. 0.5 (30 seconds) to 5 minutes, in half minutes; the default is 1 min. Click the number to type one. For no warning at all, turn off **Show** for that buff.

## Good to know

**I joined a raid in the middle of a fight and the buff key still casts the buff.**
The game locks the key's button in a fight. The new choice counts from the next one.
