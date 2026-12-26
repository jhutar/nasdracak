#!/usr/bin/env python3
"""D&D 5e (2024) resources from dnd5eapi.co → dndmd boxes, plus name search.

Subcommands: `get` fetches one resource and renders it (monsters →
dndmonster, magic-items → dnditem, equipment → dndweapon, spells →
dndspell); `search` full-text-searches all collection names and prints
copy-pasteable `collection/index` targets.

Spec: docs/source/dobrodruzstvi/hlubinodul/docs/dnd5eapi-tool.md
Stdlib only. One resource per run, output to stdout.
"""

import argparse
import json
import re
import sys
from pathlib import Path
from urllib import error, request

API_BASE = "https://www.dnd5eapi.co/api/2024/"
API_VERSION = "2024"
OVERRIDES_DIR = Path(__file__).resolve().parent / "dnd5eapi-overrides"

ABILITY_ABBR = {
    "strength": "STR",
    "dexterity": "DEX",
    "constitution": "CON",
    "intelligence": "INT",
    "wisdom": "WIS",
    "charisma": "CHA",
}

CHALLENGE_FRACTIONS = {0.25: "1/4", 0.5: "1/2", 0.75: "3/4"}

MONSTER_SECTIONS = [
    ("special_abilities", None),
    ("actions", "Actions"),
    ("bonus_actions", "Bonus Actions"),
    ("reactions", "Reactions"),
    ("legendary_actions", "Legendary Actions"),
]


def get_json(url):
    """GET url, return parsed JSON; exit 1 on HTTP/network error."""
    req = request.Request(url, headers={"Accept": "application/json"})
    try:
        with request.urlopen(req) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except (error.HTTPError, error.URLError) as exc:
        print(f"error: fetch failed for {url}: {exc}", file=sys.stderr)
        sys.exit(1)


def fetch(collection, index, lang):
    """GET one API resource; return the parsed JSON object."""
    return get_json(f"{API_BASE}{collection}/{index}?lang={lang}")


def fetch_index(collection):
    """GET a collection index: {count, results: [{index, name, url}, ...]}."""
    return get_json(f"{API_BASE}{collection}")


def run_search(query):
    """Print `collection/index` for every name containing query (case-insensitive
    substring) across all collections; silent, exit 0 on no matches."""
    needle = query.lower()
    for collection in RENDERERS:
        for entry in fetch_index(collection).get("results") or []:
            if needle in entry["name"].lower():
                print(f"{collection}/{entry['index']}")


def override_path(lang, collection, index):
    """Override file path for a resource: <script>/dnd5eapi-overrides/<lang>/<collection>/<index>.json."""
    return OVERRIDES_DIR / lang / collection / f"{index}.json"


def write_override(path, resource):
    """Write raw resource JSON to the override path, creating parent dirs."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(resource, indent=2, ensure_ascii=False) + "\n")


def type_str(resource):
    """'Medium Beast, Unaligned' — Title-case type and each alignment word."""
    alignment = " ".join(w.title() for w in resource["alignment"].split())
    return f"{resource['size']} {resource['type'].title()}, {alignment}"


def armor_class_str(armor_classes):
    """'13' or '15 (leather armor, shield)'; multiple entries joined ' or '."""
    parts = []
    for ac in armor_classes:
        armor = [a["name"] for a in (ac.get("armor") or [])]
        if armor:
            parts.append(f"{ac['value']} ({', '.join(armor)})")
        else:
            parts.append(str(ac["value"]))
    return " or ".join(parts)


def speed_str(speed):
    """'30 ft., burrow 10 ft.' — walk unlabeled, fixed key order."""
    parts = []
    for key in ("walk", "fly", "swim", "burrow", "climb"):
        value = speed.get(key)
        if value:
            parts.append(value if key == "walk" else f"{key} {value}")
    return ", ".join(parts)


def proficiencies(resource):
    """Split proficiencies into (saving_throws, skills) display strings."""
    saves, skills = [], []
    for p in resource.get("proficiencies") or []:
        name = p["proficiency"]["name"]
        value = p.get("value") or 0
        if name.startswith("Saving Throw: "):
            saves.append(f"{ABILITY_ABBR[name[len('Saving Throw: '):].lower()]} +{value}")
        elif name.startswith("Skill: "):
            skills.append(f"{name[len('Skill: '):]} +{value}")
    return saves, skills


def senses_str(senses):
    """'darkvision 60 ft., passive Perception 13' — fixed key order."""
    parts = []
    for key in ("darkvision", "blindsight", "tremorsense", "truesight"):
        if senses.get(key):
            parts.append(f"{key} {senses[key]}")
    if senses.get("passive_perception") is not None:
        parts.append(f"passive Perception {senses['passive_perception']}")
    return ", ".join(parts)


def challenge_str(challenge):
    """1/4-style fractions; integer plain; other decimals trimmed."""
    if challenge in CHALLENGE_FRACTIONS:
        return CHALLENGE_FRACTIONS[challenge]
    if isinstance(challenge, float) and challenge.is_integer():
        challenge = int(challenge)
    if isinstance(challenge, float):
        return f"{challenge:g}"
    return str(challenge)


def styled_desc(desc):
    """Light regex styling: italicize leading attack/saving-throw phrase and 'Hit:'."""
    d = re.sub(r"^(Melee|Ranged) (Attack Roll|Weapon Attack): ?", r"*\1 \2.* ", desc)
    d = re.sub(r"^(\w+) Saving Throw: ?", r"*\1 Saving Throw.* ", d)
    d = re.sub(r"(?<!\S)Hit:", "*Hit.*", d)
    return d.strip()


def render_monster(resource):
    """Render a monster resource as a ::: dndmonster box."""
    lines = ["::: dndmonster", f"name: {resource['name']}", f"type: {type_str(resource)}"]
    if resource.get("armor_class"):
        lines.append(f"armor_class: {armor_class_str(resource['armor_class'])}")
    if resource.get("hit_points") is not None:
        roll = resource.get("hit_points_roll", "")
        lines.append(f"hit_points: {resource['hit_points']} ({roll})")
    if resource.get("speed"):
        lines.append(f"speed: {speed_str(resource['speed'])}")
    for short, key in (("str", "strength"), ("dex", "dexterity"), ("con", "constitution"),
                       ("int", "intelligence"), ("wis", "wisdom"), ("cha", "charisma")):
        lines.append(f"{short}: {resource[key]}")
    saves, skills = proficiencies(resource)
    if saves:
        lines.append(f"saving_throws: {', '.join(saves)}")
    if skills:
        lines.append(f"skills: {', '.join(skills)}")
    for key in ("damage_immunities", "damage_vulnerabilities", "damage_resistances",
                "condition_immunities"):
        values = resource.get(key)
        if values:
            lines.append(f"{key}: {', '.join(v.lower() for v in values)}")
    if resource.get("senses"):
        lines.append(f"senses: {senses_str(resource['senses'])}")
    if resource.get("languages") is not None:
        langs = resource["languages"]
        lines.append(f"languages: {'—' if langs == 'None' else langs}")
    if resource.get("challenge_rating") is not None:
        lines.append(f"challenge: {challenge_str(resource['challenge_rating'])}")

    paragraphs = ["---"]
    paragraphs.extend(p for p in (resource.get("description") or []) if p)
    for field, header in MONSTER_SECTIONS:
        entries = [e for e in (resource.get(field) or [])
                   if e.get("name") and e.get("desc")]
        if not entries:
            continue
        if header:
            paragraphs.append(f"**{header}**")
        for entry in entries:
            paragraphs.append(f"**{entry['name']}.** {styled_desc(entry['desc'])}")

    return "\n".join(lines) + "\n\n" + "\n\n".join(paragraphs) + "\n:::"


def render_item(resource):
    """Render a magic-item resource as a ::: dnditem box.

    Body prose: override/API `description` (each element = one paragraph) if
    present, else the API's native `desc[1:]` (desc[0] is the type line).
    """
    desc = resource.get("desc") or []
    second_line = desc[0] if desc else ""
    rarity = (resource.get("rarity") or {}).get("name", "")
    second_line = f"{second_line}, {rarity.lower()}"
    if resource.get("attunement"):
        second_line += " (requires attunement)"
    body = [p for p in (resource.get("description") or desc[1:]) if p]
    lines = ["::: dnditem", resource["name"], second_line]
    return "\n".join(lines) + ("\n\n" + "\n\n".join(body) if body else "") + "\n:::"


def equipment_type_str(resource):
    """'Martial melee weapon' — override `type` verbatim, else the most
    specific equipment category, singularized.

    API categories are plural (['Martial Melee Weapons', 'Weapons', ...]); take
    the longest (most specific) name, lowercase it and strip the trailing 's'.
    """
    if isinstance(resource.get("type"), str) and resource["type"]:
        return resource["type"]
    names = [c["name"] for c in (resource.get("equipment_categories") or [])]
    if not names:
        return ""
    name = max(names, key=len).lower()
    if name.endswith("s"):
        name = name[:-1]
    return name[:1].upper() + name[1:]


def weapon_attack_modifier(resource):
    """Attack modifier for the roll hint: finesse → 'Strength or Dexterity',
    other melee → 'Strength', ranged → 'Dexterity'."""
    cats = " ".join(c["name"].lower()
                     for c in (resource.get("equipment_categories") or []))
    props = {p["name"].lower() for p in (resource.get("properties") or [])}
    if "finesse" in props:
        return "Strength or Dexterity"
    if "melee" in cats:
        return "Strength"
    return "Dexterity"


def weapon_roll_str(resource):
    """Practical 'How to roll:' hint for a weapon (mirrors the card examples)."""
    dice = (resource.get("damage") or {}).get("damage_dice") or ""
    mod = weapon_attack_modifier(resource)
    return (f"You attack with 1d20 + {mod} Modifier + Proficiency Bonus "
            f"(if proficient with this weapon) against the target's Armor Class; "
            f"on a hit you deal damage {dice} + {mod} Modifier")


def weapon_range_str(resource):
    """'5 ft.' (melee) or '150/600 ft.' (ranged: normal/long)."""
    rng = resource.get("range") or {}
    normal = rng.get("normal")
    if normal is None:
        return ""
    if rng.get("long"):
        return f"{normal}/{rng['long']} ft."
    return f"{normal} ft."


def render_equipment(resource):
    """Render a weapon resource as a ::: dndweapon card box (cards pipeline).

    Emits the keys the card format supports: name, type, cost, damage, weight,
    properties, range, mastery, roll. craft/utilize are API-only (no card
    key); the body description is hand-written (2024 weapons ship with empty
    description).
    """
    damage = resource.get("damage") or {}
    cost = resource.get("cost") or {}
    props = [p["name"] for p in (resource.get("properties") or [])]

    lines = ["::: dndweapon", f"name: {resource['name']}"]
    type_ = equipment_type_str(resource)
    if type_:
        lines.append(f"type: {type_}")
    if cost.get("quantity") is not None:
        lines.append(f"cost: {cost['quantity']} {cost.get('unit', '')}".strip())
    if damage.get("damage_dice"):
        dmg_type = (damage.get("damage_type") or {}).get("name", "").lower()
        lines.append(f"damage: {damage['damage_dice']} {dmg_type}".strip())
    if isinstance(resource.get("weight"), str):
        lines.append(f"weight: {resource['weight']}")
    elif resource.get("weight") is not None:
        lines.append(f"weight: {resource['weight']} lb")
    if props:
        lines.append(f"properties: {', '.join(props)}")
    rng = weapon_range_str(resource)
    if rng:
        lines.append(f"range: {rng}")
    mastery = (resource.get("mastery") or {}).get("name")
    if mastery:
        lines.append(f"mastery: {mastery}")
    roll = resource.get("roll") or (weapon_roll_str(resource) if damage.get("damage_dice") else "")
    if roll:
        lines.append(f"roll: {roll}")

    paragraphs = [p for p in (resource.get("description") or [])
                  + (resource.get("notes") or []) if p]
    if paragraphs:
        return "\n".join(lines) + "\n\n---\n\n" + "\n\n".join(paragraphs) + "\n:::"
    return "\n".join(lines) + "\n:::"


def spell_components_str(components):
    """'V, S' — list from the API, or a pre-formatted string verbatim."""
    if isinstance(components, str):
        return components
    return ", ".join(components or [])


def spell_damage_str(damage):
    """'1d6 psychic' from the API damage object; a string override verbatim.

    2024 uses damage_at_character_level, 2014 damage_at_slot_level; take the
    level-1 dice (or the first available) + lowercase damage-type name.
    """
    if isinstance(damage, str):
        return damage
    if isinstance(damage, dict):
        dice = damage.get("damage_at_character_level") or \
               damage.get("damage_at_slot_level") or {}
        dmg = dice.get("1") or next(iter(dice.values()), "")
        dmg_type = (damage.get("damage_type") or {}).get("name", "")
        if dmg and dmg_type:
            return f"{dmg} {dmg_type.lower()}"
        return dmg
    return ""


def spell_roll_str(resource):
    """Practical roll hint from `dc` / `attack_type` (2024), when no curated roll.

    Deterministic: a save-only or attack-only spell gets a generated hint, a
    spell with both needs curated wording (None → renderer uses TODO), one
    with neither needs no roll at all ("").
    """
    dc = resource.get("dc") or {}
    ability = (dc.get("dc_type") or {}).get("name", "")
    attack = resource.get("attack_type")  # "ranged" / "melee" / absent
    if attack and ability:
        return None
    if attack:
        return (f"Make a {attack} spell attack against the target with 1d20 + "
                f"Spellcasting Ability Modifier + Proficiency Bonus")
    if ability:
        return (f"Target rolls a saving throw on {ability} against your DC: "
                f"8 + Spellcasting Ability Modifier + Proficiency Bonus")
    return ""


def paragraphs_str(value):
    """Prose paragraphs: a list as-is, a single string → one paragraph."""
    if isinstance(value, str):
        return [value] if value.strip() else []
    return [p for p in value if p]


def render_spell(resource):
    """Render a spell resource as a ::: dndspell card box.

    Most display strings are curated (casting_time wording, damage, roll,
    school/name translation) — the whole resource is replaceable via override,
    and scalar fields may be given as final strings instead of API objects
    (damage, school, components). `roll` falls back to attack/save heuristics;
    an empty-string `roll` hides the "how to roll" strip, `TODO` marks a
    wording left for curation (attack + save spells).
    """
    school = resource.get("school")
    school_name = school.get("name") if isinstance(school, dict) else school

    lines = ["::: dndspell", f"name: {resource['name']}"]
    if resource.get("level") is not None:
        lines.append(f"level: {resource['level']}")
    if school_name:
        lines.append(f"school: {school_name}")
    for key in ("casting_time", "range"):
        if resource.get(key):
            lines.append(f"{key}: {resource[key]}")
    if resource.get("components"):
        lines.append(f"components: {spell_components_str(resource['components'])}")
    if resource.get("duration"):
        lines.append(f"duration: {resource['duration']}")
    for key in ("concentration", "ritual"):
        if resource.get(key) is not None:
            lines.append(f"{key}: {'true' if resource[key] else 'false'}")
    dmg = spell_damage_str(resource.get("damage"))
    if dmg:
        lines.append(f"damage: {dmg}")
    roll = resource.get("roll")
    if roll is None:  # not curated — code decides
        roll = spell_roll_str(resource)
        if roll is None:  # attack + save → wording needs curation
            roll = "TODO"
    if roll:  # empty string = no "how to roll" strip
        lines.append(f"roll: {roll}")

    paragraphs = paragraphs_str(resource.get("description"))
    if paragraphs:
        return "\n".join(lines) + "\n\n---\n\n" + "\n\n".join(paragraphs) + "\n:::"
    return "\n".join(lines) + "\n:::"


RENDERERS = {
    "monsters": render_monster,
    "magic-items": render_item,
    "equipment": render_equipment,
    "spells": render_spell,
}


def frontmatter(resource, lang):
    """YAML frontmatter for a standalone card file: title + babel lang.

    lang codes map: cs* → czech, en* → english, anything else verbatim.
    """
    title = resource.get("name", "").replace("\\", "\\\\").replace('"', '\\"')
    lang_name = "czech" if lang.lower().startswith("cs") else \
                "english" if lang.lower().startswith("en") else lang
    return f'---\ntitle: "{title}"\nlang: {lang_name}\n---\n'


def main(argv=None):
    """Parse CLI and dispatch to the get/search subcommand."""
    parser = argparse.ArgumentParser(
        description="Fetch one D&D 5e (2024) resource and emit a dndmd box.")
    sub = parser.add_subparsers(dest="command", required=True)

    get_parser = sub.add_parser("get", help="fetch one resource and render it")
    get_parser.add_argument("target", help="collection/index, e.g. monsters/giant-badger")
    get_parser.add_argument("--dump-override", action="store_true",
                            help="fetch from API and write raw JSON to the override path")
    get_parser.add_argument("--output", choices=["dndmd", "card"], default="dndmd",
                            help="output format (default: dndmd); card = dndmd box "
                                 "wrapped in YAML frontmatter for a standalone card file")
    get_parser.add_argument("--lang", default="cs-CZ",
                            help="API lang param / override subdir (default: cs-CZ)")

    search_parser = sub.add_parser(
        "search", help="full-text search resource names; prints collection/index targets")
    search_parser.add_argument("query", help="case-insensitive substring matched against names")

    args = parser.parse_args(argv)

    if args.command == "search":
        run_search(args.query)
        return

    try:
        collection, index = args.target.split("/", 1)
    except ValueError:
        get_parser.error("target must be collection/index")
    renderer = RENDERERS.get(collection)
    if renderer is None:
        get_parser.error(f"unknown collection: {collection}")

    # Also accept cs-CZ shortcuts
    if args.lang == "cs" or args.lang == "cz":
        args.lang = "cs-CZ"

    opath = override_path(args.lang, collection, index)
    if args.dump_override:
        # Always re-fetch: the dump point is seeding/refreshing the override.
        resource = fetch(collection, index, args.lang)
        if collection == "spells" and "roll" not in resource:
            # Seed the curated roll field: generated hint, "" (no strip) or
            # TODO when a wording needs curation (attack + save spells).
            default = spell_roll_str(resource)
            resource["roll"] = "TODO" if default is None else default
        write_override(opath, resource)
    elif opath.exists():
        resource = json.loads(opath.read_text())
    else:
        resource = fetch(collection, index, args.lang)

    out = renderer(resource)
    if args.output == "card":
        out = frontmatter(resource, args.lang) + out
    print(out)


if __name__ == "__main__":
    main()
