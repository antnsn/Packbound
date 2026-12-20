---
title: Your pet
parent: Features
nav_order: 1
description: A card to call your pet, revive it or feed it, one click each.
---

# Your pet

One card for your pet. It shows when the pet isn't out, has died or is hungry, and a click fixes it.

## What it does

![The pet card]({{ '/screenshots/frames/ptpoint.png' | relative_url }})

The card shows one of these:

| Card | When | A click |
| --- | --- | --- |
| **Call your pet** (Missing: click to call it) | Your pet isn't out. | Casts Call Pet. |
| **Your pet is dead** (Click to revive it) | Your pet has died. | Casts Revive Pet. |
| **Feed your pet** (Unhappy: click to feed) | Your pet is unhappy, and you have food it eats. With **Feed it when it's only content too** on, it shows at content as well (Content: click to feed). | Casts Feed Pet on the first food in your bags that your pet eats. |
| **Feed your pet** (No food it eats in your bags) | Your pet is unhappy, and none of your food suits it. | Nothing to cast. Buy or loot food your pet eats. |

- The card glows while it shows.
- It stays hidden in combat and while you are mounted.
- It shows nothing until you have learned Call Pet.
- The hungry card needs Feed Pet. Without it, Packbound doesn't nag about hunger.

### Your pet's mood

![Your pet's mood: happy, content, unhappy]({{ '/screenshots/pet-moods.png' | relative_url }})

While your pet is out, a small portrait shows how it feels: **happy**, **content** or **unhappy**, with a green, yellow or red background and a medallion on its collar. Every Classic pet family has its own painting: bat, bear, boar, carrion bird, cat, crab, crocolisk, gorilla, hyena, owl, raptor, scorpid, spider, tallstrider, turtle, wind serpent and wolf. When your pet is hungry, the feed card wears the same portrait.

![All 17 pet families]({{ '/screenshots/pet-portraits.png' | relative_url }})

- Hover it to see the mood and what a click feeds it.
- Click it, out of combat, to feed your pet the first food in your bags that it eats (once you know Feed Pet).
- Move it with `/pack move`, for example next to your pet frame.

## How to use it

1. Leave **Watch my pet** on (it is on by default).
2. When the card shows, click it, out of combat.

You can also put the click on a key: see [Buff key](buff-key.html). Travelling or fighting without your pet? Turn **The buff key looks after my pet** off, and the key leaves the card alone.

## Settings

![The Pet & ammo page]({{ '/screenshots/options-pet-ammo.png' | relative_url }})

In `/pack`, page **Pet & ammo**:

| Setting | Default | What it does |
| --- | --- | --- |
| Watch my pet | On | The pet card: call it, revive it, feed it. |
| The buff key looks after my pet | On | The [buff key](buff-key.html) calls, revives or feeds your pet before anything else. Off: the key skips the pet card and goes on to your aspect; the card still shows, and a click still works. |
| Feed it when it's only content too | Off | Also shows the hungry card when your pet is content, not only when it is unhappy. A happy pet does the most damage. |
| Show my pet's mood | On | The mood portrait. |
| Mood icon size | 32 px | 20 to 64 px. |

## Good to know

**My pet died in a fight and its body is gone. Does the card still say "dead"?**
Yes. Packbound remembers that your pet died, also when it died in combat, the corpse despawned or you changed zones, until the pet is out and alive again. It remembers this per character, across a relog. Only Revive Pet brings a dead pet back, so the card casts Revive Pet, not Call Pet.

**Which food does it use?**
The first food in your bags (bag 0 to 4, in order) that the game says your pet can eat.

**Clicks don't work in combat.**
The game doesn't let addons cast for you in combat, so the card hides then. Call or revive your pet by hand in a fight.

**How quickly does it notice?**
Packbound checks on pet, bag, mount and combat changes, and every two seconds, because happiness and death don't fire a reliable event everywhere.

## Not seeing the card?

Type `/pack pet`. Packbound says in chat what it sees: whether your pet is out, its happiness, whether you know Feed Pet, which food it would use, and what the card would show.
