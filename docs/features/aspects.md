---
title: Aspects and Trueshot Aura
parent: Features
nav_order: 3
description: A card when no aspect is up, and a timer for Trueshot Aura once you have learned it.
---

# Aspects and Trueshot Aura

An aspect is a hunter stance: Aspect of the Hawk gives ranged attack power, Monkey gives dodge. Packbound shows a card when none is up, and keeps an eye on Trueshot Aura if you have it.

## What it does

![The aspect card]({{ '/screenshots/frames/aspoint.png' | relative_url }})

![The Trueshot Aura card]({{ '/screenshots/frames/tapoint.png' | relative_url }})

### The aspect card

- The card **No aspect** shows when you have no aspect up, out of combat and not mounted.
- A click casts your aspect. The card says which one, for example "Click for Aspect of the Hawk".
- Any aspect counts as up: Hawk, Monkey, Wild, the Beast, the Cheetah and the Pack. So Cheetah and Pack count as travelling, and the card leaves you alone.
- It shows nothing until you have learned an aspect it can cast.

**Which aspect it casts:** the one you pick under **Aspect to cast**. Hawk, Monkey, Beast (level 30) or Wild (level 46). If you haven't learned that one yet, it casts Hawk, and without Hawk, Monkey. Cheetah and the Pack are not on the list: they are for travel, and have their own setting below.

### Trueshot Aura

Trueshot Aura gives you and your group more attack power. On Forever it is trained from level 25 (in Classic it was a talent). Once you have it, Packbound follows it like a long buff:

- With 1 minute left, it warns you in chat and in the middle of the screen ("Trueshot Aura: 1 min left"), and a card counts down the time.
- When it is gone, a faded card says "Missing: click to cast", and you get one "Trueshot Aura is gone, rebuff" reminder, out of combat and while alive.
- A click on either card casts Trueshot Aura.
- Before you have learned it, nothing about Trueshot Aura shows.

### Swap with the buff key

With nothing else to cast, the [buff key](buff-key.html) swaps aspects for you:

- In **Cheetah or the Pack**, a press casts your aspect (the one under **Aspect to cast**).
- In **any other aspect**, a press casts your travel aspect: Cheetah, or the Pack if you picked it and have learned it.
- **In combat**, a press always casts your aspect, never Cheetah. Pressing it when the aspect is already up does nothing, so you can't turn it off by mistake.
- Survival hunters who fight in Monkey: set **Aspect to cast** to Monkey, and the swap and the combat press use Monkey. The same goes for Beast and Wild.

### Cheetah or the Pack

Cheetah and the Pack daze you when something hits you. Packbound can catch you before that (both off by default):

- **When you target an enemy**: *Warn* shows "Aspect of the Cheetah is still up" in the middle of the screen, with the raid warning sound. *Remove* turns the aspect off and says so in chat. Only out of combat, and only for an enemy you can attack that is alive. Tab-targeting through a pack gives one warning, not one per target.
- **When a fight starts**: *Warn* gives the same warning as the fight begins, if Cheetah or the Pack was up just before. *Remove* turns the aspect off as the fight starts and says so in chat; if the game already blocks it, you get the warning instead. Then press your [buff key](buff-key.html) to cast your aspect.
- **Turn off when you mount** and **Turn off when you swim**: the aspect goes the moment you mount or start swimming, and chat says so. Out of combat only, never on a flight path. Both off by default.

## How to use it

1. Type `/pack` and open the **Aspects** page.
2. Click **Aspect to cast** to step through Hawk, Monkey, Beast and Wild (right-click goes back). The line under it says what you get now.
3. When a card shows, click it, out of combat.

Both cards can also go on a key: see [Buff key](buff-key.html).

## Settings

![The Aspects page]({{ '/screenshots/options-aspects.png' | relative_url }})

In `/pack`, page **Aspects**:

| Setting | Default | What it does |
| --- | --- | --- |
| Warn when no aspect is up | On | The aspect card. |
| Aspect to cast | Hawk | Hawk, Monkey, Beast or Wild. The line under it says "Now: ..." or "No aspect learned yet (Hawk at level 10)." |

Section **Swap with the buff key**:

| Setting | Default | What it does |
| --- | --- | --- |
| The buff key swaps travel and fighting aspect | On | The swap above, and the aspect cast in combat. Off: the key does nothing when no card asks for something, and nothing in combat. |
| Travel aspect | Cheetah | Cheetah or Pack. The Pack dazes your whole group when something hits them. Without the Pack learned, Cheetah. |

Section **Cheetah or the Pack near enemies**:

| Setting | Default | What it does |
| --- | --- | --- |
| When you target an enemy | Off | Off, Warn or Remove (turns the aspect off). Out of combat only. |
| When a fight starts | Off | Off, Warn or Remove (turns the aspect off as the fight starts; a warning if the game blocks it). |
| Turn off when you mount | Off | Cheetah or the Pack goes when you mount (out of combat). |
| Turn off when you swim | Off | Cheetah or the Pack goes when you start swimming (out of combat). |

Section **Trueshot Aura**:

| Setting | Default | What it does |
| --- | --- | --- |
| Show | On | Follows Trueshot Aura. Off turns off the warning and both cards. |
| Sound | Off | Plays the raid warning sound with the warning and the reminder. |
| When missing | On | The "Missing: click to cast" card and the one rebuff reminder when Trueshot Aura is gone. |

## Good to know

**The aspect card doesn't show in combat.**
On Forever the game hides some of your buffs from addons in combat, so Packbound can't tell if an aspect is up. The card waits until the fight is over. Clicks can't cast in combat anyway.

**Can I set when the Trueshot Aura warning comes?**
Yes: the page **Reminders** has a slider, from 30 seconds to 5 minutes; the default is 1 minute. See [Reminders](reminders.html).

**I switched to Cheetah and the card went away.**
That is on purpose: Cheetah and Pack are for travel, so Packbound doesn't ask you to switch back. Your buff key switches back in one press, also in combat.

**Why can't Packbound turn off Cheetah when a fight starts?**
The game doesn't let addons turn off a buff in combat, and on Forever it hides your buffs from addons there too. So a fight gets a warning, judged by what was up just before it. Your buff key casts your aspect in one press, which replaces Cheetah.

**Right after login or a loading screen,** Packbound waits five seconds before it says Trueshot Aura is missing, because the game may not have filled in your buffs yet.
