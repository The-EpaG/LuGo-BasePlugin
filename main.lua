-- Example plugin for Lugo.
-- Usage: lugo lbp <command> [args...]
-- Commands: version, author, logs, exec, exec-ask, data, folder, net, help
-- Any other argument is treated as a directory for a simulated backup.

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

function Create(args)
    if not LugoLog or not LogLevels then
        print("Errore: funzione o livelli di log non forniti dall'host.")
        return 1
    end

    local info = manifestInfo()
    local cmd = args[1]

    if cmd == "version" then
        LugoLog(LogLevels.INFO, (info.name or "plugin") .. " " .. (info.version or "unknown"))
        return 0
    end

    if cmd == "author" then
        local author = info.author
        if not author or author == "" then
            author = "unknown"
        end
        LugoLog(LogLevels.INFO, "Autore: " .. author)
        return 0
    end

    if cmd == "help" then
        LugoLog(LogLevels.INFO, "Comandi: version, author, logs, exec, exec-ask, data, folder, net, help")
        return 0
    end

    if cmd == "logs" then
        LugoLog(LogLevels.DEBUG, "Messaggio di debug (visibile solo con --debug)")
        LugoLog(LogLevels.INFO, "Messaggio informativo")
        LugoLog(LogLevels.ERROR, "Messaggio di errore di esempio")
        return 0
    end

    if cmd == "exec" then
        local code, out = LugoExec("echo", { "ciao da LugoExec" })
        LugoLog(LogLevels.INFO, "echo exit=" .. tostring(code) .. " stdout=" .. trim(out))
        return 0
    end

    if cmd == "exec-ask" then
        -- "uname" is not declared in the manifest, so Lugo asks the user at runtime.
        local ok, code, out = pcall(LugoExec, "uname", { "-s" })
        if not ok then
            LugoLog(LogLevels.ERROR, "Comando non approvato: " .. tostring(code))
            return 1
        end
        LugoLog(LogLevels.INFO, "uname exit=" .. tostring(code) .. " stdout=" .. trim(out))
        return 0
    end

    if cmd == "data" then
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

    if cmd == "folder" then
        local folders = info.folders or {}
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

    if cmd == "net" then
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

    -- Default behavior: simulated backup of the given directory (logs demo).
    LugoLog(LogLevels.INFO, "Inizio la procedura di backup...")

    if cmd == nil then
        LugoLog(LogLevels.ERROR, "Specifica la directory o un comando (usa 'help').")
        return 2
    end

    LugoLog(LogLevels.DEBUG, "Analizzando la directory: " .. cmd)
    LugoLog(LogLevels.INFO, "Backup simulato completato per la directory: " .. cmd)
    return 0
end
