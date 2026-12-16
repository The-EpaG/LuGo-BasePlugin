# Lugo-BasePlugin

Lugo Base Plugin is a minimal, ready-to-use template for building Lua plugins compatible with the Lugo CLI.

## Manifest

`manifest.json` describes the plugin:

```json
{
    "version": "0.0.2",
    "name": "Lugo-BasePlugin",
    "command": "lbp",
    "description": "Example Lugo plugin that simulates a backup of a directory."
}
```

- `name`: unique plugin name (also the installation directory name; no path separators).
- `version`: plugin version; must match the Git tag used for installation (semver, e.g. `v0.0.2` or `0.0.2`).
- `command` (optional): command name that runs the plugin; defaults to `name`.
- `description` (optional): shown by `lugo list`.
- `permissions` (optional): resources the plugin needs. They are shown and must be approved at install time (and re-approved if changed on upgrade):

```json
"permissions": {
    "folders": [
        { "path": "/etc/alsa", "mode": "read" },
        { "path": "~/.config/pulse", "mode": "read-write" }
    ],
    "commands": ["ffmpeg", "pactl"],
    "network": false
}
```

The plugin always has its own private writable data directory mounted at `/data` (`LUGO_DATA=/data`, `HOME=/data`). Additional folders can be granted at launch with `lugo --read DIR` or `lugo --write DIR`; network with `--net`.

## Plugin API

The plugin entry point is `main.lua` at the repository root and must define:

```lua
function Create(args)
    -- args is a 1-indexed table of strings
    return 0 -- numeric exit code (0 = success); nil is treated as 0
end
```

Host functions provided by Lugo:

- `LugoLog(level, message)`: writes a log line. `ERROR` goes to stderr, `INFO` and `DEBUG` to stdout; `DEBUG` is only printed when Lugo is invoked with `--debug`.
- `LogLevels`: table with `DEBUG`, `INFO`, `ERROR`.
- `LugoExec(command, argsTable)`: runs a command inside the sandbox and returns `exitCode, stdout, stderr`. Commands declared in the approved manifest run directly; other commands require user confirmation (`yes` / `no` / `always`). `os.execute`, `io.popen` and the `debug` library are not available.

Example:

```lua
function Create(args)
    local code, out = LugoExec("echo", { "hello" })
    LugoLog(LogLevels.INFO, "echo exited with " .. code .. ": " .. out)
    return 0
end
```

## Versioning and usage

Releases are Git tags (semver). The tag version must match `version` in `manifest.json`.

```sh
# Install the latest stable tag
lugo install https://github.com/The-EpaG/Lugo-BasePlugin.git

# Install a specific version
lugo install https://github.com/The-EpaG/Lugo-BasePlugin.git --version 0.0.2

# Create a new plugin from this template
lugo new my-plugin

# Run
lugo lbp /path/to/dir
lugo --debug lbp /path/to/dir

# Local development install (symlink, changes apply immediately)
lugo install --local /path/to/my-plugin

# Remove (with confirmation, or --yes)
lugo remove Lugo-BasePlugin
```
