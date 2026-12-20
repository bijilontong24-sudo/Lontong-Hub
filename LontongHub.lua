-- Lontong Hub | one loader for every supported game
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/bijilontong24-sudo/lontong-hub/refs/heads/main/LontongHub.lua"))()
--
-- It looks at which game you are in and loads the matching script from the scripts folder.
-- To add a game: upload the script to /scripts, then add one line to GAMES below.

local BASE = "https://raw.githubusercontent.com/bijilontong24-sudo/lontong-hub/refs/heads/main/scripts/"

-- Key = the game's GameId (the same in every place of that game).
-- Not sure of the id? Run this loader inside the game: it prints the GameId and copies it for you.
-- This hub is for the GUI scripts. Kaitun scripts (like Ultimate Toilet Defense) are run on their own.
local GAMES = {
    -- [1234567890] = { name = "FNTD Legacy", { mode = "Hub", file = "fntd_legacy.lua" } },
}

-------------------------------------------------- loader

local function say(text)
    print("[Lontong Hub] " .. text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Lontong Hub", Text = text, Duration = 6 })
    end)
end

local entry = GAMES[game.GameId]
if not entry then
    say("This game is not supported yet. GameId " .. game.GameId .. ", PlaceId " .. game.PlaceId)
    if type(setclipboard) == "function" then pcall(setclipboard, tostring(game.GameId)) end
    return
end

local wanted = tostring((getgenv and getgenv().LontongMode) or ""):lower()
local pick = entry[1]
if wanted ~= "" then
    for _, item in ipairs(entry) do
        if tostring(item.mode):lower() == wanted then pick = item break end
    end
end

say("Loading " .. entry.name .. " (" .. pick.mode .. ")")
local okGet, source = pcall(function() return game:HttpGet(BASE .. pick.file) end)
if not okGet or type(source) ~= "string" or source == "" then
    say("Could not download the script. Check your connection and try again.")
    return
end
local run, err = loadstring(source)
if not run then
    say("The script has an error: " .. tostring(err))
    return
end
run()
