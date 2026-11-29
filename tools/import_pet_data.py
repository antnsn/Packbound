"""Writes PetData.lua (Packbound's hunter pet facts) from an installed OneForAll.

Run from the addon folder:  python3 tools/import_pet_data.py [path/to/OneForAll]
(default: ../OneForAll, next to Packbound in Interface/AddOns). Re-run when OneForAll updates.

OneForAll (by Smoergi, GPL-3.0-or-later) keeps the pet families, abilities and ranks, the beasts
that teach them and where to tame them, from wow-petopia.com/forever and QuestieDB. Only these
facts are taken: OneForAll's own prose (family notes, why a rare is notable) is left out, except
the "teaches <Ability> <rank>" facts a rare's note names.
"""
import os
import re
import sys

IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*$")


class Lua:
    """A small parser for the Lua table literals OneForAll's data files hold."""

    def __init__(self, text, i=0):
        self.s, self.i = text, i

    def ws(self):
        s = self.s
        while self.i < len(s):
            if s[self.i].isspace():
                self.i += 1
            elif s.startswith("--", self.i):
                if s.startswith("--[[", self.i):
                    self.i = s.index("]]", self.i) + 2
                else:
                    j = s.find("\n", self.i)
                    self.i = len(s) if j < 0 else j + 1
            else:
                break

    def value(self):
        self.ws()
        s, c = self.s, self.s[self.i]
        if c == "{":
            return self.table()
        if c in "\"'":
            return self.string()
        for word, v in (("true", True), ("false", False), ("nil", None)):
            if s.startswith(word, self.i) and not (s[self.i + len(word):self.i + len(word) + 1].isalnum()):
                self.i += len(word)
                return v
        m = re.compile(r"-?\d+(\.\d+)?([eE][-+]?\d+)?").match(s, self.i)
        if not m:
            raise ValueError("unexpected %r at %d" % (s[self.i:self.i + 30], self.i))
        self.i = m.end()
        return float(m.group(0)) if (m.group(1) or m.group(2)) else int(m.group(0))

    def string(self):
        q, s = self.s[self.i], self.s
        self.i += 1
        out = []
        while s[self.i] != q:
            if s[self.i] == "\\":
                self.i += 1
                out.append({"n": "\n", "t": "\t"}.get(s[self.i], s[self.i]))
            else:
                out.append(s[self.i])
            self.i += 1
        self.i += 1
        return "".join(out)

    def table(self):
        self.i += 1  # {
        arr, d, n = [], {}, 0
        while True:
            self.ws()
            if self.s[self.i] == "}":
                self.i += 1
                break
            if self.s[self.i] == "[":
                self.i += 1
                key = self.value()
                self.ws()
                self.i += 1  # ]
                self.ws()
                self.i += 1  # =
                d[key] = self.value()
            else:
                m = re.compile(r"([A-Za-z_][A-Za-z0-9_]*)\s*=(?!=)").match(self.s, self.i)
                if m:
                    self.i = m.end()
                    d[m.group(1)] = self.value()
                else:
                    n += 1
                    arr.append(self.value())
            self.ws()
            if self.s[self.i] in ",;":
                self.i += 1
        if d and arr:
            for k, v in enumerate(arr, 1):
                d[k] = v
            return d
        return d if d else arr


def parse_assignments(text):
    """Every `FLT.NAME = <table>` in a file: {NAME: value}."""
    out = {}
    for m in re.finditer(r"^FLT\.([A-Z_][A-Z0-9_]*)\s*=\s*", text, re.M):
        out[m.group(1)] = Lua(text, m.end()).value()
    return out


def parse_local_table(text, name):
    m = re.search(r"^local %s\s*=\s*" % re.escape(name), text, re.M)
    if not m:
        raise ValueError("no local %s" % name)
    return Lua(text, m.end()).value()


def teaches(why):
    """The 'teaches Claw 6 and Dash 2' facts of a rare's note."""
    if not why:
        return []
    m = re.search(r"teaches ([^.;]+)", why)
    if not m:
        return []
    return re.findall(r"([A-Z][A-Za-z' !]*? \d)\b", m.group(1))


def lua_value(v, indent):
    pad = "\t" * indent
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return '"' + v.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'
    if isinstance(v, list):
        if not v:
            return "{}"
        if all(not isinstance(x, (list, dict)) for x in v):
            return "{ " + ", ".join(lua_value(x, 0) for x in v) + " }"
        return "{\n" + "".join("%s\t%s,\n" % (pad, lua_value(x, indent + 1)) for x in v) + pad + "}"
    if isinstance(v, dict):
        if not v:
            return "{}"
        parts = []
        for k, x in v.items():
            key = "[%d]" % k if isinstance(k, int) else (k if IDENT.match(k) else "[%s]" % lua_value(k, 0))
            parts.append("%s = %s" % (key, lua_value(x, indent + 1)))
        flat = "{ " + ", ".join(parts) + " }"
        if len(flat) < 110 and "\n" not in flat:
            return flat
        return "{\n" + "".join("%s\t%s,\n" % (pad, p) for p in parts) + pad + "}"
    raise TypeError(type(v))


HEADER = """-- GENERATED by tools/import_pet_data.py from OneForAll %s; do not edit by hand, re-run it.
-- Hunter pet facts: families (diet, role, abilities, trainer skills, where to tame), every pet ability
-- with its ranks and the beasts that teach each rank, notable rare tames, and the Beast Training
-- spell IDs. The facts come from OneForAll (by Smoergi, GPL-3.0-or-later), which takes them from
-- wow-petopia.com/forever and QuestieDB (Questie, GPLv3); Packbound is GPL-3.0-or-later too.
--   ns.PET_FAMILIES       { {name, icon, role, diet, abilities, trainer, modifiers, tames = {beast...}} }
--   ns.PET_ABILITIES      { {name, icon, source, families, effect, ranks = {{rank, level, tp, desc, learnFrom = {beast...}}}} }
--   ns.PET_RARES          { {name, level, zone, npcID, family, mapID, x, y, teaches = {"Dash 1"}} }
--   ns.PET_TEACH_SPELLS   [Beast Training spell ID] = { ability, rank }
--   ns.PET_ABILITY_SPELL  [ability] = one spell ID (its name is the ability's name in the client's language)
-- A beast: {name, level, zone, npcID, mapID, x, y (percent), family}; mapID is missing in dungeons.
local _, ns = ...
if ns.disabled then return end
"""

ORDER = ["PET_FAMILIES", "PET_ABILITIES", "PET_RARES", "PET_TEACH_SPELLS", "PET_ABILITY_SPELL"]


def write_lua(data, version):
    out = [HEADER % version]
    for name in ORDER + [k for k in data if k not in ORDER]:
        if name in data:
            out.append("\nns.%s = %s\n" % (name, lua_value(data[name], 0)))
    return "".join(out)


def build(src):
    def read(*p):
        with open(os.path.join(src, *p), encoding="utf-8") as f:
            return f.read()

    pets = parse_assignments(read("Data", "HunterPets.lua"))
    extra = parse_assignments(read("Data", "HunterPetTames.lua")).get("PET_TAMES_EXTRA", {})
    spells = parse_assignments(read("Data", "HunterPetSpells.lua"))["PET_TEACH_SPELLS"]
    one = parse_local_table(read("UI", "HunterPets.lua"), "PET_SPELL")
    version = (re.search(r"^## Version:\s*(\S+)", read("OneForAll.toc"), re.M) or [None, "?"])[1]

    families = []
    for f in pets["PET_FAMILIES"]:
        f = {k: v for k, v in f.items() if k not in ("note",)}
        seen = {t.get("npcID") for t in f.get("tames", [])}
        f["tames"] = list(f.get("tames", [])) + [t for t in extra.get(f["name"], []) if t.get("npcID") not in seen]
        families.append(f)
    rares = []
    for r in pets.get("PET_RARES", []):
        t = teaches(r.get("why"))
        r = {k: v for k, v in r.items() if k not in ("why",)}
        if t:
            r["teaches"] = t
        rares.append(r)
    data = {
        "PET_FAMILIES": families,
        "PET_ABILITIES": pets["PET_ABILITIES"],
        "PET_RARES": rares,
        "PET_TEACH_SPELLS": dict(sorted(spells.items())),
        "PET_ABILITY_SPELL": dict(sorted(one.items())),
    }
    return write_lua(data, version)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else os.path.join("..", "OneForAll")
    text = build(src)
    with open("PetData.lua", "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print("PetData.lua written (%d lines)" % text.count("\n"))


if __name__ == "__main__":
    main()
