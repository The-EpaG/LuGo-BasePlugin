# LuGo-BasePlugin

LuGo Base Plugin is a minimal, ready-to-use template for building Lua plugins compatible with the LuGo CLI. It also serves as a set of runnable examples for the host APIs and the permission model.

Full documentation is available in the [LuGo wiki](https://github.com/The-EpaG/LuGo/wiki).

## Manifest

`manifest.json` describes the plugin:

```json
{
    "version": "1.0.1",
    "name": "LuGo-BasePlugin",
    "command": "lbp",
    "description": "Example LuGo plugin demonstrating logs, commands, folder permissions, network and host APIs.",
    "author": "The-EpaG",
    "permissions": {
        "folders": [
            { "path": "~/.config/lugo-demo", "mode": "read" }
        ],
        "commands": ["echo", "curl"],
        "network": true
    }
}
```

- `name`: unique plugin name (also the installation directory name; no path separators).
- `version`: plugin version; must match the Git tag used for installation (semver, e.g. `v1.0.1` or `1.0.1`).
- `command` (optional): command name that runs the plugin; defaults to `name`.
- `description` (optional): shown by `lugo list`.
- `author` (optional): shown by `lugo lbp author` and available through `LugoManifest()`.
- `permissions` (optional): resources the plugin needs. They are shown and must be approved at install time (and re-approved if changed on upgrade):
  - `folders`: host folders visible to the plugin (`read` or `read-write`). Absolute paths or `~`/`$HOME` prefixes. If a declared folder does not exist at runtime, it is skipped with a warning.
  - `commands`: commands the plugin may run without asking at runtime.
  - `network`: whether the plugin gets network access.

The plugin always has its own private writable data directory mounted at `/data` (`LUGO_DATA=/data`, `HOME=/data`). Extra folders can be granted at launch with `lugo --read DIR` / `lugo --write DIR`; network with `--net`. The plugin source directory is mounted read-only, so a plugin cannot modify itself.

## Example commands

```sh
lugo lbp version    # prints name/version from LugoManifest() (read from manifest.json)
lugo lbp author     # prints author from LugoManifest()
lugo lbp logs       # demonstrates DEBUG / INFO / ERROR logging
lugo lbp exec       # runs pre-approved "echo" with LugoExec
lugo lbp exec-ask   # asks approval at runtime for "uname" (not declared in manifest)
lugo lbp data       # writes and reads /data/state.txt in the private data directory
lugo lbp folder     # reads ~/.config/lugo-demo/demo.txt (demo folder declared in manifest)
lugo lbp net        # runs "curl https://example.com" using manifest network + approved curl
lugo lbp help       # lists the example commands
```

To try the `folder` example, create `~/.config/lugo-demo/demo.txt` with some text (the folder is read-only for the plugin).

## Plugin API

The plugin entry point is `main.lua` at the repository root. It must define a global `Commands` table mapping subcommand names to functions; LuGo calls the function matching the first argument directly:

```lua
local function version(args)
    local info = LugoManifest()
    LugoLog(LogLevels.INFO, info.name .. " " .. info.version)
    return 0
end

Commands = {
    version = version,
}
```

`lugo lbp version extra` calls `Commands.version` with `args = {"extra"}` (arguments after the subcommand). The function returns a numeric exit code (`0` = success); `nil` is treated as `0`. If the subcommand is missing or not in `Commands`, LuGo exits with an error suggesting `lugo lbp help`; there is no default command.

Host functions provided by LuGo:

- `LugoLog(level, message)`: writes a log line. `ERROR` goes to stderr, `INFO` and `DEBUG` to stdout; `DEBUG` is only printed when LuGo is invoked with `--debug`.
- `LogLevels`: table with `DEBUG`, `INFO`, `ERROR`.
- `LugoManifest()`: returns a copy of the plugin metadata read from the manifest (resolved by LuGo): `name`, `version`, `command`, `description`, `author`, and `folders` (array of `{ path = ..., mode = ... }`). Modifying the returned table does not change the manifest.
- `LugoExec(command, argsTable)`: runs a command inside the sandbox and returns `exitCode, stdout, stderr`. Commands declared in the approved manifest run directly; other commands require user confirmation (`yes` / `no` / `always`). `os.execute`, `io.popen` and the `debug` library are not available.

## Lint and CI

- `./scripts/lint.sh`: validates `manifest.json` and checks `main.lua` syntax and the `Commands` table (requires `python3` and a Lua interpreter; CI installs `lua5.1`).
- GitHub Actions (`.github/workflows/ci.yml`): runs `scripts/lint.sh` on push to `main` and on pull requests to `main`. On push to `main`, after lint passes, the `tag` job reads `version` from `manifest.json`, creates and pushes the tag `v<version>`; only if that push succeeds it also force-updates the moving `stable` tag to the same commit. If `v<version>` already exists the job fails and `stable` is not touched (bump the manifest version before releasing).

## Versioning and usage

Releases are Git tags (semver). The tag version must match `version` in `manifest.json`.

```sh
# Install the latest stable tag (approve requested permissions)
lugo install https://github.com/The-EpaG/LuGo-BasePlugin.git

# Install a specific version
lugo install https://github.com/The-EpaG/LuGo-BasePlugin.git --version 1.0.1

# Create a new plugin from this template (demo permissions are not copied)
lugo new my-plugin

# Run
lugo lbp version
lugo --debug lbp logs

# Local development install (symlink, changes apply immediately)
lugo install --local /path/to/my-plugin

# Remove (with confirmation, or --yes / --keep-data)
lugo remove LuGo-BasePlugin
```
