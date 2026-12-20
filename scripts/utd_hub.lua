-- Lontong Hub | Ultimate Toilet Defense (GUI: macro playback)
-- Run it once. Auto vote, auto replay, auto speed, auto skip, hide mobs, shake off and FarmCore are always on.
-- The window only has the macro playback menu: pick a macro, switch it on or off.
-- Running it again replaces the old copy, so it never doubles up.

-------------------------------------------------- SETTINGS

local CONFIG = {
    GameName     = "Ultimate Toilet Defense",
    Version      = "1.0.0",
    Folder       = "LontongHub_UTD",

    -- the two things the window controls (saved per device)
    Preset       = "BossRush2",   -- which macro to play (see PRESETS)
    MacroEnabled = true,          -- true = place and upgrade towers by the macro

    -- always on
    AutoReplay = true,   -- replay when the end screen shows
    AutoVote   = true,   -- vote for the macro's map while the map vote is open
    AutoSpeed  = true,   -- the macro's game speed
    AutoSkip   = true,   -- the game's own Auto Skip setting
    HideMob    = true,
    ShakeOff   = true,
    Log        = true,   -- print progress to the F9 console
}

-------------------------------------------------- MACROS
-- Every macro is one entry: its map to vote for, the game speed, where each tower goes (SPOTS)
-- and the order to build them (BUILD).
--   { spot = N, upgrades = X }  places spot N and upgrades it X times (99 = until maxed)
--   { sell = N }                sells the tower at spot N once everything before it is done
-- When the BUILD list is finished, everything is upgraded to max, cheapest first.
-- To add a macro, copy one entry, change id/label and the numbers.

local PRESETS = {
    {
        id = "BossRush2", label = "Boss Rush 2", map = "BossRush", speed = "2",
        spots = {
            { name = "Sinister Large Tv man",       pos = Vector3.new(62.6579704, -38.3383789, 117.411728) },  -- 1
            { name = "Sinister Large Tv man",       pos = Vector3.new(56.5452309, -38.3383751, 119.284119) },  -- 2
            { name = "Regenerative Speaker Ship",   pos = Vector3.new(31.0668755, -38.5500946, 107.087097) },  -- 3
            { name = "DJ Alliance",                 pos = Vector3.new(28.2623444, -39.7595978, 91.6237488) },  -- 4
            { name = "DJ Alliance",                 pos = Vector3.new(34.2975998, -39.7595978, 91.2416229) },  -- 5
            { name = "DJ Alliance",                 pos = Vector3.new(40.439476,  -39.7595978, 90.8348236) },  -- 6
            { name = "Evil Agent",                  pos = Vector3.new(20.8806267, -40.0679817, 86.6471176) },  -- 7
            { name = "Titan Clock man",             pos = Vector3.new(19.5292473, -35.5677299, 94.248291) },   -- 8
            { name = "Upgrade Watch Man Of Doom",   pos = Vector3.new(16.7693787, -35.5675621, 83.7407761) },  -- 9
        },
        build = {
            { spot = 1, upgrades = 1 }, { spot = 2, upgrades = 3 }, { spot = 3, upgrades = 2 },
            { spot = 4, upgrades = 0 }, { spot = 5, upgrades = 0 }, { spot = 6, upgrades = 0 },
            { spot = 4, upgrades = 2 }, { spot = 5, upgrades = 2 }, { spot = 6, upgrades = 2 },
            { spot = 7, upgrades = 2 }, { spot = 8, upgrades = 3 }, { spot = 9, upgrades = 2 },
        },
    },
    {
        id = "BossRush1", label = "Boss Rush 1", map = "BossRush", speed = "2",
        spots = {
            { name = "Sinister Large Tv man",     pos = Vector3.new(53.1598129, -38.3383751, 118.899544) },
            { name = "Sinister Large Tv man",     pos = Vector3.new(49.4117088, -38.3383789, 122.341888) },
            { name = "DJ Alliance",               pos = Vector3.new(18.830513,  -39.7595978, 79.8828125) },
            { name = "DJ Alliance",               pos = Vector3.new(10.7700195, -39.7595978, 79.8386993) },
            { name = "DJ Alliance",               pos = Vector3.new(2.98324871, -39.7595978, 81.1624908) },
            { name = "Evil Agent",                pos = Vector3.new(13.8318214, -40.0679741, 46.0461731) },
            { name = "Chief Clockman",            pos = Vector3.new(37.7611427, -40.0679817, 102.43615) },
            { name = "Regenerative Speaker Ship", pos = Vector3.new(36.1467018, -38.5500984, 89.875351) },
        },
        build = {
            { spot = 1, upgrades = 2 }, { spot = 2, upgrades = 2 }, { spot = 3, upgrades = 2 }, { spot = 4, upgrades = 2 },
            { spot = 5, upgrades = 2 }, { spot = 6, upgrades = 2 }, { spot = 7, upgrades = 2 }, { spot = 8, upgrades = 2 },
        },
    },
    {
        id = "Endless2", label = "Endless 2", map = "Endless", speed = "2",
        spots = {
            { name = "Sinister Large Tv man",       pos = Vector3.new(-26.439846, -38.1947937, -28.7868824) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-22.8599205, -38.1947937, -28.2827625) },
            { name = "Regenerative Speaker Ship",   pos = Vector3.new(9.17875957, -38.4065132, -9.45668221) },
            { name = "DJ Alliance",                 pos = Vector3.new(-18.3236656, -39.6160126, -30.3400021) },
            { name = "DJ Alliance",                 pos = Vector3.new(-14.1207886, -39.6160126, -30.3223057) },
            { name = "DJ Alliance",                 pos = Vector3.new(-9.08257294, -39.6160126, -30.4331226) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-23.6186562, -38.1947937, -28.9403019) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-28.4021568, -38.1947937, -29.1193295) },
            { name = "Titan Clock man",             pos = Vector3.new(13.5359802, -35.4241447, -24.4364491) },
            { name = "Upgrade Watch Man Of Doom",   pos = Vector3.new(10.297184, -35.4239731, -28.6181736) },
        },
        build = {
            { spot = 1, upgrades = 99 }, { spot = 2, upgrades = 16 }, { spot = 3, upgrades = 11 },
            { spot = 4, upgrades = 2 }, { spot = 5, upgrades = 2 }, { spot = 6, upgrades = 2 },
            { sell = 1 }, { sell = 2 },
            { spot = 7, upgrades = 2 }, { spot = 8, upgrades = 2 }, { spot = 9, upgrades = 3 }, { spot = 10, upgrades = 2 },
        },
    },
    {
        id = "Endless1", label = "Endless 1", map = "Endless", speed = "2",
        spots = {
            { name = "Sinister Large Tv man",       pos = Vector3.new(-16.0730324, -38.1947975, 13.2650213) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-21.0401764, -38.1947937, 14.0803013) },
            { name = "Regenerative Speaker Ship",   pos = Vector3.new(7.49778557, -38.4065132, -9.34349251) },
            { name = "Evil Agent",                  pos = Vector3.new(6.21281815, -39.9244041, -31.7971897) },
            { name = "Titan Clock man",             pos = Vector3.new(6.77803993, -35.4241447, -26.5599899) },
            { name = "Upgrade Watch Man Of Doom",   pos = Vector3.new(-1.90610504, -35.4239731, -27.8059387) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-13.7070503, -38.1947937, 12.9705296) },
            { name = "Sinister Large Tv man",       pos = Vector3.new(-22.3052139, -38.1947937, 12.4909801) },
        },
        build = {
            { spot = 1, upgrades = 3 }, { spot = 2, upgrades = 3 }, { spot = 3, upgrades = 3 }, { spot = 4, upgrades = 2 },
            { spot = 5, upgrades = 3 }, { spot = 6, upgrades = 2 },
            { sell = 1 }, { sell = 2 },
            { spot = 7, upgrades = 2 }, { spot = 8, upgrades = 2 },
        },
    },
}

local function presetById(id)
    for _, p in ipairs(PRESETS) do
        if p.id == id then return p end
    end
    return PRESETS[1]
end

-------------------------------------------------- START UP

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do
    task.wait(0.5)
    player = Players.LocalPlayer
end

-- Only the newest copy of this script keeps running
local env = (type(getgenv) == "function" and getgenv()) or _G
env.LONTONG_KAITUN = (env.LONTONG_KAITUN or 0) + 1
local myRun = env.LONTONG_KAITUN
local function alive() return env.LONTONG_KAITUN == myRun end

local lastNote = ""
local function note(text)
    if CONFIG.Log and text ~= lastNote then
        lastNote = text
        print("[Lontong] " .. text)
    end
end

-- Runs a loop body forever, and keeps going if it errors
local function loop(label, delay, body)
    task.spawn(function()
        local failed = false
        while alive() do
            local ok, err = pcall(body)
            if not ok and not failed then
                failed = true
                warn("[Lontong] " .. label .. " error: " .. tostring(err))
            elseif ok then
                failed = false
            end
            task.wait(delay)
        end
    end)
end

-------------------------------------------------- saved choices (this device only)

local canFiles = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local SETTINGS_FILE = CONFIG.Folder .. "/settings.json"
local SAVED_KEYS = { "Preset", "MacroEnabled" }

local function saveSettings()
    if not canFiles then return end
    pcall(function()
        if type(makefolder) == "function" and not isfolder(CONFIG.Folder) then makefolder(CONFIG.Folder) end
        local data = {}
        for _, k in ipairs(SAVED_KEYS) do data[k] = CONFIG[k] end
        writefile(SETTINGS_FILE, HttpService:JSONEncode(data))
    end)
end

if canFiles and isfile(SETTINGS_FILE) then
    pcall(function()
        local data = HttpService:JSONDecode(readfile(SETTINGS_FILE))
        if type(data.Preset) == "string" then CONFIG.Preset = data.Preset end
        if type(data.MacroEnabled) == "boolean" then CONFIG.MacroEnabled = data.MacroEnabled end
    end)
end
CONFIG.Preset = presetById(CONFIG.Preset).id

-- what the window shows
local ui = { status = "Starting...", detail = "", restart = false }
local SPOTS, BUILD = {}, {}

-------------------------------------------------- WINDOW (built first, so it always shows)

do
    local parent
    pcall(function() if type(gethui) == "function" then parent = gethui() end end)
    if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
    if not parent then parent = player:WaitForChild("PlayerGui") end
    local old = parent:FindFirstChild("LontongUTD")
    if old then old:Destroy() end

    local C = {
        bg = Color3.fromRGB(22, 22, 26), card = Color3.fromRGB(34, 34, 40),
        line = Color3.fromRGB(52, 52, 60), text = Color3.fromRGB(240, 240, 245), dim = Color3.fromRGB(150, 150, 160),
        field = Color3.fromRGB(46, 46, 54), accent = Color3.fromRGB(52, 199, 89), off = Color3.fromRGB(70, 70, 80),
        sel = Color3.fromRGB(48, 48, 56),
    }
    local function round(o, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = o end
    local function pad(o, l, t, r, b)
        local p = Instance.new("UIPadding")
        p.PaddingLeft, p.PaddingTop, p.PaddingRight, p.PaddingBottom = UDim.new(0, l), UDim.new(0, t), UDim.new(0, r), UDim.new(0, b)
        p.Parent = o
    end
    local function label(p, text, size, color, font)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Text, l.TextSize = text, size or 13
        l.TextColor3 = color or C.text
        l.Font = font or Enum.Font.Gotham
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextWrapped = true
        l.Parent = p
        return l
    end

    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "LontongUTD", false, 900
    gui.Parent = parent

    local viewport = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
    local WIN_W = math.max(300, math.min(440, viewport.X - 30))
    local WIN_H = math.max(200, math.min(340, viewport.Y - 30))
    local win = Instance.new("Frame")
    win.Size = UDim2.fromOffset(WIN_W, WIN_H)
    win.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
    win.BackgroundColor3 = C.bg
    win.BackgroundTransparency = 0.04
    win.BorderSizePixel = 0
    win.Active = true
    win.Parent = gui
    round(win, 12)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 52)
    bar.BackgroundTransparency = 1
    bar.Parent = win
    local t1 = label(bar, "Lontong Hub", 15, C.text, Enum.Font.GothamBold)
    t1.Position, t1.Size = UDim2.fromOffset(18, 8), UDim2.new(1, -120, 0, 20)
    local t2 = label(bar, CONFIG.GameName .. "  v" .. CONFIG.Version, 12, C.dim)
    t2.Position, t2.Size = UDim2.fromOffset(18, 28), UDim2.new(1, -120, 0, 16)

    local body = Instance.new("Frame")
    body.Position, body.Size = UDim2.fromOffset(0, 52), UDim2.new(1, 0, 1, -52)
    body.BackgroundTransparency = 1
    body.Parent = win

    local function setMinimized(min)
        body.Visible = not min
        win.Size = min and UDim2.fromOffset(WIN_W, 52) or UDim2.fromOffset(WIN_W, WIN_H)
        if min then win.Position = UDim2.new(0.5, -WIN_W / 2, 0, 10) end
    end
    local function barButton(text, x, fn)
        local b = Instance.new("TextButton")
        b.Size, b.Position = UDim2.fromOffset(28, 28), UDim2.new(1, x, 0, 12)
        b.BackgroundTransparency = 1
        b.Text, b.TextColor3, b.TextSize, b.Font = text, C.dim, 16, Enum.Font.GothamBold
        b.Parent = bar
        b.MouseButton1Click:Connect(fn)
    end
    barButton("-", -70, function() setMinimized(body.Visible) end)
    barButton("x", -36, function() gui:Destroy() end)
    -- after an Auto Execute rejoin the window starts small so it doesn't cover the screen
    if env.LONTONG_REJOINED then setMinimized(true) end

    local dragging, startPos, startMouse
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startPos, startMouse = true, win.Position, i.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startMouse
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    -- dropdown list sits on top of everything
    local overlay = Instance.new("TextButton")
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundTransparency = 1
    overlay.Text = ""
    overlay.Visible = false
    overlay.ZIndex = 50
    overlay.Parent = win
    local listFrame = Instance.new("ScrollingFrame")
    listFrame.BackgroundColor3 = C.card
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 3
    listFrame.CanvasSize = UDim2.new()
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.ZIndex = 51
    listFrame.Parent = overlay
    round(listFrame, 8)
    local ls = Instance.new("UIStroke")
    ls.Color, ls.Thickness = C.line, 1
    ls.Parent = listFrame
    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 2)
    ll.Parent = listFrame
    pad(listFrame, 4, 4, 4, 4)
    overlay.MouseButton1Click:Connect(function() overlay.Visible = false end)

    local function openList(anchor, options, current, pick)
        for _, c in ipairs(listFrame:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for _, o in ipairs(options) do
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 26)
            b.BackgroundColor3 = (o.value == current) and C.sel or C.card
            b.BorderSizePixel = 0
            b.Text, b.TextColor3, b.TextSize, b.Font = o.label, C.text, 13, Enum.Font.Gotham
            b.ZIndex = 52
            b.Parent = listFrame
            round(b, 6)
            b.MouseButton1Click:Connect(function()
                overlay.Visible = false
                pick(o.value)
            end)
        end
        local winPos = win.AbsolutePosition
        local ap, asz = anchor.AbsolutePosition, anchor.AbsoluteSize
        local h = math.min(#options * 28 + 8, 170)
        local y = ap.Y - winPos.Y + asz.Y + 4
        if y + h > win.AbsoluteSize.Y - 6 then y = ap.Y - winPos.Y - h - 4 end
        listFrame.Position = UDim2.fromOffset(ap.X - winPos.X, y)
        listFrame.Size = UDim2.fromOffset(math.max(asz.X, 140), h)
        overlay.Visible = true
    end

    local page = Instance.new("ScrollingFrame")
    page.Position, page.Size = UDim2.fromOffset(12, 0), UDim2.new(1, -24, 1, -12)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Parent = body
    local pl = Instance.new("UIListLayout")
    pl.Padding = UDim.new(0, 8)
    pl.Parent = page
    pad(page, 0, 0, 6, 6)

    local function section(text)
        local l = label(page, text, 20, C.text, Enum.Font.GothamBold)
        l.Size = UDim2.new(1, 0, 0, 30)
    end
    local function card()
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, 0)
        f.AutomaticSize = Enum.AutomaticSize.Y
        f.BackgroundColor3 = C.card
        f.BorderSizePixel = 0
        f.Parent = page
        round(f, 10)
        local l = Instance.new("UIListLayout")
        l.SortOrder = Enum.SortOrder.LayoutOrder
        l.Parent = f
        return f
    end
    local order = 0
    local function row(cardF, title, desc)
        order = order + 1
        if #cardF:GetChildren() - 1 > 0 then
            local d = Instance.new("Frame")
            d.Size = UDim2.new(1, -24, 0, 1)
            d.Position = UDim2.fromOffset(12, 0)
            d.BackgroundColor3 = C.line
            d.BorderSizePixel = 0
            d.LayoutOrder = order * 2 - 1
            d.Parent = cardF
        end
        local hasDesc = desc and desc ~= ""
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, hasDesc and 58 or 44)
        f.BackgroundTransparency = 1
        f.LayoutOrder = order * 2
        f.Parent = cardF
        local tl = label(f, title, 14, C.text, Enum.Font.GothamMedium)
        tl.Position, tl.Size = UDim2.fromOffset(14, hasDesc and 8 or 0), UDim2.new(0.5, -14, 0, hasDesc and 20 or 44)
        tl.TextWrapped = false
        tl.TextYAlignment = Enum.TextYAlignment.Center
        local dl
        if hasDesc then
            dl = label(f, desc, 12, C.dim)
            dl.Position, dl.Size = UDim2.fromOffset(14, 28), UDim2.new(0.5, -14, 0, 26)
            dl.TextYAlignment = Enum.TextYAlignment.Top
        end
        return f, tl, dl
    end
    local function toggle(cardF, title, desc, get, set)
        local f = row(cardF, title, desc)
        local sw = Instance.new("TextButton")
        sw.Size, sw.Position = UDim2.fromOffset(46, 24), UDim2.new(1, -60, 0.5, -12)
        sw.Text, sw.BorderSizePixel = "", 0
        sw.Parent = f
        round(sw, 12)
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(18, 18)
        dot.BackgroundColor3 = Color3.new(1, 1, 1)
        dot.BorderSizePixel = 0
        dot.Parent = sw
        round(dot, 9)
        local function paint()
            local on = get() and true or false
            sw.BackgroundColor3 = on and C.accent or C.off
            dot.Position = UDim2.fromOffset(on and 25 or 3, 3)
        end
        sw.MouseButton1Click:Connect(function() set(not get()) paint() end)
        paint()
        loop("toggle", 0.5, paint)
    end
    local function dropdown(cardF, title, desc, options, get, set)
        local f = row(cardF, title, desc)
        local b = Instance.new("TextButton")
        b.Size, b.Position = UDim2.fromOffset(150, 28), UDim2.new(1, -164, 0.5, -14)
        b.BackgroundColor3 = C.field
        b.TextColor3, b.Font, b.TextSize = C.text, Enum.Font.Gotham, 13
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.BorderSizePixel = 0
        b.Parent = f
        round(b, 8)
        pad(b, 10, 0, 22, 0)
        local arrow = label(b, "v", 12, C.dim)
        arrow.Position, arrow.Size = UDim2.new(1, -2, 0, 0), UDim2.new(0, 14, 1, 0)
        local function paint()
            local cur = get()
            b.Text = tostring(cur)
            for _, o in ipairs(options) do if o.value == cur then b.Text = o.label end end
        end
        b.MouseButton1Click:Connect(function()
            openList(b, options, get(), function(v) set(v) paint() end)
        end)
        paint()
        loop("dropdown", 1, paint)
    end
    local function actionRow(cardF, title, desc, text, fn)
        local f = row(cardF, title, desc)
        local b = Instance.new("TextButton")
        b.Size, b.Position = UDim2.fromOffset(110, 28), UDim2.new(1, -124, 0.5, -14)
        b.BackgroundColor3 = C.field
        b.Text, b.TextColor3, b.TextSize, b.Font = text, C.text, 13, Enum.Font.GothamMedium
        b.BorderSizePixel = 0
        b.Parent = f
        round(b, 8)
        b.MouseButton1Click:Connect(function() fn(b) end)
        return b
    end
    local function liveRow(cardF, getTitle, getDesc)
        local f, tl, dl = row(cardF, "-", getDesc and "-" or nil)
        tl.Size = UDim2.new(1, -28, 0, getDesc and 20 or 44)
        if dl then dl.Size = UDim2.new(1, -28, 0, 26) end
        loop("liveRow", 0.5, function()
            tl.Text = getTitle()
            if dl then dl.Text = getDesc() end
        end)
    end

    ---------------- Macro Playback
    section("Macro Playback")
    local c = card()
    local options = {}
    for _, p in ipairs(PRESETS) do table.insert(options, { label = p.label, value = p.id }) end
    dropdown(c, "Macro", "Boss Rush, Endless or another saved macro.", options,
        function() return CONFIG.Preset end,
        function(v) CONFIG.Preset = v saveSettings() end)
    toggle(c, "Play Macro", "Places and upgrades towers by the macro.",
        function() return CONFIG.MacroEnabled end,
        function(v) CONFIG.MacroEnabled = v saveSettings() end)
    actionRow(c, "Restart Macro", "Builds from the start again in this match.", "Restart", function(b)
        ui.restart = true
        b.Text = "Done"
        task.delay(1.5, function() b.Text = "Restart" end)
    end)

    section("Status")
    c = card()
    liveRow(c, function() return ui.status end, function() return ui.detail end)
    liveRow(c, function()
        local p = presetById(CONFIG.Preset)
        local steps = 0
        for _ in ipairs(p.build) do steps = steps + 1 end
        return p.label .. ": map " .. p.map .. ", speed " .. p.speed .. "x"
    end, function()
        local p = presetById(CONFIG.Preset)
        return #p.spots .. " towers, " .. #p.build .. " steps. Vote, replay, speed and skip run on their own."
    end)
end

-- FarmCore runs on its own, so it never waits for the game's parts
task.spawn(function()
    local okFarm, errFarm = pcall(function()
do
    -------------------------------------------------- FARMCORE: anti-AFK, session counter, currency, auto execute, optimizer
    -- (settings for this part are in the FARM table just below)

    local FARM = {
        -- anti-AFK
        AntiAFK      = true,
        NudgeEvery   = 600,        -- seconds between scheduled nudges (Roblox kicks at 20 min)

        -- session tracker
        Session      = true,
        ResumeWithin = 30 * 60,    -- rejoin within this many seconds and the session continues
        HUD          = true,       -- small stats box in the corner (it also holds the two buttons)

        -- currency tracker: balance and how much was gained this session
        Currency     = true,
        CurrencyData = { "Functions", "GetData" },   -- the game's own "get my data" remote, used only as a lookup

        -- auto execute: start this script again after a teleport / rejoin
        -- the Auto Execute button on the stats box switches it on or off and remembers the choice on this device
        AutoExecute  = true,
        ReloadFiles  = {},         -- files in your executor's workspace folder to start again
        LoaderURL    = "https://raw.githubusercontent.com/bijilontong24-sudo/Lontong-Hub/refs/heads/main/scripts/utd_hub.lua",   -- restarted from this link after a teleport

        -- auto optimizer
        Optimize     = true,
        LowQuality   = true,       -- lowest render quality and mesh detail
        NoEffects    = true,       -- particles, trails, beams, fire, smoke, sparkles, lights
        NoTextures   = true,       -- decals, textures, surface maps, plain materials
        NoShadows    = true,       -- no shadows anywhere
        NoPostFX     = true,       -- bloom, blur, color, sun rays, depth of field, atmosphere, clouds
        MuteSound    = true,       -- sounds in the game world set to silent
        HideCoreGui  = true,       -- hides Roblox's chat, player list and backpack
        FPSCap       = 30,         -- 0 = leave alone
        Disable3D    = false,      -- true = stop drawing the 3D world (saves the most)
        CleanMemory  = true,       -- clears script memory every 5 minutes

        Log          = true,
    }

    -- How a finished game is detected (Ultimate Toilet Defense: the end screen appears).
    -- For another game, change this function. It must return true while the game is over.
    local function gameIsOver(player)
        local playerGui = player:FindFirstChild("PlayerGui")
        local gameGui = playerGui and playerGui:FindFirstChild("GameGui")
        local endScreen = gameGui and gameGui:FindFirstChild("EndScreen")
        return endScreen ~= nil and endScreen.Visible == true
    end

    -------------------------------------------------- START UP

    if not game:IsLoaded() then game.Loaded:Wait() end

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local Lighting = game:GetService("Lighting")
    local SoundService = game:GetService("SoundService")
    local StarterGui = game:GetService("StarterGui")
    local HttpService = game:GetService("HttpService")

    local player = Players.LocalPlayer
    while not player do
        task.wait(0.5)
        player = Players.LocalPlayer
    end

    -- Only the newest copy of this script keeps running
    local env = (type(getgenv) == "function" and getgenv()) or _G
    env.FARM_CORE_RUN = (env.FARM_CORE_RUN or 0) + 1
    local myRun = env.FARM_CORE_RUN
    local function alive() return env.FARM_CORE_RUN == myRun end

    local lastNote = ""
    local function note(text)
        if FARM.Log and text ~= lastNote then
            lastNote = text
            print("[FarmCore] " .. text)
        end
    end

    -- Runs a loop body forever, and keeps going if it errors
    local function loop(label, delay, body)
        task.spawn(function()
            local failed = false
            while alive() do
                local ok, err = pcall(body)
                if not ok and not failed then
                    failed = true
                    warn("[FarmCore] " .. label .. " error: " .. tostring(err))
                elseif ok then
                    failed = false
                end
                task.wait(delay)
            end
        end)
    end

    local function hms(seconds)
        seconds = math.max(0, math.floor(seconds))
        return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
    end

    local canSave = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

    -------------------------------------------------- auto execute (on/off, remembered on this device)

    local SETTINGS_FILE = "farmcore_settings.json"
    local autoExec = FARM.AutoExecute

    if canSave and isfile(SETTINGS_FILE) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(SETTINGS_FILE)) end)
        if ok and type(data) == "table" and type(data.AutoExecute) == "boolean" then
            autoExec = data.AutoExecute
        end
    end

    local function saveSettings()
        if not canSave then return end
        pcall(writefile, SETTINGS_FILE, HttpService:JSONEncode({ AutoExecute = autoExec }))
    end

    -- The queued code reads the saved choice again after the teleport, so switching it off
    -- really stops the restart even if something was queued earlier.
    local function queueRestart()
        if not autoExec or type(queue_on_teleport) ~= "function" then return end
        local lines = {}
        if canSave then
            for _, file in ipairs(FARM.ReloadFiles) do
                if isfile(file) then
                    table.insert(lines, 'loadstring(readfile("' .. file .. '"))()')
                end
            end
        end
        if FARM.LoaderURL ~= "" then
            table.insert(lines, 'loadstring(game:HttpGet("' .. FARM.LoaderURL .. '"))()')
        end
        if #lines == 0 then return end
        local check = 'local ok, d = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("'
            .. SETTINGS_FILE .. '")) end) if ok and type(d) == "table" and d.AutoExecute == false then return end '
        -- clear first so the same code is not queued twice
        if type(clear_teleport_queue) == "function" then pcall(clear_teleport_queue) end
        pcall(queue_on_teleport, check .. 'getgenv().LONTONG_REJOINED = true\n' .. table.concat(lines, "\n"))
    end

    local function setAutoExecute(value)
        autoExec = value and true or false
        saveSettings()
        if autoExec then
            queueRestart()
            note("Auto Execute ON")
        else
            if type(clear_teleport_queue) == "function" then pcall(clear_teleport_queue) end
            note("Auto Execute OFF")
        end
    end

    queueRestart()
    pcall(function() player.OnTeleport:Connect(function() if alive() then queueRestart() end end) end)

    -------------------------------------------------- session tracker

    local FILE = "farm_session_" .. player.UserId .. ".json"

    local session = { elapsed = 0, games = 0, rejoins = 0, started = os.time(), cur = {} }
    local loadedAt = os.clock()
    local nudges = 0

    local function farmingTime() return session.elapsed + (os.clock() - loadedAt) end

    local function save()
        if not (FARM.Session and canSave) then return end
        pcall(writefile, FILE, HttpService:JSONEncode({
            elapsed = farmingTime(), games = session.games, rejoins = session.rejoins,
            started = session.started, lastSeen = os.time(), cur = session.cur,
        }))
    end

    -------------------------------------------------- currency tracker

    local CURRENCIES = {
        { key = "ClockCoins", label = "Clock Coins", names = { clockcoins = true, clockcoin = true } },
        { key = "Gems",       label = "Gems",        names = { gems = true, gem = true } },
        { key = "Coins",      label = "Coins",       names = { coins = true, coin = true } },
    }
    local balance = {}   -- key -> amount now, or nil when the game's number was not found
    local getters = {}   -- key -> { get = function, source = text }
    local lastSeen = {}  -- key -> amount at the last check, so only increases are counted as gained

    local function norm(text) return (tostring(text):lower():gsub("[^%w]", "")) end

    -- "1,234", "$5", "x20", "1.5K" -> number
    local function parseAmount(value)
        if type(value) == "number" then return value end
        if type(value) ~= "string" then return nil end
        local text = (value:gsub("[,%s%$x]", ""))
        local n = tonumber(text)
        if n then return n end
        local num, suffix = text:match("^([%d%.]+)([KkMmBbTt])$")
        local mult = suffix and ({ k = 1e3, m = 1e6, b = 1e9, t = 1e12 })[suffix:lower()]
        if tonumber(num) and mult then return tonumber(num) * mult end
        return nil
    end

    local function fmt(n)
        local s = tostring(math.floor(n + 0.5))
        local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (out:gsub("^,", ""))
    end

    local function nameMatches(cur, name) return cur.names[norm(name)] == true end

    -- 1) a number value or attribute on the player (or the game's data folder for this player)
    local function findInInstances(cur)
        local roots = { player }
        for _, child in ipairs(player:GetChildren()) do
            local n = child.Name
            if n ~= "PlayerGui" and n ~= "PlayerScripts" and n ~= "Backpack" and n ~= "StarterGear" then
                table.insert(roots, child)
            end
        end
        for _, holder in ipairs({ ReplicatedStorage, ReplicatedStorage:FindFirstChild("PlayerData"),
            ReplicatedStorage:FindFirstChild("Data"), ReplicatedStorage:FindFirstChild("Players") }) do
            local mine = holder and (holder:FindFirstChild(player.Name) or holder:FindFirstChild(tostring(player.UserId)))
            if mine then table.insert(roots, mine) end
        end

        local function check(item)
            for key, value in pairs(item:GetAttributes()) do
                if nameMatches(cur, key) and parseAmount(value) then
                    return function() return parseAmount(item:GetAttribute(key)) end, "attribute " .. item:GetFullName() .. "." .. key
                end
            end
            if item:IsA("ValueBase") and nameMatches(cur, item.Name) and parseAmount(item.Value) then
                return function() return parseAmount(item.Value) end, "value " .. item:GetFullName()
            end
        end

        for _, root in ipairs(roots) do
            local getter, source = check(root)
            if getter then return getter, source end
            for _, item in ipairs(root:GetDescendants()) do
                getter, source = check(item)
                if getter then return getter, source end
            end
        end
    end

    -- 2) the table the game's own "get data" remote returns
    local dataCache, dataAt = nil, -1000
    local function playerData()
        if os.clock() - dataAt < 10 then return dataCache end
        dataAt = os.clock()
        local node = ReplicatedStorage
        for _, name in ipairs(FARM.CurrencyData) do node = node and node:FindFirstChild(name) end
        if node and node:IsA("RemoteFunction") then
            local ok, result = pcall(function() return node:InvokeServer() end)
            if ok and type(result) == "table" then dataCache = result end
        end
        return dataCache
    end

    local function searchTable(tbl, cur, depth, seen)
        if depth > 5 or seen[tbl] then return nil end
        seen[tbl] = true
        for k, v in pairs(tbl) do
            if type(k) == "string" and nameMatches(cur, k) and parseAmount(v) then return { k } end
        end
        for k, v in pairs(tbl) do
            if type(v) == "table" then
                local path = searchTable(v, cur, depth + 1, seen)
                if path then table.insert(path, 1, k) return path end
            end
        end
        return nil
    end

    local function findInData(cur)
        local data = playerData()
        if type(data) ~= "table" then return nil end
        local path = searchTable(data, cur, 1, {})
        if not path then return nil end
        local text = {}
        for _, k in ipairs(path) do table.insert(text, tostring(k)) end
        return function()
            local t = playerData()
            for _, k in ipairs(path) do t = type(t) == "table" and t[k] or nil end
            return parseAmount(t)
        end, "data " .. table.concat(text, ".")
    end

    -- 3) a number shown on screen (last resort, shortened numbers like 1.2K are rounded)
    local function findInGui(cur)
        local gui = player:FindFirstChild("PlayerGui")
        if not gui then return nil end
        for _, item in ipairs(gui:GetDescendants()) do
            if item:IsA("TextLabel") and not item:FindFirstAncestor("EndScreen")
                and item.Text:match("^%s*%$?[%d,%.]+%s*[KkMmBb]?%s*$")
                and (nameMatches(cur, item.Name) or (item.Parent and nameMatches(cur, item.Parent.Name))) then
                return function() return parseAmount(item.Text) end, "screen " .. item:GetFullName()
            end
        end
        return nil
    end

    local lastScan, missingNoted = -1000, {}
    local function refreshCurrency()
        local scan = os.clock() - lastScan >= 20
        for _, cur in ipairs(CURRENCIES) do
            local got = getters[cur.key]
            local value
            if got then
                local ok, result = pcall(got.get)
                value = ok and result or nil
                if value == nil then getters[cur.key] = nil got = nil end
            end
            if not got and scan then
                local getter, source = findInInstances(cur)
                if not getter then getter, source = findInData(cur) end
                if not getter then getter, source = findInGui(cur) end
                if getter then
                    getters[cur.key] = { get = getter, source = source }
                    local ok, result = pcall(getter)
                    value = ok and result or nil
                    note(cur.label .. " found: " .. source)
                elseif not missingNoted[cur.key] then
                    missingNoted[cur.key] = true
                    note(cur.label .. " not found yet" .. ((cur.key == "ClockCoins") and "" or ", counting from the end screen"))
                end
            end
            balance[cur.key] = value
            if value then
                local last = lastSeen[cur.key]
                if last and value > last then
                    session.cur[cur.key] = (session.cur[cur.key] or 0) + (value - last)
                end
                lastSeen[cur.key] = value
            end
        end
        if scan then lastScan = os.clock() end
    end

    -- when a number can't be read, Coins and Gems are still added up from each game's end screen
    local function readEndScreenEarnings()
        local gui = player:FindFirstChild("PlayerGui")
        local gameGui = gui and gui:FindFirstChild("GameGui")
        local endScreen = gameGui and gameGui:FindFirstChild("EndScreen")
        local stats = endScreen and endScreen:FindFirstChild("Stats")
        if not stats then return end
        for _, key in ipairs({ "Gems", "Coins" }) do
            if not getters[key] then
                local row = stats:FindFirstChild(key)
                local total = row and row:FindFirstChild("Total")
                local n = total and parseAmount(total.Text)
                if n and n > 0 then
                    session.cur[key] = (session.cur[key] or 0) + n
                    note("End screen: +" .. fmt(n) .. " " .. key)
                end
            end
        end
        save()
    end

    -------------------------------------------------- load the saved session

    if FARM.Session then
        if not canSave then
            warn("[FarmCore] Your executor can't save files, so the session restarts on every rejoin")
        elseif isfile(FILE) then
            local ok, data = pcall(function() return HttpService:JSONDecode(readfile(FILE)) end)
            if ok and type(data) == "table" and type(data.lastSeen) == "number"
                and os.time() - data.lastSeen <= FARM.ResumeWithin then
                session.elapsed = tonumber(data.elapsed) or 0
                session.games = tonumber(data.games) or 0
                session.rejoins = (tonumber(data.rejoins) or 0) + 1
                session.started = tonumber(data.started) or session.started
                if type(data.cur) == "table" then
                    for _, cur in ipairs(CURRENCIES) do
                        session.cur[cur.key] = tonumber(data.cur[cur.key]) or 0
                    end
                end
                note("Resumed session: " .. hms(session.elapsed) .. ", " .. session.games .. " games, rejoin #" .. session.rejoins)
            else
                note("Started a new session")
            end
        else
            note("Started a new session")
        end
        save()

        loop("Save", 5, save)
        pcall(function() player.OnTeleport:Connect(function() if alive() then save() end end) end)

        local lastGameClock = -1000
        local wasOver = false
        loop("Game counter", 0.5, function()
            local over = gameIsOver(player)
            -- counted once when the game ends, not while the end screen stays up
            if over and not wasOver and os.clock() - lastGameClock > 10 then
                lastGameClock = os.clock()
                session.games = session.games + 1
                save()
                note("Game finished. Total games: " .. session.games)
                if FARM.Currency then task.delay(1.2, function() pcall(readEndScreenEarnings) end) end
            end
            wasOver = over
        end)
    end

    if FARM.Currency then
        loop("Currency", 2, refreshCurrency)
    end

    -- Other scripts can use these
    env.FarmCore = {
        GameDone = function() session.games = session.games + 1 save() end,
        Stats = function() return farmingTime(), session.games, session.rejoins end,
        Currency = function() return balance, session.cur end,
        AutoExecute = function(value) if value ~= nil then setAutoExecute(value) end return autoExec end,
        Sources = function()
            for _, cur in ipairs(CURRENCIES) do
                print("[FarmCore] " .. cur.label .. ": " .. (getters[cur.key] and getters[cur.key].source or "not found"))
            end
        end,
        Reset = function()
            session.elapsed, session.games, session.rejoins, session.started = 0, 0, 0, os.time()
            session.cur = {}
            loadedAt = os.clock()
            save()
        end,
    }

    -------------------------------------------------- stats box

    if FARM.HUD then
        local parent
        if type(gethui) == "function" then parent = gethui() else parent = player:WaitForChild("PlayerGui") end
        local old = parent:FindFirstChild("FarmCoreHUD")
        if old then old:Destroy() end

        local gui = Instance.new("ScreenGui")
        gui.Name = "FarmCoreHUD"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 998
        gui.Parent = parent

        local WIDTH, HEIGHT = 290, FARM.Currency and 140 or 90
        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromOffset(WIDTH, HEIGHT)
        label.Position = UDim2.fromOffset(10, 10)
        label.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
        label.BackgroundTransparency = 0.15
        label.BorderSizePixel = 0
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Font = Enum.Font.Code
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.Active = true
        label.Draggable = true
        label.Parent = gui

        local function makeButton(x, width)
            local button = Instance.new("TextButton")
            button.Size = UDim2.fromOffset(width, 20)
            button.Position = UDim2.new(0, x, 1, -26)
            button.TextColor3 = Color3.new(1, 1, 1)
            button.Font = Enum.Font.Code
            button.TextSize = 12
            button.BorderSizePixel = 0
            button.Parent = label
            return button
        end

        -- Auto Execute on / off
        local execBtn = makeButton(6, 138)
        local function showExec()
            execBtn.Text = "Auto Execute: " .. (autoExec and "ON" or "OFF")
            execBtn.BackgroundColor3 = autoExec and Color3.fromRGB(40, 90, 55) or Color3.fromRGB(80, 45, 45)
        end
        showExec()
        execBtn.MouseButton1Click:Connect(function()
            setAutoExecute(not autoExec)
            showExec()
        end)

        -- Reset session (two clicks)
        local resetBtn = makeButton(WIDTH - 144, 138)
        resetBtn.BackgroundColor3 = Color3.fromRGB(70, 40, 40)
        resetBtn.Text = "Reset session"
        local armed = 0
        resetBtn.MouseButton1Click:Connect(function()
            if os.clock() - armed < 3 then
                armed = 0
                resetBtn.Text = "Reset session"
                nudges = 0
                if env.FarmCore then env.FarmCore.Reset() end
            else
                armed = os.clock()
                resetBtn.Text = "Click again"
                task.delay(3, function() if armed ~= 0 and os.clock() - armed >= 3 then resetBtn.Text = "Reset session" end end)
            end
        end)

        local function currencyLine(cur)
            local gained = session.cur[cur.key] or 0
            local name = string.format("%-11s", cur.label)
            local amount = balance[cur.key]
            if amount then
                return string.format(" %s %s (+%s)", name, fmt(amount), fmt(gained))
            elseif cur.key == "ClockCoins" and gained == 0 then
                return " " .. name .. " not found"
            end
            return string.format(" %s +%s", name, fmt(gained))
        end

        loop("Stats box", 1, function()
            local time, games = farmingTime(), session.games
            local average = games > 0 and (hms(time / games):sub(4)) or "--:--"
            local text = string.format(" Farming  %s\n Games    %d  (avg %s)\n Rejoins  %d  Nudges %d",
                hms(time), games, average, session.rejoins, nudges)
            if FARM.Currency then
                text = text .. "\n"
                for _, cur in ipairs(CURRENCIES) do text = text .. "\n" .. currencyLine(cur) end
            end
            label.Text = text
            showExec()
            if not alive() then gui:Destroy() end
        end)
    end

    -------------------------------------------------- anti-AFK

    if FARM.AntiAFK then
        local ok, VirtualUser = pcall(game.GetService, game, "VirtualUser")
        if not ok then VirtualUser = nil end
        local lastNudge = os.clock()

        local function nudge(reason)
            local done = false
            if VirtualUser then
                done = pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end
            -- only if VirtualUser is blocked: a tiny mouse move
            if not done and type(mousemoverel) == "function" then
                pcall(mousemoverel, 3, 0)
                pcall(mousemoverel, -3, 0)
                done = true
            end
            nudges = nudges + 1
            lastNudge = os.clock()
            note("Anti-AFK nudge #" .. nudges .. " (" .. reason .. ")" .. (done and "" or ", no way to nudge"))
        end

        pcall(function()
            player.Idled:Connect(function()
                if alive() then nudge("idle warning") end
            end)
        end)

        loop("Anti-AFK", 5, function()
            if os.clock() - lastNudge >= FARM.NudgeEvery then nudge("scheduled") end
        end)
    end

    -------------------------------------------------- auto optimizer

    if FARM.Optimize then
        local EFFECTS = { ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
            PointLight = true, SpotLight = true, SurfaceLight = true }
        local POST = { BloomEffect = true, BlurEffect = true, ColorCorrectionEffect = true,
            DepthOfFieldEffect = true, SunRaysEffect = true }

        -- things in the 3D world
        local function optimizeWorld(item)
            pcall(function()
                local class = item.ClassName
                if FARM.NoEffects and EFFECTS[class] then
                    item.Enabled = false
                elseif FARM.NoTextures and (class == "Decal" or class == "Texture") then
                    item.Transparency = 1
                elseif FARM.NoTextures and class == "SurfaceAppearance" then
                    item.ColorMap, item.NormalMap, item.MetalnessMap, item.RoughnessMap = "", "", "", ""
                elseif FARM.MuteSound and class == "Sound" then
                    item.Volume = 0
                elseif (FARM.NoTextures or FARM.NoShadows) and class ~= "Terrain" and item:IsA("BasePart") then
                    if FARM.NoTextures then
                        item.Material = Enum.Material.SmoothPlastic
                        item.Reflectance = 0
                        if class == "MeshPart" then item.TextureID = "" end
                    end
                    if FARM.NoShadows then item.CastShadow = false end
                end
            end)
        end

        -- lighting and camera effects
        local function optimizePost(item)
            pcall(function()
                local class = item.ClassName
                if not FARM.NoPostFX then return end
                if POST[class] or class == "Clouds" then
                    item.Enabled = false
                elseif class == "Atmosphere" then
                    item.Density = 0
                    item.Haze = 0
                end
            end)
        end

        if FARM.LowQuality then
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
            pcall(function() settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01 end)
        end

        if FARM.NoShadows then
            pcall(function() Lighting.GlobalShadows = false end)
            pcall(function() Lighting.ShadowSoftness = 0 end)
        end
        if FARM.NoPostFX then
            pcall(function() Lighting.FogEnd = 9e9 end)
            pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)
            pcall(function() Lighting.EnvironmentSpecularScale = 0 end)
            pcall(function()
                local terrain = workspace.Terrain
                terrain.WaterWaveSize, terrain.WaterWaveSpeed, terrain.WaterReflectance = 0, 0, 0
            end)
        end

        if type(setfpscap) == "function" and FARM.FPSCap > 0 then
            pcall(setfpscap, FARM.FPSCap)
        end

        -- new things that appear later (enemies, attacks, waves) get the same treatment
        workspace.DescendantAdded:Connect(function(item)
            if alive() then optimizeWorld(item) end
        end)
        Lighting.DescendantAdded:Connect(function(item)
            if alive() then optimizePost(item) end
        end)

        -- everything that already exists, in small steps so the game doesn't freeze
        task.spawn(function()
            local count = 0
            local function step() count = count + 1 if count % 300 == 0 then task.wait() end end

            for _, item in ipairs(Lighting:GetDescendants()) do optimizePost(item) step() end
            if workspace.CurrentCamera then
                for _, item in ipairs(workspace.CurrentCamera:GetDescendants()) do optimizePost(item) step() end
            end
            pcall(function()
                for _, item in ipairs(workspace.Terrain:GetChildren()) do optimizePost(item) end
            end)
            if FARM.MuteSound then
                for _, item in ipairs(SoundService:GetDescendants()) do optimizeWorld(item) step() end
            end
            for _, item in ipairs(workspace:GetDescendants()) do
                if not alive() then return end
                optimizeWorld(item)
                step()
            end
            note("Optimizer finished the first pass")
        end)

        if FARM.HideCoreGui then
            loop("Hide core gui", 30, function()
                StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
            end)
        end

        if FARM.Disable3D then
            pcall(function() RunService:Set3dRenderingEnabled(false) end)
        end

        if FARM.CleanMemory then
            loop("Clean memory", 300, function() collectgarbage("collect") end)
        end
    end

    note("FarmCore running")
end
    end)
    if not okFarm then warn("[FarmCore] " .. tostring(errFarm)) end
end)

task.spawn(function()
    local okMain, errMain = pcall(function()
player:WaitForChild("PlayerGui")

local function wait(parent, name)
    return parent and parent:WaitForChild(name, 30)
end

local Functions = wait(ReplicatedStorage, "Functions")
local Events = wait(ReplicatedStorage, "Events")
local ReplayRemote = wait(ReplicatedStorage, "ReplayButtonPressed")
local TowerTemplates = wait(ReplicatedStorage, "Towers")
local Gold = wait(player, "Gold")

local RequestTower = wait(Functions, "RequestTower")
local SpawnTower = wait(Functions, "SpawnTower")
local UpgradeTower = wait(Functions, "UpgradeTower")
local SellTower = wait(Functions, "SellTower")
local VoteSkip = wait(Functions, "VoteSkip")
local VoteRemote = wait(Events, "VoteForMap")
local SpeedRemote = wait(Events, "ChangeSpeed")

do
    local missing = {}
    for label, item in pairs({
        Functions = Functions, Events = Events, ReplayButtonPressed = ReplayRemote,
        Towers = TowerTemplates, Gold = Gold, RequestTower = RequestTower,
        SpawnTower = SpawnTower, UpgradeTower = UpgradeTower, SellTower = SellTower, VoteSkip = VoteSkip,
        VoteForMap = VoteRemote, ChangeSpeed = SpeedRemote,
    }) do
        if not item then table.insert(missing, label) end
    end
    note(#missing == 0 and "Started, everything found" or ("Started, not found: " .. table.concat(missing, ", ")))
end

local function fire(remote, ...)
    if remote and remote:IsA("RemoteEvent") then remote:FireServer(...) end
end

local function dig(root, ...)
    local node = root
    for _, name in ipairs({ ... }) do
        node = node and node:FindFirstChild(name)
    end
    return node
end

-- Same press the game's own buttons listen for
local function press(button)
    if not button then return false end
    if type(firesignal) == "function" then
        return pcall(firesignal, button.MouseButton1Click)
    elseif type(getconnections) == "function" then
        local ok = false
        for _, connection in ipairs(getconnections(button.MouseButton1Click)) do
            ok = pcall(function() connection:Fire() end) or ok
        end
        return ok
    end
    return false
end

-------------------------------------------------- building

local done = {} -- upgrades finished per spot, this match
local retired = {} -- spots that were sold on purpose and must not be built again

local function findTower(spot)
    local folder = workspace:FindFirstChild("Towers")
    if not folder then return nil end
    for _, tower in ipairs(folder:GetChildren()) do
        local ok, position = pcall(function() return tower:GetPivot().Position end)
        if ok then
            local offset = position - spot.pos
            if Vector2.new(offset.X, offset.Z).Magnitude < 2.5 then
                return tower
            end
        end
    end
    return nil
end

-- Same lookup the game uses: first the next "Level", then an evolved model
local function nextUpgrade(tower)
    local stat = tower:FindFirstChild("Stat")
    if stat then
        local level = stat:FindFirstChild("Level" .. ((tower:GetAttribute("Level") or 1) + 1))
        local price = level and level:FindFirstChild("Price")
        if level and price then return { kind = "level", price = price.Value } end
    end

    local config = tower:FindFirstChild("Config")
    local upgrade = config and config:FindFirstChild("Upgrade")
    local model = upgrade and upgrade.Value
    if model then
        local modelConfig = model:FindFirstChild("Config")
        if not modelConfig then
            local modelStat = model:FindFirstChild("Stat")
            modelConfig = modelStat and modelStat:FindFirstChild("Level1")
        end
        local price = modelConfig and modelConfig:FindFirstChild("Price")
        if price then return { kind = "model", price = price.Value, model = model } end
    end
    return nil
end

local function placePrice(name)
    local template = TowerTemplates and TowerTemplates:FindFirstChild(name)
    if not template then return nil end
    local config = template:FindFirstChild("Config")
    if not config then
        local stat = template:FindFirstChild("Stat")
        config = stat and stat:FindFirstChild("Level1")
    end
    local price = config and config:FindFirstChild("Price")
    return price and price.Value
end

local function canAfford(price)
    local gold = Gold and tonumber(Gold.Value)
    if not gold or not price then return true end
    return gold >= price
end

-- The next thing to do, following BUILD, then cheapest upgrade of anything
local function nextAction()
    for _, entry in ipairs(BUILD) do
        if entry.sell then
            local tower = not retired[entry.sell] and findTower(SPOTS[entry.sell])
            if tower then
                return { kind = "sell", index = entry.sell, tower = tower, price = 0 }
            end
        elseif not retired[entry.spot] then
            local spot = SPOTS[entry.spot]
            local tower = findTower(spot)
            if not tower then
                done[entry.spot] = 0
                return { kind = "place", index = entry.spot, price = placePrice(spot.name) }
            end
            if (done[entry.spot] or 0) < entry.upgrades then
                local upgrade = nextUpgrade(tower)
                if upgrade then
                    return { kind = "upgrade", index = entry.spot, tower = tower, upgrade = upgrade, price = upgrade.price }
                end
            end
        end
    end

    local best
    for index, spot in ipairs(SPOTS) do
        local tower = not retired[index] and findTower(spot)
        local upgrade = tower and nextUpgrade(tower)
        if upgrade and (not best or upgrade.price < best.price) then
            best = { kind = "upgrade", index = index, tower = tower, upgrade = upgrade, price = upgrade.price }
        end
    end
    return best
end

local function perform(action)
    local spot = SPOTS[action.index]
    if action.kind == "sell" then
        local ok, result = pcall(function() return SellTower:InvokeServer(action.tower) end)
        if ok then
            task.wait(1)
            -- only count it as sold once the tower is really gone
            if action.tower.Parent == nil then retired[action.index] = true else return false end
        end
        return ok
    end
    if action.kind == "place" then
        local ok, result = pcall(function()
            if RequestTower and not RequestTower:InvokeServer(spot.name) then return false end
            return SpawnTower:InvokeServer(spot.name, CFrame.new(spot.pos))
        end)
        return ok and result
    end

    local tower = action.tower
    local ok, result
    if action.upgrade.kind == "level" then
        ok, result = pcall(function() return UpgradeTower:InvokeServer(tower) end)
    else
        ok, result = pcall(function()
            return SpawnTower:InvokeServer(action.upgrade.model.Name, tower.PrimaryPart.CFrame, tower)
        end)
    end
    if ok and result then done[action.index] = (done[action.index] or 0) + 1 end
    return ok and result
end

-------------------------------------------------- macro playback

local appliedPreset
local function syncPreset()
    local p = presetById(CONFIG.Preset)
    if appliedPreset ~= p.id then
        appliedPreset = p.id
        SPOTS, BUILD = p.spots, p.build
        done, retired = {}, {}
        note("Macro: " .. p.label)
    end
    return p
end

if SpawnTower and UpgradeTower and SellTower then
    loop("Macro Playback", 0.5, function()
        local p = syncPreset()
        if ui.restart then
            ui.restart = false
            done, retired = {}, {}
        end
        if not CONFIG.MacroEnabled then
            ui.status, ui.detail = "Macro is off", "Switch Play Macro on to build."
            return
        end

        local up = 0
        for index, spot in ipairs(SPOTS) do
            if not retired[index] and findTower(spot) then up = up + 1 end
        end
        local action = nextAction()
        if not action then
            ui.status, ui.detail = p.label .. ": all done", "Everything placed and maxed."
            note("Everything placed and maxed")
        elseif not canAfford(action.price) then
            ui.status = p.label .. ": waiting for gold"
            ui.detail = SPOTS[action.index].name .. " costs " .. tostring(action.price) .. ". " .. up .. "/" .. #SPOTS .. " towers up."
            note("Waiting for gold: " .. tostring(action.price) .. " (" .. SPOTS[action.index].name .. ")")
        else
            local ok = perform(action)
            ui.status = p.label .. ": " .. action.kind .. " " .. SPOTS[action.index].name
            ui.detail = up .. "/" .. #SPOTS .. " towers up."
            note((ok and "Did " or "Failed ") .. action.kind .. " " .. SPOTS[action.index].name)
            if not ok then task.wait(2) end
        end
    end)
end

-------------------------------------------------- match flow

-- The game shows GameGui.EndScreen only when the match is over
local function endScreenShown()
    local endScreen = dig(player:FindFirstChild("PlayerGui"), "GameGui", "EndScreen")
    return endScreen ~= nil and endScreen.Visible == true
end

-- True only while the map vote is open
local function votingOpen()
    local voting = dig(workspace, "Info", "Voting")
    return voting ~= nil and voting.Value == true
end

if CONFIG.AutoReplay then
    local shownFor = 0
    loop("Auto Replay", 0.5, function()
        if endScreenShown() then
            retired = {}
            done = {}
            shownFor = shownFor + 0.5
            -- wait a moment so the screen is really up before pressing replay
            if shownFor >= 1.5 then
                note("Match ended, replaying")
                fire(ReplayRemote)
            end
        else
            shownFor = 0
        end
    end)
end

if CONFIG.AutoVote then
    loop("Auto Vote", 2, function()
        if votingOpen() then fire(VoteRemote, presetById(CONFIG.Preset).map) end
    end)
end

if CONFIG.AutoSpeed then
    loop("Auto Speed", 5, function() fire(SpeedRemote, presetById(CONFIG.Preset).speed or "2") end)
end

-------------------------------------------------- settings the game reads

local lastSkipWave
loop("Settings", 2, function()
    if CONFIG.HideMob then player:SetAttribute("ShowMobs", false) end
    if CONFIG.ShakeOff then player:SetAttribute("ShakeEnabled", false) end

    if CONFIG.AutoSkip then
        -- the game's own Auto Skip button reads On or Off
        local button = dig(player:FindFirstChild("PlayerGui"), "GameGui", "SettingsFrame",
            "ScrollingFrame", "AutoSkip", "PossibleButtons", "Button")
        if button and button.Text ~= "On" then
            if press(button) then return end
        end

        -- no way to press it? vote to skip ourselves when the skip prompt is up
        local gameGui = dig(player:FindFirstChild("PlayerGui"), "GameGui")
        local prompt = gameGui and gameGui:FindFirstChild("WaveSkipGui")
        local info = workspace:FindFirstChild("Info")
        local wave = info and info:FindFirstChild("Wave")
        local blocked = info and info:FindFirstChild("SkipBlocked")
        if button and button.Text ~= "On" and prompt and prompt.Visible
            and not (blocked and blocked.Value) and VoteSkip
            and (not wave or wave.Value ~= lastSkipWave) then
            lastSkipWave = wave and wave.Value
            pcall(function() VoteSkip:InvokeServer() end)
        end
    end
end)
    end)
    if not okMain then
        ui.status, ui.detail = "Error", tostring(errMain)
        warn("[Lontong] " .. tostring(errMain))
    end
end)
