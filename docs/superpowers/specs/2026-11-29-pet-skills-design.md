# Pet skills: teacher alert, known ranks, abilities and tame guide (design)

Date: 2026-11-29. Status: draft for approval.

## Intent

On Forever, as in Classic, a hunter's pet learns new ability ranks only from the hunter, and the
hunter learns a rank by taming a wild beast that knows it and letting the pet use it. Which beast
teaches which rank, and what a family can learn, is hard to know without a site open. OneForAll
(GPL-3.0-or-later, by Smoergi) has a Hunter Pets tab with the data and the logic; the maintainer
wants all of it in Packbound.

**Constraint from the maintainer: our own UI.** OneForAll's data and its hard-won logic (how to
read known ranks on Forever) may be reused under GPL with credit, but nothing may *look* lifted:
the windows, layout, wording and flow are Packbound's own, in the Bound look.

## Goals

1. **Teacher alert**: when a beast that teaches a rank you don't know (and that one of your pets
   can learn) is your target, under your mouse or on a nameplate nearby, Packbound says so.
2. **Known ranks**: Packbound knows, per character, which ranks of each pet ability the hunter has
   learned, without the player typing anything.
3. **Abilities**: every pet ability, every rank (pet level, training points, effect), which families
   learn it, and which beasts teach each rank, with where they are.
4. **Tame guide**: every family (diet, role, stat modifiers, abilities, trainer skills), where to
   tame it, and notable rare tames.
5. A click on any beast with a known spawn sets a waypoint (as the ammo vendor does).

## Non-goals

- No stable management, pet renaming or happiness changes (PetMood.lua stays as it is).
- No talent or training-point calculator beyond showing each rank's cost.
- No new LibBound feature in this round. The list window may move to LibBound later if another
  class wants one; it is written so that is possible (no hunter logic inside the window code).
- No translations beyond what the client gives (ability names map back through spell IDs).

## Anti-goals (a failure even if it works)

- Anything a OneForAll user would recognise as its UI: its tab layout, side list with emblem,
  "eyebrow" popups, its button labels ("Snooze 15 min"), its colours.
- A popup that steals focus or nags: the alert must be as calm as the other Packbound cards.
- Alerting about a beast the player can't use (too high level, wrong family, in a dungeon, while
  on the level-10 taming quest with a Taming Rod).

## Constraints

- Forever client rules (forever-client skill): `GetSpellInfo` is gone (use `C_Spell`), GUIDs can be
  secret (nameplates in instances), unit-state reads may be secret: `pcall` and `ns.IsSecret`.
- LibBound conventions (bound-addons skill): module with `Init`/`Update`/`Layout`, cards through
  `ns.MakeCard`, frames movable with `/pack unlock`, three skins, option pages in `ns.optionPages`.
- SavedVariables: only `PackboundDB` (account-wide). Per-character data is keyed by character, like
  the existing `petDied` table.
- GPL credit: `PetData.lua` header names OneForAll (Smoergi), wow-petopia.com/forever and QuestieDB;
  the README/CURSEFORGE credit line too. Packbound is already GPL-3.0-or-later (Questie vendor data).

## Approaches considered

- **A. Import OneForAll's data, write our own UI (chosen).** A script converts OneForAll's
  `Data/HunterPets.lua`, `HunterPetTames.lua` and `HunterPetSpells.lua` into one generated
  `PetData.lua`; Packbound gets its own card and its own window. Everything looks like Bound; the
  window is new UI work because LibBound has no list/tab window.
- B. Same data, all inside the options window. Less new UI, but 590 px of content width is too tight
  for long beast lists with search. Rejected.
- C. Copy OneForAll's UI code. Fastest, but it depends on OneForAll's UI framework and would be
  visibly theirs, which the maintainer ruled out. Rejected.

## Design

### Data: `tools/import_pet_data.py` → `PetData.lua` (generated)

- Reads `../OneForAll/Data/HunterPets.lua`, `HunterPetTames.lua`, `HunterPetSpells.lua` (Lua table
  literals) and writes `PetData.lua` with `ns.PET_FAMILIES`, `ns.PET_ABILITIES`, `ns.PET_RARES`,
  `ns.PET_TAMES_EXTRA` (merged into each family's tames at load), `ns.PET_TEACH_SPELLS`
  (Beast Training spell ID → ability, rank) and `ns.PET_ABILITY_SPELL` (ability → one spell ID, for
  the client's own name). Field names stay as in the source so a re-import is a plain rerun.
- Drops OneForAll-only fields we don't show and its prose `note`/`why` texts are kept only where
  they are facts (e.g. "teaches Dash 1"); flavour text in its words is dropped so nothing reads as
  copied.
- The header says generated, from which OneForAll version, and the credits. `tools/test_*.py`
  unit test for the parser (as Crapbound/Craftbound do).

### Known ranks: `PetRanks.lua`

Stored in `PackboundDB.petRanks[character][ability] = { [rank] = true }`. Only ever adds, except by
the player's own toggle. Sources, all learned the hard way by OneForAll's testers:

1. At login (after 3 s) and on `SPELLS_CHANGED` (debounced 1 s): `IsPlayerSpell` on every Beast
   Training spell ID. Ignored if it says yes to more than 90 % (the client doesn't know them).
2. `LEARNED_SPELL_IN_TAB` / `LEARNED_SPELL_IN_SKILL_LINE` with a Beast Training spell ID.
3. `CHAT_MSG_SYSTEM` matched against the client's own `ERR_LEARN_*` / `ERR_PET_LEARN_*` patterns: the
   linked spell ID first, then the rank in the text, then the spell's subtext, else rank 1 only for
   one-rank abilities.
4. The Beast Training window (`CRAFT_SHOW`/`CRAFT_UPDATE`) if Forever still has it: adds what it lists
   (it only lists what fits the current pet, so never replace).
5. A right-click on a rank in the Abilities tab toggles it by hand (for ranks learned long ago).
6. **Carry-over from OneForAll** (builder's call): on each character's first login with OneForAll
   loaded, copy `OneForAllCharDB.petAbilities` (`{[rank]=true}` or an old plain number) into
   `petRanks[character]`, once (`petRanksImported[character] = true`), before the first
   `IsPlayerSpell` scan. Adding only, like every other source.

The pet's own spellbook is **not** a source for known ranks (a fresh pet lists abilities the hunter
hasn't learned yet); it is only used to keep quiet about an ability the active pet already has.

Stabled pets: read on `PET_STABLE_SHOW`/`PET_STABLE_UPDATE` (`C_StableInfo.GetStablePetInfo`),
stored per character as `petStable[character] = { {name, level, family}, ... }`. Your families =
the active pet's (`UnitCreatureFamily`) plus the stabled ones. "Owl" is the Bird of Prey family.

### Teacher alert: `PetTeacher.lua` (a card, not a popup)

- Checks `target`, `mouseover` and `NAME_PLATE_UNIT_ADDED` units. Quiet when: off in options, below
  level 10, a Taming Rod in the bags, in an instance, the unit is dead or above your level, its GUID
  is secret or not a creature, no rank it teaches is new **and** learnable by one of your families,
  the ability is on the ignore list (Cower by default), the active pet already has that rank, or it
  is the kind you just tamed (`UNIT_SPELLCAST_START` of Tame Beast 1515 remembers the target).
- Shows a Packbound card (`ns.MakeCard`, point `trPoint`, movable): title "<Beast> teaches <Ability>
  <rank>", second line "You know rank N" / "New for you" and which of your pets can learn it.
  Left-click: target it (a secure `/targetexact` macro button, out of combat) or, if it is not in
  sight, a waypoint to its spawn. Right-click: hide it for this beast (15 min per beast, as now).
  Shift-right-click: ignore the ability (undo in options).
- **OneForAll side by side** (builder's call): when OneForAll is loaded and its teacher alerts are on
  (`OneForAllDB.petTeachAlerts ~= false`), Packbound's alert stays quiet and the options section
  says why ("OneForAll already alerts; turn its alert off to use Packbound's"). Known-rank tracking
  and the window work either way.
- Plays the card's normal glow; optional sound (off by default). No chat spam: one chat line the
  first time per beast per session, if "say in chat" is on (off by default).
- Best match wins: the highest new rank; ties prefer an ability the active pet's family learns.

### The Pets window: `PetWindow.lua` (`/pack pets`, button on the Pet & ammo page, minimap menu)

Packbound's own frame in the active skin (class skin with crest, Blizzard, Flat), movable, Escape
closes it, size ~720×520. Three tabs along the top (not a side list): **Abilities**, **Families**,
**Tames**. A search box filters the active tab by family, ability or beast name.

- **Abilities**: one row per ability (icon, name, families or "All"), your rank as pips (filled =
  known, right-click toggles). Clicking a row expands its ranks: rank, pet level, training points,
  effect, and the teaching beasts (name, level, zone; click = waypoint). A filter "only what my pets
  can learn" (on by default when you have a pet).
- **Families**: a grid of the 19 Forever families (the 17 Classic ones plus Core Hound and Fox) using
  Packbound's own mood portraits (content face) as the icon; Core Hound and Fox: see open question. Clicking one shows diet, role, modifiers, wild abilities, trainer skills, and its tames.
- **Tames**: rare and notable tames grouped by family (name, level, zone, what it teaches; click =
  waypoint). Your active and stabled families first.

Waypoints reuse `Vendor.lua`'s waypoint code, factored into a shared `ns.Waypoint(mapID, x, y, title)`
(map pin + TomTom if loaded). Entries without a spawn (dungeon mobs) show the zone only.

### Options (Pet & ammo page, new section "Pet skills")

Teacher alert on/off, sound, chat line, also alert for a missing *lower* rank (off), the ignore list
(checkboxes per ability), "Open the Pets window". Defaults go in `Core.lua`.

### Docs, release

- `docs/features/pet-skills.md` (alert, known ranks, window), `docs/commands.md` (`/pack pets`).
- CHANGELOG `## Unreleased`, CURSEFORGE bullet + credit line, `python3 tools/sync_curseforge.py`.
- Screenshots of the card and the three tabs via `/pack shots` once it works in game.
- Beads: "Verify in game: pet skills" (known ranks after login, a learn message, the alert on a real
  teacher, waypoint from the window).

## Left to the builder

- Exact widget composition of the window (row heights, scroll implementation, pip art from existing
  media), as long as it uses the skin's fonts, borders and colours.
- How the import script parses the Lua tables (a small Lua-literal parser or running `lua5.1`).
- wowbench scenarios: rank sources 1-3, alert gating (rod, level, family, ignore), window opens and
  filters, waypoint call.
- File split beyond the three named files if one grows past ~400 lines.
