# Pet skills Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Packbound tracks the hunter's known pet ability ranks, alerts on nearby beasts that teach a new rank, and has its own Pets window (Abilities, Families, Tames) with waypoints.

**Architecture:** OneForAll's GPL pet data is converted once by a script into a generated `PetData.lua`. Three new Packbound files hold the logic (`PetRanks.lua`), the teacher card (`PetTeacher.lua`) and the window (`PetWindow.lua`); the waypoint code in `Vendor.lua` becomes a shared `ns.Waypoint`. All UI is built from LibBound's skin helpers (`ns.UI`), never from OneForAll's.

**Tech Stack:** Lua 5.1 (WoW Forever 1.60.1, Interface 16001), LibBound-1.0, wowbench scenarios, Python 3 for the import tool.

**Spec:** `docs/superpowers/specs/2026-11-29-pet-skills-design.md`

## Global Constraints

- No OneForAll UI, layout, wording or colours; its data and detection logic may be reused (GPL-3.0-or-later) with credit to OneForAll (Smoergi), wow-petopia.com/forever and QuestieDB.
- Forever API: `C_Spell.GetSpellName` (no `GetSpellInfo`), `pcall` + `ns.IsSecret` on every unit/GUID/spell read; new globals into `.luacheckrc` `read_globals` and checked against `~/code/wowbench/api/client.txt`.
- Per-character data in `PackboundDB` keyed by `Name-Realm` (same `Me()` form as `Pet.lua`).
- Families: 19 (17 Classic + Core Hound + Fox). Core Hound and Fox use the client's family icon until paintings exist; "Owl" from the client means Bird of Prey in the data.
- Every file after Core starts with `local _, ns = ... if ns.disabled then return end`.
- Before each commit: `tools/sync-libbound.sh`, `luac5.1 -p`, `~/.luarocks/bin/luacheck .`, `wowbench check . && wowbench test .`, `python3 -m unittest discover -s tools`.

## Review Focus

- Secret GUIDs (nameplates in instances): `npcFromGUID` returns nil, no error. → test in Task 3.
- Non-English client: a learn message names the ability in the client's language; mapping goes through `C_Spell.GetSpellName(ns.PET_ABILITY_SPELL[en])`. → test in Task 2.
- OneForAll's old plain-number rank values (`petAbilities.Bite = 3`) import as `{[3]=true}`. → test in Task 2.
- A beast with no `mapID` (dungeon mob): click says the zone, sets no waypoint, no error. → test in Task 1 (`ns.Waypoint` with nil map) and Task 4.
- Search text with Lua pattern characters (`"(rare"`) does not error: use plain `string.find(..., 1, true)`. → test in Task 4.

---

### Task 1: Pet data import and shared waypoint

**Files:**
- Create: `tools/import_pet_data.py`, `tools/test_import_pet_data.py`, `PetData.lua` (generated)
- Modify: `Vendor.lua:103-130` (factor out `ns.Waypoint`), `Packbound.toc` (add `PetData.lua` after `VendorData.lua`)
- Test: `tests/petdata.scenario.lua`, `tests/vendor.scenario.lua` (still green)

**Interfaces:**
- Produces: `ns.PET_FAMILIES` (array of `{name, icon, role, diet, abilities, trainer, modifiers, tames}`, tames merged with OneForAll's `PET_TAMES_EXTRA`), `ns.PET_ABILITIES` (array of `{name, icon, source, families, effect, ranks = {{rank, level, tp, desc, learnFrom = {{name, level, zone, npcID, mapID?, x?, y?, family}}}}}`), `ns.PET_RARES` (array of `{name, level, zone, npcID, family, mapID?, x?, y?, teaches?}`), `ns.PET_TEACH_SPELLS` (`[spellID] = {ability, rank}`), `ns.PET_ABILITY_SPELL` (`[ability] = spellID`, the 31 IDs from OneForAll `UI/HunterPets.lua` PET_SPELL).
- Produces: `ns.Waypoint(mapID|nil, x, y, title) -> boolean set` (x, y in percent 0-100 as the data has them; map pin + super-track + TomTom; returns whether one was set). `ns.WaypointToAmmo` calls it (vendor coords are 0-1: convert at the call).

- [ ] **Step 1: Write the failing Python test** `test_import_pet_data.py`: parsing a small Lua literal (`FLT.X = { {name="Bat", n=1, l={"a","b"}}, [24495] = { "Arcane Resistance", 1 } }`) gives the expected Python structures; `rares_teaches("Named cat; teaches Dash 1.") == "Dash 1"`; `rares_teaches("White lion skin") is None`; the writer output starts with the `-- GENERATED` header naming OneForAll, petopia and QuestieDB.
- [ ] **Step 2:** `python3 -m unittest discover -s tools` → FAIL (module missing).
- [ ] **Step 3: Implement** `import_pet_data.py`: a small Lua-literal parser (strings, numbers, booleans, nested tables, `[n]=` and `name=` keys); reads `../OneForAll/Data/HunterPets.lua`, `HunterPetTames.lua`, `HunterPetSpells.lua` and the `PET_SPELL` table in `../OneForAll/UI/HunterPets.lua`; drops `note` and `why` prose, keeps only a `teaches` fact extracted by regex `teaches ([A-Z][\w' ]+ \d)`; writes `PetData.lua` with `ns.` names and the OneForAll version from its `.toc`.
- [ ] **Step 4:** unit tests pass; run the tool; `luac5.1 -p PetData.lua`.
- [ ] **Step 5: Scenario** `petdata.scenario.lua`: `#ns.PET_FAMILIES == 19`; the Bite entry has 8 ranks and rank 1 lists npcID 1509; `ns.PET_TEACH_SPELLS[17254]` is `{"Bite", 1}`; `ns.Waypoint(nil, 10, 10, "x") == false` without error; with `C_Map.CanSetUserWaypointOnMap` true, `ns.Waypoint(1420, 36.6, 60.8, "Ragged Scavenger") == true`.
- [ ] **Step 6:** refactor `Vendor.lua` to use `ns.Waypoint`; `wowbench test .` all green.
- [ ] **Step 7: Commit** `Pet data from OneForAll (generated) and a shared waypoint`.

### Task 2: Known ranks (`PetRanks.lua`)

**Files:**
- Create: `PetRanks.lua`, `tests/petranks.scenario.lua`
- Modify: `Core.lua` defaults (`petRanks = {}`, `petRanksImported = {}`, `petStable = {}`), `Packbound.toc` (after `PetData.lua`), `.luacheckrc`

**Interfaces:**
- Consumes: `ns.PET_TEACH_SPELLS`, `ns.PET_ABILITY_SPELL`, `ns.PET_ABILITIES`, `ns.PET_FAMILIES`.
- Produces: `ns.KnownRank(ability) -> number` (highest, 0 none), `ns.HasRank(ability, rank) -> boolean`, `ns.ToggleRank(ability, rank)`, `ns.AbilityEnglish(clientName) -> string|nil`, `ns.MyFamilies() -> { [family] = "who" }` (active pet + stabled; Owl → Bird of Prey), `ns.CanLearn(abilityEntry, fams) -> { "Family (who)", ... }`, `ns.PetRanksChanged` callback list fired as `ns.Fire("PET_RANKS_CHANGED")` (use LibBound's `ns.On`/`ns.Fire` if present, else a local list).

- [ ] **Step 1: Write failing scenarios** (each its own `wb.check`):
  - IsPlayerSpell true for 17254, 17262 only → `KnownRank("Bite") == 2` after `wb.advance(4)`.
  - IsPlayerSpell true for every Beast Training ID → nothing stored (90 % guard).
  - `LEARNED_SPELL_IN_TAB` with 2980 → `HasRank("Claw", 1)`.
  - `CHAT_MSG_SYSTEM` "You have learned a new ability: |Hspell:17263|h[Bite]|h." → Bite rank 3; with a client name: stub `C_Spell.GetSpellName(17253)` to "Biss", message "... [Biss] (Rang 4)." → Bite rank 4.
  - Saved `OneForAllCharDB = { petAbilities = { Bite = 3, Claw = { [1] = true, [2] = true } } }` and `OneForAll` loaded → after login `HasRank("Bite", 3)`, `HasRank("Claw", 2)`, and a second login does not re-import a rank the player toggled off.
  - `ToggleRank("Bite", 3)` twice → off then on.
  - Stable: `PET_STABLE_SHOW` with `C_StableInfo.GetStablePetInfo(1)` = `{name="Hoot", level=12, familyName="Owl"}` → `MyFamilies()["Bird of Prey"]` names Hoot.
- [ ] **Step 2:** `wowbench test .` → those checks FAIL.
- [ ] **Step 3: Implement** `PetRanks.lua` with the five sources and the import as in the spec ("Known ranks"); learn-message patterns built from `ERR_LEARN_ABILITY_S`, `ERR_LEARN_SPELL_S`, `ERR_PET_LEARN_ABILITY_S`, `ERR_PET_LEARN_SPELL_S`; rank order: linked spell ID → `(Rank N)` in text → `C_Spell.GetSpellSubtext` → 1 only for one-rank abilities. The pet spellbook is not a source. Register only on a hunter (the addon is already disabled otherwise).
- [ ] **Step 4:** `wowbench test .` all green; luacheck clean.
- [ ] **Step 5: Commit** `Known pet ability ranks, per character (PetRanks.lua)`.

### Task 3: Teacher card (`PetTeacher.lua`) and its options

**Files:**
- Create: `PetTeacher.lua`, `tests/petteacher.scenario.lua`
- Modify: `Core.lua` defaults (`teacher = true`, `teacherSound = false`, `teacherChat = false`, `teacherLower = false`, `teacherIgnore = { Cower = true }`, `trPoint = { "CENTER", "UIParent", "CENTER", 0, 200 }`), `Options.lua` (section "Pet skills" on the Pet & ammo page), `Help.lua` (`ns.Help.teacher`), `Packbound.toc`

**Interfaces:**
- Consumes: Task 2's `KnownRank`, `HasRank`, `MyFamilies`, `CanLearn`; Task 1's `ns.Waypoint`.
- Produces: `ns.TeacherFor(unit) -> { beast, ability, rank, known, fits } | nil` (pure gating + best match, testable), `ns.OneForAllAlerts() -> boolean`.

- [ ] **Step 1: Write failing scenarios** with a level-14 hunter, active pet family "Wolf", target GUID `Creature-0-0-0-0-1509-0` (Ragged Scavenger, teaches Bite 1), UnitLevel target 3:
  - Bite unknown → `TeacherFor("target").rank == 1` and the card `PackboundTeacherFrame` shows "Ragged Scavenger teaches Bite 1".
  - Bite 1 known → nil, card hidden.
  - Taming Rod (item 15908) in bags → nil. Player level 9 → nil. `IsInInstance` true → nil. Target level 20 → nil.
  - GUID is `wb.SECRET` → nil, no Lua error.
  - Ability in `teacherIgnore` → nil. Active pet family "Turtle" and no stable, beast teaching Dash (Cat/Hyena/...) → nil.
  - `OneForAll` loaded with `OneForAllDB.petTeachAlerts = nil` → card stays hidden; the options note text exists.
  - Right-click on the card → hidden, same target again within 900 s stays hidden.
- [ ] **Step 2:** run → FAIL.
- [ ] **Step 3: Implement** the gating and card per spec ("Teacher alert"). The target button is its own `SecureActionButtonTemplate` (`type = "macro"`, `macrotext = "/targetexact <name>"`) over the card, hidden in combat by a state driver, **not** `ns.CastOverlay` (that would feed the buff key). With no unit in sight (nameplate gone), left-click calls `ns.Waypoint` with the beast's spawn. Shift-right-click adds the ability to `teacherIgnore`. Events: `PLAYER_TARGET_CHANGED`, `UPDATE_MOUSEOVER_UNIT`, `NAME_PLATE_UNIT_ADDED`, `UNIT_SPELLCAST_START` (player, Tame Beast 1515 remembers the target's npcID), `PET_RANKS_CHANGED`, `UNIT_PET`.
- [ ] **Step 4:** options section: toggles for the four settings, ignore list as one checkbox per ability that has ranks, note when `ns.OneForAllAlerts()`. Tests green.
- [ ] **Step 5: Commit** `Teacher card: a beast nearby that teaches your pet something new`.

### Task 4: The Pets window (`PetWindow.lua`, `/pack pets`)

**Files:**
- Create: `PetWindow.lua`, `tests/petwindow.scenario.lua`
- Modify: `Core.lua` (`commands.pets`), `Options.lua` (button "Open the Pets window" on Pet & ammo), `Packbound.toc` (before `Options.lua`)

**Interfaces:**
- Consumes: data (Task 1), ranks (Task 2), `ns.Waypoint`, `ns.UI` (Skin, Crest/Watermark, SetFont, Border, Button, EditBox, colours `ns.UI.C`), `ns.PetPortrait(family, "Content")` path from `PetMood.lua` (add it there if missing; Core Hound/Fox → client icon from `ns.PET_FAMILIES[i].icon`).
- Produces: `ns.OpenPets(tab?)`, `ns.PetsWindow` (frame `PackboundPets`), `ns.PetsFilter(tab, text) -> rows` (pure, testable).

- [ ] **Step 1: Write failing scenarios:**
  - `/pack pets` shows `PackboundPets`; Escape list contains it.
  - `PetsFilter("abilities", "bite")` contains Bite; `PetsFilter("abilities", "(rare")` returns a table without error.
  - With "only what my pets can learn" on and pet family Turtle, `PetsFilter("abilities", "")` contains Shell Shield and not Prowl.
  - `PetsFilter("families", "")` has 19 rows; `PetsFilter("tames", "humar")` finds Humar the Pridelord.
  - Clicking a beast row with a mapID calls `ns.Waypoint` (spy) with its map, x, y; one without mapID prints its zone.
  - Right-click a rank pip toggles `HasRank`.
- [ ] **Step 2:** run → FAIL.
- [ ] **Step 3: Implement** the window per spec ("The Pets window"): ~720×520, tabs along the top, search box, scroll list with recycled rows, expandable ability rows, family grid → detail view, tames grouped by family with your families first. Own layout and wording, the active skin's look.
- [ ] **Step 4:** tests green; luacheck clean.
- [ ] **Step 5: Commit** `Pets window: abilities, families and tames (/pack pets)`.

### Task 5: Docs, changelog, page, review, merge

**Files:** `docs/features/pet-skills.md`, `docs/features/index.md`, `docs/commands.md`, `CHANGELOG.md`, `CURSEFORGE.md`, `README.md` (credit), `.beads/issues.jsonl`

- [ ] **Step 1:** docs page (alert, known ranks and the right-click, window, settings table), `/pack pets` in commands, `## Unreleased` lines, CURSEFORGE bullets + credit line, `python3 tools/sync_curseforge.py --check` → up to date.
- [ ] **Step 2:** bead "Verify in game: pet skills" (ranks after login at level 14, a learn message, the card on a real teacher, waypoint from the window).
- [ ] **Step 3:** `/codex:review`; fix or answer every finding.
- [ ] **Step 4:** PR `Pet skills: known ranks, teacher card, Pets window`, squash-merge, `git switch main && git pull --rebase`.
