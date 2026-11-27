local tab = gui.get_tab("Events LSPD & Halloween 2026")

-- États des interrupteurs (on/off)
local ghosthunt_on = false
local freemode_events_on = false
local ufo_on = false
local halloween_weather_on = false

-- 1. CHASSE AUX FANTÔMES (Ghosts Exposed)
tab:add_button("1. Ghosts Exposed (Fantômes 20h-6h) [On/Off]", function()
    ghosthunt_on = not ghosthunt_on
    gui.show_message(
        "Ghosts Exposed",
        ghosthunt_on
            and "Chasse aux fantômes ACTIVÉE en boucle ! Change de session."
            or "Chasse aux fantômes désactivée."
    )
end)

-- 2. ÉVÉNEMENTS ALÉATOIRES D'HALLOWEEN (Slashers, Cerberus, Voiture fantôme, Animaux possédés)
tab:add_button("2. Tueurs & Clones d'Halloween (Mode Libre) [On/Off]", function()
    freemode_events_on = not freemode_events_on
    gui.show_message(
        "Halloween Mode Libre",
        freemode_events_on
            and "Slashers, voiture fantôme, Cerberus et animaux possédés ACTIVÉS en boucle ! Change de session."
            or "Événements aléatoires d'Halloween désactivés."
    )
end)

-- 3. SIGHTSEEING (OVNIs)
tab:add_button("3. OVNIs d'Halloween (22h-4h) [On/Off]", function()
    ufo_on = not ufo_on
    gui.show_message(
        "OVNIs Halloween",
        ufo_on
            and "Sightseeing (OVNIs) ACTIVÉ en boucle ! Change de session."
            or "Sightseeing (OVNIs) désactivé."
    )
end)

-- 4. MÉTÉO D'HALLOWEEN (même adresse globale que ton menu BRAND : 262145 + 32247)
local HALLOWEEN_WEATHER = 262145 + 32247
tab:add_button("4. Météo d'Halloween [On/Off]", function()
    halloween_weather_on = not halloween_weather_on
    gui.show_message(
        "Météo Halloween",
        halloween_weather_on
            and "Météo d'Halloween ACTIVÉE (visible entre 19h et 7h30 en jeu)."
            or "Météo d'Halloween désactivée."
    )
end)

-- BOUCLE UNIQUE DE MAINTIEN EN MÉMOIRE (empêche le jeu de réinitialiser les tunables au changement de session)
local was_on = { ghost = false, free = false, ufo = false, weather = false }

script.register_looped("unlocker_halloween_events_loop", function(script)
    script:yield()

    -- Évite d'écrire pendant les écrans de chargement (ignoré si la fonction n'existe pas)
    if HUD.IS_LOADING_SCREEN_VISIBLE and HUD.IS_LOADING_SCREEN_VISIBLE() then return end

    -- Ghosts Exposed
    if ghosthunt_on then
        tunables.set_bool("ENABLE_HALLOWEEN_GHOSTHUNT", true)
        tunables.set_bool(-818123201, true)
    elseif was_on.ghost then
        tunables.set_bool("ENABLE_HALLOWEEN_GHOSTHUNT", false)
        tunables.set_bool(-818123201, false)
    end
    was_on.ghost = ghosthunt_on

    -- Mode libre
    if freemode_events_on then
        tunables.set_int("STANDARDCONTROLLERVOLUME", 1)              -- The Slashers
        tunables.set_int("STANDARDTARGETTINGTIME", 1)                -- Phantom Car
        tunables.set_int("NC_SOURCE_TRUCK_HEAD_COUNT", 3)            -- Cerberus Surprise
        tunables.set_bool("ENABLE_HALLOWEEN_POSSESSED_ANIMAL", true) -- Possessed Animals
    elseif was_on.free then
        tunables.set_int("STANDARDCONTROLLERVOLUME", -1)
        tunables.set_int("STANDARDTARGETTINGTIME", -1)
        tunables.set_int("NC_SOURCE_TRUCK_HEAD_COUNT", 1)
        tunables.set_bool("ENABLE_HALLOWEEN_POSSESSED_ANIMAL", false)
    end
    was_on.free = freemode_events_on

    -- OVNIs (simule le lancement de l'event il y a 10 jours)
    if ufo_on then
        local t = NETWORK.GET_CLOUD_TIME_AS_INT()
        if t > 0 then tunables.set_int("SSP2POSIX", t - 864000) end
    elseif was_on.ufo then
        tunables.set_int("SSP2POSIX", -1)
    end
    was_on.ufo = ufo_on

    -- Météo
    if halloween_weather_on then
        globals.set_int(HALLOWEEN_WEATHER, 1)
    elseif was_on.weather then
        globals.set_int(HALLOWEEN_WEATHER, 0)
    end
    was_on.weather = halloween_weather_on
end)

-- 5. RÉCOMPENSES TENUES LSPD (4 tenues officielles)
tab:add_button("5. Débloquer les 4 Tenues de Police (LSPD)", function()
    script.run_in_fiber(function()
        local lspd = { 54576, 54577, 54578, 54579 }
        for _, id in ipairs(lspd) do
            stats.set_packed_stat_bool(id, true)
        end
        gui.show_message("Tenues LSPD", "Les 4 tenues LSPD ont été ajoutées à ta garde-robe !")
    end)
end)

-- 6. RÉCOMPENSES TENUES & MASQUES HALLOWEEN 2026
tab:add_button("6. Débloquer Tenues & Masques Halloween 2026", function()
    script.run_in_fiber(function()
        local halloween_outfits = {
            54664, -- Casquette Ghosts Exposed
            54688, -- Tenue Clown tueur en série
            54711, -- Tenue Intrus de l'espace gris
            54712, -- Combinaison Onesie squelette orange
            54713, -- Masque Crâne lumineux rose
            54714, -- Masque Crâne vintage vert
            54715, -- Masque Crâne vintage marron
            54716  -- Masque Démon high-tech blanc et rouge
        }
        for _, id in ipairs(halloween_outfits) do
            stats.set_packed_stat_bool(id, true)
        end
        gui.show_message("Tenues & Masques Halloween", "Toutes les tenues et masques d'Halloween 2026 ajoutés !")
    end)
end)

-- 7. T-SHIRTS HALLOWEEN (Jeudis d'octobre 2026)
tab:add_button("7. Débloquer les 3 T-shirts Cinéma Halloween", function()
    script.run_in_fiber(function()
        local halloween_tees = {
            4261,  -- T-shirt Le bistouri de la nuit (Twilight Knife)
            4262,  -- T-shirt Boucherie et autres hobbies (Butchery and Other Hobbies)
            4263,  -- T-shirt Cheerleader Massacre 3
            27079  -- Variante Butchery and Other Hobbies
        }
        for _, id in ipairs(halloween_tees) do
            stats.set_packed_stat_bool(id, true)
        end
        gui.show_message("T-shirts Halloween", "Les 3 t-shirts cinéma d'Halloween ont été ajoutés !")
    end)
end)

-- 8. EVENTS SUPPLÉMENTAIRES (tirés de random_events.lua)
-- Chaque bouton est un interrupteur On/Off. À la désactivation, la valeur d'origine du jeu est restaurée.
-- Format : { nom, type, tunable (nom ou hash), valeur d'activation }
local extra_events = {
    -- GROUPE A : tunables que random_events.lua écrit lui-même (même logique que tes boutons 1 à 4)
    { "Le Gooch (Xmas Mugger)",            "int",  "STANDARD_KEYBIND_SELECTION",      1 },
    { "Weazel Plaza Shootout",             "bool", "ENABLE_MAZEBANKSHOOTOUT_DLC22022", true },
    { "Happy Holidays Hauler",             "bool", 2093114948,                         true },
    { "Stoner Survival",                   "bool", "ENABLE_RE_SURVIVAL_GROUPING",      true },
    { "Valentine Cheater",                 "bool", "ENABLE_RE_VALENTINES_CHEATER",     true },

    -- GROUPE B (expérimental) : random_events.lua ne fait que LIRE ces tunables, jamais les écrire.
    -- Les noms sont réels, mais écrire "true" dessus n'a pas été vérifié.
    { "Drug Vehicle",                      "bool", "SUM_RANDOM_EVENT_DRUG_VEHICLE_ENABLE", true },
    { "Movie Props",                       "bool", "COLLECTABLES_MOVIE_PROPS",         true },
    { "Smuggler Trail",                    "bool", "ENABLE_SU22_SMUGGLER_TRAIL",       true },
    { "Smuggler Plane",                    "bool", "ENABLE_SU22_SMUGGLER_PLANE",       true },
    { "Crime Scene",                       "bool", "ENABLE_SUM22_CRIME_SCENES",        true },
    { "Metal Detector",                    "bool", "COLLECTABLES_BURIED_STASH",        true },
    { "Finders Keepers (Convoy)",          "bool", "ENABLE_GANGCONVOY_DLC22022",       true },
    { "Shop Robbery",                      "bool", "XM22_ROBBERY_ENABLE",              true },
    { "Armored Truck",                     "bool", "ENABLE_RANDOM_EVENT_ARMORED_TRUCK", true },
    { "Community Outreach",                "bool", "ENABLE_RE_COMMUNITY_OUTREACH",     true },
    { "Getaway Driver",                    "bool", "ENABLE_RE_GETAWAY_DRIVER",         true },
}
-- Sleeping Guard et Exotic Exports n'ont aucun tunable dans random_events.lua : rien à activer ici.

local GROUP_A_COUNT = 5
local extra_on   = {}
local extra_orig = {}

for i, e in ipairs(extra_events) do
    local label = (i <= GROUP_A_COUNT and "8. " or "8. [Expérimental] ") .. e[1] .. " [On/Off]"
    tab:add_button(label, function()
        extra_on[i] = not extra_on[i]
        gui.show_message(
            e[1],
            extra_on[i] and "ACTIVÉ en boucle ! Change de session." or "Désactivé (valeur d'origine restaurée)."
        )
    end)
end

script.register_looped("unlocker_extra_events_loop", function(script)
    script:yield()

    if HUD.IS_LOADING_SCREEN_VISIBLE and HUD.IS_LOADING_SCREEN_VISIBLE() then return end

    for i, e in ipairs(extra_events) do
        local kind, key, on_value = e[2], e[3], e[4]
        if extra_on[i] then
            if extra_orig[i] == nil then
                if kind == "int" then
                    extra_orig[i] = tunables.get_int(key)
                else
                    extra_orig[i] = tunables.get_bool(key)
                end
            end
            if kind == "int" then
                tunables.set_int(key, on_value)
            else
                tunables.set_bool(key, on_value)
            end
        elseif extra_orig[i] ~= nil then
            if kind == "int" then
                tunables.set_int(key, extra_orig[i])
            else
                tunables.set_bool(key, extra_orig[i])
            end
            extra_orig[i] = nil
        end
    end
end)

-- 9. DIAGNOSTIC (lecture seule, n'écrit rien) : le script du jeu de Ghosts Exposed tourne-t-il ?
tab:add_button("9. [Diagnostic] Script Ghosts Exposed actif ? (lecture seule)", function()
    script.run_in_fiber(function()
        if not (script and script.is_active) then
            gui.show_message("Diagnostic", "script.is_active n'existe pas dans ta version de YimMenu.")
            return
        end
        local ok, active = pcall(script.is_active, "fm_content_ghosthunt")
        if not ok then
            gui.show_message("Diagnostic", "Lecture impossible (erreur) : " .. tostring(active))
        elseif active then
            gui.show_message("Diagnostic", "fm_content_ghosthunt est ACTIF : le jeu a lancé le script de l'event.")
        else
            gui.show_message("Diagnostic", "fm_content_ghosthunt n'est PAS actif pour l'instant.")
        end
    end)
end)
