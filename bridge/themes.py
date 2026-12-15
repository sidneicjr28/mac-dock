#!/usr/bin/env python3
"""Theme files for the dock: ~/.config/mac-dock/themes/<id>/theme.json (or <id>.json).

One command per run; prints JSON on success, an error on stderr and exit 1 otherwise.

  list                      -> [{id, name, author, description, version, values, components, path}]
  import <file-or-folder>   -> {"id"}   copies a theme.json (or a folder holding one) in
  save <json>               -> {"id"}   {"name", "values", "id"?: overwrite, "base"?: copy its components}
  delete <id>               -> {"id"}
  export <id> <folder>      -> {"path"} writes <folder>/<id>/ ready to share

theme.json: {"name", "author"?, "description"?, "version"?, "values": {...},
             "components"?: {"bar": "Bar.qml", "previews": "Previews.qml"}}  (see docs/THEMES.md)
"""
import json
import os
import re
import shutil
import sys

THEMES_DIR = os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"),
                          "mac-dock", "themes")
# Shipped with the dock: listed and applied like the others, never written or deleted.
BUNDLED_DIR = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "themes"))
COMPONENTS = ("bar", "previews")
RESERVED = {"default"}


class ThemeError(Exception):
    pass


def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-") or "theme"


def unique_id(base):
    taken = {t["id"] for t in list_themes()} | RESERVED
    candidate, n = base, 2
    while candidate in taken:
        candidate, n = f"{base}-{n}", n + 1
    return candidate


def validate(data, folder):
    """Checks a parsed theme.json; folder (or None for a lone file) resolves components."""
    if not isinstance(data, dict):
        raise ThemeError("theme.json must hold a JSON object")
    if not isinstance(data.get("name"), str) or not data["name"].strip():
        raise ThemeError('theme.json needs a "name"')
    if not isinstance(data.get("values", {}), dict):
        raise ThemeError('"values" must be an object')
    components = data.get("components", {})
    if not isinstance(components, dict):
        raise ThemeError('"components" must be an object')
    for key, rel in components.items():
        if key not in COMPONENTS:
            raise ThemeError(f'unknown component "{key}" (expected one of {", ".join(COMPONENTS)})')
        if not isinstance(rel, str) or not rel.endswith(".qml") or os.path.isabs(rel) or ".." in rel.split("/"):
            raise ThemeError(f'component "{key}" must be a relative .qml path inside the theme folder')
        if folder is None:
            raise ThemeError("a theme with components must be a folder holding theme.json and the .qml files")
        if not os.path.isfile(os.path.join(folder, rel)):
            raise ThemeError(f'component "{key}": {rel} not found next to theme.json')
    return data


def read_theme(path):
    """path: a theme folder or a lone .json file."""
    folder = path if os.path.isdir(path) else None
    file = os.path.join(path, "theme.json") if folder else path
    try:
        with open(file, encoding="utf-8") as f:
            data = json.load(f)
    except FileNotFoundError:
        raise ThemeError(f"{file} not found")
    except json.JSONDecodeError as error:
        raise ThemeError(f"{file} is not valid JSON: {error}")
    return validate(data, folder), folder


def scan(folder, bundled):
    themes = []
    for entry in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
        path = os.path.join(folder, entry)
        if os.path.isdir(path):
            tid = entry
        elif entry.endswith(".json"):
            tid = entry[:-5]
        else:
            continue
        if tid in RESERVED or tid.endswith((".tmp", ".base")):
            continue
        try:
            data, theme_folder = read_theme(path)
        except ThemeError as error:
            print(f"themes.py: skipping {path}: {error}", file=sys.stderr)
            continue
        themes.append({
            "id": tid,
            "name": data["name"].strip(),
            "author": str(data.get("author", "")),
            "description": str(data.get("description", "")),
            "version": str(data.get("version", "")),
            "values": data.get("values", {}),
            "components": {k: os.path.join(theme_folder, v) for k, v in data.get("components", {}).items()},
            "path": path,
            "bundled": bundled,
        })
    return themes


def list_themes():
    os.makedirs(THEMES_DIR, exist_ok=True)   # so "Open themes folder" has somewhere to go
    bundled = scan(BUNDLED_DIR, True)
    taken = {t["id"] for t in bundled}
    user = []
    for theme in scan(THEMES_DIR, False):
        if theme["id"] in taken:
            print(f"themes.py: skipping {theme['path']}: the id is a bundled theme's", file=sys.stderr)
        else:
            user.append(theme)
    return bundled + user


def find(folder, tid):
    for path in (os.path.join(folder, tid), os.path.join(folder, tid + ".json")):
        if os.path.exists(path):
            return path
    return None


def theme_path(tid, writable=False):
    """The theme's folder or file; writable: only the user's own themes."""
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", tid or "") or tid in RESERVED:
        raise ThemeError(f"invalid theme id {tid!r}")
    if find(BUNDLED_DIR, tid):
        if writable:
            raise ThemeError(f"{tid!r} comes with the dock and can't be changed; save it as a new theme")
        return find(BUNDLED_DIR, tid)
    path = find(THEMES_DIR, tid)
    if path:
        return path
    raise ThemeError(f"no theme {tid!r}")


def write_folder(tid, data, copy_from=None):
    """Writes themes/<tid>/ atomically: built in a temp folder, then swapped in."""
    os.makedirs(THEMES_DIR, exist_ok=True)
    final = os.path.join(THEMES_DIR, tid)
    temp = final + ".tmp"
    shutil.rmtree(temp, ignore_errors=True)
    if copy_from and os.path.isdir(copy_from):
        shutil.copytree(copy_from, temp)
    else:
        os.makedirs(temp)
    with open(os.path.join(temp, "theme.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4)
        f.write("\n")
    for old in (final, final + ".json"):
        if os.path.isdir(old):
            shutil.rmtree(old)
        elif os.path.exists(old):
            os.remove(old)
    os.rename(temp, final)


def cmd_import(src):
    src = os.path.abspath(os.path.expanduser(src))
    data, folder = read_theme(src)
    tid = unique_id(slug(data["name"]))
    write_folder(tid, data, copy_from=folder)
    return {"id": tid}


def cmd_save(raw):
    try:
        req = json.loads(raw)
    except json.JSONDecodeError as error:
        raise ThemeError(f"bad request: {error}")
    data = {"name": str(req.get("name", "")).strip(), "author": str(req.get("author", "")),
            "values": req.get("values", {})}
    base = None
    if req.get("base") and req["base"] not in RESERVED:
        base_path = theme_path(req["base"])
        base_data, base = read_theme(base_path)
        if base_data.get("components"):
            data["components"] = base_data["components"]
        data["author"] = data["author"] or str(base_data.get("author", ""))
    if req.get("id"):
        tid = req["id"]
        theme_path(tid, writable=True)   # must exist: overwriting, not creating
    else:
        tid = unique_id(slug(data["name"]))
    validate(data, base)
    # Overwriting the base itself: copy from a snapshot, since write_folder replaces it.
    if base and os.path.realpath(base) == os.path.realpath(os.path.join(THEMES_DIR, tid)):
        snapshot = base + ".base"
        shutil.rmtree(snapshot, ignore_errors=True)
        shutil.copytree(base, snapshot)
        try:
            write_folder(tid, data, copy_from=snapshot)
        finally:
            shutil.rmtree(snapshot, ignore_errors=True)
    else:
        write_folder(tid, data, copy_from=base)
    return {"id": tid}


def cmd_delete(tid):
    path = theme_path(tid, writable=True)
    if os.path.isdir(path):
        shutil.rmtree(path)
    else:
        os.remove(path)
    return {"id": tid}


def cmd_export(tid, dest):
    path = theme_path(tid)
    target = os.path.join(os.path.abspath(os.path.expanduser(dest)), tid)
    if os.path.exists(target):
        raise ThemeError(f"{target} already exists")
    if os.path.isdir(path):
        shutil.copytree(path, target)
    else:
        os.makedirs(target)
        shutil.copy(path, os.path.join(target, "theme.json"))
    return {"path": target}


def main(argv):
    commands = {"list": (0, list_themes), "import": (1, cmd_import), "save": (1, cmd_save),
                "delete": (1, cmd_delete), "export": (2, cmd_export)}
    if not argv or argv[0] not in commands or len(argv) - 1 != commands[argv[0]][0]:
        sys.exit(__doc__)
    try:
        result = commands[argv[0]][1](*argv[1:])
    except (ThemeError, OSError) as error:
        print(f"themes.py: {error}", file=sys.stderr)
        sys.exit(1)
    print(json.dumps(result))


if __name__ == "__main__":
    main(sys.argv[1:])
