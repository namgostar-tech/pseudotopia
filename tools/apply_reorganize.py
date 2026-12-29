#!/usr/bin/env python3
"""Apply the Pseudotopia old-to-new path map.

The map in tools/reorganize_map.json is the only source of moves.
Sidecar .import and .uid files are listed in the map and travel with their source.

Usage:
  python3 tools/apply_reorganize.py --write-map
  python3 tools/apply_reorganize.py --move
  python3 tools/apply_reorganize.py --rewrite
  python3 tools/apply_reorganize.py --check-coverage
  python3 tools/apply_reorganize.py --translate-path OLD
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MAP_PATH = ROOT / "tools" / "reorganize_map.json"

KEEP_PREFIXES = (
    "addons/",
    "art_source/",
    "docs/",
    "tools/",
    "script_templates/",
    ".github/",
)

KEEP_ROOT_FILES = {
    ".env.example",
    ".gitattributes",
    ".gitignore",
    "CHANGELOG.md",
    "CODE_OF_CONDUCT.md",
    "CONTRIBUTING.md",
    "LICENSE",
    "README.md",
    "SECURITY.md",
    "default_bus_layout.tres",
    "icon.png",
    "icon.png.import",
    "icon.svg",
    "icon.svg.import",
    "project.godot",
    "tinyutopi.png",
    "tinyutopi.png.import",
    "utopi.ico",
}

CODE_SUFFIXES = {".gd", ".tscn", ".tres", ".gdshader", ".gdshaderinc"}
KEEP_FILENAME_SUFFIXES = {".dtl", ".dch"}

PLAYER_STATE_FILES = {
    "ClimbingPlayerState.gd",
    "CrouchingPlayerState.gd",
    "IdlePlayerState.gd",
    "InMenuPlayerState.gd",
    "JumpingPlayerState.gd",
    "jumpscare_player_state.gd",
    "OperatingPlayerState.gd",
    "PlayerMovementState.gd",
    "SprintingPlayerState.gd",
    "WalkingPlayerState.gd",
    "state.gd",
    "state_machine.gd",
}

PLAYER_HUD_FILES = {
    "user_interface.gd",
    "Reticle.gd",
    "task_list.gd",
    "text_flashes.gd",
    "textflash.gd",
    "tutorial.gd",
    "debug.gd",
    "cmd.gd",
    "PauseMenu.gd",
}

INVENTORY_UI_FILES = {
    "Inventory.gd",
    "InventoryInterface.gd",
    "ItemContainer.gd",
    "item_holder.gd",
    "item_viewer.gd",
    "item_viewer.tscn",
    "Selector.gd",
    "Slot.gd",
    "big_slot.png",
    "selection.png",
    "slot.png",
}

ENTITY_BEHAVIOR_FILES = {
    "idle.gd",
    "walk.gd",
    "look_at_player.gd",
    "is_in_range.gd",
}

REWRITE_SUFFIXES = {
    ".gd",
    ".tscn",
    ".tres",
    ".gdshader",
    ".gdshaderinc",
    ".import",
    ".dtl",
    ".dch",
    ".godot",
    ".cfg",
    ".md",
    ".yml",
    ".yaml",
    ".json",
    ".py",
    ".txt",
    ".svg",
}

SKIP_REWRITE_FILES = {
    "tools/reorganize_map.json",
    "tools/apply_reorganize.py",
}

TEXT_DOC_PREFIXES = (
    "docs/",
    ".github/",
    "README.md",
    "CONTRIBUTING.md",
    "CHANGELOG.md",
)


def to_snake(name: str) -> str:
    stem, dot, ext = name.partition(".")
    if not stem:
        return name.lower()
    s1 = re.sub(r"(.)([A-Z][a-z]+)", r"\1_\2", stem)
    s2 = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s1)
    snake = s2.replace("-", "_").replace(" ", "_").lower()
    snake = re.sub(r"_+", "_", snake).strip("_")
    return snake + (("." + ext) if dot else "")


def snake_filename(filename: str) -> str:
    lower = filename.lower()
    for suffix in KEEP_FILENAME_SUFFIXES:
        if lower.endswith(suffix):
            return filename
    # Keep authored asset names; only rewrite code/scene/resource names.
    for suffix in CODE_SUFFIXES:
        if lower.endswith(suffix):
            return to_snake(filename)
    return filename


def snake_dir(name: str) -> str:
    return to_snake(name)


def rewrite_rel_path(rel: str) -> str:
    parts = rel.split("/")
    if not parts:
        return rel
    filename = parts[-1]
    dirs = [snake_dir(p) for p in parts[:-1]]
    return "/".join(dirs + [snake_filename(filename)])


def map_project_path(rel: str) -> str:
    if rel in KEEP_ROOT_FILES or any(rel == p[:-1] or rel.startswith(p) for p in KEEP_PREFIXES):
        return rel

    # Sidecars are resolved after their source is mapped.
    if rel.endswith(".uid"):
        return map_project_path(rel[: -len(".uid")]) + ".uid"
    if rel.endswith(".import"):
        return map_project_path(rel[: -len(".import")]) + ".import"

    if rel == "global.gd":
        return "autoload/global.gd"
    if rel == "TaskManager.gd":
        return "autoload/task_manager.gd"
    if rel == "Scripts/SettingsManager.gd":
        return "autoload/settings_manager.gd"

    if rel.startswith("Scripts/"):
        return "core/" + snake_filename(rel.split("/", 1)[1])

    if rel.startswith("Scenes/DataCenter/DesktopOS/"):
        rest = rel[len("Scenes/DataCenter/DesktopOS/") :]
        return "desktop_os/" + rewrite_rel_path(rest)

    if rel.startswith("Scenes/Apartment/"):
        return "levels/apartment/" + rewrite_rel_path(rel[len("Scenes/Apartment/") :])
    if rel.startswith("Scenes/Cafe/"):
        return "levels/cafe/" + rewrite_rel_path(rel[len("Scenes/Cafe/") :])
    if rel.startswith("Scenes/DataCenter/"):
        return "levels/data_center/" + rewrite_rel_path(rel[len("Scenes/DataCenter/") :])
    if rel == "Scenes/UtopiSmall.png":
        return "shared/textures/UtopiSmall.png"
    if rel.startswith("TheEnd/"):
        return "levels/the_end/" + rewrite_rel_path(rel[len("TheEnd/") :])

    if rel.startswith("Models/Human/Barista/"):
        return "entities/human/barista/model/" + rewrite_rel_path(rel[len("Models/Human/Barista/") :])
    if rel.startswith("Models/Human/"):
        return "entities/human/" + rewrite_rel_path(rel[len("Models/Human/") :])
    if rel == "Models/DropMaterial.tres":
        return "shared/materials/drop_material.tres"
    if rel.startswith("Models/"):
        return "props/" + rewrite_rel_path(rel[len("Models/") :])

    if rel.startswith("Entities/Human/"):
        return "entities/human/" + rewrite_rel_path(rel[len("Entities/Human/") :])
    if rel.startswith("Entities/Sentinel/"):
        return "entities/sentinel/" + rewrite_rel_path(rel[len("Entities/Sentinel/") :])
    if rel.startswith("Entities/Shadow/"):
        return "entities/shadow/" + rewrite_rel_path(rel[len("Entities/Shadow/") :])
    if rel.startswith("Entities/"):
        name = rel.split("/", 1)[1]
        base = name.split("/")[0]
        if base in ENTITY_BEHAVIOR_FILES or name.startswith(tuple(f + "." for f in ENTITY_BEHAVIOR_FILES)):
            return "entities/behaviors/" + snake_filename(name) if "/" not in name else "entities/behaviors/" + rewrite_rel_path(name)
        return "entities/" + rewrite_rel_path(name)

    if rel.startswith("Interactions/Messes/"):
        return "props/messes/" + rewrite_rel_path(rel[len("Interactions/Messes/") :])
    if rel.startswith("Interactions/"):
        return "props/" + rewrite_rel_path(rel[len("Interactions/") :])

    if rel.startswith("Inventory/Items/"):
        return "inventory/items/" + rewrite_rel_path(rel[len("Inventory/Items/") :])
    if rel.startswith("Inventory/"):
        name = rel.split("/", 1)[1]
        base = name.split("/")[0]
        stem_base = base
        for extra in (".uid", ".import"):
            if stem_base.endswith(extra):
                stem_base = stem_base[: -len(extra)]
        if stem_base in INVENTORY_UI_FILES or base in INVENTORY_UI_FILES:
            return "inventory/ui/" + snake_filename(name) if "/" not in name else "inventory/ui/" + rewrite_rel_path(name)
        return "inventory/" + rewrite_rel_path(name)

    if rel.startswith("Player/AnxietyMeter/"):
        return "player/anxiety_meter/" + rewrite_rel_path(rel[len("Player/AnxietyMeter/") :])
    if rel.startswith("Player/"):
        name = rel.split("/", 1)[1]
        base = name.split("/")[0]
        stem_base = base
        for extra in (".uid", ".import"):
            if stem_base.endswith(extra):
                stem_base = stem_base[: -len(extra)]
        if stem_base in PLAYER_STATE_FILES:
            return "player/states/" + snake_filename(name)
        if stem_base in PLAYER_HUD_FILES:
            return "player/hud/" + snake_filename(name)
        return "player/" + rewrite_rel_path(name)

    phone_apps = {
        "Flashlight": "flashlight",
        "HomeButton": "home_button",
        "HomeScreen": "home_screen",
        "LockScreen": "lock_screen",
        "Maps": "maps",
        "Sloppr": "sloppr",
        "Wallet": "wallet",
    }
    if rel.startswith("PhoneOS/"):
        rest = rel[len("PhoneOS/") :]
        top = rest.split("/", 1)[0]
        if top in phone_apps:
            tail = rest[len(top) :].lstrip("/")
            dest = "phone_os/apps/" + phone_apps[top]
            return dest + ("/" + rewrite_rel_path(tail) if tail else "")
        return "phone_os/" + rewrite_rel_path(rest)

    if rel.startswith("Menus/"):
        return "menus/" + rewrite_rel_path(rel[len("Menus/") :])
    if rel.startswith("Music/"):
        return "shared/audio/music/" + rel[len("Music/") :]
    if rel.startswith("Sounds/"):
        return "shared/audio/sounds/" + rel[len("Sounds/") :]
    if rel.startswith("Particles/"):
        return "shared/particles/" + rel[len("Particles/") :]
    if rel.startswith("Themes/"):
        return "shared/themes/" + rewrite_rel_path(rel[len("Themes/") :])
    if rel.startswith("Dialogue/"):
        return "shared/dialogue/" + rewrite_rel_path(rel[len("Dialogue/") :])
    if rel.startswith("Advertisements/"):
        return "props/advertisements/" + rel[len("Advertisements/") :]
    if rel.startswith("Videos/"):
        return "shared/videos/" + rel[len("Videos/") :]
    if rel.startswith("JustForFun/"):
        name = rel.split("/", 1)[1]
        if name.lower().endswith((".ttf", ".ttf.import", ".otf", ".otf.import")):
            return "shared/fonts/" + name
        return "tools/model_viewer/" + rewrite_rel_path(name)
    if rel.startswith("Tests/"):
        return "tests/" + rewrite_rel_path(rel[len("Tests/") :])

    raise ValueError(f"no mapping rule for {rel}")


def git_ls_files() -> list[str]:
    out = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT)
    files = [p.decode("utf-8") for p in out.split(b"\0") if p]
    return files


def build_map() -> dict:
    files = git_ls_files()
    mapping: dict[str, str] = {}
    unclear: list[dict[str, str]] = []
    for rel in files:
        dest = map_project_path(rel)
        mapping[rel] = dest

    destinations: dict[str, list[str]] = {}
    for src, dest in mapping.items():
        destinations.setdefault(dest, []).append(src)
    collisions = {d: srcs for d, srcs in destinations.items() if len(srcs) > 1}
    if collisions:
        raise SystemExit("destination collisions:\n" + json.dumps(collisions, indent=2))

    unclear.extend(
        [
            {
                "path": "Dialogue/",
                "placed_at": "shared/dialogue/",
                "reason": "Dialogic styles are project content, not a listed layout folder.",
            },
            {
                "path": "Advertisements/",
                "placed_at": "props/advertisements/",
                "reason": "Apartment TV ads are reusable media rather than level geometry.",
            },
            {
                "path": "Videos/",
                "placed_at": "shared/videos/",
                "reason": "Briefing video lives outside DesktopOS; placeholders stay with the app.",
            },
            {
                "path": "JustForFun/*.TTF",
                "placed_at": "shared/fonts/",
                "reason": "Fonts are referenced by menus, GoopBar, and Dialogic.",
            },
            {
                "path": "JustForFun/ModelViewer.*",
                "placed_at": "tools/model_viewer/",
                "reason": "Debug model viewer reached from the main menu.",
            },
            {
                "path": "Models/Human/",
                "placed_at": "entities/human/",
                "reason": "Character models sit with human entities; Barista meshes go under barista/model to avoid scene name clash.",
            },
            {
                "path": "Models/DropMaterial.tres",
                "placed_at": "shared/materials/drop_material.tres",
                "reason": "Shared drop shader material used by several props.",
            },
            {
                "path": "Scenes/UtopiSmall.png",
                "placed_at": "shared/textures/UtopiSmall.png",
                "reason": "Loose branding texture beside the old Scenes folder.",
            },
            {
                "path": "Entities/Shadow/",
                "placed_at": "entities/shadow/",
                "reason": "Night anxiety shade is not the Sentinel.",
            },
            {
                "path": "Entities/*.gd behavior leaves",
                "placed_at": "entities/behaviors/",
                "reason": "idle/walk/look_at_player/is_in_range are shared BT leaves.",
            },
            {
                "path": "Scripts/user_data_paths.gd",
                "placed_at": "core/user_data_paths.gd",
                "reason": "Shared save-path helper, not an autoload.",
            },
            {
                "path": "root icons, bus layout, project.godot",
                "placed_at": "project root",
                "reason": "Godot and OS expect these at the project root.",
            },
            {
                "path": "PhoneOS app folders",
                "placed_at": "phone_os/apps/",
                "reason": "Plan lists phone_os/apps.",
            },
            {
                "path": "Scenes/DataCenter/DesktopOS/",
                "placed_at": "desktop_os/",
                "reason": "Plan lists desktop_os at the project root.",
            },
        ]
    )

    return {
        "base_sha": "df57436e6b61e8f9cfb5813c71aabbe219096759",
        "notes": {
            "dtl_dch_filenames_kept": True,
            "asset_filenames_kept": True,
            "code_scene_resource_filenames_snake_case": True,
            "addons_unchanged": True,
        },
        "unclear_placements": unclear,
        "paths": mapping,
    }


def load_map() -> dict[str, str]:
    data = json.loads(MAP_PATH.read_text(encoding="utf-8"))
    return data["paths"]


def write_map() -> None:
    data = build_map()
    MAP_PATH.write_text(json.dumps(data, indent=2, sort_keys=False) + "\n", encoding="utf-8")
    print(f"wrote {MAP_PATH} entries={len(data['paths'])}")


def check_coverage() -> None:
    mapping = load_map()
    files = set(git_ls_files())
    # After the map commit, new tool files exist; they stay in tools/.
    missing = sorted(files - set(mapping) - {"tools/reorganize_map.json", "tools/apply_reorganize.py"})
    extra = sorted(set(mapping) - files)
    if missing or extra:
        print("missing from map:", *missing, sep="\n  ")
        print("in map but not tracked:", *extra, sep="\n  ")
        raise SystemExit(1)
    print(f"coverage ok files={len(files)} mapped={len(mapping)}")


def run_git(args: list[str]) -> None:
    subprocess.check_call(["git", *args], cwd=ROOT)


def apply_moves() -> None:
    mapping = load_map()
    stage = ROOT / "__reorg_stage"
    if stage.exists():
        raise SystemExit("__reorg_stage already exists")
    stage.mkdir()

    moves = [(src, dest) for src, dest in mapping.items() if src != dest]
    # Longest source first so files move before parents disappear.
    moves.sort(key=lambda item: item[0].count("/"), reverse=True)

    for src, dest in moves:
        src_path = ROOT / src
        if not src_path.exists():
            raise SystemExit(f"missing source {src}")
        staged = stage / src
        staged.parent.mkdir(parents=True, exist_ok=True)
        run_git(["mv", src, str(staged.relative_to(ROOT))])

    for src, dest in moves:
        staged = stage / src
        dest_path = ROOT / dest
        dest_path.parent.mkdir(parents=True, exist_ok=True)
        if dest_path.exists():
            raise SystemExit(f"destination already exists: {dest}")
        run_git(["mv", str(staged.relative_to(ROOT)), dest])

    # Remove leftover empty stage dirs.
    for dirpath, dirnames, filenames in os.walk(stage, topdown=False):
        if not dirnames and not filenames:
            Path(dirpath).rmdir()
    if stage.exists():
        leftover = list(stage.rglob("*"))
        raise SystemExit(f"stage not empty: {leftover[:10]}")
    print(f"moved {len(moves)} files")


def directory_prefix_map(mapping: dict[str, str]) -> dict[str, str]:
    """Map an old directory to a new one only when every child lands under it."""
    children: dict[str, list[str]] = {}
    for src, dest in mapping.items():
        parts = src.split("/")
        for i in range(1, len(parts)):
            old_dir = "/".join(parts[:i])
            children.setdefault(old_dir, []).append(dest)
    prefixes: dict[str, str] = {}
    for old_dir, dests in children.items():
        split_dests = [d.split("/") for d in dests]
        common: list[str] = []
        for pieces in zip(*split_dests):
            if len(set(pieces)) == 1:
                common.append(pieces[0])
            else:
                break
        if not common:
            continue
        new_dir = "/".join(common)
        if new_dir != old_dir:
            prefixes[old_dir] = new_dir
    return prefixes


def replacement_pairs(mapping: dict[str, str], *, include_bare_paths: bool) -> list[tuple[str, str]]:
    pairs = []
    for src, dest in mapping.items():
        if src == dest:
            continue
        pairs.append(("res://" + src, "res://" + dest))
        if include_bare_paths and not dest.endswith("/" + src) and dest != src:
            pairs.append((src, dest))
    for old_dir, new_dir in directory_prefix_map(mapping).items():
        pairs.append(("res://" + old_dir + "/", "res://" + new_dir + "/"))
        if include_bare_paths:
            pairs.append((old_dir + "/", new_dir + "/"))
    # Longest first so a file path wins over its directory prefix.
    pairs.sort(key=lambda item: len(item[0]), reverse=True)
    seen = set()
    unique = []
    for old, new in pairs:
        if old in seen:
            continue
        seen.add(old)
        unique.append((old, new))
    return unique


def should_rewrite(rel: str) -> bool:
    if rel in SKIP_REWRITE_FILES:
        return False
    if rel.startswith("addons/"):
        return False
    suffix = Path(rel).suffix.lower()
    if rel == "project.godot":
        return True
    if suffix in REWRITE_SUFFIXES:
        return True
    if any(rel == p or rel.startswith(p) for p in TEXT_DOC_PREFIXES):
        return True
    return False


def apply_rewrites() -> None:
    mapping = load_map()
    godot_pairs = replacement_pairs(mapping, include_bare_paths=False)
    doc_pairs = replacement_pairs(mapping, include_bare_paths=True)
    changed = 0
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in {".git", ".godot", "__reorg_stage"}]
        for filename in filenames:
            path = Path(dirpath) / filename
            rel = str(path.relative_to(ROOT)).replace("\\", "/")
            if not should_rewrite(rel):
                continue
            try:
                text = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            pairs = doc_pairs if rel.endswith((".md", ".yml", ".yaml")) or rel.startswith(".github/") else godot_pairs
            new = text
            for old, dest in pairs:
                if old in new:
                    new = new.replace(old, dest)
            if new != text:
                path.write_text(new, encoding="utf-8")
                changed += 1
    print(f"rewrote paths in {changed} files")


def translate_path(old: str) -> str:
    mapping = load_map()
    key = old[6:] if old.startswith("res://") else old
    dest = mapping.get(key)
    if dest is None:
        raise SystemExit(f"unmapped path {old}")
    return ("res://" + dest) if old.startswith("res://") else dest


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--write-map", action="store_true")
    parser.add_argument("--move", action="store_true")
    parser.add_argument("--rewrite", action="store_true")
    parser.add_argument("--check-coverage", action="store_true")
    parser.add_argument("--translate-path")
    args = parser.parse_args()
    if args.write_map:
        write_map()
    elif args.move:
        apply_moves()
    elif args.rewrite:
        apply_rewrites()
    elif args.check_coverage:
        check_coverage()
    elif args.translate_path:
        print(translate_path(args.translate_path))
    else:
        parser.print_help()
        raise SystemExit(2)


if __name__ == "__main__":
    main()
