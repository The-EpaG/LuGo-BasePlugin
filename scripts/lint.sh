#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "==> Validating manifest.json"
python3 - <<'PY'
import json
import re
import sys

with open("manifest.json", encoding="utf-8") as f:
    m = json.load(f)

errors = []
name = m.get("name", "")
if not isinstance(name, str) or not name or name in (".", "..") or "/" in name or "\\" in name:
    errors.append(f"invalid name: {name!r}")

version = m.get("version")
if not isinstance(version, str) or not re.fullmatch(r"v?\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?", version):
    errors.append(f"invalid semver version: {version!r}")

command = m.get("command")
if command is not None and (not isinstance(command, str) or not re.fullmatch(r"[A-Za-z0-9._+-]+", command)):
    errors.append(f"invalid command: {command!r}")

for field in ("description", "author"):
    if field in m and not isinstance(m[field], str):
        errors.append(f"{field} must be a string")

perms = m.get("permissions", {})
if not isinstance(perms, dict):
    errors.append("permissions must be an object")
else:
    folders = perms.get("folders", [])
    if not isinstance(folders, list):
        errors.append("permissions.folders must be a list")
    else:
        for folder in folders:
            if not isinstance(folder, dict):
                errors.append("permissions.folders entries must be objects")
                continue
            path = folder.get("path", "")
            mode = folder.get("mode")
            valid_path = isinstance(path, str) and (
                path.startswith("/") or path in ("~", "$HOME") or path.startswith("~/") or path.startswith("$HOME/")
            )
            if not valid_path:
                errors.append(f"invalid folder path: {path!r}")
            if mode not in ("read", "read-write"):
                errors.append(f"invalid folder mode {mode!r} for {path!r}")

    commands = perms.get("commands", [])
    if not isinstance(commands, list):
        errors.append("permissions.commands must be a list")
    else:
        for c in commands:
            if not isinstance(c, str) or not re.fullmatch(r"[A-Za-z0-9._+-]+", c):
                errors.append(f"invalid permission command: {c!r}")

    if "network" in perms and not isinstance(perms["network"], bool):
        errors.append("permissions.network must be a boolean")

if errors:
    for e in errors:
        print(f"manifest error: {e}", file=sys.stderr)
    sys.exit(1)

print("manifest.json OK")
PY

echo "==> Checking main.lua"
LUA_BIN=""
for candidate in lua5.1 lua5.4 lua5.3 lua5.2 lua luajit; do
    if command -v "$candidate" >/dev/null 2>&1; then
        LUA_BIN="$candidate"
        break
    fi
done

if [ -z "$LUA_BIN" ]; then
    echo "Warning: no Lua interpreter found; skipping main.lua syntax/structure check" >&2
    exit 0
fi

"$LUA_BIN" - <<'LUA'
local chunk, err = loadfile("main.lua")
if not chunk then
    error("main.lua syntax error: " .. tostring(err))
end
chunk()

if type(Commands) ~= "table" then
    error("main.lua must define a global Commands table")
end

local count = 0
for name, fn in pairs(Commands) do
    if type(name) ~= "string" or type(fn) ~= "function" then
        error("Commands." .. tostring(name) .. " must be a function")
    end
    count = count + 1
end

if count == 0 then
    error("Commands table is empty")
end
if type(Commands.help) ~= "function" then
    error("Commands.help is required")
end

print("main.lua OK (" .. count .. " commands)")
LUA
