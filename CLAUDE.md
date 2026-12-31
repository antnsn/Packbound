# Packbound: instructions for AI agents

Hunter addon of the Bound family for WoW: Forever, built on LibBound-1.0 (`../LibBound`). Design:
the Obsidian vault, `Private/projects/Bound Addons/Packbound Design.md`.

## Code map

`docs/CODEMAP.md` says what is where: files, functions with their line, events, slash commands, saved
settings, options pages and the LibBound parts used. Read it before searching the code. After changing any `.lua`
file, refresh it from this folder and commit it with the change: `python3 ../LibBound/tools/codemap.py`
(`--check` says whether it is out of date).

## Skills

Shared knowledge lives in Claude Code skills (plugin `wow-addons`, repo antnsn/addon-skills). Load the
one that fits before working here; this file only holds what is specific to this repo.

- `wow-addons:bound-addons`: the Bound family and LibBound: what goes where, MINOR, rolling a change out, tests, style
- `wow-addons:forever-client`: the Forever client API: secret values, missing globals, API lookups, probing in game
- `wow-addons:addon-release`: releasing: tag, CurseForge webhook, the token, changelog, docs, screenshots

## Build & test

No build step: WoW loads the .lua files directly. Before committing, from this folder:

```bash
tools/sync-libbound.sh                                                # LibBound into Libs/ (not tracked)
for f in *.lua; do luac5.1 -p "$f" || echo "syntax error: $f"; done
~/.luarocks/bin/luacheck .
wowbench check . && wowbench test .                                   # 0 errors, every scenario ok
```

Scenarios live in `tests/*.scenario.lua` (`tests/_hunter.lua` is shared setup). Anything shared by
every Bound addon belongs in LibBound, not here. Run `/codex:review` before every commit.

## Git flow: main is protected

Changes go through pull requests that Claude opens and merges itself:
`git switch -c <topic>`, commit (with `.beads/issues.jsonl`), `git push -u origin <topic>`,
`gh pr create --fill` (body ends with the Claude Code attribution line),
`gh pr merge --squash --delete-branch`. Releases: `wow-addons:addon-release` (a signed tag on main;
CurseForge packages it through the webhook).

CurseForge: `CURSEFORGE.md` is the project page (pasted by hand) and `Packbound.png` its picture (made by `tools/make_media.py`). Before a release: write the version in `CHANGELOG.md`, run `python3 tools/sync_curseforge.py` (it copies the changelog to the bottom of the page). The comment at the top of `CURSEFORGE.md` is the text for CurseForge's "Summary" field (at most 256 characters; the tool checks it, `--summary` prints it).

## Issues

Beads (`bd`). There is no Dolt remote: skip `bd dolt push`.


<!-- BEGIN BEADS INTEGRATION v:1 profile:minimal hash:ca08a54f -->
## Beads Issue Tracker

This project uses **bd (beads)** for issue tracking. Run `bd prime` to see full workflow context and commands.

### Quick Reference

```bash
bd ready              # Find available work
bd show <id>          # View issue details
bd update <id> --claim  # Claim work
bd close <id>         # Complete work
```

### Rules

- Use `bd` for ALL task tracking — do NOT use TodoWrite, TaskCreate, or markdown TODO lists
- Run `bd prime` for detailed command reference and session close protocol
- Use `bd remember` for persistent knowledge — do NOT use MEMORY.md files

## Session Completion

**When ending a work session**, you MUST complete ALL steps below. Work is NOT complete until `git push` succeeds.

**MANDATORY WORKFLOW:**

1. **File issues for remaining work** - Create issues for anything that needs follow-up
2. **Run quality gates** (if code changed) - Tests, linters, builds
3. **Update issue status** - Close finished work, update in-progress items
4. **PUSH TO REMOTE** - This is MANDATORY:
   ```bash
   git pull --rebase
   bd dolt push
   git push
   git status  # MUST show "up to date with origin"
   ```
5. **Clean up** - Clear stashes, prune remote branches
6. **Verify** - All changes committed AND pushed
7. **Hand off** - Provide context for next session

**CRITICAL RULES:**
- Work is NOT complete until `git push` succeeds
- NEVER stop before pushing - that leaves work stranded locally
- NEVER say "ready to push when you are" - YOU must push
- If push fails, resolve and retry until it succeeds
<!-- END BEADS INTEGRATION -->
