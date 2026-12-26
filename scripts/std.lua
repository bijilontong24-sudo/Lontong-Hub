-------------------------------------------------- LONTONG HUB | STD
-- Simple hub: macro recorder + playback (places, upgrades, abilities, Unit Manager auto-upgrade),
-- auto execute, minimize button and an optimizer.
-- Untested in game. Using macros or executors can get an account banned.

local CONFIG = {
    GameName    = "STD",             -- shown under the title
    Version     = "1.2.2",
    -- hosted mode: put the raw link of this file here, then Auto Execute reloads it from the link after a teleport.
    -- Leave empty to use the local file below instead.
    LoaderURL   = "https://raw.githubusercontent.com/bijilontong24-sudo/Lontong-Hub/refs/heads/main/scripts/std.lua",
    ScriptFile  = "lontong_std.lua",   -- this file's name, so it can restart itself after a teleport
    Folder      = "LontongHub_STD",

    -- macro
    AutoPlay    = true,               -- play the selected macro at the start of every match
    MacroName   = "",                 -- empty = "Default"
    PlaybackMode = "Hybrid",          -- Hybrid (waits for the recorded time, then for the cash) / Money (cash only, as soon as you can pay)
    RetryTimeout = 60,                -- seconds to keep trying one step before skipping it

    AutoReplay  = true,               -- votes Replay on the game over screen
    ReplayMin   = 3,                  -- seconds to wait before pressing Replay (random between min and max)
    ReplayMax   = 8,
    AutoSpeed   = true,               -- keeps the game speed on the value below (2x needs the in-game unlock)
    Speed       = 2,
    SellClickCheck = false,           -- record a sell only if you clicked the Sell button (filters stray sells)
    AutoSkip    = true,               -- switches the game's Auto Skip button on

    Webhook      = false,             -- send updates to YOUR Discord webhook (off until you paste a link in the Misc tab)
    WebhookURL   = "",                -- saved only on this device, never inside the script
    WebhookEvery = 30,                -- minutes between session reports (0 = only match results)

    AutoExecute = true,
    FPSBoost    = true,
    AntiAFK     = true,               -- blocks Roblox's 20 minute idle kick
    AntiIdle    = true,               -- mouse move, corner click and jump every 60 s

    Window      = true,
    Log         = true,
}


if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
while not player do task.wait(0.5) player = Players.LocalPlayer end

local env = (type(getgenv) == "function" and getgenv()) or _G
env.LONTONG_RUN = (env.LONTONG_RUN or 0) + 1
local myRun = env.LONTONG_RUN
local function alive() return env.LONTONG_RUN == myRun end

local statusText = "starting"
local lastLog = ""
local logLines = {}
local function note(text)
    statusText = text
    if text ~= lastLog then
        table.insert(logLines, string.format("[%d] %s", math.floor(os.clock() % 100000), text))
        if #logLines > 120 then table.remove(logLines, 1) end
    end
    if CONFIG.Log and text ~= lastLog then
        lastLog = text
        print("[Lontong] " .. text)
    end
end

local function loop(label, delay, body)
    task.spawn(function()
        while alive() do
            local ok, err = pcall(body)
            if not ok then note(label .. " error: " .. tostring(err)) end
            task.wait(delay)
        end
    end)
end

-- the window is built first; the game logic below plugs into B once it has loaded
local canFiles = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local B = {
    isRecording = function() return false end,
    steps = function() return 0 end,
    savedSteps = function() return 0 end,
    toggleRecord = function() end,
    state = function() return "Loading" end,
    detail = function() return "" end,
    playNow = function() end,
    stop = function() end,
    restartReady = function() return false end,
}
local function currentMacro()
    if CONFIG.MacroName ~= "" then return CONFIG.MacroName end
    return "Default"
end
note("loading game data...")

-- settings are remembered between sessions
local SETTINGS_FILE = CONFIG.Folder .. "/settings.json"
local SAVED_KEYS = { "AutoPlay", "MacroName", "PlaybackMode", "AutoReplay", "ReplayMin", "ReplayMax", "AutoSpeed", "Speed", "AutoSkip", "AutoExecute", "FPSBoost", "AntiAFK", "AntiIdle", "GameId", "SellClickCheck", "Webhook", "WebhookURL", "WebhookEvery" }
local function ensureFolder()
    pcall(function() if type(makefolder) == "function" and not isfolder(CONFIG.Folder) then makefolder(CONFIG.Folder) end end)
end
local function saveSettings()
    if not canFiles then return end
    pcall(function()
        ensureFolder()
        local data = {}
        for _, k in ipairs(SAVED_KEYS) do data[k] = CONFIG[k] end
        writefile(SETTINGS_FILE, HttpService:JSONEncode(data))
    end)
end
if canFiles and isfile(SETTINGS_FILE) then
    pcall(function()
        local data = HttpService:JSONDecode(readfile(SETTINGS_FILE))
        for _, k in ipairs(SAVED_KEYS) do
            if data[k] ~= nil then CONFIG[k] = data[k] end
        end
    end)
end

if CONFIG.PlaybackMode ~= "Hybrid" and CONFIG.PlaybackMode ~= "Money" then CONFIG.PlaybackMode = "Hybrid" end

-- The auto-execute restart only follows you into the game this hub was first used in.
-- (We remember the game's id the first time the hub runs here.)
if CONFIG.GameId and CONFIG.GameId ~= game.GameId then
    if type(clear_teleport_queue) == "function" then pcall(clear_teleport_queue) end
    return
end
if not CONFIG.GameId then
    CONFIG.GameId = game.GameId
    saveSettings()
end

local function macroFiles()
    local names, seen = {}, {}
    if type(listfiles) == "function" then
        pcall(function()
            for _, path in ipairs(listfiles(CONFIG.Folder)) do
                local n = tostring(path):match("([^/\\]+)%.json$")
                if n and n ~= "settings" and not seen[n] then seen[n] = true table.insert(names, n) end
            end
        end)
    end
    if not seen[currentMacro()] then table.insert(names, currentMacro()) end
    table.sort(names)
    return names
end

if CONFIG.Window then
    local parent
    pcall(function() if type(gethui) == "function" then parent = gethui() end end)
    if not parent then pcall(function() parent = game:GetService("CoreGui") end) end
    if not parent then parent = player:WaitForChild("PlayerGui") end
    local old = parent:FindFirstChild("LontongHub")
    if old then old:Destroy() end

    local C = {
        bg = Color3.fromRGB(22, 22, 26), side = Color3.fromRGB(26, 26, 31), card = Color3.fromRGB(34, 34, 40),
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
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "LontongHub", false, 900
    gui.Parent = parent

    local win = Instance.new("Frame")
    win.Size = UDim2.fromOffset(580, 400)
    win.Position = UDim2.new(0.5, -290, 0.5, -200)
    win.BackgroundColor3 = C.bg
    win.BackgroundTransparency = 0.04
    win.BorderSizePixel = 0
    win.Active = true
    win.ClipsDescendants = false
    win.Parent = gui
    round(win, 12)

    -- title bar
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

    local function barButton(text, x, fn)
        local b = Instance.new("TextButton")
        b.Size, b.Position = UDim2.fromOffset(28, 28), UDim2.new(1, x, 0, 12)
        b.BackgroundTransparency = 1
        b.Text, b.TextColor3, b.TextSize, b.Font = text, C.dim, 16, Enum.Font.GothamBold
        b.Parent = bar
        b.MouseButton1Click:Connect(fn)
    end
    barButton("-", -70, function()
        body.Visible = not body.Visible
        win.Size = body.Visible and UDim2.fromOffset(580, 400) or UDim2.fromOffset(580, 52)
    end)
    barButton("x", -36, function() gui:Destroy() end)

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
        listFrame.Size = UDim2.fromOffset(math.max(asz.X, 120), h)
        overlay.Visible = true
    end

    -- sidebar + pages
    local side = Instance.new("Frame")
    side.Size = UDim2.new(0, 150, 1, -12)
    side.Position = UDim2.fromOffset(8, 0)
    side.BackgroundTransparency = 1
    side.Parent = body
    local sl = Instance.new("UIListLayout")
    sl.Padding = UDim.new(0, 4)
    sl.Parent = side

    local pages, tabButtons = {}, {}
    local function showTab(name)
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, b in pairs(tabButtons) do
            b.BackgroundTransparency = (n == name) and 0 or 1
            b.TextColor3 = (n == name) and C.text or C.dim
        end
    end
    local function addTab(name)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 34)
        b.BackgroundColor3 = C.sel
        b.BackgroundTransparency = 1
        b.Text, b.TextSize, b.Font = "   " .. name, 14, Enum.Font.GothamMedium
        b.TextColor3 = C.dim
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.BorderSizePixel = 0
        b.Parent = side
        round(b, 8)
        tabButtons[name] = b
        local page = Instance.new("ScrollingFrame")
        page.Position, page.Size = UDim2.fromOffset(166, 0), UDim2.new(1, -176, 1, -12)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.CanvasSize = UDim2.new()
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = body
        local l = Instance.new("UIListLayout")
        l.Padding = UDim.new(0, 8)
        l.Parent = page
        pad(page, 0, 0, 8, 6)
        pages[name] = page
        b.MouseButton1Click:Connect(function() showTab(name) end)
        return page
    end

    -- building blocks (same look as the hub this is modelled on)
    local function section(page, text)
        local l = label(page, text, 20, C.text, Enum.Font.GothamBold)
        l.Size = UDim2.new(1, 0, 0, 30)
    end
    local function card(page)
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
        local n = #cardF:GetChildren() - 1
        if n > 0 then
            local d = Instance.new("Frame")
            d.Size = UDim2.new(1, -24, 0, 1)
            d.Position = UDim2.fromOffset(12, 0)
            d.BackgroundColor3 = C.line
            d.BorderSizePixel = 0
            d.LayoutOrder = order * 2 - 1
            d.Parent = cardF
        end
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, (desc and desc ~= "") and 58 or 44)
        f.BackgroundTransparency = 1
        f.LayoutOrder = order * 2
        f.Parent = cardF
        local tl = label(f, title, 14, C.text, Enum.Font.GothamMedium)
        tl.Position, tl.Size = UDim2.fromOffset(14, (desc and desc ~= "") and 8 or 0), UDim2.new(0.58, -14, 0, (desc and desc ~= "") and 20 or 44)
        tl.TextWrapped = false
        tl.TextYAlignment = Enum.TextYAlignment.Center
        local dl
        if desc and desc ~= "" then
            dl = label(f, desc, 12, C.dim)
            dl.Position, dl.Size = UDim2.fromOffset(14, 28), UDim2.new(0.58, -14, 0, 26)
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
    local function configToggle(cardF, title, desc, key)
        toggle(cardF, title, desc, function() return CONFIG[key] end, function(v) CONFIG[key] = v saveSettings() end)
    end
    local function field(f, width)
        local box = Instance.new("TextBox")
        box.Size, box.Position = UDim2.fromOffset(width or 150, 28), UDim2.new(1, -(width or 150) - 14, 0.5, -14)
        box.BackgroundColor3 = C.field
        box.TextColor3, box.PlaceholderColor3 = C.text, C.dim
        box.Font, box.TextSize = Enum.Font.Gotham, 13
        box.ClearTextOnFocus = false
        box.BorderSizePixel = 0
        box.Parent = f
        round(box, 8)
        return box
    end
    local function input(cardF, title, desc, placeholder, get, set)
        local f = row(cardF, title, desc)
        local box = field(f)
        box.PlaceholderText = placeholder or ""
        box.Text = get()
        box.FocusLost:Connect(function() set(box.Text) box.Text = get() end)
        return box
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
        local function list() return type(options) == "function" and options() or options end
        local function paint()
            local cur = get()
            b.Text = tostring(cur)
            for _, o in ipairs(list()) do if o.value == cur then b.Text = o.label end end
        end
        b.MouseButton1Click:Connect(function()
            openList(b, list(), get(), function(v) set(v) paint() end)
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
    -- a row whose title and description are filled in live
    local function liveRow(cardF, getTitle, getDesc)
        local f, tl, dl = row(cardF, "-", getDesc and "-" or nil)
        tl.Size = UDim2.new(1, -28, 0, getDesc and 20 or 44)
        if dl then dl.Size = UDim2.new(1, -28, 0, 26) end
        loop("liveRow", 0.5, function()
            tl.Text = getTitle()
            if dl then dl.Text = getDesc() end
        end)
    end

    local function numList(n, prefix)
        local out = {}
        for i = 1, n do table.insert(out, { label = prefix .. i, value = i }) end
        return out
    end


    ---------------- Macros
    local macros = addTab("Macros")
    section(macros, "Macro")
    local c = card(macros)
    liveRow(c, function() return "State: " .. B.state() end, function() return B.detail() end)
    liveRow(c, function()
        local n = B.isRecording() and B.steps() or B.savedSteps()
        return "Recorded steps: " .. n
    end, function() return "Macro: " .. currentMacro() end)
    local newName = ""
    input(c, "Create Macro", nil, "Macro name", function() return newName end, function(v) newName = v end)
    actionRow(c, "Create New Macro", nil, "Create", function(b)
        local name = newName:match("^%s*(.-)%s*$")
        name = name:gsub("[^%w%s_%-]", "")
        if name == "" then b.Text = "Enter a name" task.delay(1.5, function() b.Text = "Create" end) return end
        CONFIG.MacroName = name
        if canFiles then
            ensureFolder()
            pcall(writefile, CONFIG.Folder .. "/" .. name .. ".json", HttpService:JSONEncode({ name = name, actions = {} }))
        end
        newName = ""
        saveSettings()
        b.Text = "Created"
        task.delay(1.5, function() b.Text = "Create" end)
    end)
    dropdown(c, "Select Macro", nil, function()
        local out = {}
        for _, n in ipairs(macroFiles()) do table.insert(out, { label = n, value = n }) end
        return out
    end, currentMacro, function(v) CONFIG.MacroName = v saveSettings() end)
    actionRow(c, "Delete Selected Macro", nil, "Delete", function(b)
        if type(delfile) == "function" and canFiles and isfile(CONFIG.Folder .. "/" .. currentMacro() .. ".json") then
            pcall(delfile, CONFIG.Folder .. "/" .. currentMacro() .. ".json")
        end
        CONFIG.MacroName = ""
        saveSettings()
    end)
    dropdown(c, "Playback Mode", "Hybrid waits for the recorded time, then for the cash. Money only waits for the cash.",
        { { label = "Hybrid", value = "Hybrid" }, { label = "Money", value = "Money" } },
        function() return CONFIG.PlaybackMode end, function(v) CONFIG.PlaybackMode = v saveSettings() end)
    toggle(c, "Record", "Start it at the beginning of a match.", function() return B.isRecording() end,
        function(v) if v ~= B.isRecording() then B.toggleRecord() end end)
    configToggle(c, "Auto Playback Every Match", nil, "AutoPlay")
    configToggle(c, "Only Record Sells I Click", "Off records every sell. On ignores sells that did not come from a click on the Sell button.", "SellClickCheck")
    actionRow(c, "Play Macro Now", "Starts the selected macro in the current match.", "Play", function() B.playNow() end)
    actionRow(c, "Stop Macro", nil, "Stop", function() B.stop() end)

    ---------------- Macro sharing
    section(macros, "Share Macros")
    c = card(macros)

    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local B64LOOK = {}
    for i = 1, 64 do B64LOOK[B64:byte(i)] = i - 1 end
    local function b64encode(data)
        local out = {}
        for i = 1, #data, 3 do
            local a, b, c3 = data:byte(i, i + 2)
            local n = a * 65536 + (b or 0) * 256 + (c3 or 0)
            local x1, x2, x3, x4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
            out[#out + 1] = B64:sub(x1 + 1, x1 + 1) .. B64:sub(x2 + 1, x2 + 1)
                .. (b and B64:sub(x3 + 1, x3 + 1) or "=") .. (c3 and B64:sub(x4 + 1, x4 + 1) or "=")
        end
        return table.concat(out)
    end
    local function b64decode(text)
        text = (text:gsub("[^%w%+/=]", ""))
        local out = {}
        for i = 1, #text, 4 do
            local a, b, c3, d = text:byte(i, i + 3)
            local n1, n2 = B64LOOK[a], B64LOOK[b or 0]
            if not n1 or not n2 then return nil end
            local n3 = (c3 and c3 ~= 61) and B64LOOK[c3] or nil
            local n4 = (d and d ~= 61) and B64LOOK[d] or nil
            local n = n1 * 262144 + n2 * 4096 + (n3 or 0) * 64 + (n4 or 0)
            out[#out + 1] = string.char(math.floor(n / 65536) % 256)
            if n3 then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
            if n4 then out[#out + 1] = string.char(n % 256) end
        end
        return table.concat(out)
    end

    local KINDS = { Place = true, Upgrade = true, Ability = true, Sell = true, Target = true, Auto = true }
    -- imported data only ever contains numbers, text, true/false and plain tables
    local function plain(v, depth)
        local t = type(v)
        if t == "number" or t == "string" or t == "boolean" then return true end
        if t ~= "table" or depth > 4 then return false end
        for k, x in pairs(v) do
            if type(k) ~= "string" and type(k) ~= "number" then return false end
            if not plain(x, depth + 1) then return false end
        end
        return true
    end
    local function validAction(a)
        if type(a) ~= "table" or not KINDS[a.k] then return false end
        if a.t ~= nil and type(a.t) ~= "number" then return false end
        if a.h ~= nil and type(a.h) ~= "number" then return false end
        if a.k == "Place" then
            if type(a.id) ~= "string" or #a.id > 60 or type(a.pos) ~= "table" then return false end
            for n = 1, 3 do if type(a.pos[n]) ~= "number" then return false end end
            if a.rot ~= nil and type(a.rot) ~= "number" then return false end
            if a.slot ~= nil and type(a.slot) ~= "number" then return false end
        end
        if a.i ~= nil and type(a.i) ~= "number" then return false end
        if a.x ~= nil and not plain(a.x, 0) then return false end
        return true
    end

    -- turns a share code (or plain macro text) into a saved macro; returns ok, name or message, step count
    local function importMacroText(text, fallbackName)
        if not canFiles then return false, "Executor cannot save files" end
        text = tostring(text or ""):match("^%s*(.-)%s*$")
        local json
        local body = text:match("^LONTONG1:(.+)$")
        if body then json = b64decode(body) elseif text:sub(1, 1) == "{" then json = text end
        if not json then return false, "Not a share code" end
        local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
        if not ok or type(data) ~= "table" or type(data.actions) ~= "table" then return false, "Not a macro" end
        local count = #data.actions
        if count == 0 then return false, "Macro is empty" end
        if count > 5000 then return false, "Macro too big" end
        for _, a in ipairs(data.actions) do
            if not validAction(a) then return false, "Unknown action" end
        end
        local name = tostring(data.name or fallbackName or "Imported"):gsub("[^%w%s_%-]", ""):match("^%s*(.-)%s*$")
        if name == "" then name = "Imported" end
        ensureFolder()
        local base, n = name, 2
        while isfile(CONFIG.Folder .. "/" .. name .. ".json") do
            name = base .. " " .. n
            n = n + 1
        end
        local wrote = pcall(writefile, CONFIG.Folder .. "/" .. name .. ".json", HttpService:JSONEncode({ name = name, actions = data.actions }))
        if not wrote then return false, "Could not save" end
        CONFIG.MacroName = name
        saveSettings()
        return true, name, count
    end

    local function flash(b, text, back)
        b.Text = text
        task.delay(2, function() b.Text = back end)
    end
    local function importResult(b, back, ok, a, count)
        flash(b, ok and ("Imported " .. count) or tostring(a), back)
        if ok then note("imported macro '" .. a .. "' (" .. count .. " steps)") end
    end

    actionRow(c, "Copy Share Code", "Copies the selected macro as one text code you can send to anyone.", "Copy", function(b)
        local path = CONFIG.Folder .. "/" .. currentMacro() .. ".json"
        if not canFiles or not isfile(path) then flash(b, "No macro", "Copy") return end
        local ok, text = pcall(readfile, path)
        if not ok or text == "" then flash(b, "Failed", "Copy") return end
        local code = "LONTONG1:" .. b64encode(text)
        if type(setclipboard) == "function" then
            pcall(setclipboard, code)
            flash(b, "Copied", "Copy")
        else
            pcall(writefile, CONFIG.Folder .. "/share_code.txt", code)
            flash(b, "Saved file", "Copy")
        end
        note("share code made (" .. #code .. " characters)")
    end)
    actionRow(c, "Save Share Code To File", "Writes the code to " .. CONFIG.Folder .. "/share_code.txt (for very long macros).", "Save", function(b)
        local path = CONFIG.Folder .. "/" .. currentMacro() .. ".json"
        if not canFiles or not isfile(path) then flash(b, "No macro", "Save") return end
        local ok, text = pcall(readfile, path)
        if ok and pcall(writefile, CONFIG.Folder .. "/share_code.txt", "LONTONG1:" .. b64encode(text)) then
            flash(b, "Saved", "Save")
        else
            flash(b, "Failed", "Save")
        end
    end)

    local pasted = ""
    input(c, "Import Share Code", "Paste a code here, then press Import.", "Paste code", function() return pasted end, function(v) pasted = v end)
    actionRow(c, "Import From Pasted Code", nil, "Import", function(b)
        local ok, a, count = importMacroText(pasted)
        if ok then pasted = "" end
        importResult(b, "Import", ok, a, count)
    end)
    actionRow(c, "Import From File", "Put a share code in " .. CONFIG.Folder .. "/import.txt, then press Import.", "Import", function(b)
        local path = CONFIG.Folder .. "/import.txt"
        if not canFiles or not isfile(path) then flash(b, "No import.txt", "Import") return end
        local okRead, body = pcall(readfile, path)
        if not okRead then flash(b, "Read failed", "Import") return end
        local ok, a, count = importMacroText(body)
        importResult(b, "Import", ok, a, count)
    end)

    ---------------- Match
    local match = addTab("Match")
    section(match, "Match")
    c = card(match)
    configToggle(c, "Auto Replay", "Votes Replay on the game over screen.", "AutoReplay")
    local delays = {}
    for _, n in ipairs({ 1, 3, 5, 8, 10, 15, 20, 30, 45, 60, 90, 120 }) do delays[#delays + 1] = { label = n .. " s", value = n } end
    dropdown(c, "Replay Delay Min", "The shortest wait before pressing Replay. Each match picks a random time between min and max.", delays,
        function() return CONFIG.ReplayMin end,
        function(v) CONFIG.ReplayMin = v if CONFIG.ReplayMax < v then CONFIG.ReplayMax = v end saveSettings() end)
    dropdown(c, "Replay Delay Max", "The longest wait before pressing Replay. If it is below the min, the min is used.", delays,
        function() return CONFIG.ReplayMax end,
        function(v) CONFIG.ReplayMax = v if CONFIG.ReplayMin > v then CONFIG.ReplayMin = v end saveSettings() end)
    configToggle(c, "Auto Set Speed", "Keeps the game speed on the value below.", "AutoSpeed")
    dropdown(c, "Speed", "2x needs the in-game unlock; without it the hub uses 1.5x.",
        { { label = "1x", value = 1 }, { label = "1.5x", value = 1.5 }, { label = "2x", value = 2 } },
        function() return CONFIG.Speed end, function(v) CONFIG.Speed = v saveSettings() end)
    configToggle(c, "Auto Toggle Auto Skip", "Switches the game's Auto Skip button on.", "AutoSkip")

    ---------------- Misc
    local misc = addTab("Misc")
    section(misc, "Automation")
    c = card(misc)
    toggle(c, "Auto Execute", "Automatically reload the hub after teleporting.", function() return CONFIG.AutoExecute end,
        function(v)
            CONFIG.AutoExecute = v
            saveSettings()
            if not v and type(clear_teleport_queue) == "function" then pcall(clear_teleport_queue) end
        end)
    liveRow(c, function() return "Auto execute file: " .. (B.restartReady() and "found" or "missing") end,
        function() return B.restartReady() and (CONFIG.LoaderURL ~= "" and "Reloads from the hosted link" or CONFIG.ScriptFile) or ("Save this script as " .. CONFIG.ScriptFile .. " in your workspace") end)
    section(misc, "Performance")
    c = card(misc)
    configToggle(c, "FPS Boost", "Removes effects, textures and shadows. Applies the next time the hub loads.", "FPSBoost")
    section(misc, "Anti-AFK")
    c = card(misc)
    configToggle(c, "Anti-AFK", "Stops Roblox kicking you after 20 minutes idle. No clicking or jumping.", "AntiAFK")
    configToggle(c, "Anti-Idle", "Mouse move, corner click and jump every 60 s, for the game's own AFK check.", "AntiIdle")
    liveRow(c, function() return CONFIG.AntiIdle and "Anti-Idle: ON" or "Anti-Idle: OFF" end, function()
        if not CONFIG.AntiIdle then return "Switched off" end
        if not env.LONTONG_IDLE_AT then return "First input within a few seconds" end
        return string.format("Inputs sent: %d (last %d s ago)", env.LONTONG_IDLE_COUNT or 0, math.floor(os.clock() - env.LONTONG_IDLE_AT))
    end)
    local function stats()
        local fc = env.FarmCore
        if not fc then return nil end
        local ok, time, games, rejoins = pcall(fc.Stats)
        if not ok then return nil end
        return time, games, rejoins
    end
    liveRow(c, function()
        local time = stats()
        if not time then return "Farming time: --" end
        local s = math.floor(time)
        return string.format("Farming time: %02d:%02d:%02d", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
    end, function()
        local time, games, rejoins = stats()
        if not time then return "FarmCore is still loading" end
        local avg = games > 0 and string.format("%d min", math.floor(time / games / 60)) or "--"
        return "Games: " .. games .. " (avg " .. avg .. ") | Rejoins: " .. rejoins
    end)
    local armedAt = 0
    actionRow(c, "Reset Session", "Click twice to confirm.", "Reset", function(b)
        if os.clock() - armedAt < 3 then
            armedAt = 0
            if env.FarmCore then env.FarmCore.Reset() end
            b.Text = "Reset"
        else
            armedAt = os.clock()
            b.Text = "Click again"
            task.delay(3, function() if os.clock() - armedAt >= 3 then b.Text = "Reset" end end)
        end
    end)
    section(misc, "Discord Webhook")
    c = card(misc)
    configToggle(c, "Webhook", "Sends match results and session reports to YOUR Discord webhook. Nothing is sent anywhere else.", "Webhook")
    input(c, "Webhook Link", "Paste your own Discord webhook link. It is saved only on this device.", "https://discord.com/api/webhooks/...", function() return CONFIG.WebhookURL end, function(v) CONFIG.WebhookURL = v:gsub("%s", "") saveSettings() end)
    local every = {}
    for _, n in ipairs({ 0, 10, 30, 60, 120 }) do every[#every + 1] = { label = n == 0 and "Off" or (n .. " min"), value = n } end
    dropdown(c, "Session Report Every", "How often a session report is sent. Off = only a message after each match.", every,
        function() return CONFIG.WebhookEvery end,
        function(v) CONFIG.WebhookEvery = v saveSettings() end)
    actionRow(c, "Send Test Message", "Checks that the link works.", "Send", function(b)
        local ok = B.webhookTest()
        flash(b, ok and "Sent" or "Failed", "Send")
    end)
    section(misc, "Debug")
    c = card(misc)
    liveRow(c, function() return "Last events" end, function()
        return logLines[#logLines - 1] and (logLines[#logLines - 1] .. "  |  " .. logLines[#logLines]) or (logLines[#logLines] or "")
    end)
    actionRow(c, "Copy Debug Log", "Copies the recent log to your clipboard.", "Copy", function(b)
        local text = table.concat(logLines, "\n")
        if type(setclipboard) == "function" then pcall(setclipboard, text) end
        if canFiles then ensureFolder() pcall(writefile, CONFIG.Folder .. "/debug_log.txt", text) end
        b.Text = "Copied"
        task.delay(1.5, function() b.Text = "Copy" end)
    end)

    ---------------- Info
    local infoPage = addTab("Info")
    section(infoPage, "How to use")
    c = card(infoPage)
    liveRow(c, function() return "1. Create a macro" end, function() return "Macros tab: type a name, press Create." end)
    liveRow(c, function() return "2. Record" end, function() return "Record on at match start, play normally, turn it off." end)
    liveRow(c, function() return "3. Play" end, function() return "Turn on Auto Playback Every Match, or press Play Macro Now." end)
    liveRow(c, function() return "Note" end, function() return "Untested software. Macros and executors can get an account banned." end)

    showTab("Macros")
    loop("windowAlive", 1, function() if not gui.Parent then env.LONTONG_RUN = -1 end end)
end

-------------------------------------------------- FARM CORE (anti-AFK, farming time + games counter, optimizer)
task.spawn(function()
 local okFarm, errFarm = pcall(function()
local FARM = {
    -- anti-AFK
    AntiAFK      = CONFIG.AntiAFK ~= false,
    NudgeEvery   = 600,        -- seconds between scheduled nudges (Roblox kicks at 20 min)

    -- session tracker
    Session      = true,
    ResumeWithin = 30 * 60,    -- rejoin within this many seconds and the session continues
    HUD          = false,      -- stats are in the window (Misc tab)       -- small stats box in the corner

    -- auto optimizer
    Optimize     = CONFIG.FPSBoost ~= false,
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

    -- scripts to start again automatically after a teleport or rejoin
    -- (only files that exist in your executor's workspace folder are used)
    ReloadFiles  = {},   -- this script restarts itself already

    Log          = true,
}

-- How a finished game is detected (STD: the game over menu appears).
-- For another game, change this function. It must return true while the game is over.
local function gameIsOver(player)
    local playerGui = player:FindFirstChild("PlayerGui")
    local menu = playerGui and playerGui:FindFirstChild("GameOverMenu")
    return menu ~= nil and menu:FindFirstChild("Main") ~= nil
end

-------------------------------------------------- START UP

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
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
env.LONTONG_FARM_RUN = (env.LONTONG_FARM_RUN or 0) + 1
local myRun = env.LONTONG_FARM_RUN
local function alive() return env.LONTONG_FARM_RUN == myRun end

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

-------------------------------------------------- start again after a rejoin

if type(queue_on_teleport) == "function" and type(isfile) == "function" then
    local lines = {}
    for _, file in ipairs(FARM.ReloadFiles) do
        if isfile(file) then
            table.insert(lines, 'loadstring(readfile("' .. file .. '"))()')
        end
    end
    if #lines > 0 then pcall(queue_on_teleport, table.concat(lines, "\n")) end
end

-------------------------------------------------- session tracker

local FILE = "farm_session_" .. player.UserId .. ".json"
local canSave = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

local session = { elapsed = 0, games = 0, rejoins = 0, started = os.time() }
local loadedAt = os.clock()
local nudges = 0

local function farmingTime() return session.elapsed + (os.clock() - loadedAt) end

local function save()
    if not (FARM.Session and canSave) then return end
    pcall(writefile, FILE, HttpService:JSONEncode({
        elapsed = farmingTime(), games = session.games, rejoins = session.rejoins,
        started = session.started, lastSeen = os.time(),
    }))
end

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
        end
        wasOver = over
    end)
end

-- Other scripts can use these
env.FarmCore = {
    GameDone = function() session.games = session.games + 1 save() end,
    Stats = function() return farmingTime(), session.games, session.rejoins end,
    Reset = function()
        session.elapsed, session.games, session.rejoins, session.started = 0, 0, 0, os.time()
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

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromOffset(210, 84)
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

    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.fromOffset(70, 18)
    resetBtn.Position = UDim2.new(1, -76, 1, -22)
    resetBtn.BackgroundColor3 = Color3.fromRGB(70, 40, 40)
    resetBtn.TextColor3 = Color3.new(1, 1, 1)
    resetBtn.Font = Enum.Font.Code
    resetBtn.TextSize = 12
    resetBtn.Text = "Reset session"
    resetBtn.BorderSizePixel = 0
    resetBtn.Parent = label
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

    loop("Stats box", 1, function()
        local time, games = farmingTime(), session.games
        local average = games > 0 and (hms(time / games):sub(4)) or "--:--"
        label.Text = string.format(" Farming  %s\n Games    %d  (avg %s)\n Rejoins  %d  Nudges %d",
            hms(time), games, average, session.rejoins, nudges)
        if not alive() then gui:Destroy() end
    end)
end

-------------------------------------------------- anti-AFK

do
    local ok, VirtualUser = pcall(game.GetService, game, "VirtualUser")
    if not ok then VirtualUser = nil end
    local lastNudge = os.clock()

    local function nudge(reason)
        if CONFIG.AntiAFK == false then return end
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

    -- anti-idle input: a mouse move, a click in an empty corner and a jump every minute, so the game's
    -- own idle check (and Roblox's 20 minute idle kick) never triggers. VirtualUser above only resets Roblox's warning.
    do
        local UserInputService = game:GetService("UserInputService")
        local VIM
        pcall(function() VIM = game:GetService("VirtualInputManager") end)
        local lastInput = os.clock()

        local function sendInput()
            local sent = false
            if VIM then
                sent = pcall(function()
                    local pos = UserInputService:GetMouseLocation()
                    VIM:SendMouseMoveEvent(pos.X + 2, pos.Y, game)
                    VIM:SendMouseMoveEvent(pos.X, pos.Y, game)
                    -- click in the bottom right corner, where there is no button
                    local cam = workspace.CurrentCamera
                    local x, y = 2, 2
                    if cam then x, y = cam.ViewportSize.X - 2, cam.ViewportSize.Y - 2 end
                    VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
                    task.wait(0.05)
                    VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
                    VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                    task.wait(0.1)
                    VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                end)
            end
            if not sent and type(mousemoverel) == "function" then
                sent = pcall(function() mousemoverel(3, 0) mousemoverel(-3, 0) end)
            end
            pcall(function()
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid then humanoid.Jump = true sent = true end
            end)
            return sent
        end

        loop("Anti-idle input", 5, function()
            if CONFIG.AntiIdle == false then lastInput = -1000 return end   -- switched off: send right away when turned back on
            if os.clock() - lastInput >= 60 then
                lastInput = os.clock()
                if sendInput() then
                    nudges = nudges + 1
                    env.LONTONG_IDLE_COUNT = (env.LONTONG_IDLE_COUNT or 0) + 1
                    env.LONTONG_IDLE_AT = os.clock()
                    note("Anti-idle input sent (#" .. nudges .. ")")
                end
            end
        end)
    end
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

 end)
 if not okFarm then note("FarmCore error: " .. tostring(errFarm)) end
end)

-------------------------------------------------- GAME LOGIC (starts after the window is up)
task.spawn(function()
 local okMain, errMain = pcall(function()
-------------------------------------------------- start again after a teleport

local function queueRestart()
    if type(queue_on_teleport) ~= "function" then return end
    if not CONFIG.AutoExecute then return end
    -- the queued code reads the saved settings again after the teleport, so switching Auto Execute off
    -- really stops the restart, and it only runs in the game this hub was first used in
    local check = 'local ok, d = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("'
        .. CONFIG.Folder .. '/settings.json")) end) if ok and type(d) == "table" and (d.AutoExecute == false or (d.GameId and d.GameId ~= game.GameId)) then return end '
    if type(clear_teleport_queue) == "function" then pcall(clear_teleport_queue) end
    if CONFIG.LoaderURL ~= "" then
        pcall(queue_on_teleport, check .. 'loadstring(game:HttpGet("' .. CONFIG.LoaderURL .. '"))()')
        return
    end
    if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(CONFIG.ScriptFile) then return end
    pcall(queue_on_teleport, check .. 'loadstring(readfile("' .. CONFIG.ScriptFile .. '"))()')
end
queueRestart()
player.OnTeleport:Connect(function() if alive() then queueRestart() end end)
B.restartReady = function()
    return CONFIG.LoaderURL ~= "" or (type(isfile) == "function" and isfile(CONFIG.ScriptFile))
end

-------------------------------------------------- game objects (Knit UnitService remotes)

local function findUnitRemotes()
    local packages = RS:WaitForChild("Packages", 30)
    local index = packages and packages:WaitForChild("_Index", 30)
    if not index then return nil end
    for _ = 1, 60 do
        for _, pkg in ipairs(index:GetChildren()) do
            local knit = pkg:FindFirstChild("knit")
            local services = knit and knit:FindFirstChild("Services")
            local unit = services and services:FindFirstChild("UnitService")
            local rf = unit and unit:FindFirstChild("RF")
            if rf then return rf end
        end
        task.wait(0.5)
    end
    return nil
end

local rfFolder = findUnitRemotes()
if not rfFolder then
    note("this place has no UnitService (are you in the lobby?). The hub will wait.")
    repeat task.wait(2) rfFolder = findUnitRemotes() until rfFolder or not alive()
end
if not rfFolder then return end

local RF, tracked = {}, {}
for _, name in ipairs({ "PlaceUnit", "UpgradeUnit", "UseAbility", "DeleteUnit", "ChangeTargetMode" }) do
    local r = rfFolder:FindFirstChild(name)
    RF[name] = r
    if r then tracked[r] = name end
end
note("found remotes: " .. (RF.PlaceUnit and "PlaceUnit " or "") .. (RF.UpgradeUnit and "UpgradeUnit " or "")
    .. (RF.UseAbility and "UseAbility " or "") .. (RF.DeleteUnit and "DeleteUnit " or "") .. (RF.ChangeTargetMode and "ChangeTargetMode" or ""))

local function money() return tonumber(player:GetAttribute("Money")) or 0 end
local function unitsFolder()
    local rendered = workspace:FindFirstChild("Rendered")
    return rendered and rendered:FindFirstChild("Units")
end
local function unitSet()
    local set, folder = {}, unitsFolder()
    if folder then
        for _, m in ipairs(folder:GetChildren()) do
            local id = tonumber(m.Name)
            if id then set[id] = true end
        end
    end
    return set
end
local function getPath(root, ...)
    local node = root
    for _, name in ipairs({ ... }) do
        node = node and node:FindFirstChild(name)
    end
    return node
end
local function hasPath(root, ...) return getPath(root, ...) ~= nil end


-- how the game's screens show a match: the gameplay menu is on while playing, the game over menu is filled in only at the end
local function screenOn(gui)
    return gui ~= nil and gui:IsA("ScreenGui") and gui.Enabled ~= false
end
local function gameOverUp()
    local pg = player:FindFirstChild("PlayerGui")
    local menu = pg and pg:FindFirstChild("GameOverMenu")
    local main = menu and menu:FindFirstChild("Main")
    local frame = main and (main:FindFirstChild("GameOver") or main:FindFirstChild("Frame"))   -- the game over window (new UI: GameOverMenu.Main.GameOver, old: Main.Frame)
    if not frame or not screenOn(menu) then return false end
    local item = frame
    while item and item ~= menu do
        if item:IsA("GuiObject") and not item.Visible then return false end
        item = item.Parent
    end
    return true
end
local function gameplayUp()
    local pg = player:FindFirstChild("PlayerGui")
    local menu = pg and pg:FindFirstChild("MainGameplayMenu")
    return screenOn(menu) and menu:FindFirstChild("Main") ~= nil
end

-- units that just appeared (so a placement can be matched to the unit it created)
local fresh = {}
local freshHooked = false
local function hookFresh()
    local folder = unitsFolder()
    if not folder or freshHooked then return end
    freshHooked = true
    folder.ChildAdded:Connect(function(m)
        local id = tonumber(m.Name)
        if id then table.insert(fresh, { id = id, at = os.clock() }) end
        while #fresh > 40 do table.remove(fresh, 1) end
    end)
end

-------------------------------------------------- match state

local matchActive = false
local gclock = 0          -- seconds of game time since the match started (follows the game speed)
local token = 0           -- changes every match, so old playback loops stop
local handleOf, uidOf, deadH = {}, {}, {}   -- live unit id <-> handle in the macro
local nextHandle = 1
local autoSet = {}        -- units with the Unit Manager auto-upgrade switched on
local recording, playing = false, false
local macro = { actions = {} }

local heartbeat
heartbeat = RunService.Heartbeat:Connect(function(dt)
    if not alive() then heartbeat:Disconnect() return end
    if matchActive then gclock = gclock + dt * (tonumber(workspace:GetAttribute("GameSpeed")) or 1) end
end)

-------------------------------------------------- macro storage

local function macroPath() return CONFIG.Folder .. "/" .. currentMacro() .. ".json" end

local function saveMacro()
    if not canFiles then note("this executor cannot save files") return end
    ensureFolder()
    local ok, err = pcall(writefile, macroPath(), HttpService:JSONEncode({ name = currentMacro(), actions = macro.actions }))
    note(ok and ("saved " .. #macro.actions .. " steps to " .. macroPath()) or ("save failed: " .. tostring(err)))
end

local function loadMacro()
    if not canFiles or not isfile(macroPath()) then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(macroPath())) end)
    if ok and type(data) == "table" and type(data.actions) == "table" then return data.actions end
    return nil
end

-------------------------------------------------- plain-data copies of call arguments (for saving and playing back)

-- unit ids inside arguments are swapped for macro handles, and back again on playback
local function ser(v)
    local t = typeof(v)
    if t == "number" or t == "string" or t == "boolean" then return v end
    if t == "Vector3" then return { v3 = { v.X, v.Y, v.Z } } end
    if t == "table" then
        local out = {}
        for k, x in pairs(v) do
            if k == "uid" and type(x) == "number" then
                out.uidH = handleOf[x]
            elseif type(k) == "string" or type(k) == "number" then
                out[k] = ser(x)
            end
        end
        return out
    end
    return nil
end
local function deser(v)
    if type(v) ~= "table" then return v end
    if v.v3 then return Vector3.new(v.v3[1], v.v3[2], v.v3[3]) end
    local out = {}
    for k, x in pairs(v) do
        if k == "uidH" then out.uid = uidOf[x] else out[k] = deser(x) end
    end
    return out
end

-------------------------------------------------- recorder (only steps the server accepted are kept)

local function addAction(a)
    a.t = math.floor(gclock * 10) / 10
    table.insert(macro.actions, a)
    return a
end

-- A sell only counts when you really pressed the Sell button on screen. The click is checked two ways:
-- when the click happens, and again when the sell call arrives (the mouse is still on the button then).
-- Positions are tried with and without the top bar offset, since executors differ on that.
local lastSellClick = -1000
local GuiService = game:GetService("GuiService")

local function objectsAt(x, y)
    local pg = player:FindFirstChild("PlayerGui")
    local found = {}
    if not pg then return found, pg end
    local inset = 0
    pcall(function() inset = GuiService:GetGuiInset().Y end)
    for _, yy in ipairs({ y, y - inset, y + inset }) do
        local ok, list = pcall(function() return pg:GetGuiObjectsAtPosition(x, yy) end)
        if ok and type(list) == "table" then
            for _, obj in ipairs(list) do table.insert(found, obj) end
        end
    end
    return found, pg
end

local function sellUnder(x, y)
    local list, pg = objectsAt(x, y)
    for _, obj in ipairs(list) do
        local node = obj
        while node and node ~= pg do
            if node.Name == "Sell" then return true end
            node = node.Parent
        end
    end
    return false, list
end

local function mouseOverSell()
    local ok, pos = pcall(function() return UIS:GetMouseLocation() end)
    if not ok or not pos then return false end
    local over, list = sellUnder(pos.X, pos.Y)
    if over then return true end
    local names = {}
    for i, obj in ipairs(list or {}) do if i <= 4 then names[#names + 1] = obj.Name end end
    return false, table.concat(names, ",")
end

pcall(function()
    local conn
    conn = UIS.InputBegan:Connect(function(input)
        if not alive() then conn:Disconnect() return end
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then return end
        if sellUnder(input.Position.X, input.Position.Y) or mouseOverSell() then lastSellClick = os.clock() end
    end)
end)

local function onCall(name, args, results)
    if not recording then return end
    local first = results[1]
    if name == "PlaceUnit" then
        local id, info, slot = args[1], args[2], args[3]
        if type(id) ~= "string" or type(info) ~= "table" or typeof(info.Position) ~= "Vector3" then return end
        if not first then note("placement of " .. id .. " was refused, not recorded (money " .. money() .. ")") return end
        local callAt = os.clock() - 0.5
        local uid
        if type(first) == "number" then uid = first
        elseif type(first) == "table" and type(first.UID) == "number" then uid = first.UID end
        if not uid then
            local deadline = os.clock() + 3
            while not uid and os.clock() < deadline do
                for _, f in ipairs(fresh) do
                    if f.at >= callAt and not handleOf[f.id] then uid = f.id break end
                end
                if not uid then task.wait(0.15) end
            end
        end
        if not uid then note("could not tell which unit " .. id .. " became, not recorded") return end
        local h = nextHandle
        nextHandle = nextHandle + 1
        handleOf[uid], uidOf[h] = h, uid
        local p = info.Position
        addAction({ k = "Place", h = h, id = id, pos = { p.X, p.Y, p.Z }, rot = info.Rotation, slot = slot })
        note("recorded place " .. id .. " as unit #" .. h .. " (live id " .. uid .. ")")
        return
    end

    local uid = args[1]
    local h = type(uid) == "number" and handleOf[uid]
    if not h then note(name .. " on a unit that was not placed in this recording, ignored") return end
    if name == "UpgradeUnit" then
        if first ~= false then addAction({ k = "Upgrade", h = h }) end
    elseif name == "UseAbility" then
        -- the game may return nothing on success, so only an explicit false counts as refused
        if first ~= false then
            local a = { k = "Ability", h = h, i = args[2] }
            if args[3] ~= nil then a.x = ser(args[3]) end
            addAction(a)
            note("recorded ability " .. tostring(args[2]) .. " of unit #" .. h)
        else
            note("ability was refused (cooldown?), not recorded")
        end
    elseif name == "DeleteUnit" then
        local overNow, under = mouseOverSell()   -- checked right away, before the Sell panel closes
        -- the sell remote may return nothing on success, so also check that the unit is really gone
        local gone = false
        local deadline = os.clock() + 1.5
        while os.clock() < deadline do
            if not unitSet()[uid] then gone = true break end
            task.wait(0.1)
        end
        local clicked = os.clock() - lastSellClick <= 4 or overNow
        if CONFIG.SellClickCheck and not clicked then
            note("DeleteUnit on unit #" .. h .. " without a click on the Sell button, ignored (under the mouse: " .. tostring(under) .. ")")
        elseif first == true or (first ~= false and gone) or gone then
            addAction({ k = "Sell", h = h })
            handleOf[uid] = nil
            note("recorded sell of unit #" .. h .. (clicked and " (Sell button click seen)" or " (no Sell button click seen, under the mouse: " .. tostring(under) .. ")"))
        else
            note("sell of unit #" .. h .. " did not remove the unit, not recorded")
        end
    elseif name == "ChangeTargetMode" then
        local rest = {}
        for i = 2, args.n do rest[#rest + 1] = ser(args[i]) end
        addAction({ k = "Target", h = h, x = rest })
    end
end

local hooked = false
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local name = tracked[self]
        if name and method == "InvokeServer" and recording and alive() and not checkcaller() then
            local args = table.pack(...)
            if type(setnamecallmethod) == "function" then setnamecallmethod(method) end
            local results = table.pack(old(self, ...))
            -- read everything later, outside this hook (calling game methods in here can overwrite the pending call)
            task.defer(onCall, name, args, results)
            return table.unpack(results, 1, results.n)
        end
        if type(setnamecallmethod) == "function" then setnamecallmethod(method) end
        return old(self, ...)
    end))
    hooked = true
else
    note("recording needs hookmetamethod, which this executor lacks")
end

-- the Unit Manager "Auto" buttons run on the client, so they are recorded from the button itself
local watchedButtons = {}
local function watchAutoButtons()
    local pg = player:FindFirstChild("PlayerGui")
    local ui = pg and pg:FindFirstChild("UnitManagerGui")
    if not ui then return end
    for _, item in ipairs(ui:GetDescendants()) do
        if item.Name == "Auto" and item:IsA("GuiButton") and not watchedButtons[item] then
            local uid = item.Parent and tonumber(item.Parent.Name)
            if uid then
                watchedButtons[item] = true
                item.Activated:Connect(function()
                    if not recording or not alive() then return end
                    task.wait(0.25)
                    local state = item:FindFirstChild("State")
                    local text = state and state:IsA("TextLabel") and state.Text or ""
                    local h = handleOf[uid]
                    if not h then return end
                    local on = text:upper():find("ON", 1, true) ~= nil
                    addAction({ k = "Auto", h = h, on = on })
                    note("recorded auto upgrade " .. (on and "ON" or "OFF") .. " for unit #" .. h)
                end)
            end
        end
    end
end
loop("watch auto buttons", 1, function() if recording then watchAutoButtons() end end)

local function stopRecording()
    if not recording then return end
    recording = false
    saveMacro()
end

local function startRecording()
    if not hooked then note("cannot record: hookmetamethod is missing") return end
    if not matchActive and not (gameplayUp() and not gameOverUp()) then
        note("start recording inside a match (gameplay screen: " .. tostring(gameplayUp()) .. ", game over screen: " .. tostring(gameOverUp()) .. ")")
        return
    end
    macro.actions = {}
    handleOf, uidOf, deadH, nextHandle = {}, {}, {}, 1
    local n = 0
    for _ in pairs(unitSet()) do n = n + 1 end
    if n > 0 then note("warning: " .. n .. " units are already on the map; they will not be part of the macro") end
    -- the macro clock starts at zero when recording starts
    gclock = 0
    recording = true
    note("recording: place and upgrade your units now")
end

-------------------------------------------------- playback

local why = ""
local progress = ""

local function invoke(name, ...)
    local remote = RF[name]
    if not remote then why = name .. " remote not found" return false end
    local args = table.pack(...)
    local ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
    if not ok then why = name .. " error: " .. tostring(res) return false end
    return res
end

local function perform(a)
    why = ""
    if a.k == "Place" then
        local before = unitSet()
        local mark = os.clock()
        local res = invoke("PlaceUnit", a.id, { Position = Vector3.new(a.pos[1], a.pos[2], a.pos[3]), Rotation = a.rot or 0 }, a.slot)
        if res == false then
            if why == "" then why = "PlaceUnit refused for " .. a.id .. " (money " .. money() .. ")" end
            return false
        end
        local uid
        if type(res) == "number" then uid = res
        elseif type(res) == "table" and type(res.UID) == "number" then uid = res.UID end
        if not uid then
            for _ = 1, 15 do
                for u in pairs(unitSet()) do if not before[u] then uid = u break end end
                if uid then break end
                for _, f in ipairs(fresh) do if f.at >= mark - 0.2 then uid = f.id break end end
                if uid then break end
                task.wait(0.2)
            end
        end
        if not uid then why = "PlaceUnit refused for " .. a.id .. " (no new unit appeared, money " .. money() .. ")" return false end
        uidOf[a.h] = uid
        handleOf[uid] = a.h
        return true
    end

    local uid = uidOf[a.h]
    if not uid then why = "unit #" .. tostring(a.h) .. " is not placed yet" return false end
    if a.k == "Upgrade" then
        local res = invoke("UpgradeUnit", uid)
        -- the game may return nothing on success, so only an explicit false counts as refused
        -- (retrying a success would upgrade the unit again and waste money)
        if res == false then why = "upgrade refused (money " .. money() .. ")" end
        return res ~= false
    elseif a.k == "Ability" then
        local res
        if a.x ~= nil then res = invoke("UseAbility", uid, a.i, deser(a.x)) else res = invoke("UseAbility", uid, a.i) end
        if res == false then why = "ability " .. tostring(a.i) .. " not ready" end
        return res ~= false
    elseif a.k == "Sell" then
        local res = invoke("DeleteUnit", uid)
        local gone = false
        if res ~= false then
            local deadline = os.clock() + 1.5
            while os.clock() < deadline do
                if not unitSet()[uid] then gone = true break end
                task.wait(0.1)
            end
        end
        if res == true or gone then uidOf[a.h] = nil autoSet[uid] = nil deadH[a.h] = true return true end
        why = "sell did not remove the unit"
        return false
    elseif a.k == "Target" then
        local rest = {}
        for i, v in ipairs(a.x or {}) do rest[i] = deser(v) end
        local res = invoke("ChangeTargetMode", uid, table.unpack(rest))
        return res ~= false
    elseif a.k == "Auto" then
        autoSet[uid] = a.on and true or nil
        return true
    end
    return true
end

local function runMacro(myToken)
    if recording then note("not playing while recording") return end
    local actions = loadMacro()
    if not actions or #actions == 0 then note("no saved macro called " .. currentMacro() .. " - record one first") return end
    local timed = CONFIG.PlaybackMode ~= "Money"
    note("playing " .. currentMacro() .. " (" .. #actions .. " steps, " .. CONFIG.PlaybackMode .. ")")
    playing = true
    for i, a in ipairs(actions) do
        progress = i .. "/" .. #actions
        if myToken ~= token or not alive() or recording or not matchActive then playing = false return end
        if a.h and deadH[a.h] then
            note("step " .. i .. " skipped: its unit is gone")
        else
            if timed or a.k == "Ability" then
                while myToken == token and alive() and matchActive and gclock < (a.t or 0) do task.wait(0.2) end
            end
            local deadline = os.clock() + CONFIG.RetryTimeout
            local done = false
            why = ""
            while myToken == token and alive() and matchActive and os.clock() < deadline do
                local ok, result = pcall(perform, a)
                if ok and result then done = true break end
                if not ok then why = tostring(result) end
                task.wait(0.5)
            end
            if myToken ~= token or not matchActive then playing = false return end
            if done then
                note("macro step " .. i .. "/" .. #actions .. " " .. a.k)
            else
                note("step " .. i .. "/" .. #actions .. " (" .. a.k .. ") skipped: " .. why)
                if a.k == "Place" and a.h then deadH[a.h] = true end
            end
        end
    end
    playing = false
    if myToken == token then note("macro finished") end
end

-- the game's own Unit Manager auto-upgrade is a client loop; this does the same for units the macro switched on
local backoff = {}
loop("auto upgrade", 0.6, function()
    if not matchActive or recording then return end
    local live = unitSet()
    local lowest
    for uid, on in pairs(autoSet) do
        if on and live[uid] and (not backoff[uid] or os.clock() > backoff[uid]) and (not lowest or uid < lowest) then
            lowest = uid
        end
    end
    if not lowest then return end
    local res = invoke("UpgradeUnit", lowest)
    backoff[lowest] = (not res) and (os.clock() + 1.5) or nil
end)

-------------------------------------------------- Discord webhook (your own link, off by default)

local httpRequest = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
local webhookQueueAt = 0

local function webhookValid(url)
    return type(url) == "string" and (url:find("^https://discord%.com/api/webhooks/") or url:find("^https://discordapp%.com/api/webhooks/")
        or url:find("^https://canary%.discord%.com/api/webhooks/") or url:find("^https://ptb%.discord%.com/api/webhooks/")) ~= nil
end

local function sendWebhook(title, fields, color)
    if not webhookValid(CONFIG.WebhookURL) or not httpRequest then return false, "no valid link or no request function" end
    local wait = webhookQueueAt - os.clock()
    webhookQueueAt = math.max(os.clock(), webhookQueueAt) + 2
    if wait > 0 then task.wait(wait) end
    local body = HttpService:JSONEncode({
        username = "Lontong Hub",
        embeds = { {
            title = title,
            color = color or 5793266,
            fields = fields,
            footer = { text = "Lontong Hub | STD | " .. player.Name },
            timestamp = DateTime.now():ToIsoDate(),
        } },
    })
    local ok, res = pcall(httpRequest, { Url = CONFIG.WebhookURL, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
    local code = ok and type(res) == "table" and (res.StatusCode or res.status_code) or nil
    if ok and code and code >= 200 and code < 300 then return true end
    return false, ok and ("status " .. tostring(code)) or tostring(res)
end

-- numbers the game shows the player (leaderstats + number attributes with money-like names)
local function readCurrencies()
    local out = {}
    local stats = player:FindFirstChild("leaderstats")
    for _, v in ipairs(stats and stats:GetChildren() or {}) do
        if v:IsA("ValueBase") and type(v.Value) == "number" then out[v.Name] = v.Value end
    end
    local okAttr, attrs = pcall(function() return player:GetAttributes() end)
    for k, v in pairs(okAttr and attrs or {}) do
        if type(v) == "number" then
            local n = k:lower()
            if n:find("cash") or n:find("gem") or n:find("coin") or n:find("gold") or n:find("money") or n:find("credit") or n:find("token") then out[k] = v end
        end
    end
    return out
end
local function diffCurrencies(from)
    local lines, now = {}, readCurrencies()
    for name, v in pairs(now) do
        local d = v - (from[name] or v)
        if d ~= 0 then table.insert(lines, string.format("%s: %s%d (now %d)", name, d > 0 and "+" or "", d, v)) end
    end
    table.sort(lines)
    return #lines > 0 and table.concat(lines, "\n") or "no change"
end
local sessionBase, matchBase = readCurrencies(), readCurrencies()
local sessionStart, matchStartedAt = os.clock(), os.clock()

local function endScreenTexts()
    local menu = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("GameOverMenu")
    local out, seen = {}, {}
    for _, item in ipairs(menu and menu:GetDescendants() or {}) do
        if item:IsA("TextLabel") and item.Visible then
            local t = tostring(item.Text or ""):gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if t ~= "" and #t <= 40 and not seen[t] then seen[t] = true table.insert(out, t) end
            if #out >= 18 then break end
        end
    end
    return #out > 0 and table.concat(out, " | ") or "not readable"
end

local function farmStats()
    local fc = env.FarmCore
    if not fc then return nil end
    local ok, time, games, rejoins = pcall(fc.Stats)
    if ok then return time, games, rejoins end
end
local function hmsText(s)
    s = math.floor(s or 0)
    return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
end

local function webhookSessionFields()
    local time, games, rejoins = farmStats()
    return {
        { name = "Farming time", value = hmsText(time or (os.clock() - sessionStart)), inline = true },
        { name = "Games", value = tostring(games or "--"), inline = true },
        { name = "Rejoins", value = tostring(rejoins or "--"), inline = true },
        { name = "Currency this session", value = diffCurrencies(sessionBase), inline = false },
    }
end

B.webhookMatchStarted = function()
    matchBase, matchStartedAt = readCurrencies(), os.clock()
end
B.webhookMatchEnded = function(wasOver)
    if not CONFIG.Webhook then return end
    local screen = wasOver and endScreenTexts() or "screen already gone"
    local duration = os.clock() - matchStartedAt
    task.spawn(function()
        task.wait(4)   -- rewards arrive a moment after the end screen
        local fields = {
            { name = "End screen", value = screen, inline = false },
            { name = "Match time", value = hmsText(duration), inline = true },
            { name = "Currency this match", value = diffCurrencies(matchBase), inline = false },
        }
        for _, f in ipairs(webhookSessionFields()) do table.insert(fields, f) end
        local ok, err = sendWebhook("Match finished", fields)
        if not ok then note("webhook failed: " .. tostring(err)) end
    end)
end
B.webhookTest = function()
    local fields = webhookSessionFields()
    return sendWebhook("Test message", fields, 3066993)
end
loop("webhook report", 30, function()
    if not CONFIG.Webhook or (tonumber(CONFIG.WebhookEvery) or 0) <= 0 then return end
    env.LONTONG_WH_LAST = env.LONTONG_WH_LAST or os.clock()
    if os.clock() - env.LONTONG_WH_LAST < CONFIG.WebhookEvery * 60 then return end
    env.LONTONG_WH_LAST = os.clock()
    local ok, err = sendWebhook("Session report", webhookSessionFields())
    if not ok then note("webhook failed: " .. tostring(err)) end
end)

-------------------------------------------------- match start / end detection

local function newMatch()
    token = token + 1
    matchActive = true
    gclock = 0
    handleOf, uidOf, deadH, autoSet, backoff, fresh = {}, {}, {}, {}, {}, {}
    nextHandle = 1
    playing = false
    hookFresh()
    note("match started")
    pcall(B.webhookMatchStarted)
    local myToken = token
    if CONFIG.AutoPlay and not recording then
        task.delay(2, function()
            if myToken == token and alive() and matchActive and not recording then task.spawn(runMacro, myToken) end
        end)
    end
end

local function endMatch(wasOver)
    pcall(B.webhookMatchEnded, wasOver)
    matchActive = false
    token = token + 1
    playing = false
    if recording then stopRecording() end
    note("match over")
end

-- The screens can flicker for a moment (boss intros, cutscenes). A match only counts as over when the
-- game over screen is really up for a moment, or the gameplay screen has been gone for a long time.
local overSince, goneSince
loop("match", 0.5, function()
    local over = gameOverUp()
    local play = gameplayUp()
    local active = play and not over
    if active then hookFresh() end
    if active then
        overSince, goneSince = nil, nil
        if not matchActive then newMatch() end
        return
    end
    if not matchActive then return end
    local now = os.clock()
    if over then
        overSince = overSince or now
        if now - overSince >= 1.5 then note("game over screen is up") endMatch(true) overSince, goneSince = nil, nil end
    else
        overSince = nil
        goneSince = goneSince or now
        if now - goneSince >= 20 then note("gameplay screen gone for 20s (gameplay " .. tostring(play) .. ")") endMatch() overSince, goneSince = nil, nil end
    end
end)


-------------------------------------------------- match buttons: replay, speed, auto skip
-- These press the game's own buttons, the same way a click does.

local VIM
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local lastPressInfo = ""

-- method "signal": runs the game's own click handlers; method "click": a real mouse click on the button
local function pressButton(button, method)
    if not button then return false end
    if not button:IsA("GuiButton") then
        button = button:FindFirstChildWhichIsA("GuiButton", true) or button
    end
    if method ~= "click" then
        local fired, count = false, 0
        if type(getconnections) == "function" and button:IsA("GuiButton") then
            for _, signal in ipairs({ "Activated", "MouseButton1Click" }) do
                local ok, conns = pcall(getconnections, button[signal])
                if ok and type(conns) == "table" then
                    count = count + #conns
                    for _, conn in ipairs(conns) do
                        if pcall(function() conn:Fire() end) then fired = true end
                    end
                    if fired then break end
                end
            end
        end
        if not fired and type(firesignal) == "function" and button:IsA("GuiButton") then
            fired = pcall(firesignal, button.Activated) or pcall(firesignal, button.MouseButton1Click)
        end
        lastPressInfo = tostring(button.Name) .. " signal, connections " .. count .. ", fired " .. tostring(fired)
        return fired
    end
    if not VIM or not button:IsA("GuiObject") then lastPressInfo = "no VirtualInputManager" return false end
    local pos, size = button.AbsolutePosition, button.AbsoluteSize
    if not pos or not size then lastPressInfo = "no screen position" return false end
    local insetY = 0
    pcall(function() insetY = game:GetService("GuiService"):GetGuiInset().Y end)
    local x, y = pos.X + size.X / 2, pos.Y + size.Y / 2 + insetY
    local ok = pcall(function()
        VIM:SendMouseMoveEvent(x, y, game)
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.05)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    lastPressInfo = string.format("click at %d,%d (size %dx%d), ok %s", x, y, size.X, size.Y, tostring(ok))
    return ok
end

local function findIn(root, name)
    return root and root:FindFirstChild(name, true)
end
local function gameplayGui()
    return getPath(player:FindFirstChild("PlayerGui"), "MainGameplayMenu", "Main")
end

-- text shown on a button or on a label inside it
local function textOf(item)
    if item:IsA("TextButton") or item:IsA("TextLabel") then return tostring(item.Text or "") end
    return ""
end

-- Auto Replay: press the Replay button of the game over menu once
local replayAt, lastReplayPress, replayTries = nil, -1000, 0
loop("auto replay", 0.5, function()
    if not CONFIG.AutoReplay then replayAt = nil return end
    local pg = player:FindFirstChild("PlayerGui")
    local main = getPath(pg, "GameOverMenu", "Main")
    if not main or not gameOverUp() then replayAt = nil return end
    -- wait a random time between the min and max from the Match tab, so accounts do not all vote at the same second
    if not replayAt then
        local lo = tonumber(CONFIG.ReplayMin) or 3
        local hi = math.max(lo, tonumber(CONFIG.ReplayMax) or 8)
        local wait = lo + math.random() * (hi - lo)
        replayAt = os.clock() + wait
        note(string.format("replay will be pressed in %.1f s (random between %d and %d)", wait, lo, hi))
    end
    if os.clock() < replayAt or os.clock() - lastReplayPress < 25 then return end
    local dock = findIn(main, "PlayDock")
    local target = findIn(main, "Replay")   -- new UI: GameOverMenu.Main.GameOver.Replay
    if target and not target:IsA("GuiButton") then target = target:FindFirstChildWhichIsA("GuiButton", true) end
    for _, item in ipairs((not target and dock) and dock:GetDescendants() or {}) do
        if item:IsA("GuiButton") then
            local txt = textOf(item)
            if txt == "" then
                for _, sub in ipairs(item:GetDescendants()) do
                    if sub:IsA("TextLabel") then txt = sub.Text break end
                end
            end
            if txt:lower():find("replay", 1, true) then target = item break end
        end
    end
    if not target and dock then
        -- the spy log showed the Replay vote on the first dock cell
        local cell = dock and findIn(dock, "0x0")
        target = cell and cell:FindFirstChildWhichIsA("GuiButton", true)
    end
    if not target then note("replay button not found on the game over menu") return end
    lastReplayPress = os.clock()
    replayTries = (replayTries or 0) + 1
    note("pressing Replay: " .. (pressButton(target, replayTries % 2 == 0 and "click" or "signal") and "ok" or "could not press it"))
end)

-- Auto Set Speed: press the speed button until the game speed matches
local speedIndex = { [1] = 1, [1.5] = 2, [2] = 3 }
local speedTries, speedTarget = 0, nil
loop("auto speed", 2.5, function()
    if not CONFIG.AutoSpeed or not gameplayUp() or gameOverUp() then return end
    local want = tonumber(CONFIG.Speed) or 2
    if speedTarget ~= want then speedTarget, speedTries = want, 0 end
    local current = tonumber(workspace:GetAttribute("GameSpeed")) or 1
    if math.abs(current - want) < 0.01 then speedTries = 0 return end
    if speedTries >= 6 and want == 2 then
        -- 2x is locked on this account: use 1.5x instead
        want = 1.5
        if math.abs(current - want) < 0.01 then return end
    end
    local slot = findIn(gameplayGui(), "Slot" .. tostring(speedIndex[want] or 3))   -- new UI: GameSpeedButtons.Slot3.SpeedButton
    local button = slot and (slot:FindFirstChild("SpeedButton", true) or slot:FindFirstChildWhichIsA("GuiButton", true))
        or findIn(gameplayGui(), "GameSpeedButton" .. tostring(speedIndex[want] or 3))
    if not button then note("speed button not found") return end
    speedTries = speedTries + 1
    local ok = pressButton(button, speedTries % 2 == 0 and "click" or "signal")
    note("speed button for " .. want .. "x (now " .. current .. "x): " .. lastPressInfo)
end)

-- Auto Toggle Auto Skip: the game's button reads "Auto Skip: OFF" / "Auto Skip: ON"
local skipPresses = 0
loop("auto skip", 3, function()
    if not CONFIG.AutoSkip or not gameplayUp() or gameOverUp() then skipPresses = 0 return end
    -- new UI: the game keeps the choice in the player attribute "AutoSkip" and the button is named AutoSkipButton
    local button = findIn(gameplayGui(), "AutoSkipButton")
    if button then
        if player:GetAttribute("AutoSkip") == true then skipPresses = 0 return end
        if skipPresses < 8 then
            skipPresses = skipPresses + 1
            pressButton(button, skipPresses % 2 == 0 and "click" or "signal")
            note("Auto Skip is off, pressing it: " .. lastPressInfo)
        end
        return
    end
    button = findIn(gameplayGui(), "GameSpeedResetButton")
    if not button then return end
    local state
    for _, item in ipairs(button:GetDescendants()) do
        local txt = textOf(item)
        local s = txt:match("[Aa]uto [Ss]kip:%s*(%a+)")
        if s then state = s:upper() break end
    end
    if not state then state = textOf(button):match("[Aa]uto [Ss]kip:%s*(%a+)") state = state and state:upper() end
    if state == "OFF" and skipPresses < 8 then
        skipPresses = skipPresses + 1
        pressButton(button, skipPresses % 2 == 0 and "click" or "signal")
        note("Auto Skip is off, pressing it: " .. lastPressInfo)
    elseif state == "ON" then
        skipPresses = 0
    end
end)

-------------------------------------------------- hooks for the window

B.isRecording = function() return recording end
B.steps = function() return #macro.actions end
B.markSellClick = function() lastSellClick = os.clock() end
B.savedSteps = function() local m = loadMacro() return m and #m or 0 end
B.toggleRecord = function()
    if recording then stopRecording() else startRecording() end
end
B.state = function()
    if recording then return "Recording" end
    if playing then return "Playing " .. progress end
    if matchActive then return "In match" end
    return "Waiting for a match"
end
B.detail = function()
    if matchActive then return string.format("Money %d | Game time %ds | %s", money(), math.floor(gclock), statusText) end
    return string.format("gameplay screen: %s, game over screen: %s | %s", tostring(gameplayUp()), tostring(gameOverUp()), statusText)
end
B.playNow = function()
    if not matchActive then note("no match is running") return end
    if recording then note("stop recording first") return end
    token = token + 1
    local myToken = token
    gclock = gclock -- keep the clock: Timed mode waits for each step's time
    task.spawn(runMacro, myToken)
end
B.stop = function()
    token = token + 1
    playing = false
    note("macro stopped")
end

note("ready")

 end)
 if not okMain then note("hub error: " .. tostring(errMain)) end
end)
