<!-- summary (CurseForge "Summary" field, at most 256 characters):
Hunter helper for WoW: Forever: one-click cards to call, revive or feed your pet, cast your aspect and fix low ammo, with a waypoint to the nearest ammo vendor; Trueshot Aura timer, and Cheetah, Pack and the vendor beside the Escape menu.
-->

# Packbound

**The hunter helper for World of Warcraft: Forever: your pet, your ammo and your aspect, explained.**

Packbound looks after the things a hunter forgets: a pet that isn't out, died or is hungry, ammo that runs low, and an aspect that isn't up. Every card is one click away from fixing it.

**Full guide with screenshots:** https://antnsn.github.io/Packbound/

![Your pet's mood: happy, content, unhappy](https://antnsn.github.io/Packbound/screenshots/pet-moods.png)

## Your pet
- **Not out**: click the card to call it.
- **Dead**: click to revive it, also after the corpse is gone or it died in a fight.
- **Hungry**: click to feed it a food from your bags that it eats. Says so when you have none.
- **Pet skills**: knows which ranks of Bite, Claw, Dash and the rest you have learned, and shows a card when a beast in sight teaches a rank you don't have yet and your pet can learn it. Click it to target the beast, shift-click for a waypoint.
- **Pets window** (`/pack pets`): every pet ability with its ranks and the beasts that teach them, all 19 families (diet, stats, where to tame), and notable rare tames, with a waypoint on every beast.
- **Its mood at a glance**: a small painted portrait of your pet's kind (wolf, cat, boar, owl, all 17 families), happy, content or unhappy. Click it to feed your pet.

![The pet card](https://antnsn.github.io/Packbound/screenshots/frames/ptpoint.png)

![All 17 pet families, painted for Packbound](https://antnsn.github.io/Packbound/screenshots/pet-portraits.png)

## Ammo and aspect
- **Ammo**: a card when your arrows or bullets run low (with a bow, gun or crossbow equipped).
- **Nearest ammo vendor**: the ammo card names the closest vendor on your side who sells your kind of ammo. Click it, or type `/pack ammo`, for a waypoint. Packbound knows the ammo vendors all over the world (no other addon needed) and corrects its list with every one you open. It also sits on top of your open bags (EllesmereUI or the game's own).
- **Aspect**: a card when no aspect is up. Click to cast yours (Hawk, Monkey, Beast or Wild). Cheetah and Pack count as travelling.
- **Cheetah near enemies** (optional): a warning when you target an enemy or a fight starts in Cheetah or the Pack, or have Packbound turn the aspect off when you target an enemy, a fight starts, mount or start swimming.
- **Trueshot Aura** as a timer once you have learned it.

![The ammo card](https://antnsn.github.io/Packbound/screenshots/frames/ampoint.png)

![The aspect card](https://antnsn.github.io/Packbound/screenshots/frames/aspoint.png)

## Travel
- **Press Escape**: beside the game menu you get Aspect of the Cheetah, Aspect of the Pack, the nearest ammo vendor (click for a waypoint) and your Hearthstone.

![The travel panel beside the game menu](https://antnsn.github.io/Packbound/screenshots/travel.png)

## Also in it
- **DoT timers** (DoTs page): your stings and Hunter's Mark on the target as bars, drawn by the game so they keep running in dungeons, and every mob you DoT in a frame of its own with a timer per DoT, your target framed.
- **Dismiss a card**: right-click it, and it stays away until the problem is fixed.
- **Riding or in town**: buff cards can wait while you're mounted or in a city or inn (Skin page, off by default).
- **Show when** (Reminders page): per buff reminder, always, only in a group, or not in a raid. How early it warns has a slider too.
- **Mongoose Bite and Counterattack**: their painted icons show while you can press them, in combat too; one that procs again while it still cools down shows grey with the cooldown sweeping over it (Procs page, sound optional).
- **Buff key** (Extras page): out of combat, each press casts the next thing a card asks for; with nothing to do it swaps between Cheetah and your aspect, and in combat it casts your aspect. It can leave the pet card alone (page Pet & ammo), for when you travel without your pet.
- **Well Rested and Well Fed**: a countdown before they run out, with a sound if you like.
- **Camp Benefits**: a countdown before the campfire buff runs out, and which ticked camp features it lacks.
- **Stats** (Stats page): the stats your spec gears for in a panel beside the character sheet, hit shown as `5.0% / 8%` against the cap. Tick the rows you want, or turn it off.
- **Carrot on a Stick** (Extras page, off by default): worn while you ride, in the trinket slot you pick; your own trinket goes back on when you get off. Not in instances, and never in combat.
- **Explained**: hover over a card or button for a plain-word explanation of what it does and why (can be turned off).
- **Your layout**: every frame can be moved, snapped to a grid and scaled (`/pack unlock`).
- **Three skins**: the hunter look, Blizzard and Flat.
- Loads on hunters only.

![The Pet & ammo page in the options](https://antnsn.github.io/Packbound/screenshots/options-pet-ammo.png)

## Commands
- `/pack`: open the options
- `/pack help`: list every command
- `/pack unlock`: show every frame so you can drag it into place
- `/pack lock`: lock the frames again
- `/pack reset`: put every frame back where it started
- `/pack grid [size]`: snap to a grid while moving, or set its size
- `/pack minimap`: show or hide the minimap button
- `/pack explain`: turn the plain-word explanations in tooltips on or off
- `/pack ammo`: set a waypoint to the nearest ammo vendor
- `/pack pets`: open the Pets window (abilities, families, tames)
- `/pack pet`: say what Packbound sees about your pet (family, happiness, food)

## Credits
- Pet abilities, teachers and tames: OneForAll by Smoergi (GPL-3.0), from wow-petopia.com/forever and QuestieDB.
- Ammo vendors: QuestieDB (Questie, GPLv3).

## Ideas and contributions
- **Missing something?** New features are added on request: leave a comment here.
- **Feel free to contribute**: the code is on GitHub, https://github.com/antnsn/Packbound (issues and pull requests welcome).
- **Want a Bound addon for another class?** The shared core, LibBound, has a guide and API reference: https://antnsn.github.io/LibBound/

## The Bound family
Packbound is one of the Bound addons, one per class, built on the same core: Lightbound (paladin), Chronobound (mage), Stormbound (shaman), Packbound (hunter), Spiritbound (priest), Felbound (warlock), Dreambound (druid), Ragebound (warrior) and Shadowbound (rogue). They look like their class but work the same way, so if you know one, you know them all.

## Changelog
<!-- changelog:start -->
### 0.7.0

- **Buff key in combat without the aspect swap: Trueshot Aura.** With **the buff key swaps aspects** off, the key did nothing in a fight. Now it casts Trueshot Aura, and the card goes away when the cast lands. With the swap on it casts your fighting aspect, as before. From LibBound 97.
- **Show when, per reminder** (new **Reminders** page): **Always** (default), **Only in a group** (party or raid) or **Hide in raid**. While it says no there is no card, no warning, and the buff key skips it. For Aspect, Trueshot Aura, Well-Rested, Well Fed and Camp Benefits. From LibBound 98.
- **Warn with time left** (**Reminders** page): a slider for Trueshot Aura, 0.5 (30 seconds) to 5 minutes. It was fixed at 1 min, which is still the default. From LibBound 98.

### 0.6.0

- **Aspect of the Beast as your aspect** (**Aspects** page, **Aspect to cast**): the choices are now Hawk, Monkey, Beast and Wild, every aspect you fight in. The card, the buff key's swap and its press in combat all cast the one you pick; until you have learned it (Beast at level 30, Wild at 46) you get Hawk, and without Hawk, Monkey. Asked for on CurseForge.

### 0.5.0

- **A second proc right after the first shows at once.** When your target dodges again while Mongoose Bite still cools down (or you parry again while Counterattack does), the icon used to stay hidden until the cooldown was over, so it came late or not at all. Now it shows grey with the cooldown sweeping over it, and lights up (with the sound, if on) when you can press it. From LibBound 96.
- **Stats beside the character sheet** (new **Stats** page): a panel on the right of the character sheet with the stats your spec gears for (ranged hit, Agility, ranged crit, ranged attack power, Intellect). It picks the spec from your talent points; on the page you can pick another, and tick any row on or off. Hit reads `5.0% / 8%`: what you have and the cap, green once you reach it (the caps are settings). The first switch on the page, or `/pack stats`, turns the whole panel off. From LibBound 94.
- **The buff key can leave your pet alone** (**Pet & ammo** page, **The buff key looks after my pet**, on by default). Off: the key skips the pet card and goes on to your aspect, for travelling or fighting without a pet. The card still shows, and a click still calls, revives or feeds. Asked for on CurseForge.
- **Your stings and Hunter's Mark on the target, with timers** (**DoTs** page): a bar per debuff. The game draws the timers, so they keep running in dungeon fights where addons can't read the target's debuffs. A debuff you haven't put on shows dim; the last 3 seconds pulse. From LibBound 81-82.
- **A shorter Procs page.** **Painted** and **Sound** sit side by side under each ability, with what they do said once below. From LibBound 93.
- **Every mob you DoT, in a frame of its own.** Like DoTimer: a block per mob with a timer per DoT, your target framed, and a mob's raid mark and "focus" next to its name. Where Forever hides which mob is which (dungeons), it follows mobs by their nameplates: turn on enemy nameplates (V). `/pack dots` says for each DoT cast whether it was listed and why. Move it with the other frames; turn it off on the **DoTs** page. From LibBound 92-93.
- **A right-click doesn't minimize the DoT frames** unless you turn on **Can be minimized** on the **DoTs** page (off by default). From LibBound 93.
- **A tidier DoTs page.** The switch per debuff sits two to a row, only for debuffs you know. From LibBound 93.
- **Options pages fit.** The Camp page's Enchanted Lute switch fits on one line, and the wild skin's description is no longer cut off on the **Skin** page. From LibBound 93.

### 0.4.5

- **Right-click the pet mood button to minimize it** into a small dock shared by all Bound addons; a left-click still feeds. Click the dock for the list, click a name to bring it back, drag it to move it, right-click it to open upward or downward. From LibBound 77-80.

### 0.4.4

- **Cheetah or the Pack off when a fight starts** (Aspects page, **When a fight starts** → *Remove*): the aspect goes as the fight begins, before the game locks buffs. If the game already blocks it, you get the warning instead. Asked for on CurseForge.

### 0.4.3

- **Cheetah or the Pack off when you mount or swim** (Aspects page, both off by default): the aspect goes the moment you mount or start swimming, out of combat. The Aspects page section is now called **Cheetah or the Pack**.

### 0.4.2

- **No reminders while you're dead.** Cards stay hidden while you're dead or running back as a spirit, and come back once you're alive. From LibBound 67.

### 0.4.1

- **Options look clearer.** A choice with a few short values shows them side by side, a longer list opens as a dropdown. Sliders show their range, and a click on the number lets you type one. **Reset positions** asks for a second click. From LibBound 63-64.
- **Cards that need a click stand out; timers are quieter.** From LibBound 63.
- The minimap button no longer takes the place of EllesmereUI's minimap button collector. From LibBound 65.

### 0.4.0

- **Right-click a card to dismiss it** until it is fixed: it stays away through a fight or a ride, and comes back the next time it is needed. A right-click never casts. From LibBound 62.
- **Cheetah or the Pack near enemies** (page Aspects, both off by default): **When you target an enemy** can warn you or turn the aspect off; **When a fight starts** can warn you. The game doesn't let addons turn off a buff in combat, so a fight only gets a warning; your buff key then casts your aspect. Asked for on CurseForge.
- **The nearest ammo vendor on your bags**: while your bags are open, a card on top of them names the nearest ammo vendor; a click sets the waypoint, like `/pack ammo`. EllesmereUI's bags or the game's own (page Pet & ammo).
- **The buff key swaps aspects**: with nothing else to cast, a press goes from Cheetah or the Pack to your aspect, and from your aspect to Cheetah (or the Pack, page Aspects). In combat it casts your aspect, so a fight that catches you in Cheetah is one press from Hawk (or Monkey, if you picked it). From LibBound 59.

### 0.3.4

- **Trueshot Aura is trained on Forever** (from level 25, a talent in Classic): Packbound now knows all its ranks, including Forever's new ranks 1 and 2, so the timer shows from the first rank.
- **Counterattack**: Forever's new rank 2 counts too.
- **/pack procs** prints what the proc watches set up, for bug reports. From LibBound.
- Option descriptions that wrap to a third line no longer run into the switch below. From LibBound.

### 0.3.3

- **Hide buff cards while mounted** and **in cities and inns** (Skin page, General; both off by default): the buff cards and their warnings wait until you get off or leave town. From LibBound.

### 0.3.2

- **Counterattack, painted**: crossed daggers on a burst of fire, light running up the blade, like Shadowbound's Riposte. **Painted Counterattack** on the Procs page switches back to the game's icon.

### 0.3.1

- **Mongoose Bite and Counterattack** (new **Procs** page): their icons show while you can press them (after the target dodges, after you parry), in combat too; Mongoose Bite as a painted axe striking through red streaks (or the game's icon); dimmed while mana is short. A sound if you like.
- Also from 0.3.1 beta 1 below: **Unlock frames** in the options window steps the window aside while you drag.

### 0.3.1 beta 1

- **Unlock frames** in the options window steps the window aside so you can drag the frames; locking them brings it back. From LibBound.

### 0.3.0

- **Pet skills**: Packbound knows which pet ability ranks you have learned (read from the game, per character; right-click a rank in the Pets window to fix one by hand).
- **Teacher card**: when a beast in sight knows a rank you don't, and one of your pets can learn it, a card says so. Click to target it, shift-click for a waypoint, right-click for not now. Settings on the new Pet skills page.
- **Pets window** (`/pack pets`): every pet ability with its ranks and the beasts that teach them, all 19 families with diet, stats and where to tame them, and notable rare tames. Click a beast for a waypoint. The facts come from OneForAll (wow-petopia.com/forever, QuestieDB).

### 0.2.0

- **Your pet's mood**: a painted portrait of your pet's family (all 17, painted for Packbound), happy, content or unhappy, while it's out. Click it to feed your pet; the feed card wears it too. On the Pet & ammo page, with its size. `/pack pet` also names the family.

### 0.1.0

- **Camp Benefits** (Forever's campfire buff, new **Camp** page): a warning before it runs out, and a chat line naming the camp features you ticked that the campfire lacks (Camp Chair, First Aid Kit, Mana Well, ...). From LibBound, the same in every Bound addon.

### 0.1.0 beta 7

- **Carrot on a Stick** (Extras page, off by default): put it on when you mount, in the trinket slot you pick, and your own trinket back when you get off. Not in instances; in combat it waits until the fight is over. From LibBound, the same as in Lightbound.
- The Extras page is tidier: the Well-Rested and Well Fed switches sit in one row each.

### 0.1.0 beta 6

- **Feed your pet**: the pet card says so plainly, with why underneath (Unhappy, or Content when that option is on).
- `/pack pet` says in chat what Packbound sees about your pet: happiness, Feed Pet, the food it would use.
- **The nearest ammo vendor works without Questie**: Packbound has its own list of every ammo vendor in the world (made from Questie's database) and corrects it with every ammo vendor you open.
- **On the Escape menu too**: the travel panel shows the nearest ammo vendor; click it for a waypoint.
- **License**: Packbound is GPL-3.0-or-later now (it was MIT), because the vendor list comes from Questie's GPL data.
- Built on the latest LibBound, the shared core of the Bound addons, with its small fixes. Published on CurseForge straight from GitHub now.

### 0.1.0 beta 5

- **Nearest ammo vendor**: with Questie installed, the ammo card names the closest vendor on your side who sells arrows (bow, crossbow) or bullets (gun). Click the card, or type `/pack ammo`, for a map waypoint (and a TomTom one, if you use TomTom).
- The ammo card shows the count in its title ("Ammo: 120 left").

### 0.1.0 beta 4

- **Minimap button** works with minimap addons (EllesmereUI, SexyMap, ElvUI, MinimapButtonBag, broker bars): it is a LibDBIcon button now. Its place on the minimap is kept.

### 0.1.0 beta 3

- **New icon**: hand-painted class art for the icon, the emblem and the faint crest behind the cards.

### 0.1.0 beta 2

- **New look**: a painted icon and emblem, and a faint class crest behind every card and in the corner of the options window and the travel panel (the Blizzard and Flat skins stay plain).

### 0.1.0 beta 1

- First test build: pet card (call, revive, feed), ammo card, aspect card (click to cast), Trueshot Aura timer, Aspect of the Cheetah and of the Pack beside the Escape menu, Well-Rested and Well Fed, explanations, movable frames, Wild, Blizzard and Flat skins. Built on LibBound-1.0.
<!-- changelog:end -->
