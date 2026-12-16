-- autoclose.lua
-- Fermeture automatique des guillemets et parenthèses pour SciTE

-- Paires à fermer : caractère tapé -> caractère de fermeture
local pairs_map = {
    ['"']  = '"',
    ["'"]  = "'",
    ["("]  = ")",
    ["["]  = "]",
    ["{"]  = "}",
}

-- Caractères de fermeture (pour "sauter" par-dessus au lieu de doubler)
local closers = {
    ['"'] = true,
    ["'"] = true,
    [")"] = true,
    ["]"] = true,
    ["}"] = true,
}

local busy = false

function OnChar(ch)
    if busy then return false end

    local pos = editor.CurrentPos
    local nextChar = editor:textrange(pos, pos + 1)

    -- Si le caractère tapé est une fermeture et que le suivant est identique : on saute
    if closers[ch] and nextChar == ch then
        busy = true
        editor:DeleteRange(pos, 1)
        busy = false
        return false
    end

    -- Sinon, si c'est une ouverture : on insère la fermeture
    local closing = pairs_map[ch]
    if closing then
        -- Évite de fermer une apostrophe collée à un mot (ex : l'homme, it's)
        if ch == "'" then
            local prev = editor:textrange(pos - 2, pos - 1)
            if prev:match("[%w_]") then
                return false
            end
        end

        busy = true
        editor:InsertText(pos, closing)
        busy = false
    end

    return false
end