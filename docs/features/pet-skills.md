---
title: Pet skills
parent: Features
nav_order: 1.5
description: Which pet ability ranks you know, a card when a beast nearby teaches a new one, and the Pets window.
---

# Pet skills

Your pet learns new ranks of Bite, Claw, Dash and the rest from you. You learn a rank by taming a wild beast that knows it and letting it use the ability a few times. Packbound keeps track of the ranks you know, tells you when a beast in sight teaches one you don't, and has a window with every ability, family and tame.

## Ranks you know

Packbound reads them from the game, per character:

- at login and whenever your spellbook changes,
- when the game says "You have learned a new ability" (in any client language),
- once, from OneForAll, if you used it before.

A rank you learned long ago that the game doesn't report: right-click it in the Pets window (Abilities tab) to mark it learned. Right-click again to unmark it.

## The teacher card

When your target, the beast under your mouse or a beast nearby knows a rank you haven't learned, and your pet (out or in the stable) can learn it, a card shows: "Ragged Scavenger teaches Bite 1", with the rank you know and which pet it is for.

- **Click**: target the beast (out of combat).
- **Shift-click**: a waypoint to where it lives.
- **Right-click**: not now (that beast stays quiet for 15 minutes).
- **Shift-right-click**: never for this ability.

The card stays quiet in combat, below level 10, with a Taming Rod in your bags (the level-10 taming quest), in dungeons, for beasts above your level, for the ability your pet out already has, and for the kind of beast you just tamed. Packbound learns your stabled pets' families when you open the stable master.
{: .note }
If OneForAll is on with its own pet alert, Packbound's card stays off, so you don't get two. Turn OneForAll's alert off to use Packbound's.

## The Pets window

`/pack pets`, or **Open the Pets window** on the Pet & ammo page.

- **Abilities**: every pet ability with the rank you know. Click one for its ranks (pet level, training points, what it does) and the beasts that teach each rank. **Only what my pets can learn** narrows the list to your pets' families.
- **Families**: all 19 families (the 17 from Classic plus Core Hound and Fox). Click one for its diet, role, health, armor and damage, what it learns in the wild and from a trainer, and where to tame one.
- **Tames**: notable rare tames by family, your own families first.

Click any beast for a waypoint. Dungeon mobs have no spot on the map: Packbound names the zone. The search box filters the open tab by family, ability, beast or zone.

## Settings

In `/pack`, page **Pet & ammo**, section **Pet skills**:

| Setting | What it does |
| --- | --- |
| Show beasts that teach my pet something new | The teacher card. On by default. |
| Sound | A sound when the card shows. Off by default. |
| Line in chat | One chat line per beast and session. Off by default. |
| Lower ranks too | Also a rank below the highest you know, if you never learned it. Off by default. |
| Never show the card for | One switch per ability. Cower is on by default. |

The facts (abilities, ranks, teachers, tames) come from OneForAll by Smoergi, which takes them from wow-petopia.com/forever and QuestieDB.
