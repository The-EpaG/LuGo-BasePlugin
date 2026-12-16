-- Entry point called by Lugo as: lugo <command> [args...]
-- Return a number: 0 means success, any other value is used as exit code.
function Create(args)
    if not LugoLog or not LogLevels then
        print("Errore: funzione o livelli di log non forniti dall'host.")
        return 1
    end

    LugoLog(LogLevels.INFO, "Inizio la procedura di backup...")

    if args[1] == nil then
        LugoLog(LogLevels.ERROR, "Specifica la directory.")
        return 2
    end

    local dir = args[1]

    LugoLog(LogLevels.DEBUG, "Analizzando la directory: " .. dir)
    LugoLog(LogLevels.INFO, "Backup simulato completato per la directory: " .. dir)

    return 0
end
