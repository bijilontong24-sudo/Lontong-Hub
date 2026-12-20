-- Lontong Hub | one loader for every supported game
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/bijilontong24-sudo/Lontong-Hub/refs/heads/main/LontongHub.lua"))()
--
-- It looks at which game you are in and loads the matching script from the scripts folder.
-- To add a game: upload the script to /scripts, then add one line to GAMES below.

local BASE = "https://raw.githubusercontent.com/bijilontong24-sudo/Lontong-Hub/refs/heads/main/scripts/"

-- Key = the game's GameId (the same in every place of that game) or a PlaceId (one place only).
-- Not sure of the id? Run this loader inside the game: it prints both ids.
-- If the game has a lobby and a match place with different PlaceIds, add a line for each one.
-- This hub is for the GUI scripts. Kaitun scripts (like Ultimate Toilet Defense) are run on their own.
local GAMES = {
    [10787596341] = { name = "FNTD Legacy", { mode = "Hub", file = "fntd_legacy.lua" } },
}

-------------------------------------------------- loader

local function say(text)
    print("[Lontong Hub] " .. text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Lontong Hub", Text = text, Duration = 6 })
    end)
end

local entry = GAMES[game.GameId] or GAMES[game.PlaceId]
if not entry then
    say("This game is not supported yet. GameId " .. game.GameId .. ", PlaceId " .. game.PlaceId)
    if type(setclipboard) == "function" then pcall(setclipboard, game.GameId .. " " .. game.PlaceId) end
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
if source:sub(1, 3) == "404" then
    say("File not found: " .. BASE .. pick.file .. " (check the file name and folder in the repo)")
    return
end
local run, err = loadstring(source)
if not run then
    say("The script has an error: " .. tostring(err))
    return
end
run()
