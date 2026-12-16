-- Example plugin for Lugo.
-- Usage: lugo lbp <command> [args...]
-- Each command is a function in the global Commands table.
-- Lugo passes the arguments after the subcommand as a 1-indexed table.

local function manifestInfo()
    if LugoManifest then
        return LugoManifest()
    end
    return {}
end

local function trim(s)
    local t = tostring(s)
    t = t:gsub("^%s+", "")
    t = t:gsub("%s+$", "")
    return t
end

local function version()
    local info = manifestInfo()
    LugoLog(LogLevels.INFO, (info.name or "plugin") .. " " .. (info.version or "unknown"))
    return 0
end

local function author()
    local info = manifestInfo()
    local name = info.author
    if not name or name == "" then
        name = "unknown"
    end
    LugoLog(LogLevels.INFO, "Autore: " .. name)
    return 0
end

local descriptions = {
    author = "mostra l'autore dal manifest",
    data = "scrive e rilegge /data/state.txt",
    exec = "esegue echo (comando pre-approvato)",
    ["exec-ask"] = "chiede permesso per eseguire uname",
    folder = "legge demo.txt dalla cartella concessa",
    help = "mostra questo aiuto",
    logs = "esempio di log DEBUG/INFO/ERROR",
    net = "esempio di chiamata internet con curl",
    version = "mostra nome e versione dal manifest",
}

local function help()
    local info = manifestInfo()
    local pluginCommand = info.command
    if not pluginCommand or pluginCommand == "" then
        pluginCommand = "lbp"
    end

    local names = {}
    for name in pairs(Commands) do
        names[#names + 1] = name
    end
    table.sort(names)

    LugoLog(LogLevels.INFO, "Uso: lugo " .. pluginCommand .. " <comando> [argomenti]")
    for _, name in ipairs(names) do
        local description = descriptions[name] or ""
        LugoLog(LogLevels.INFO, "  " .. name .. " - " .. description)
    end
    return 0
end

local function logs()
    LugoLog(LogLevels.DEBUG, "Messaggio di debug (visibile solo con --debug)")
    LugoLog(LogLevels.INFO, "Messaggio informativo")
    LugoLog(LogLevels.ERROR, "Messaggio di errore di esempio")
    return 0
end

local function exec()
    local code, out = LugoExec("echo", { "ciao da LugoExec" })
    LugoLog(LogLevels.INFO, "echo exit=" .. tostring(code) .. " stdout=" .. trim(out))
    return 0
end

local function exec_ask()
    -- "uname" is not declared in the manifest, so Lugo asks the user at runtime.
    local ok, code, out = pcall(LugoExec, "uname", { "-s" })
    if not ok then
        LugoLog(LogLevels.ERROR, "Comando non approvato: " .. tostring(code))
        return 1
    end
    LugoLog(LogLevels.INFO, "uname exit=" .. tostring(code) .. " stdout=" .. trim(out))
    return 0
end

local function data()
    local dataDir = os.getenv("LUGO_DATA") or "/data"
    local path = dataDir .. "/state.txt"
    local f = assert(io.open(path, "w"))
    f:write("scritto dal plugin a " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    f:close()

    local r = assert(io.open(path, "r"))
    local content = r:read("*a")
    r:close()
    LugoLog(LogLevels.INFO, "Dati salvati in " .. path .. ": " .. trim(content))
    return 0
end

local function folder()
    local folders = manifestInfo().folders or {}
    local first = folders[1]
    if not first then
        LugoLog(LogLevels.ERROR, "Nessuna cartella dichiarata nei permessi del manifest")
        return 1
    end

    local path = first.path .. "/demo.txt"
    local f = io.open(path, "r")
    if not f then
        LugoLog(LogLevels.ERROR, "File non trovato: " .. path .. " (crea la cartella e demo.txt per provare)")
        return 1
    end
    local content = f:read("*a")
    f:close()
    LugoLog(LogLevels.INFO, "Contenuto di " .. path .. ": " .. trim(content))
    return 0
end

local function net()
    -- Network access comes from the approved manifest (permissions.network = true)
    -- and curl is one of the pre-approved commands.
    local ok, code, out, errout = pcall(LugoExec, "curl", {
        "-sS", "--max-time", "5", "-o", "/dev/null", "-w", "HTTP %{http_code}", "https://example.com"
    })
    if not ok then
        LugoLog(LogLevels.ERROR, "curl non approvato: " .. tostring(code))
        return 1
    end
    LugoLog(LogLevels.INFO, "curl exit=" .. tostring(code) .. " result=" .. trim(out))
    if code ~= 0 then
        LugoLog(LogLevels.ERROR, "curl stderr=" .. trim(errout))
        return 1
    end
    return 0
end

Commands = {
    author = author,
    data = data,
    exec = exec,
    ["exec-ask"] = exec_ask,
    folder = folder,
    help = help,
    logs = logs,
    net = net,
    version = version,
}
