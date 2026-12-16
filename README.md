# Lugo-BasePlugin

Lugo Base Plugin is a minimal, ready-to-use template for building Lua plugins compatible with the Lugo CLI.

## Manifest

`manifest.json` describes the plugin:

```json
{
    "version": "0.0.2",
    "name": "Lugo-BasePlugin",
    "command": "lbp"
}
```

- `name`: unique plugin name (also the installation directory name; no path separators).
- `version`: plugin version, used by `lugo update` / `lugo upgrade`.
- `command` (optional): command name that runs the plugin; defaults to `name`.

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

## Usage

```sh
lugo install <repo-url> [ref]
lugo lbp /path/to/dir
lugo --debug lbp /path/to/dir
```
