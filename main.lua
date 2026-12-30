--[[
    SQUID GAME X — NANI & NITHISH (MIDNIGHT GLASS EDITION v2.1)
    Tabs: Default | Player | Guard | Misc | Detective | Gamemode | Teleport
    - 3-Second Glass Loading Screen + Blur + Shimmer + Progress Counter
    - Always-Visible Floating "SG" Button (Smooth Global Drag + Tap Toggle)
    - Default Tab: LIVE Users + Server Count + Active Powers List (with OFF)
    - Hit / Pull / Weapon Popup ("!" Button -> Auto Hitbox 2000 + Red Leg Glow)
    - Complete Single Script • Fixed Top Section & table.unpack
]]

-- Optional: Firebase Realtime DB URL for global cross-server live script users
local LIVE_DB_URL = ""

-- ============================================================
--  SERVICES
-- ============================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local CoreGui           = game:GetService("CoreGui")
local VirtualUser       = game:GetService("VirtualUser")
local HttpService       = game:GetService("HttpService")

local LP = Players.LocalPlayer

local UI_PARENT
do
    local okHui, hui = pcall(function() return gethui and gethui() end)
    if okHui and hui then
        UI_PARENT = hui
    else
        local okCore = pcall(function() local _ = CoreGui.Name end)
        UI_PARENT = okCore and CoreGui or LP:WaitForChild("PlayerGui")
    end
end

-- ============================================================
--  CLEANUP OLD INSTANCES
-- ============================================================
pcall(function()
    if type(_G.SGXLeaveLive) == "function" then _G.SGXLeaveLive() end
end)

pcall(function()
    local names = {
        "SGX_GlassUI", "SGX_GlassBanner", "SGX_AutoWalkGlass",
        "SGX_IncinGlass", "SGX_FollowGlass", "SGX_LoadingBlur", "AutoWalkGUI"
    }
    local roots = { UI_PARENT, CoreGui, Lighting }
    local pg = LP and LP:FindFirstChild("PlayerGui")
    if pg then table.insert(roots, pg) end
    for _, root in ipairs(roots) do
        if root then
            for _, n in ipairs(names) do
                local old = root:FindFirstChild(n)
                if old then old:Destroy() end
            end
        end
    end
end)

-- ============================================================
--  THEME & UI HELPERS
-- ============================================================
local THEME = {
    BG_DARK   = Color3.fromRGB(12, 15, 25),
    BG_SIDE   = Color3.fromRGB(16, 20, 34),
    BG_CARD   = Color3.fromRGB(22, 27, 44),
    BTN_BG    = Color3.fromRGB(34, 41, 64),
    TRACK_OFF = Color3.fromRGB(40, 46, 68),
    CYAN      = Color3.fromRGB(0, 210, 255),
    VIOLET    = Color3.fromRGB(138, 92, 246),
    GREEN     = Color3.fromRGB(46, 229, 130),
    ROSE      = Color3.fromRGB(244, 63, 94),
    GOLD      = Color3.fromRGB(250, 204, 21),
    TEXT      = Color3.fromRGB(245, 248, 255),
    TEXT_DIM  = Color3.fromRGB(152, 165, 196),
    WHITE     = Color3.fromRGB(255, 255, 255),
}

local function addGrad(parent, rot, c1, c2)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1 or THEME.CYAN),
        ColorSequenceKeypoint.new(1, c2 or THEME.VIOLET),
    })
    g.Rotation = rot or 35
    g.Parent = parent
    return g
end

local function makeCorner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end

local function makeStroke(parent, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.WHITE
    s.Thickness = thickness or 1
    s.Transparency = trans or 0.72
    s.Parent = parent
    return s
end

local function makeDraggable(handle, target, onStateChange)
    local dragging, dragInput, startTouch, startCenter = false, nil, nil, nil

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragInput = input
            startTouch = input.Position
            local abs = target.AbsolutePosition
            local sz  = target.AbsoluteSize
            local anc = target.AnchorPoint
            startCenter = Vector2.new(abs.X + sz.X * anc.X, abs.Y + sz.Y * anc.Y)
            if onStateChange then onStateChange(true) end
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local cam = Workspace.CurrentCamera
            if not cam then return end
            local vp = cam.ViewportSize
            local sz = target.AbsoluteSize
            local anc = target.AnchorPoint
            local delta = input.Position - startTouch
            local minX = sz.X * anc.X + 4
            local maxX = math.max(minX, vp.X - sz.X * (1 - anc.X) - 4)
            local minY = sz.Y * anc.Y + 4
            local maxY = math.max(minY, vp.Y - sz.Y * (1 - anc.Y) - 4)
            target.Position = UDim2.new(
                0, math.clamp(startCenter.X + delta.X, minX, maxX),
                0, math.clamp(startCenter.Y + delta.Y, minY, maxY)
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            dragInput = nil
            if onStateChange then onStateChange(false) end
        end
    end)
end

-- ============================================================
--  3-SECOND GLASS LOADING SCREEN (NANI & NITHISH)
-- ============================================================
do
    local blur = Instance.new("BlurEffect")
    blur.Name = "SGX_LoadingBlur"
    blur.Size = 0
    pcall(function() blur.Parent = Lighting end)

    local loadGui = Instance.new("ScreenGui")
    loadGui.Name = "SGX_GlassBanner"
    loadGui.ResetOnSpawn = false
    loadGui.DisplayOrder = 2147483647
    loadGui.IgnoreGuiInset = true
    loadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() loadGui.Parent = UI_PARENT end)

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(5, 8, 16)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0
    backdrop.Parent = loadGui

    local orb1 = Instance.new("Frame")
    orb1.AnchorPoint = Vector2.new(0.5, 0.5)
    orb1.Position = UDim2.new(0.38, 0, 0.44, 0)
    orb1.Size = UDim2.new(0, 180, 0, 180)
    orb1.BackgroundColor3 = THEME.CYAN
    orb1.BackgroundTransparency = 1
    orb1.BorderSizePixel = 0
    orb1.Parent = backdrop
    makeCorner(orb1, 90)

    local orb2 = Instance.new("Frame")
    orb2.AnchorPoint = Vector2.new(0.5, 0.5)
    orb2.Position = UDim2.new(0.62, 0, 0.56, 0)
    orb2.Size = UDim2.new(0, 190, 0, 190)
    orb2.BackgroundColor3 = THEME.VIOLET
    orb2.BackgroundTransparency = 1
    orb2.BorderSizePixel = 0
    orb2.Parent = backdrop
    makeCorner(orb2, 95)

    local card = Instance.new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.54, 0)
    card.Size = UDim2.new(0, 344, 0, 152)
    card.BackgroundColor3 = THEME.BG_DARK
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.ZIndex = 10
    card.Parent = loadGui
    makeCorner(card, 20)

    local cScale = Instance.new("UIScale", card)
    cScale.Scale = 0.84

    local cStroke = makeStroke(card, THEME.WHITE, 1.6, 1)
    local strokeGrad = addGrad(cStroke, 0)

    local topGlow = Instance.new("Frame")
    topGlow.Size = UDim2.new(1, 0, 0, 3)
    topGlow.BackgroundColor3 = THEME.WHITE
    topGlow.BackgroundTransparency = 1
    topGlow.BorderSizePixel = 0
    topGlow.ZIndex = 12
    topGlow.Parent = card
    addGrad(topGlow, 0)

    local shimmer = Instance.new("Frame")
    shimmer.Size = UDim2.new(0.32, 0, 2.0, 0)
    shimmer.Position = UDim2.new(-0.5, 0, -0.5, 0)
    shimmer.Rotation = 22
    shimmer.BackgroundColor3 = THEME.WHITE
    shimmer.BackgroundTransparency = 0.86
    shimmer.BorderSizePixel = 0
    shimmer.ZIndex = 11
    shimmer.Parent = card
    local shGrad = Instance.new("UIGradient", shimmer)
    shGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.2),
        NumberSequenceKeypoint.new(1, 1),
    })

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 16)
    pill.Size = UDim2.new(0, 152, 0, 18)
    pill.BackgroundColor3 = THEME.BG_CARD
    pill.BackgroundTransparency = 1
    pill.BorderSizePixel = 0
    pill.ZIndex = 12
    pill.Parent = card
    makeCorner(pill, 9)
    local pillStroke = makeStroke(pill, THEME.CYAN, 1, 1)

    local pillTxt = Instance.new("TextLabel")
    pillTxt.Size = UDim2.new(1, 0, 1, 0)
    pillTxt.BackgroundTransparency = 1
    pillTxt.Text = "GLASS EDITION  •  v2.1"
    pillTxt.TextColor3 = THEME.TEXT_DIM
    pillTxt.TextTransparency = 1
    pillTxt.Font = Enum.Font.GothamBold
    pillTxt.TextSize = 9
    pillTxt.ZIndex = 13
    pillTxt.Parent = pill

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 34)
    title.Position = UDim2.new(0, 12, 0, 42)
    title.BackgroundTransparency = 1
    title.Text = "SQUID GAME X"
    title.TextColor3 = THEME.WHITE
    title.TextTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 27
    title.ZIndex = 12
    title.Parent = card
    addGrad(title, 0, THEME.WHITE, THEME.CYAN)

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -24, 0, 18)
    sub.Position = UDim2.new(0, 12, 0, 77)
    sub.BackgroundTransparency = 1
    sub.Text = "by NANI & NITHISH"
    sub.TextColor3 = THEME.CYAN
    sub.TextTransparency = 1
    sub.Font = Enum.Font.GothamBold
    sub.TextSize = 13
    sub.ZIndex = 12
    sub.Parent = card

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(0.72, -16, 0, 16)
    statusLbl.Position = UDim2.new(0, 20, 1, -39)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = "Initializing glass engine..."
    statusLbl.TextColor3 = THEME.TEXT_DIM
    statusLbl.TextTransparency = 1
    statusLbl.Font = Enum.Font.GothamMedium
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.ZIndex = 12
    statusLbl.Parent = card

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Size = UDim2.new(0.28, -20, 0, 16)
    pctLbl.Position = UDim2.new(0.72, 0, 1, -39)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = THEME.CYAN
    pctLbl.TextTransparency = 1
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.TextSize = 10
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.ZIndex = 12
    pctLbl.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -40, 0, 5)
    barBg.Position = UDim2.new(0, 20, 1, -19)
    barBg.BackgroundColor3 = THEME.WHITE
    barBg.BackgroundTransparency = 1
    barBg.BorderSizePixel = 0
    barBg.ZIndex = 12
    barBg.Parent = card
    makeCorner(barBg, 4)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = THEME.WHITE
    barFill.BackgroundTransparency = 1
    barFill.BorderSizePixel = 0
    barFill.ZIndex = 13
    barFill.Parent = barBg
    makeCorner(barFill, 4)
    addGrad(barFill, 0)

    local spinning = true
    local rotConn = RunService.RenderStepped:Connect(function(dt)
        if spinning then strokeGrad.Rotation = (strokeGrad.Rotation + dt * 90) % 360 end
    end)

    pcall(function()
        -- Phase 1: Entrance (0.40s)
        local easeIn = TweenInfo.new(0.40, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(blur, easeIn, { Size = 14 }):Play()
        TweenService:Create(backdrop, easeIn, { BackgroundTransparency = 0.58 }):Play()
        TweenService:Create(orb1, easeIn, { BackgroundTransparency = 0.88, Position = UDim2.new(0.42, 0, 0.46, 0) }):Play()
        TweenService:Create(orb2, easeIn, { BackgroundTransparency = 0.88, Position = UDim2.new(0.58, 0, 0.54, 0) }):Play()
        TweenService:Create(card, easeIn, { Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 0.14 }):Play()
        TweenService:Create(cScale, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        TweenService:Create(cStroke, easeIn, { Transparency = 0.25 }):Play()
        TweenService:Create(topGlow, easeIn, { BackgroundTransparency = 0.05 }):Play()
        TweenService:Create(pill, easeIn, { BackgroundTransparency = 0.3 }):Play()
        TweenService:Create(pillStroke, easeIn, { Transparency = 0.55 }):Play()
        TweenService:Create(pillTxt, easeIn, { TextTransparency = 0.05 }):Play()
        TweenService:Create(title, easeIn, { TextTransparency = 0 }):Play()
        TweenService:Create(sub, easeIn, { TextTransparency = 0.05 }):Play()
        TweenService:Create(statusLbl, easeIn, { TextTransparency = 0.1 }):Play()
        TweenService:Create(pctLbl, easeIn, { TextTransparency = 0 }):Play()
        TweenService:Create(barBg, easeIn, { BackgroundTransparency = 0.88 }):Play()
        TweenService:Create(barFill, easeIn, { BackgroundTransparency = 0 }):Play()
        task.wait(0.40)

        -- Phase 2: 2.20s Loading Progression + Dual Shimmer
        task.spawn(function()
            shimmer.Position = UDim2.new(-0.5, 0, -0.5, 0)
            TweenService:Create(shimmer, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                Position = UDim2.new(1.3, 0, -0.5, 0)
            }):Play()
            task.wait(1.15)
            if not loadGui.Parent then return end
            shimmer.Position = UDim2.new(-0.5, 0, -0.5, 0)
            TweenService:Create(shimmer, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
                Position = UDim2.new(1.3, 0, -0.5, 0)
            }):Play()
        end)

        TweenService:Create(barFill, TweenInfo.new(2.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(1, 0, 1, 0)
        }):Play()

        local tStart, loadDur = tick(), 2.20
        local msgs = {
            { 0.00, "Initializing glass engine..." },
            { 0.25, "Loading Hit Alert & Active Tracker..." },
            { 0.52, "Loading Player, Guard & Detective..." },
            { 0.78, "Setting up NANI & NITHISH UI..." },
            { 0.96, "Ready!" },
        }
        while true do
            local p = math.clamp((tick() - tStart) / loadDur, 0, 1)
            local eased = 1 - math.pow(1 - p, 3)
            pctLbl.Text = math.floor(eased * 100 + 0.5) .. "%"
            for i = #msgs, 1, -1 do
                if p >= msgs[i][1] then statusLbl.Text = msgs[i][2]; break end
            end
            if p >= 1 then break end
            RunService.RenderStepped:Wait()
        end

        pctLbl.Text = "100%"
        statusLbl.Text = "Ready!"
        task.wait(0.10)

        -- Phase 3: Exit (0.30s) -> Total ~3.00s
        local easeOut = TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        TweenService:Create(blur, easeOut, { Size = 0 }):Play()
        TweenService:Create(backdrop, easeOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(orb1, easeOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(orb2, easeOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(card, easeOut, { Position = UDim2.new(0.5, 0, 0.45, 0), BackgroundTransparency = 1 }):Play()
        TweenService:Create(cScale, easeOut, { Scale = 0.90 }):Play()
        TweenService:Create(cStroke, easeOut, { Transparency = 1 }):Play()
        TweenService:Create(topGlow, easeOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(pill, easeOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(pillStroke, easeOut, { Transparency = 1 }):Play()
        TweenService:Create(pillTxt, easeOut, { TextTransparency = 1 }):Play()
        TweenService:Create(title, easeOut, { TextTransparency = 1 }):Play()
        TweenService:Create(sub, easeOut, { TextTransparency = 1 }):Play()
        TweenService:Create(statusLbl, easeOut, { TextTransparency = 1 }):Play()
        TweenService:Create(pctLbl, easeOut, { TextTransparency = 1 }):Play()
        TweenService:Create(barBg, easeOut, { BackgroundTransparency = 1 }):Play()
        local last = TweenService:Create(barFill, easeOut, { BackgroundTransparency = 1 })
        last:Play()
        last.Completed:Wait()
    end)

    spinning = false
    pcall(function() rotConn:Disconnect() end)
    pcall(function() loadGui:Destroy() end)
    pcall(function() blur:Destroy() end)
end

-- ============================================================
--  UNIFIED SAFE METAMETHOD HOOK (RLGL + CUTSCENE REMOVER)
-- ============================================================
local HookState = {
    rlglBlocking    = false,
    rlglRemote      = nil,
    cutsceneEnabled = false,
    installed       = false,
}

local function ensureMetaHook()
    if HookState.installed then return end
    if type(getrawmetatable) ~= "function"
        or type(setreadonly) ~= "function"
        or type(newcclosure) ~= "function"
        or type(getnamecallmethod) ~= "function" then
        return
    end
    pcall(function()
        local mt = getrawmetatable(game)
        local oldNamecall = mt.__namecall
        local oldIndex    = mt.__index
        setreadonly(mt, false)

        mt.__namecall = newcclosure(function(self, ...)
            if typeof(self) == "Instance" then
                local method = getnamecallmethod()
                if HookState.rlglBlocking and method == "FireServer" and HookState.rlglRemote and self == HookState.rlglRemote then
                    return
                end
                if HookState.cutsceneEnabled then
                    local name = self.Name
                    local path = tostring(self):lower()
                    if method == "FireServer" and name == "RequestTeleportAsync" and self.Parent and self.Parent.Name == "Remotes" then
                        return
                    end
                    if (name == "SafeCutscene" or path:find("cutscene") or path:find("ending"))
                        and (method == "Play" or method:find("Ending") or method:find("Skippable")) then
                        return
                    end
                    local firstArg = select(1, ...)
                    if name == "GameHandler" and method == "Toggle" and firstArg ~= nil and tostring(firstArg):lower():find("door") then
                        return
                    end
                end
            end
            return oldNamecall(self, ...)
        end)

        mt.__index = newcclosure(function(self, key)
            if HookState.cutsceneEnabled and typeof(self) == "Instance" and key == "InvokeServer"
                and self.Name == "RequestTeleportAsync" and self.Parent and self.Parent.Name == "Remotes" then
                return function() return nil end
            end
            return oldIndex(self, key)
        end)

        setreadonly(mt, true)
        HookState.installed = true
    end)
end

-- ============================================================
--  ACTIVE POWERS REGISTRY
-- ============================================================
local ActivePowers = {}
local activeSeq    = 0
local refreshActiveUI = function() end

local function registerActivePower(key, label, offFn)
    if not ActivePowers[key] then
        activeSeq = activeSeq + 1
        ActivePowers[key] = { label = label, off = offFn, order = activeSeq }
    else
        ActivePowers[key].label = label
        ActivePowers[key].off   = offFn
    end
    refreshActiveUI()
end

local function unregisterActivePower(key)
    if ActivePowers[key] then
        ActivePowers[key] = nil
        refreshActiveUI()
    end
end

-- ============================================================
--  GLASS UI FRAMEWORK (NO RAYFIELD NEEDED)
-- ============================================================
local sg = Instance.new("ScreenGui")
sg.Name = "SGX_GlassUI"
sg.ResetOnSpawn = false
sg.DisplayOrder = 2147483640
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() sg.Parent = UI_PARENT end)

-- Top-Right Stack (Toasts + Hit Alert Popups)
local topRightHolder = Instance.new("Frame")
topRightHolder.Name = "TopRightHolder"
topRightHolder.Parent = sg
topRightHolder.AnchorPoint = Vector2.new(1, 0)
topRightHolder.Position = UDim2.new(1, -12, 0, 12)
topRightHolder.Size = UDim2.new(0, 236, 0, 280)
topRightHolder.BackgroundTransparency = 1
topRightHolder.ZIndex = 120

local topRightList = Instance.new("UIListLayout", topRightHolder)
topRightList.FillDirection = Enum.FillDirection.Vertical
topRightList.HorizontalAlignment = Enum.HorizontalAlignment.Right
topRightList.VerticalAlignment = Enum.VerticalAlignment.Top
topRightList.Padding = UDim.new(0, 6)
topRightList.SortOrder = Enum.SortOrder.LayoutOrder

local toastSeq = 0
local function Notify(opts, optContent, optDur)
    local title, content, duration
    if type(opts) == "table" then
        title    = tostring(opts.Title or "Squid Game X")
        content  = tostring(opts.Content or "")
        duration = tonumber(opts.Duration) or 3.5
    else
        title    = tostring(opts or "Squid Game X")
        content  = tostring(optContent or "")
        duration = tonumber(optDur) or 3.5
    end
    toastSeq = toastSeq + 1

    local slot = Instance.new("Frame")
    slot.Size = UDim2.new(1, 0, 0, 46)
    slot.BackgroundTransparency = 1
    slot.LayoutOrder = 1000 - toastSeq
    slot.ZIndex = 121
    slot.Parent = topRightHolder

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 1, 0)
    card.Position = UDim2.new(0, 260, 0, 0)
    card.BackgroundColor3 = THEME.BG_DARK
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.ZIndex = 122
    card.Parent = slot
    makeCorner(card, 10)
    addGrad(makeStroke(card, THEME.WHITE, 1.2, 0.45), 30)

    local tLbl = Instance.new("TextLabel")
    tLbl.Size = UDim2.new(1, -20, 0, 15)
    tLbl.Position = UDim2.new(0, 10, 0, 6)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = title
    tLbl.TextColor3 = THEME.CYAN
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tLbl.ZIndex = 123
    tLbl.Parent = card

    local cLbl = Instance.new("TextLabel")
    cLbl.Size = UDim2.new(1, -20, 0, 18)
    cLbl.Position = UDim2.new(0, 10, 0, 21)
    cLbl.BackgroundTransparency = 1
    cLbl.Text = content
    cLbl.TextColor3 = THEME.TEXT
    cLbl.Font = Enum.Font.Gotham
    cLbl.TextSize = 10
    cLbl.TextXAlignment = Enum.TextXAlignment.Left
    cLbl.TextTruncate = Enum.TextTruncate.AtEnd
    cLbl.ZIndex = 123
    cLbl.Parent = card

    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0, 1)
    bar.Position = UDim2.new(0, 0, 1, 0)
    bar.Size = UDim2.new(1, 0, 0, 2)
    bar.BackgroundColor3 = THEME.WHITE
    bar.BorderSizePixel = 0
    bar.ZIndex = 123
    bar.Parent = card
    addGrad(bar, 0)

    TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
    TweenService:Create(bar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()

    task.delay(duration, function()
        if not card.Parent then return end
        local tw = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(0, 260, 0, 0) })
        tw:Play()
        tw.Completed:Connect(function() pcall(function() slot:Destroy() end) end)
    end)
end

-- Always-Visible Floating "SG" Glass Button
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "SG_Floating"
floatBtn.Parent = sg
floatBtn.AnchorPoint = Vector2.new(0, 0)
floatBtn.Size = UDim2.new(0, 48, 0, 48)
floatBtn.Position = UDim2.new(0, 14, 0.5, -24)
floatBtn.BackgroundColor3 = THEME.BG_DARK
floatBtn.BackgroundTransparency = 0.12
floatBtn.BorderSizePixel = 0
floatBtn.Text = "SG"
floatBtn.TextColor3 = THEME.TEXT
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 15
floatBtn.AutoButtonColor = false
floatBtn.Active = true
floatBtn.Visible = true
floatBtn.ZIndex = 200
makeCorner(floatBtn, 24)
local fbStroke = makeStroke(floatBtn, THEME.WHITE, 2, 0.18)
addGrad(fbStroke, 45)

local function clampFloatBtn()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local abs = floatBtn.AbsolutePosition
    floatBtn.Position = UDim2.new(
        0, math.clamp(abs.X, 6, math.max(6, vp.X - 54)),
        0, math.clamp(abs.Y, 6, math.max(6, vp.Y - 54))
    )
end
task.defer(clampFloatBtn)

-- Main Glass Window
local win = Instance.new("Frame")
win.Name = "MainWindow"
win.Parent = sg
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.Size = UDim2.new(0, 468, 0, 314)
win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.BackgroundColor3 = THEME.BG_DARK
win.BackgroundTransparency = 0.12
win.BorderSizePixel = 0
win.Active = true
win.ClipsDescendants = true
win.ZIndex = 10
makeCorner(win, 16)
addGrad(makeStroke(win, THEME.WHITE, 1.4, 0.50), 35)

local winScale = Instance.new("UIScale", win)
local function computeFitScale()
    local cam = Workspace.CurrentCamera
    if not cam then return 1 end
    local vp = cam.ViewportSize
    return math.clamp(math.min((vp.X - 24) / 468, (vp.Y - 24) / 314, 1), 0.72, 1)
end
local targetScale = computeFitScale()
winScale.Scale = targetScale * 0.85

if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        targetScale = computeFitScale()
        if win.Visible then winScale.Scale = targetScale end
        clampFloatBtn()
    end)
end

local winGlow = Instance.new("Frame")
winGlow.AnchorPoint = Vector2.new(0.5, 0)
winGlow.Position = UDim2.new(0.5, 0, 0, 0)
winGlow.Size = UDim2.new(0.6, 0, 0, 2)
winGlow.BackgroundColor3 = THEME.WHITE
winGlow.BorderSizePixel = 0
winGlow.ZIndex = 15
winGlow.Parent = win
addGrad(winGlow, 0)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = THEME.BG_SIDE
header.BackgroundTransparency = 0.35
header.BorderSizePixel = 0
header.Active = true
header.ZIndex = 12
header.Parent = win

local gripPill = Instance.new("Frame")
gripPill.AnchorPoint = Vector2.new(0.5, 0.5)
gripPill.Position = UDim2.new(0.5, 0, 0, 7)
gripPill.Size = UDim2.new(0, 50, 0, 4)
gripPill.BackgroundColor3 = THEME.TEXT_DIM
gripPill.BackgroundTransparency = 0.35
gripPill.BorderSizePixel = 0
gripPill.ZIndex = 14
gripPill.Parent = header
makeCorner(gripPill, 2)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -60, 0, 22)
titleLbl.Position = UDim2.new(0, 14, 0, 15)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "SQUID GAME X  •  by NANI & NITHISH"
titleLbl.TextColor3 = THEME.TEXT
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 12
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 14
titleLbl.Parent = header
addGrad(titleLbl, 0, THEME.WHITE, THEME.CYAN)

local closeWinBtn = Instance.new("TextButton")
closeWinBtn.Size = UDim2.new(0, 26, 0, 22)
closeWinBtn.Position = UDim2.new(1, -36, 0, 12)
closeWinBtn.BackgroundColor3 = THEME.BTN_BG
closeWinBtn.BackgroundTransparency = 0.3
closeWinBtn.BorderSizePixel = 0
closeWinBtn.Text = "✕"
closeWinBtn.TextColor3 = THEME.TEXT
closeWinBtn.Font = Enum.Font.GothamBold
closeWinBtn.TextSize = 12
closeWinBtn.ZIndex = 16
closeWinBtn.Parent = header
makeCorner(closeWinBtn, 7)

makeDraggable(header, win, function(active)
    gripPill.BackgroundColor3 = active and THEME.CYAN or THEME.TEXT_DIM
    gripPill.BackgroundTransparency = active and 0 or 0.35
end)

local isOpen, isAnimating = true, false
local function openWin()
    if isOpen or isAnimating then return end
    isAnimating = true; isOpen = true; win.Visible = true
    winScale.Scale = targetScale * 0.85; fbStroke.Transparency = 0.18
    local tw = TweenService:Create(winScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale })
    tw:Play(); tw.Completed:Connect(function() isAnimating = false end)
end

local function closeWin()
    if not isOpen or isAnimating then return end
    isAnimating = true; isOpen = false; fbStroke.Transparency = 0.05
    local tw = TweenService:Create(winScale, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = targetScale * 0.82 })
    tw:Play(); tw.Completed:Connect(function() win.Visible = false; isAnimating = false end)
end
closeWinBtn.Activated:Connect(closeWin)

do
    local fDrag, fMoved, fInput, fStart, fPos, lastTap = false, false, nil, nil, nil, 0
    floatBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            fDrag = true; fMoved = false; fInput = input; fStart = input.Position
            local abs = floatBtn.AbsolutePosition; fPos = Vector2.new(abs.X, abs.Y)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if fDrag and (input == fInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - fStart
            if not fMoved and (math.abs(delta.X) > 8 or math.abs(delta.Y) > 8) then fMoved = true end
            if fMoved and Workspace.CurrentCamera then
                local vp = Workspace.CurrentCamera.ViewportSize
                floatBtn.Position = UDim2.new(0, math.clamp(fPos.X + delta.X, 4, math.max(4, vp.X - 52)), 0, math.clamp(fPos.Y + delta.Y, 4, math.max(4, vp.Y - 52)))
            end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if fDrag and (input == fInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            if not fMoved and tick() - lastTap > 0.25 then
                lastTap = tick()
                if isOpen then closeWin() else openWin() end
            end
            fDrag = false; fInput = nil
        end
    end)
end

-- Sidebar & Pages
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 114, 1, -48)
sidebar.Position = UDim2.new(0, 6, 0, 44)
sidebar.BackgroundColor3 = THEME.BG_SIDE
sidebar.BackgroundTransparency = 0.25
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 12
sidebar.Parent = win
makeCorner(sidebar, 11)
makeStroke(sidebar, THEME.WHITE, 1, 0.88)

local sideList = Instance.new("ScrollingFrame")
sideList.Size = UDim2.new(1, -8, 1, -30)
sideList.Position = UDim2.new(0, 4, 0, 6)
sideList.BackgroundTransparency = 1
sideList.BorderSizePixel = 0
sideList.ScrollBarThickness = 2
sideList.ScrollBarImageColor3 = THEME.CYAN
sideList.CanvasSize = UDim2.new(0, 0, 0, 0)
sideList.AutomaticCanvasSize = Enum.AutomaticSize.Y
sideList.ScrollingDirection = Enum.ScrollingDirection.Y
sideList.ZIndex = 13
sideList.Parent = sidebar
local sLayout = Instance.new("UIListLayout", sideList)
sLayout.Padding = UDim.new(0, 4); sLayout.SortOrder = Enum.SortOrder.LayoutOrder

local sideFooter = Instance.new("TextLabel")
sideFooter.Size = UDim2.new(1, -6, 0, 20)
sideFooter.Position = UDim2.new(0, 3, 1, -22)
sideFooter.BackgroundTransparency = 1
sideFooter.Text = "NANI & NITHISH"
sideFooter.TextColor3 = THEME.CYAN
sideFooter.Font = Enum.Font.GothamBlack
sideFooter.TextSize = 8
sideFooter.ZIndex = 13
sideFooter.Parent = sidebar

local pagesHolder = Instance.new("Frame")
pagesHolder.Size = UDim2.new(1, -132, 1, -50)
pagesHolder.Position = UDim2.new(0, 125, 0, 45)
pagesHolder.BackgroundTransparency = 1
pagesHolder.ZIndex = 12
pagesHolder.Parent = win

local allTabBtns, allPages, tabOrder, toggleSeq = {}, {}, 0, 0

local function CreateTab(name)
    tabOrder = tabOrder + 1
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(1, -2, 0, 29)
    tBtn.BackgroundColor3 = THEME.WHITE
    tBtn.BackgroundTransparency = 1
    tBtn.BorderSizePixel = 0
    tBtn.Text = "  " .. name
    tBtn.TextColor3 = THEME.TEXT_DIM
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 11
    tBtn.TextXAlignment = Enum.TextXAlignment.Left
    tBtn.AutoButtonColor = false
    tBtn.LayoutOrder = tabOrder
    tBtn.ZIndex = 14
    tBtn.Parent = sideList
    makeCorner(tBtn, 8)
    local tGrad = addGrad(tBtn, 25); tGrad.Enabled = false

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = THEME.CYAN
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    page.Visible = false
    page.ZIndex = 13
    page.Parent = pagesHolder
    local pLayout = Instance.new("UIListLayout", page)
    pLayout.Padding = UDim.new(0, 6); pLayout.SortOrder = Enum.SortOrder.LayoutOrder
    local pPad = Instance.new("UIPadding", page)
    pPad.PaddingRight = UDim.new(0, 6); pPad.PaddingBottom = UDim.new(0, 8)

    local function activate()
        for i, b in ipairs(allTabBtns) do
            b.btn.BackgroundTransparency = 1; b.grad.Enabled = false
            b.btn.TextColor3 = THEME.TEXT_DIM; allPages[i].Visible = false
        end
        tBtn.BackgroundTransparency = 0.14; tGrad.Enabled = true
        tBtn.TextColor3 = THEME.WHITE; page.Visible = true
    end
    tBtn.Activated:Connect(activate)
    table.insert(allTabBtns, { btn = tBtn, grad = tGrad })
    table.insert(allPages, page)
    if #allTabBtns == 1 then activate() end

    local Tab, itemOrder = { Page = page }, 0
    local function nextOrder() itemOrder = itemOrder + 1; return itemOrder end
    Tab.NextOrder = nextOrder

    function Tab:CreateSection(text)
        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, 0, 0, 20); wrap.BackgroundTransparency = 1
        wrap.LayoutOrder = nextOrder(); wrap.ZIndex = 14; wrap.Parent = page
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -4, 0, 14); lbl.Position = UDim2.new(0, 2, 0, 2)
        lbl.BackgroundTransparency = 1; lbl.Text = string.upper(tostring(text))
        lbl.TextColor3 = THEME.CYAN; lbl.Font = Enum.Font.GothamBlack; lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 15; lbl.Parent = wrap
        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 1); line.Position = UDim2.new(0, 0, 1, -1)
        line.BackgroundColor3 = THEME.WHITE; line.BackgroundTransparency = 0.65
        line.BorderSizePixel = 0; line.ZIndex = 15; line.Parent = wrap; addGrad(line, 0)
        return lbl
    end

    function Tab:CreateToggle(cfg)
        toggleSeq = toggleSeq + 1
        local val = cfg.CurrentValue == true
        local cb = cfg.Callback or function() end
        local track = (cfg.TrackActive ~= false)
        local pKey, pName = "tog_" .. tostring(toggleSeq), tostring(cfg.Name or "Toggle")

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 36); card.BackgroundColor3 = THEME.BG_CARD
        card.BackgroundTransparency = 0.22; card.BorderSizePixel = 0
        card.LayoutOrder = nextOrder(); card.ZIndex = 14; card.Parent = page
        makeCorner(card, 9); makeStroke(card, THEME.WHITE, 1, 0.87)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -60, 1, 0); lbl.Position = UDim2.new(0, 11, 0, 0)
        lbl.BackgroundTransparency = 1; lbl.Text = pName; lbl.TextColor3 = THEME.TEXT
        lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 15; lbl.Parent = card

        local sw = Instance.new("Frame")
        sw.Size = UDim2.new(0, 38, 0, 20); sw.Position = UDim2.new(1, -48, 0.5, -10)
        sw.BackgroundColor3 = val and THEME.WHITE or THEME.TRACK_OFF; sw.BorderSizePixel = 0
        sw.ZIndex = 15; sw.Parent = card; makeCorner(sw, 10)
        local swGrad = addGrad(sw, 0); swGrad.Enabled = val

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = THEME.WHITE; knob.BorderSizePixel = 0
        knob.ZIndex = 16; knob.Parent = sw; makeCorner(knob, 7)

        local hit = Instance.new("TextButton")
        hit.Size = UDim2.new(1, 0, 1, 0); hit.BackgroundTransparency = 1
        hit.Text = ""; hit.ZIndex = 17; hit.Parent = card

        local function setState(newVal, silent)
            val = newVal
            swGrad.Enabled = val
            sw.BackgroundColor3 = val and THEME.WHITE or THEME.TRACK_OFF
            TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
            }):Play()
            if track then
                if val then
                    registerActivePower(pKey, pName, function() setState(false, false) end)
                else
                    unregisterActivePower(pKey)
                end
            end
            if not silent then task.spawn(pcall, cb, val) end
        end
        hit.Activated:Connect(function() setState(not val, false) end)
        return { Set = setState }
    end

    function Tab:CreateButton(cfg)
        local cb = cfg.Callback or function() end
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34); btn.BackgroundColor3 = THEME.BG_CARD
        btn.BackgroundTransparency = 0.20; btn.BorderSizePixel = 0; btn.Text = ""
        btn.AutoButtonColor = false; btn.LayoutOrder = nextOrder(); btn.ZIndex = 14; btn.Parent = page
        makeCorner(btn, 9); local st = makeStroke(btn, THEME.CYAN, 1, 0.78)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -34, 1, 0); lbl.Position = UDim2.new(0, 11, 0, 0)
        lbl.BackgroundTransparency = 1; lbl.Text = tostring(cfg.Name or "Button")
        lbl.TextColor3 = THEME.TEXT; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 15; lbl.Parent = btn

        local arr = Instance.new("TextLabel")
        arr.Size = UDim2.new(0, 18, 1, 0); arr.Position = UDim2.new(1, -24, 0, 0)
        arr.BackgroundTransparency = 1; arr.Text = "›"; arr.TextColor3 = THEME.CYAN
        arr.Font = Enum.Font.GothamBlack; arr.TextSize = 16; arr.ZIndex = 15; arr.Parent = btn

        btn.Activated:Connect(function()
            TweenService:Create(st, TweenInfo.new(0.1), { Transparency = 0.25 }):Play()
            TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundTransparency = 0.05 }):Play()
            task.delay(0.14, function()
                if btn.Parent then
                    TweenService:Create(st, TweenInfo.new(0.2), { Transparency = 0.78 }):Play()
                    TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundTransparency = 0.20 }):Play()
                end
            end)
            task.spawn(pcall, cb)
        end)
        return btn
    end

    function Tab:CreateSlider(cfg)
        local range = cfg.Range or { 0, 100 }
        local minV, maxV = tonumber(range[1]) or 0, tonumber(range[2]) or 100
        local inc, suffix = tonumber(cfg.Increment) or 1, tostring(cfg.Suffix or "")
        local val = math.clamp(tonumber(cfg.CurrentValue) or minV, minV, maxV)
        local cb = cfg.Callback or function() end
        local function fmt(n) return inc < 1 and string.format("%.2f", n) or tostring(math.floor(n + 0.5)) end

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 48); card.BackgroundColor3 = THEME.BG_CARD
        card.BackgroundTransparency = 0.22; card.BorderSizePixel = 0
        card.LayoutOrder = nextOrder(); card.ZIndex = 14; card.Parent = page
        makeCorner(card, 9); makeStroke(card, THEME.WHITE, 1, 0.87)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(0.68, -10, 0, 16); nameLbl.Position = UDim2.new(0, 11, 0, 5)
        nameLbl.BackgroundTransparency = 1; nameLbl.Text = tostring(cfg.Name or "Slider")
        nameLbl.TextColor3 = THEME.TEXT; nameLbl.Font = Enum.Font.GothamSemibold; nameLbl.TextSize = 11
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left; nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 15; nameLbl.Parent = card

        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(0.32, -10, 0, 16); valLbl.Position = UDim2.new(0.68, 0, 0, 5)
        valLbl.BackgroundTransparency = 1; valLbl.Text = fmt(val) .. suffix
        valLbl.TextColor3 = THEME.CYAN; valLbl.Font = Enum.Font.GothamBold; valLbl.TextSize = 10
        valLbl.TextXAlignment = Enum.TextXAlignment.Right; valLbl.ZIndex = 15; valLbl.Parent = card

        local hit = Instance.new("Frame")
        hit.Size = UDim2.new(1, -22, 0, 22); hit.Position = UDim2.new(0, 11, 0, 22)
        hit.BackgroundTransparency = 1; hit.Active = true; hit.ZIndex = 16; hit.Parent = card

        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, 0, 0, 6); track.Position = UDim2.new(0, 0, 0.5, -3)
        track.BackgroundColor3 = THEME.TRACK_OFF; track.BorderSizePixel = 0; track.ZIndex = 15; track.Parent = hit
        makeCorner(track, 3)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(0, 0, 1, 0); fill.BackgroundColor3 = THEME.WHITE
        fill.BorderSizePixel = 0; fill.ZIndex = 16; fill.Parent = track; makeCorner(fill, 3); addGrad(fill, 0)

        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(0.5, 0.5); knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = UDim2.new(0, 0, 0.5, 0); knob.BackgroundColor3 = THEME.WHITE
        knob.BorderSizePixel = 0; knob.ZIndex = 17; knob.Parent = track
        makeCorner(knob, 7); makeStroke(knob, THEME.CYAN, 1.8, 0.1)

        local function renderVal(v)
            val = math.clamp(v, minV, maxV)
            local alpha = math.clamp((val - minV) / math.max(0.0001, maxV - minV), 0, 1)
            fill.Size = UDim2.new(alpha, 0, 1, 0); knob.Position = UDim2.new(alpha, 0, 0.5, 0)
            valLbl.Text = fmt(val) .. suffix
        end
        renderVal(val)

        local sDrag, sInput = false, nil
        local function applyFromX(absX)
            local alpha = math.clamp((absX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
            local snapped = math.clamp(math.floor(((minV + alpha * (maxV - minV)) - minV) / inc + 0.5) * inc + minV, minV, maxV)
            if snapped ~= val then renderVal(snapped); task.spawn(pcall, cb, snapped) end
        end
        hit.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                sDrag = true; sInput = inp; applyFromX(inp.Position.X)
            end
        end)
        UserInputService.InputChanged:Connect(function(inp)
            if sDrag and (inp == sInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then applyFromX(inp.Position.X) end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if sDrag and (inp == sInput or inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                sDrag = false; sInput = nil
            end
        end)

        local h = {}
        function h:UpdateRange(nr) minV = tonumber(nr[1]) or minV; maxV = tonumber(nr[2]) or maxV; renderVal(val) end
        function h:UpdateValue(nv) renderVal(tonumber(nv) or val) end
        return h
    end

    function Tab:CreateInput(cfg)
        local cb = cfg.Callback or function() end
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 52); card.BackgroundColor3 = THEME.BG_CARD
        card.BackgroundTransparency = 0.22; card.BorderSizePixel = 0
        card.LayoutOrder = nextOrder(); card.ZIndex = 14; card.Parent = page
        makeCorner(card, 9); makeStroke(card, THEME.WHITE, 1, 0.87)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -20, 0, 15); lbl.Position = UDim2.new(0, 11, 0, 5)
        lbl.BackgroundTransparency = 1; lbl.Text = tostring(cfg.Name or "Input")
        lbl.TextColor3 = THEME.TEXT; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 10
        lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 15; lbl.Parent = card

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(1, -22, 0, 24); box.Position = UDim2.new(0, 11, 0, 22)
        box.BackgroundColor3 = THEME.BG_DARK; box.BackgroundTransparency = 0.2; box.BorderSizePixel = 0
        box.PlaceholderText = tostring(cfg.PlaceholderText or "Type here..."); box.PlaceholderColor3 = THEME.TEXT_DIM
        box.Text = ""; box.TextColor3 = THEME.TEXT; box.Font = Enum.Font.Gotham; box.TextSize = 11
        box.TextXAlignment = Enum.TextXAlignment.Left; box.ClearTextOnFocus = false; box.ZIndex = 16; box.Parent = card
        makeCorner(box, 6); makeStroke(box, THEME.CYAN, 1, 0.72)
        local pad = Instance.new("UIPadding", box); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8)
        box.FocusLost:Connect(function()
            local txt = box.Text
            if cfg.RemoveTextAfterFocusLost then box.Text = "" end
            task.spawn(pcall, cb, txt)
        end)
        return box
    end

    return Tab
end

-- Create All 7 Tabs
local DefaultTab       = CreateTab("Default")
local PlayerTab        = CreateTab("Player")
local GuardTab         = CreateTab("Guard")
local MiscellaneousTab = CreateTab("Misc")
local DetectiveTab     = CreateTab("Detective")
local GamemodeTab      = CreateTab("Gamemode")
local TeleportTab      = CreateTab("Teleport")

TweenService:Create(winScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale }):Play()

local guardFriendProtection = true
local hitAlertEnabled = true
local clearAllHitPopups = function() end

-- ============================================================
--  HITBOX 2000 + RED LEG GLOW + HIT / PULL / WEAPON ALERT ("!")
-- ============================================================
do
    local LEG_PARTS = {
        ["Left Leg"] = true, ["Right Leg"] = true,
        ["LeftUpperLeg"] = true, ["LeftLowerLeg"] = true, ["LeftFoot"] = true,
        ["RightUpperLeg"] = true, ["RightLowerLeg"] = true, ["RightFoot"] = true,
    }
    local targetHitboxes = {}

    local function clearTargetHitbox(plr)
        targetHitboxes[plr] = nil
        if plr then unregisterActivePower("hb2000_" .. tostring(plr.UserId)) end
        pcall(function()
            if not plr or not plr.Character then return end
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 1
                hrp.CanCollide = false; hrp.Massless = false
            end
            for _, obj in ipairs(plr.Character:GetDescendants()) do
                if obj.Name == "SGX_HitboxRedLeg" then obj:Destroy() end
            end
        end)
    end

    local function applyTargetHitbox2000(plr)
        if not plr or plr == LP then return end
        targetHitboxes[plr] = 2000
        registerActivePower("hb2000_" .. tostring(plr.UserId), "Hitbox 2000: " .. plr.DisplayName, function()
            clearTargetHitbox(plr)
        end)
    end

    RunService.Heartbeat:Connect(function()
        if not sg.Parent then return end
        for plr, sz in pairs(targetHitboxes) do
            pcall(function()
                if not plr or not plr.Parent then targetHitboxes[plr] = nil; return end
                local char = plr.Character; if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(sz, sz, sz)
                    hrp.Color = THEME.WHITE
                    hrp.Material = Enum.Material.SmoothPlastic
                    hrp.Transparency = 0.7
                    hrp.CanCollide = false
                    hrp.CanTouch = true
                    hrp.CanQuery = true
                    hrp.Massless = true
                end
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") and LEG_PARTS[part.Name] and not part:FindFirstChild("SGX_HitboxRedLeg") then
                        local light = Instance.new("PointLight")
                        light.Name = "SGX_HitboxRedLeg"; light.Color = Color3.fromRGB(255, 20, 20)
                        light.Brightness = 4; light.Range = 10; light.Parent = part
                        local glow = Instance.new("BoxHandleAdornment")
                        glow.Name = "SGX_HitboxRedLeg"; glow.Adornee = part
                        glow.Size = part.Size + Vector3.new(0.08, 0.08, 0.08)
                        glow.Color3 = Color3.fromRGB(255, 30, 30); glow.Transparency = 0.35
                        glow.ZIndex = 5; glow.Parent = part
                    end
                end
            end)
        end
    end)

    local activePopups, popupOrder, popupSeq, POPUP_DUR = {}, {}, 0, 7
    local function removePopupOrder(plr)
        for i = #popupOrder, 1, -1 do if popupOrder[i] == plr then table.remove(popupOrder, i) end end
    end

    local function dismissHitPopup(plr)
        local entry = activePopups[plr]
        if not entry or entry.closing then return end
        entry.closing = true; activePopups[plr] = nil; removePopupOrder(plr)
        pcall(function()
            if entry.timerTween then entry.timerTween:Cancel() end
            local tw = TweenService:Create(entry.card, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = UDim2.new(0, 260, 0, 0) })
            tw:Play(); tw.Completed:Connect(function() pcall(function() entry.slot:Destroy() end) end)
            task.delay(0.3, function() if entry.slot and entry.slot.Parent then entry.slot:Destroy() end end)
        end)
    end

    clearAllHitPopups = function()
        local keys = {}; for k in pairs(activePopups) do table.insert(keys, k) end
        for _, k in ipairs(keys) do dismissHitPopup(k) end
    end

    local function resetPopupTimer(entry, plr)
        entry.token = (entry.token or 0) + 1
        local tok = entry.token
        pcall(function()
            if entry.timerTween then entry.timerTween:Cancel() end
            entry.bar.Size = UDim2.new(1, 0, 0, 2)
            local tw = TweenService:Create(entry.bar, TweenInfo.new(POPUP_DUR, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
            entry.timerTween = tw; tw:Play()
        end)
        task.delay(POPUP_DUR, function()
            if sg.Parent and activePopups[plr] == entry and entry.token == tok then dismissHitPopup(plr) end
        end)
    end

    local function showHitPopup(attacker, reasonText)
        if not sg.Parent or not hitAlertEnabled or not attacker or attacker == LP then return end
        local existing = activePopups[attacker]
        if existing and not existing.closing then
            pcall(function() existing.subLbl.Text = reasonText end)
            resetPopupTimer(existing, attacker); return
        end
        while #popupOrder >= 3 do dismissHitPopup(popupOrder[1]) end
        popupSeq = popupSeq + 1

        local slot = Instance.new("Frame")
        slot.Size = UDim2.new(1, 0, 0, 46); slot.BackgroundTransparency = 1
        slot.LayoutOrder = -popupSeq; slot.ZIndex = 125; slot.Parent = topRightHolder

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 1, 0); card.Position = UDim2.new(0, 260, 0, 0)
        card.BackgroundColor3 = THEME.BG_DARK; card.BackgroundTransparency = 0.08
        card.BorderSizePixel = 0; card.ClipsDescendants = true; card.Active = true
        card.ZIndex = 126; card.Parent = slot
        makeCorner(card, 10); makeStroke(card, THEME.ROSE, 1.3, 0.25)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -76, 0, 16); nameLbl.Position = UDim2.new(0, 10, 0, 6)
        nameLbl.BackgroundTransparency = 1; nameLbl.Text = attacker.DisplayName
        nameLbl.TextColor3 = THEME.TEXT; nameLbl.Font = Enum.Font.GothamBlack; nameLbl.TextSize = 11
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left; nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 127; nameLbl.Parent = card

        local subLbl = Instance.new("TextLabel")
        subLbl.Size = UDim2.new(1, -76, 0, 14); subLbl.Position = UDim2.new(0, 10, 0, 23)
        subLbl.BackgroundTransparency = 1; subLbl.Text = reasonText
        subLbl.TextColor3 = THEME.ROSE; subLbl.Font = Enum.Font.GothamSemibold; subLbl.TextSize = 9
        subLbl.TextXAlignment = Enum.TextXAlignment.Left; subLbl.TextTruncate = Enum.TextTruncate.AtEnd
        subLbl.ZIndex = 127; subLbl.Parent = card

        local bangBtn = Instance.new("TextButton")
        bangBtn.Size = UDim2.new(0, 34, 0, 26); bangBtn.Position = UDim2.new(1, -58, 0.5, -13)
        bangBtn.BackgroundColor3 = THEME.WHITE; bangBtn.BackgroundTransparency = 0.04
        bangBtn.BorderSizePixel = 0; bangBtn.Text = "!"; bangBtn.TextColor3 = THEME.WHITE
        bangBtn.Font = Enum.Font.GothamBlack; bangBtn.TextSize = 16; bangBtn.ZIndex = 128; bangBtn.Parent = card
        makeCorner(bangBtn, 7)
        local bangGrad = addGrad(bangBtn, 30, THEME.ROSE, THEME.VIOLET)

        local xBtn = Instance.new("TextButton")
        xBtn.Size = UDim2.new(0, 20, 0, 26); xBtn.Position = UDim2.new(1, -22, 0.5, -13)
        xBtn.BackgroundTransparency = 1; xBtn.Text = "✕"; xBtn.TextColor3 = THEME.TEXT_DIM
        xBtn.Font = Enum.Font.GothamBold; xBtn.TextSize = 11; xBtn.ZIndex = 128; xBtn.Parent = card

        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0, 1); bar.Position = UDim2.new(0, 0, 1, 0)
        bar.Size = UDim2.new(1, 0, 0, 2); bar.BackgroundColor3 = THEME.ROSE
        bar.BorderSizePixel = 0; bar.ZIndex = 128; bar.Parent = card

        local entry = { slot = slot, card = card, subLbl = subLbl, bar = bar, closing = false, token = 0 }
        activePopups[attacker] = entry; table.insert(popupOrder, attacker)

        bangBtn.Activated:Connect(function()
            if entry.closing then return end
            applyTargetHitbox2000(attacker)
            pcall(function() bangGrad.Enabled = false; bangBtn.BackgroundColor3 = THEME.GREEN; bangBtn.Text = "✓" end)
            Notify("Hitbox 2000 Set", attacker.DisplayName .. " locked (2000)", 3)
            task.delay(0.26, function() dismissHitPopup(attacker) end)
        end)
        xBtn.Activated:Connect(function() dismissHitPopup(attacker) end)
        TweenService:Create(card, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
        resetPopupTimer(entry, attacker)
    end

    local function getPlayerFromPart(part)
        if not part then return nil, false end
        local isWep = (part:FindFirstAncestorOfClass("Tool") ~= nil)
        local cur = part
        while cur and cur ~= Workspace do
            if cur:IsA("Model") then
                local plr = Players:GetPlayerFromCharacter(cur)
                if plr and plr ~= LP then return plr, isWep end
            end
            cur = cur.Parent
        end
        return nil, false
    end

    local function getTagAttacker(hum)
        for _, tn in ipairs({ "creator", "Creator", "LastAttacker", "Attacker", "Pusher", "killer" }) do
            local tag = hum:FindFirstChild(tn)
            if tag and tag:IsA("ObjectValue") and tag.Value then
                if tag.Value:IsA("Player") and tag.Value ~= LP then return tag.Value
                elseif tag.Value:IsA("Model") then
                    local plr = Players:GetPlayerFromCharacter(tag.Value)
                    if plr and plr ~= LP then return plr end
                end
            end
        end
        return nil
    end

    local function findClosestAttacker(myPos, maxDist)
        local bestPlr, bestScore, bestWep = nil, math.huge, false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (hrp.Position - myPos).Magnitude
                    if d <= (maxDist or 22) then
                        local hasWep = (p.Character:FindFirstChildOfClass("Tool") ~= nil)
                        local score = hasWep and (d * 0.6) or d
                        if score < bestScore then bestScore = score; bestPlr = p; bestWep = hasWep end
                    end
                end
            end
        end
        return bestPlr, bestWep
    end

    local alertConns = {}
    local function hookLocalChar(char)
        for _, c in ipairs(alertConns) do pcall(function() c:Disconnect() end) end
        alertConns = {}
        if not char or not sg.Parent then return end
        local hum = char:WaitForChild("Humanoid", 5)
        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        if not hum or not hrp then return end

        local lastHp, lastVel = hum.Health, hrp.AssemblyLinearVelocity
        local lastTouchPlr, lastTouchTime, lastTouchWep, lastAlertTime = nil, 0, false, {}

        local function triggerAlert(attacker, reason)
            if not attacker or attacker == LP or not hitAlertEnabled or not sg.Parent then return end
            local now = tick()
            if now - (lastAlertTime[attacker] or 0) < 1.5 then return end
            lastAlertTime[attacker] = now
            showHitPopup(attacker, reason)
        end

        local function bindTouch(part)
            if not part:IsA("BasePart") then return end
            table.insert(alertConns, part.Touched:Connect(function(hit)
                if not hitAlertEnabled or not sg.Parent then return end
                local plr, isWep = getPlayerFromPart(hit)
                if plr then
                    lastTouchPlr = plr; lastTouchTime = tick(); lastTouchWep = isWep
                    if isWep then triggerAlert(plr, "Weapon attack!") end
                end
            end))
        end
        for _, ch in ipairs(char:GetChildren()) do bindTouch(ch) end
        table.insert(alertConns, char.ChildAdded:Connect(bindTouch))

        table.insert(alertConns, hum.HealthChanged:Connect(function(newHp)
            local dmg = lastHp - newHp; lastHp = newHp
            if not hitAlertEnabled or dmg < 0.5 or not sg.Parent then return end
            local now = tick()
            local attacker, viaWep = getTagAttacker(hum), false
            if attacker and attacker.Character and attacker.Character:FindFirstChildOfClass("Tool") then
                viaWep = true
            elseif lastTouchPlr and (now - lastTouchTime) <= 2.2 then
                attacker = lastTouchPlr; viaWep = lastTouchWep
            else
                attacker, viaWep = findClosestAttacker(hrp.Position, 24)
            end
            if attacker then
                triggerAlert(attacker, (viaWep and "Weapon hit" or "Hit you") .. "  •  -" .. math.floor(dmg + 0.5) .. " HP")
            end
        end))

        table.insert(alertConns, char.DescendantAdded:Connect(function(obj)
            if not hitAlertEnabled or not sg.Parent then return end
            if obj:IsA("BodyVelocity") or obj:IsA("LinearVelocity") or obj:IsA("VectorForce")
                or obj:IsA("AlignPosition") or obj:IsA("RopeConstraint") or obj:IsA("BodyForce") then
                local now = tick()
                local attacker = (lastTouchPlr and (now - lastTouchTime) <= 2.0) and lastTouchPlr or findClosestAttacker(hrp.Position, 16)
                if attacker then triggerAlert(attacker, "Pushed / Pulled you!") end
            end
        end))

        table.insert(alertConns, RunService.Heartbeat:Connect(function()
            if not sg.Parent or not hrp or not hrp.Parent then return end
            local curVel = hrp.AssemblyLinearVelocity
            if hitAlertEnabled then
                if Vector3.new(curVel.X - lastVel.X, 0, curVel.Z - lastVel.Z).Magnitude > 28 then
                    local now = tick()
                    local attacker = (lastTouchPlr and (now - lastTouchTime) <= 1.6) and lastTouchPlr or findClosestAttacker(hrp.Position, 14)
                    if attacker then triggerAlert(attacker, "Pushed / Pulled you!") end
                end
            end
            lastVel = curVel
        end))
    end

    if LP.Character then task.spawn(hookLocalChar, LP.Character) end
    LP.CharacterAdded:Connect(function(c) task.spawn(hookLocalChar, c) end)
end

-- ============================================================
--  DEFAULT TAB (LIVE COUNT + HIT ALERT + ACTIVE POWERS)
-- ============================================================
do
    local httpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
    local sessionId = tostring(LP.UserId) .. "_" .. tostring(math.random(100000, 999999))
    local cleanDBUrl = tostring(LIVE_DB_URL or ""):gsub("/+$", "")

    _G.SGXLeaveLive = function()
        if cleanDBUrl == "" or type(httpRequest) ~= "function" then return end
        pcall(function() httpRequest({ Url = cleanDBUrl .. "/active/" .. sessionId .. ".json", Method = "DELETE" }) end)
    end

    local liveCard = Instance.new("Frame")
    liveCard.Size = UDim2.new(1, 0, 0, 34); liveCard.BackgroundColor3 = THEME.BG_CARD
    liveCard.BackgroundTransparency = 0.16; liveCard.BorderSizePixel = 0
    liveCard.LayoutOrder = DefaultTab.NextOrder(); liveCard.ZIndex = 14; liveCard.Parent = DefaultTab.Page
    makeCorner(liveCard, 9); makeStroke(liveCard, THEME.GREEN, 1.1, 0.55)

    local liveDot = Instance.new("Frame")
    liveDot.Size = UDim2.new(0, 8, 0, 8); liveDot.Position = UDim2.new(0, 10, 0.5, -4)
    liveDot.BackgroundColor3 = THEME.GREEN; liveDot.BorderSizePixel = 0
    liveDot.ZIndex = 15; liveDot.Parent = liveCard; makeCorner(liveDot, 4)
    TweenService:Create(liveDot, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.72 }):Play()

    local liveLbl = Instance.new("TextLabel")
    liveLbl.Size = UDim2.new(0.62, -24, 1, 0); liveLbl.Position = UDim2.new(0, 24, 0, 0)
    liveLbl.BackgroundTransparency = 1
    liveLbl.Text = (cleanDBUrl ~= "") and "LIVE  •  Connecting..." or "LIVE  •  1 Active User"
    liveLbl.TextColor3 = THEME.GREEN; liveLbl.Font = Enum.Font.GothamBold; liveLbl.TextSize = 10
    liveLbl.TextXAlignment = Enum.TextXAlignment.Left; liveLbl.TextTruncate = Enum.TextTruncate.AtEnd
    liveLbl.ZIndex = 15; liveLbl.Parent = liveCard

    local srvLbl = Instance.new("TextLabel")
    srvLbl.Size = UDim2.new(0.38, -10, 1, 0); srvLbl.Position = UDim2.new(0.62, 0, 0, 0)
    srvLbl.BackgroundTransparency = 1
    srvLbl.Text = "Server: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers
    srvLbl.TextColor3 = THEME.CYAN; srvLbl.Font = Enum.Font.GothamBold; srvLbl.TextSize = 10
    srvLbl.TextXAlignment = Enum.TextXAlignment.Right; srvLbl.ZIndex = 15; srvLbl.Parent = liveCard

    local function updSrv()
        if sg.Parent then srvLbl.Text = "Server: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers end
    end
    Players.PlayerAdded:Connect(updSrv)
    Players.PlayerRemoving:Connect(function() task.defer(updSrv) end)

    task.spawn(function()
        while sg.Parent do
            updSrv()
            if cleanDBUrl ~= "" then
                local count, serverNow = nil, nil
                if type(httpRequest) == "function" then
                    pcall(function()
                        local res = httpRequest({
                            Url = cleanDBUrl .. "/active/" .. sessionId .. ".json", Method = "PUT",
                            Headers = { ["Content-Type"] = "application/json" }, Body = '{"t":{".sv":"timestamp"}}',
                        })
                        if res and res.Body then
                            local dec = HttpService:JSONDecode(res.Body)
                            if type(dec) == "table" and tonumber(dec.t) then serverNow = tonumber(dec.t) end
                        end
                    end)
                end
                pcall(function()
                    local raw = game:HttpGet(cleanDBUrl .. "/active.json")
                    if raw and raw ~= "null" then
                        local all = HttpService:JSONDecode(raw)
                        if type(all) == "table" then
                            local nowMs, c = serverNow or (os.time() * 1000), 0
                            for _, v in pairs(all) do
                                if type(v) == "table" and tonumber(v.t) and (nowMs - tonumber(v.t)) <= 45000 then c = c + 1 end
                            end
                            count = math.max(1, c)
                        end
                    end
                end)
                liveLbl.Text = count and ("LIVE  •  " .. count .. (count == 1 and " Active User" or " Active Users")) or "LIVE  •  Offline (Check URL)"
            end
            task.wait(15)
        end
    end)

    DefaultTab:CreateToggle({
        Name = "Hit / Pull Popup (! = Hitbox 2000)",
        CurrentValue = true,
        TrackActive = false,
        Callback = function(v)
            hitAlertEnabled = v
            if not v then clearAllHitPopups() end
        end
    })

    local activeSecLbl = DefaultTab:CreateSection("Active Powers (0)")
    local offAllBtn = DefaultTab:CreateButton({
        Name = "Turn OFF All Active Powers",
        Callback = function()
            local list = {}
            for _, info in pairs(ActivePowers) do table.insert(list, info.off) end
            for _, fn in ipairs(list) do pcall(fn) end
            Notify("Default", "All active powers turned OFF!", 3)
        end
    })
    offAllBtn.Visible = false

    local activeBox = Instance.new("Frame")
    activeBox.Size = UDim2.new(1, 0, 0, 0); activeBox.AutomaticSize = Enum.AutomaticSize.Y
    activeBox.BackgroundTransparency = 1; activeBox.LayoutOrder = DefaultTab.NextOrder()
    activeBox.ZIndex = 14; activeBox.Parent = DefaultTab.Page
    local abLayout = Instance.new("UIListLayout", activeBox)
    abLayout.Padding = UDim.new(0, 5); abLayout.SortOrder = Enum.SortOrder.LayoutOrder

    refreshActiveUI = function()
        if not activeBox.Parent then return end
        for _, ch in ipairs(activeBox:GetChildren()) do
            if not ch:IsA("UIListLayout") then ch:Destroy() end
        end
        local items = {}
        for k, info in pairs(ActivePowers) do
            table.insert(items, { key = k, label = info.label, off = info.off, order = info.order })
        end
        table.sort(items, function(a, b) return a.order < b.order end)
        activeSecLbl.Text = "ACTIVE POWERS (" .. #items .. ")"
        offAllBtn.Visible = (#items > 0)

        if #items == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 38); empty.BackgroundColor3 = THEME.BG_CARD
            empty.BackgroundTransparency = 0.45; empty.BorderSizePixel = 0
            empty.Text = "No powers active right now.\nTurn ON any feature or tap ! on Hit Alert."
            empty.TextColor3 = THEME.TEXT_DIM; empty.Font = Enum.Font.Gotham; empty.TextSize = 10
            empty.TextWrapped = true; empty.ZIndex = 15; empty.Parent = activeBox; makeCorner(empty, 8)
            return
        end

        for idx, item in ipairs(items) do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 32); row.BackgroundColor3 = THEME.BG_CARD
            row.BackgroundTransparency = 0.18; row.BorderSizePixel = 0; row.LayoutOrder = idx
            row.ZIndex = 15; row.Parent = activeBox
            makeCorner(row, 8); makeStroke(row, THEME.GREEN, 1, 0.72)

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 8, 0, 8); dot.Position = UDim2.new(0, 10, 0.5, -4)
            dot.BackgroundColor3 = THEME.GREEN; dot.BorderSizePixel = 0; dot.ZIndex = 16; dot.Parent = row
            makeCorner(dot, 4)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -72, 1, 0); lbl.Position = UDim2.new(0, 24, 0, 0)
            lbl.BackgroundTransparency = 1; lbl.Text = item.label; lbl.TextColor3 = THEME.TEXT
            lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 10
            lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.ZIndex = 16; lbl.Parent = row

            local offBtn = Instance.new("TextButton")
            offBtn.Size = UDim2.new(0, 40, 0, 22); offBtn.Position = UDim2.new(1, -46, 0.5, -11)
            offBtn.BackgroundColor3 = THEME.ROSE; offBtn.BackgroundTransparency = 0.15
            offBtn.BorderSizePixel = 0; offBtn.Text = "OFF"; offBtn.TextColor3 = THEME.WHITE
            offBtn.Font = Enum.Font.GothamBlack; offBtn.TextSize = 10; offBtn.ZIndex = 16; offBtn.Parent = row
            makeCorner(offBtn, 6)
            offBtn.Activated:Connect(function() pcall(item.off) end)
        end
    end
    refreshActiveUI()
end

-- ============================================================
--  SUB-GUI BUILDERS (GLASS THEME)
-- ============================================================
local function openAutoWalkGUI()
    local old = UI_PARENT:FindFirstChild("SGX_AutoWalkGlass"); if old then old:Destroy() end
    local waypoints = {
        Vector3.new(8126.35, 88.50, 3617.58),
        Vector3.new(8118.12, 81.51, 3575.48),
        Vector3.new(8116.68, 81.51, 3555.21),
    }
    local gui = Instance.new("ScreenGui")
    gui.Name = "SGX_AutoWalkGlass"; gui.ResetOnSpawn = false; gui.DisplayOrder = 2147483642; gui.Parent = UI_PARENT

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 186, 0, 88); frame.Position = UDim2.new(0.05, 0, 0.68, 0)
    frame.BackgroundColor3 = THEME.BG_DARK; frame.BackgroundTransparency = 0.14
    frame.BorderSizePixel = 0; frame.Active = true; frame.Parent = gui
    makeCorner(frame, 12); addGrad(makeStroke(frame, THEME.WHITE, 1.3, 0.45), 35)

    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 28); hdr.BackgroundColor3 = THEME.BG_SIDE; hdr.BackgroundTransparency = 0.35
    hdr.BorderSizePixel = 0; hdr.Active = true; hdr.Parent = frame; makeCorner(hdr, 12); makeDraggable(hdr, frame)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -54, 1, 0); title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1; title.Text = "AutoWalk • N&N"; title.TextColor3 = THEME.CYAN
    title.Font = Enum.Font.GothamBold; title.TextSize = 11; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = hdr

    local mini = Instance.new("TextButton")
    mini.Size = UDim2.new(0, 22, 0, 22); mini.Position = UDim2.new(1, -46, 0, 3); mini.BackgroundTransparency = 1
    mini.Text = "—"; mini.TextColor3 = THEME.TEXT; mini.Font = Enum.Font.GothamBold; mini.TextSize = 13; mini.Parent = hdr

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 22, 0, 22); close.Position = UDim2.new(1, -24, 0, 3); close.BackgroundTransparency = 1
    close.Text = "✕"; close.TextColor3 = THEME.ROSE; close.Font = Enum.Font.GothamBold; close.TextSize = 12; close.Parent = hdr

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(1, -20, 0, 38); toggle.Position = UDim2.new(0, 10, 0, 38)
    toggle.BackgroundColor3 = THEME.BTN_BG; toggle.BorderSizePixel = 0; toggle.Text = "AUTO WALK : OFF"
    toggle.TextColor3 = THEME.TEXT; toggle.Font = Enum.Font.GothamBlack; toggle.TextSize = 11; toggle.Parent = frame
    makeCorner(toggle, 8); local tGrad = addGrad(toggle, 0, THEME.GREEN, THEME.CYAN); tGrad.Enabled = false

    local walking, minimized = false, false
    mini.Activated:Connect(function()
        minimized = not minimized; toggle.Visible = not minimized
        frame.Size = minimized and UDim2.new(0, 186, 0, 28) or UDim2.new(0, 186, 0, 88)
        mini.Text = minimized and "+" or "—"
    end)
    close.Activated:Connect(function() walking = false; gui:Destroy() end)
    toggle.Activated:Connect(function()
        walking = not walking
        toggle.Text = walking and "AUTO WALK : ON" or "AUTO WALK : OFF"
        tGrad.Enabled = walking
        toggle.BackgroundColor3 = walking and THEME.WHITE or THEME.BTN_BG
        if not walking then
            local char = LP.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and char.PrimaryPart then hum:MoveTo(char.PrimaryPart.Position) end
        end
    end)

    task.spawn(function()
        while gui.Parent do
            if walking then
                for _, pt in ipairs(waypoints) do
                    if not walking or not gui.Parent then break end
                    local char = LP.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then hum:MoveTo(pt); hum.MoveToFinished:Wait(); task.wait(0.5)
                    else task.wait(0.3) end
                end
            end
            task.wait(0.1)
        end
    end)
end

local function openIncinerationGUI()
    local old = UI_PARENT:FindFirstChild("SGX_IncinGlass"); if old then old:Destroy() end
    local dataFolder = Workspace:FindFirstChild("Data")
    local incin = dataFolder and dataFolder:FindFirstChild("IncinerationRoom")
    if not incin then Notify("Incineration", "Room not found yet! Try inside Coffin Room.", 4); return end
    local doorParent, misc = incin:FindFirstChild("EntryDoor"), incin:FindFirstChild("Misc")

    local gui = Instance.new("ScreenGui")
    gui.Name = "SGX_IncinGlass"; gui.ResetOnSpawn = false; gui.DisplayOrder = 2147483642; gui.Parent = UI_PARENT

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 212, 0, 88); frame.Position = UDim2.new(0.5, -106, 0.35, 0)
    frame.BackgroundColor3 = THEME.BG_DARK; frame.BackgroundTransparency = 0.14
    frame.BorderSizePixel = 0; frame.Active = true; frame.Parent = gui
    makeCorner(frame, 12); addGrad(makeStroke(frame, THEME.WHITE, 1.3, 0.45), 35)

    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 28); hdr.BackgroundColor3 = THEME.BG_SIDE; hdr.BackgroundTransparency = 0.35
    hdr.BorderSizePixel = 0; hdr.Active = true; hdr.Parent = frame; makeCorner(hdr, 12); makeDraggable(hdr, frame)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -54, 1, 0); title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1; title.Text = "Incineration • N&N"; title.TextColor3 = THEME.CYAN
    title.Font = Enum.Font.GothamBold; title.TextSize = 11; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = hdr

    local mini = Instance.new("TextButton")
    mini.Size = UDim2.new(0, 22, 0, 22); mini.Position = UDim2.new(1, -46, 0, 3); mini.BackgroundTransparency = 1
    mini.Text = "—"; mini.TextColor3 = THEME.TEXT; mini.Font = Enum.Font.GothamBold; mini.TextSize = 13; mini.Parent = hdr

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 22, 0, 22); close.Position = UDim2.new(1, -24, 0, 3); close.BackgroundTransparency = 1
    close.Text = "✕"; close.TextColor3 = THEME.ROSE; close.Font = Enum.Font.GothamBold; close.TextSize = 12; close.Parent = hdr

    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(1, -20, 0, 36); tBtn.Position = UDim2.new(0, 10, 0, 38)
    tBtn.BackgroundColor3 = THEME.BTN_BG; tBtn.BorderSizePixel = 0; tBtn.Text = "Remove Plane & Door [OFF]"
    tBtn.TextColor3 = THEME.TEXT; tBtn.Font = Enum.Font.GothamBold; tBtn.TextSize = 11; tBtn.Parent = frame
    makeCorner(tBtn, 8); local tGrad = addGrad(tBtn, 0, THEME.GREEN, THEME.CYAN); tGrad.Enabled = false

    local toggled, minimized, storedPlane, storedDoor, planeParent = false, false, nil, nil, nil
    mini.Activated:Connect(function()
        minimized = not minimized; tBtn.Visible = not minimized
        frame.Size = minimized and UDim2.new(0, 212, 0, 28) or UDim2.new(0, 212, 0, 88)
        mini.Text = minimized and "+" or "—"
    end)
    close.Activated:Connect(function() gui:Destroy() end)
    tBtn.Activated:Connect(function()
        toggled = not toggled
        tGrad.Enabled = toggled
        tBtn.BackgroundColor3 = toggled and THEME.WHITE or THEME.BTN_BG
        tBtn.Text = toggled and "Remove Plane & Door [ON]" or "Remove Plane & Door [OFF]"
        if toggled then
            if misc then
                for _, ch in ipairs(misc:GetChildren()) do
                    local pl = ch:FindFirstChild("Plane.022")
                    if pl then storedPlane = pl; planeParent = ch; pl.Parent = nil end
                end
            end
            if doorParent then
                local d = doorParent:FindFirstChild("IncinDoor")
                if d then storedDoor = d; d.Parent = nil end
            end
        else
            if storedPlane and planeParent then storedPlane.Parent = planeParent end
            if storedDoor and doorParent then storedDoor.Parent = doorParent end
        end
    end)
end

local function openFollowPlayerGUI()
    local old = UI_PARENT:FindFirstChild("SGX_FollowGlass"); if old then old:Destroy() end
    local followEnabled, faceTarget, minimized, targetPlr = false, false, false, nil
    local followDist, followSpeed, followConn = 5, 10, nil

    local gui = Instance.new("ScreenGui")
    gui.Name = "SGX_FollowGlass"; gui.ResetOnSpawn = false
    gui.DisplayOrder = 2147483643; gui.IgnoreGuiInset = true; gui.Parent = UI_PARENT

    local introBg = Instance.new("Frame")
    introBg.Size = UDim2.new(1, 0, 1, 0); introBg.BackgroundColor3 = Color3.fromRGB(5, 8, 16)
    introBg.BackgroundTransparency = 0.25; introBg.ZIndex = 100; introBg.Parent = gui

    local introTxt = Instance.new("TextLabel")
    introTxt.AnchorPoint = Vector2.new(0.5, 0.5); introTxt.Position = UDim2.new(0.5, 0, 0.5, 0)
    introTxt.Size = UDim2.new(1, 0, 0, 80); introTxt.BackgroundTransparency = 1
    introTxt.Text = "NANI & NITHISH"; introTxt.Font = Enum.Font.GothamBlack; introTxt.TextSize = 20
    introTxt.TextColor3 = THEME.CYAN; introTxt.TextTransparency = 1; introTxt.ZIndex = 101; introTxt.Parent = introBg
    local ig = makeStroke(introTxt, THEME.VIOLET, 0, 1)

    TweenService:Create(introTxt, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), { TextTransparency = 0, TextSize = 42 }):Play()
    TweenService:Create(ig, TweenInfo.new(0.6), { Thickness = 2, Transparency = 0.2 }):Play()
    task.wait(0.9)
    TweenService:Create(introTxt, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { TextTransparency = 1, TextSize = 62 }):Play()
    TweenService:Create(ig, TweenInfo.new(0.35), { Transparency = 1, Thickness = 0 }):Play()
    TweenService:Create(introBg, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
    task.wait(0.35); introBg:Destroy()

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 248, 0, 344); main.Position = UDim2.new(0.5, -124, 0.5, -172)
    main.BackgroundColor3 = THEME.BG_DARK; main.BackgroundTransparency = 0.12
    main.ClipsDescendants = true; main.Active = true; main.Parent = gui
    makeCorner(main, 14); addGrad(makeStroke(main, THEME.WHITE, 1.5, 0.35), 35)

    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 38); hdr.BackgroundColor3 = THEME.BG_SIDE; hdr.BackgroundTransparency = 0.3
    hdr.BorderSizePixel = 0; hdr.Active = true; hdr.Parent = main; makeDraggable(hdr, main)

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, -68, 1, 0); hTitle.Position = UDim2.new(0, 12, 0, 0)
    hTitle.BackgroundTransparency = 1; hTitle.Text = "Follow Player • NANI & NITHISH"
    hTitle.TextColor3 = THEME.CYAN; hTitle.Font = Enum.Font.GothamBlack; hTitle.TextSize = 10
    hTitle.TextXAlignment = Enum.TextXAlignment.Left; hTitle.Parent = hdr

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 26, 0, 26); minBtn.Position = UDim2.new(1, -56, 0, 6); minBtn.BackgroundTransparency = 1
    minBtn.Text = "—"; minBtn.TextColor3 = THEME.TEXT; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 14; minBtn.Parent = hdr

    local clsBtn = Instance.new("TextButton")
    clsBtn.Size = UDim2.new(0, 26, 0, 26); clsBtn.Position = UDim2.new(1, -30, 0, 6); clsBtn.BackgroundTransparency = 1
    clsBtn.Text = "✕"; clsBtn.TextColor3 = THEME.ROSE; clsBtn.Font = Enum.Font.GothamBold; clsBtn.TextSize = 13; clsBtn.Parent = hdr

    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, 0, 1, -38); content.Position = UDim2.new(0, 0, 0, 38)
    content.BackgroundTransparency = 1; content.BorderSizePixel = 0
    content.ScrollBarThickness = 2; content.ScrollBarImageColor3 = THEME.CYAN
    content.CanvasSize = UDim2.new(0, 0, 0, 0); content.AutomaticCanvasSize = Enum.AutomaticSize.Y; content.Parent = main
    Instance.new("UIListLayout", content).Padding = UDim.new(0, 7)
    local cp = Instance.new("UIPadding", content)
    cp.PaddingTop = UDim.new(0, 8); cp.PaddingBottom = UDim.new(0, 10); cp.PaddingLeft = UDim.new(0, 12); cp.PaddingRight = UDim.new(0, 12)

    local function sec(t)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 14); l.BackgroundTransparency = 1; l.Text = t
        l.TextColor3 = THEME.TEXT_DIM; l.Font = Enum.Font.GothamBold; l.TextSize = 9
        l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = content
    end

    sec("TARGET")
    local pScroll = Instance.new("ScrollingFrame")
    pScroll.Size = UDim2.new(1, 0, 0, 96); pScroll.BackgroundTransparency = 1; pScroll.BorderSizePixel = 0
    pScroll.ScrollBarThickness = 2; pScroll.ScrollBarImageColor3 = THEME.CYAN
    pScroll.CanvasSize = UDim2.new(0, 0, 0, 0); pScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; pScroll.Parent = content
    Instance.new("UIListLayout", pScroll).Padding = UDim.new(0, 4)

    local curLbl = Instance.new("TextLabel")
    curLbl.Size = UDim2.new(1, 0, 0, 15); curLbl.BackgroundTransparency = 1; curLbl.Text = "TARGET: NONE"
    curLbl.TextColor3 = THEME.TEXT; curLbl.Font = Enum.Font.GothamBold; curLbl.TextSize = 10
    curLbl.TextXAlignment = Enum.TextXAlignment.Left; curLbl.Parent = content

    local function refresh()
        for _, v in ipairs(pScroll:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, -6, 0, 26); b.BackgroundColor3 = (targetPlr == p) and THEME.VIOLET or THEME.BG_CARD
                b.BorderSizePixel = 0; b.Text = "  " .. p.Name; b.TextColor3 = THEME.TEXT
                b.Font = Enum.Font.GothamMedium; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left
                b.Parent = pScroll; makeCorner(b, 6)
                b.Activated:Connect(function()
                    targetPlr = p; curLbl.Text = "TARGET: " .. string.upper(p.Name); curLbl.TextColor3 = THEME.CYAN; refresh()
                end)
            end
        end
    end
    refresh()
    local pAddConn = Players.PlayerAdded:Connect(refresh)
    local pRemConn = Players.PlayerRemoving:Connect(function() task.defer(refresh) end)

    sec("CONTROLS")
    local function mkTog(text, cb)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 32); row.BackgroundColor3 = THEME.BG_CARD; row.BackgroundTransparency = 0.2
        row.Parent = content; makeCorner(row, 8)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.7, 0, 1, 0); l.Position = UDim2.new(0, 10, 0, 0); l.BackgroundTransparency = 1
        l.Text = text; l.TextColor3 = THEME.TEXT; l.Font = Enum.Font.GothamMedium; l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = row
        local ind = Instance.new("Frame")
        ind.Size = UDim2.new(0, 34, 0, 18); ind.Position = UDim2.new(1, -44, 0.5, -9)
        ind.BackgroundColor3 = THEME.TRACK_OFF; ind.Parent = row; makeCorner(ind, 9)
        local ig2 = addGrad(ind, 0); ig2.Enabled = false
        local kn = Instance.new("Frame")
        kn.Size = UDim2.new(0, 14, 0, 14); kn.Position = UDim2.new(0, 2, 0.5, -7)
        kn.BackgroundColor3 = THEME.WHITE; kn.Parent = ind; makeCorner(kn, 7)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = row
        local st = false
        btn.Activated:Connect(function()
            st = not st; cb(st); ig2.Enabled = st; ind.BackgroundColor3 = st and THEME.WHITE or THEME.TRACK_OFF
            TweenService:Create(kn, TweenInfo.new(0.18), { Position = st and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) }):Play()
        end)
    end
    mkTog("Enable Follow", function(s) followEnabled = s end)
    mkTog("Face Target", function(s) faceTarget = s end)

    local dLbl = Instance.new("TextLabel")
    dLbl.Size = UDim2.new(1, 0, 0, 14); dLbl.BackgroundTransparency = 1; dLbl.Text = "DISTANCE: " .. followDist
    dLbl.TextColor3 = THEME.CYAN; dLbl.Font = Enum.Font.GothamBold; dLbl.TextSize = 10
    dLbl.TextXAlignment = Enum.TextXAlignment.Left; dLbl.Parent = content

    local sHit = Instance.new("Frame")
    sHit.Size = UDim2.new(1, 0, 0, 22); sHit.BackgroundTransparency = 1; sHit.Active = true; sHit.Parent = content
    local sBg = Instance.new("Frame")
    sBg.Size = UDim2.new(1, 0, 0, 6); sBg.Position = UDim2.new(0, 0, 0.5, -3)
    sBg.BackgroundColor3 = THEME.TRACK_OFF; sBg.Parent = sHit; makeCorner(sBg, 3)
    local sFill = Instance.new("Frame")
    sFill.Size = UDim2.new(followDist / 50, 0, 1, 0); sFill.BackgroundColor3 = THEME.WHITE
    sFill.Parent = sBg; makeCorner(sFill, 3); addGrad(sFill, 0)
    local sKnob = Instance.new("Frame")
    sKnob.AnchorPoint = Vector2.new(0.5, 0.5); sKnob.Size = UDim2.new(0, 14, 0, 14)
    sKnob.Position = UDim2.new(followDist / 50, 0, 0.5, 0); sKnob.BackgroundColor3 = THEME.WHITE
    sKnob.Parent = sBg; makeCorner(sKnob, 7)

    local sd, si = false, nil
    local function updDist(x)
        local p = math.clamp((x - sBg.AbsolutePosition.X) / math.max(1, sBg.AbsoluteSize.X), 0, 1)
        sFill.Size = UDim2.new(p, 0, 1, 0); sKnob.Position = UDim2.new(p, 0, 0.5, 0)
        followDist = math.floor(p * 50); dLbl.Text = "DISTANCE: " .. followDist
    end
    sHit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            sd = true; si = inp; updDist(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if sd and (inp == si or inp.UserInputType == Enum.UserInputType.MouseMovement) then updDist(inp.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if sd and (inp == si or inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            sd = false; si = nil
        end
    end)

    minBtn.Activated:Connect(function()
        minimized = not minimized; content.Visible = not minimized; minBtn.Text = minimized and "+" or "—"
        TweenService:Create(main, TweenInfo.new(0.28, Enum.EasingStyle.Quart), { Size = minimized and UDim2.new(0, 248, 0, 38) or UDim2.new(0, 248, 0, 344) }):Play()
    end)
    clsBtn.Activated:Connect(function()
        followEnabled = false
        if followConn then followConn:Disconnect() end
        pAddConn:Disconnect(); pRemConn:Disconnect(); gui:Destroy()
    end)
    followConn = RunService.RenderStepped:Connect(function(dt)
        if not gui.Parent then return end
        if followEnabled and targetPlr and targetPlr.Character then
            local tHRP = targetPlr.Character:FindFirstChild("HumanoidRootPart")
            local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and myHRP then
                local goal = faceTarget and (CFrame.new(myHRP.Position, tHRP.Position) * CFrame.new(0, 0, followDist)) or (tHRP.CFrame * CFrame.new(0, 0, followDist))
                myHRP.CFrame = myHRP.CFrame:Lerp(goal, math.clamp(followSpeed * dt, 0, 1))
            end
        end
    end)
end

-- ============================================================
--  PLAYER TAB
-- ============================================================
do
    local wsEnabled, wsValue, wsConn = false, 16, nil
    local infJumpConn, noclipConn, origCollision = nil, nil, {}
    local playerEspOn, autoSwing = false, false

    PlayerTab:CreateToggle({
        Name = "Walk Speed Enable", CurrentValue = false,
        Callback = function(state)
            wsEnabled = state
            if wsConn then wsConn:Disconnect(); wsConn = nil end
            if not state then
                local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            else
                wsConn = RunService.Heartbeat:Connect(function()
                    if not sg.Parent then return end
                    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum.WalkSpeed = wsValue end
                end)
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Walk Speed", Range = { 16, 200 }, Increment = 1, CurrentValue = 16,
        Callback = function(v) wsValue = v end
    })

    PlayerTab:CreateToggle({
        Name = "Infinite Jump", CurrentValue = false,
        Callback = function(val)
            if infJumpConn then infJumpConn:Disconnect(); infJumpConn = nil end
            if val then
                infJumpConn = UserInputService.JumpRequest:Connect(function()
                    if not sg.Parent then return end
                    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
            end
        end
    })

    PlayerTab:CreateToggle({
        Name = "NoClip", CurrentValue = false,
        Callback = function(val)
            if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
            if val then
                noclipConn = RunService.Stepped:Connect(function()
                    if not sg.Parent or not LP.Character then return end
                    for _, part in ipairs(LP.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide == true then
                            origCollision[part] = true; part.CanCollide = false
                        end
                    end
                end)
            else
                for part in pairs(origCollision) do
                    if part and part:IsA("BasePart") then part.CanCollide = true end
                end
                origCollision = {}
            end
        end
    })

    local function applySquidESP(plr)
        if not playerEspOn or plr == LP or not plr.Character or plr.Character:FindFirstChild("SquidESP") then return end
        local hl = Instance.new("Highlight")
        hl.Name = "SquidESP"; hl.FillColor = Color3.fromRGB(255, 0, 0)
        hl.OutlineColor = THEME.WHITE; hl.FillTransparency = 0.5; hl.Parent = plr.Character
    end

    PlayerTab:CreateToggle({
        Name = "Player ESP", CurrentValue = false,
        Callback = function(val)
            playerEspOn = val
            for _, p in ipairs(Players:GetPlayers()) do
                if val then applySquidESP(p)
                elseif p.Character then
                    local hl = p.Character:FindFirstChild("SquidESP"); if hl then hl:Destroy() end
                end
            end
        end
    })

    local function bindEspChar(plr)
        if plr == LP then return end
        plr.CharacterAdded:Connect(function()
            task.wait(0.6); if sg.Parent and playerEspOn then applySquidESP(plr) end
        end)
    end
    for _, p in ipairs(Players:GetPlayers()) do bindEspChar(p) end
    Players.PlayerAdded:Connect(bindEspChar)

    -- Bulk Kill All
    do
        local KA_SIZE = Vector3.new(100000000, 100000000, 100000000)
        local killAll, kaFriend, kaQueue, kaActive, kaCache = false, true, {}, 0, {}

        local function kaDetectFriends()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local ok, isF = pcall(function() return p:IsFriendsWith(LP.UserId) end)
                    kaCache[p] = (ok and isF) and true or nil
                end
            end
        end

        local function kaQueuePlayers(list)
            for _, p in ipairs(list) do
                if p and p ~= LP and (not kaFriend or not kaCache[p]) then kaQueue[p] = true end
            end
        end

        local kaLast = 0
        RunService.Heartbeat:Connect(function()
            if not sg.Parent then return end
            if killAll and kaActive < 2 then
                local todo = {}
                for p in pairs(kaQueue) do if p and p.Parent then table.insert(todo, p) end end
                if #todo > 0 then
                    kaQueue = {}
                    for i = 1, #todo, 10 do
                        local b = {}
                        for j = i, math.min(i + 9, #todo) do table.insert(b, todo[j]) end
                        kaActive = kaActive + 1
                        task.spawn(function()
                            for _, p in ipairs(b) do
                                if p ~= LP and (not kaFriend or not kaCache[p]) and p.Character then
                                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                                    if hrp then hrp.Size = KA_SIZE; hrp.Transparency = 1; hrp.CanCollide = false end
                                end
                            end
                            task.wait(0.1); kaActive = math.max(0, kaActive - 1)
                        end)
                    end
                end
            end
            local now = os.time()
            if now - kaLast >= 3 then
                kaLast = now; kaDetectFriends()
                if killAll then
                    local need = {}
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and (not kaFriend or not kaCache[p]) and p.Character then
                            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                            if hrp and hrp.Size ~= KA_SIZE then table.insert(need, p) end
                        end
                    end
                    if #need > 0 then kaQueuePlayers(need) end
                end
            end
        end)

        local function bindKA(p)
            if p == LP then return end
            p.CharacterAdded:Connect(function()
                task.wait(0.3); if sg.Parent and killAll and (not kaFriend or not kaCache[p]) then kaQueuePlayers({ p }) end
            end)
        end
        for _, p in ipairs(Players:GetPlayers()) do bindKA(p) end
        Players.PlayerAdded:Connect(function(p) task.wait(0.5); kaDetectFriends(); bindKA(p); if killAll then kaQueuePlayers({ p }) end end)
        Players.PlayerRemoving:Connect(function(p) kaCache[p] = nil; kaQueue[p] = nil end)

        PlayerTab:CreateToggle({
            Name = "Kill All Players", CurrentValue = false,
            Callback = function(v) killAll = v; if v then kaQueuePlayers(Players:GetPlayers()) end end
        })
        PlayerTab:CreateToggle({
            Name = "Friend Protection (Kill All)", CurrentValue = true, TrackActive = false,
            Callback = function(v) kaFriend = v; kaDetectFriends(); if killAll then kaQueuePlayers(Players:GetPlayers()) end end
        })
    end

    PlayerTab:CreateToggle({ Name = "Auto Swing ON/OFF", CurrentValue = false, Callback = function(v) autoSwing = v end })
    task.spawn(function()
        while sg.Parent and task.wait(0.1) do
            if autoSwing then
                local tool = LP.Character and LP.Character:FindFirstChildOfClass("Tool")
                if tool then pcall(function() tool:Activate() end) end
            end
        end
    end)

    PlayerTab:CreateSection("Baby Pickup (Fast + Instant Back)")
    local autoBaby, lastBaby = false, {}
    PlayerTab:CreateToggle({
        Name = "Auto Baby Pickup", CurrentValue = false,
        Callback = function(val)
            autoBaby = val
            if val then
                task.spawn(function()
                    while autoBaby and sg.Parent do
                        for _, obj in ipairs(Workspace:GetDescendants()) do
                            if not autoBaby or not sg.Parent then break end
                            if obj:IsA("ProximityPrompt") and obj.Name == "PickupPrompt"
                                and obj.Parent and obj.Parent.Parent and obj.Parent.Parent.Name == "BabyPickup" then
                                local now = tick()
                                if not lastBaby[obj] or now - lastBaby[obj] >= 0.05 then
                                    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                                    if hrp and obj.Parent:IsA("BasePart") then
                                        local origCF = hrp.CFrame
                                        pcall(function() hrp.CFrame = CFrame.new(obj.Parent.Position + Vector3.new(0, 3, 0)) end)
                                        pcall(function()
                                            if obj.HoldDuration > 0 then fireproximityprompt(obj, obj.HoldDuration) else fireproximityprompt(obj) end
                                        end)
                                        pcall(function() hrp.CFrame = origCF end)
                                        lastBaby[obj] = tick()
                                    end
                                end
                            end
                        end
                        task.wait(0.05)
                    end
                end)
            end
        end
    })
end

-- ============================================================
--  GUARD TAB
-- ============================================================
do
    local autoHit, autoClean, cleanTPBack, lastCleanFired = false, false, true, {}

    GuardTab:CreateToggle({
        Name = "Friend Protection", CurrentValue = true, TrackActive = false,
        Callback = function(v)
            guardFriendProtection = v
            Notify("Friend Protection", v and "ON (Friends Safe)" or "OFF (No Protection)", 3)
        end
    })

    GuardTab:CreateToggle({
        Name = "Auto Kill (Universal - Any Gun)", CurrentValue = false,
        Callback = function(v)
            autoHit = v
            if v then
                task.spawn(function()
                    local weaponHit, weaponFired, onGunUsed
                    pcall(function()
                        weaponHit   = ReplicatedStorage:WaitForChild("Local", 10):WaitForChild("GunSystem", 10):WaitForChild("Network", 10):WaitForChild("WeaponHit", 10)
                        weaponFired = ReplicatedStorage.Local.GunSystem.Network:WaitForChild("WeaponFired", 10)
                        onGunUsed   = ReplicatedStorage:WaitForChild("Remotes", 10):WaitForChild("onGunUsed", 10)
                    end)
                    if not weaponHit or not weaponFired then
                        Notify("Auto Kill", "Gun remotes not found in this game.", 4); return
                    end
                    while autoHit and sg.Parent do
                        task.wait(0.15)
                        if not autoHit or not sg.Parent then break end
                        local char = LP.Character
                        local myHRP = char and char:FindFirstChild("HumanoidRootPart")
                        if not myHRP then continue end
                        local gun = char:FindFirstChildWhichIsA("Tool") or (LP.Backpack and LP.Backpack:FindFirstChildWhichIsA("Tool"))
                        if not gun then continue end
                        if onGunUsed then pcall(function() onGunUsed:FireServer() end) end
                        for _, tPlr in ipairs(Players:GetPlayers()) do
                            if tPlr == LP or not tPlr.Character then continue end
                            if guardFriendProtection then
                                local ok, isF = pcall(function() return LP:IsFriendsWith(tPlr.UserId) end)
                                if ok and isF then continue end
                            end
                            local tc = tPlr.Character
                            local hum = tc:FindFirstChildOfClass("Humanoid")
                            local tHRP = tc:FindFirstChild("HumanoidRootPart")
                            if not hum or not tHRP then continue end
                            local part = tc:FindFirstChild("Head") or tHRP
                            local dist = (myHRP.Position - part.Position).Magnitude
                            local dir  = (part.Position - myHRP.Position).Unit
                            local args = {
                                gun,
                                { p = part.Position, pid = 1, part = part, d = dist, maxDist = dist + 100, h = hum, m = Enum.Material.Plastic, n = dir, t = tick(), sid = math.random(10, 999) }
                            }
                            pcall(function() weaponFired:FireServer(gun, { myHRP.Position, dir }) end)
                            pcall(function() weaponHit:FireServer(table.unpack(args)) end)
                        end
                    end
                end)
            end
        end
    })

    local function safeFireCleanPrompt(prompt)
        if not prompt or not prompt:IsA("ProximityPrompt") then return end
        local now = tick()
        if lastCleanFired[prompt] and now - lastCleanFired[prompt] < 0.01 then return end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp or not prompt.Parent or not prompt.Parent:IsA("BasePart") then return end
        local origPos = hrp.CFrame
        local origDist, origEn, origLOS, origHold = prompt.MaxActivationDistance, prompt.Enabled, prompt.RequiresLineOfSight, prompt.HoldDuration
        pcall(function()
            prompt.MaxActivationDistance = 9999; prompt.Enabled = true
            prompt.RequiresLineOfSight = false; prompt.HoldDuration = 0.05
            hrp.CFrame = CFrame.new(prompt.Parent.Position + Vector3.new(0, 5, 0))
            fireproximityprompt(prompt, 0.05)
        end)
        task.wait(0.01)
        if cleanTPBack then pcall(function() hrp.CFrame = origPos end) end
        task.wait(0.005)
        pcall(function()
            prompt.MaxActivationDistance = origDist; prompt.Enabled = origEn
            prompt.RequiresLineOfSight = origLOS; prompt.HoldDuration = origHold
        end)
        lastCleanFired[prompt] = tick()
    end

    RunService.Heartbeat:Connect(function()
        if not autoClean or not sg.Parent then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local model = Workspace:FindFirstChild(plr.Name)
                if model then
                    for _, pn in ipairs({ "HumanoidRootPart", "Head", "UpperTorso", "Torso" }) do
                        local pt = model:FindFirstChild(pn)
                        if pt then
                            for _, ch in ipairs(pt:GetChildren()) do
                                if ch:IsA("ProximityPrompt") and (ch.Name == "Clean" or ch.ActionText == "Clean Up") then
                                    task.spawn(safeFireCleanPrompt, ch)
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    GuardTab:CreateToggle({ Name = "Auto Clean (100x/sec)", CurrentValue = false, Callback = function(v) autoClean = v end })
    GuardTab:CreateToggle({ Name = "Teleport Back After Clean", CurrentValue = true, TrackActive = false, Callback = function(v) cleanTPBack = v end })

    GuardTab:CreateSection("Kitchen")
    local origDurations, promptConn, interactRange, autoInteractLoop = {}, nil, 15, nil

    GuardTab:CreateToggle({
        Name = "Instant Interact (Tap, No Hold)", CurrentValue = false,
        Callback = function(val)
            if promptConn then promptConn:Disconnect(); promptConn = nil end
            if val then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") then origDurations[obj] = obj.HoldDuration; obj.HoldDuration = 0 end
                end
                promptConn = Workspace.DescendantAdded:Connect(function(obj)
                    if obj:IsA("ProximityPrompt") then origDurations[obj] = obj.HoldDuration; obj.HoldDuration = 0 end
                end)
            else
                for pr, dur in pairs(origDurations) do if pr and pr.Parent then pr.HoldDuration = dur end end
                origDurations = {}
            end
        end
    })

    GuardTab:CreateSlider({ Name = "Interact Range", Range = { 10, 100 }, Increment = 1, Suffix = " studs", CurrentValue = 15, Callback = function(v) interactRange = v end })

    GuardTab:CreateToggle({
        Name = "Auto Interact (auto complete prompts)", CurrentValue = false,
        Callback = function(val)
            _G.AutoInteract = val
            if autoInteractLoop then task.cancel(autoInteractLoop); autoInteractLoop = nil end
            if val then
                autoInteractLoop = task.spawn(function()
                    while _G.AutoInteract and sg.Parent do
                        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            for _, pr in ipairs(Workspace:GetDescendants()) do
                                if pr:IsA("ProximityPrompt") and pr.Enabled and pr.Parent and pr.Parent:IsA("BasePart") then
                                    if (hrp.Position - pr.Parent.Position).Magnitude <= interactRange then
                                        pcall(function() fireproximityprompt(pr) end)
                                    end
                                end
                            end
                        end
                        task.wait(0.08)
                    end
                end)
            end
        end
    })

    GuardTab:CreateSection("Coffin Room")
    local autoPickup, autoBurn, autoCoffinTP = false, false, false
    local coffinCF = CFrame.new(8115.72949, 81.5116348, 3563.58252)

    GuardTab:CreateToggle({
        Name = "Auto Pickup Body", CurrentValue = false,
        Callback = function(val)
            autoPickup = val
            if val then
                task.spawn(function()
                    while autoPickup and sg.Parent do
                        task.wait(0.3)
                        pcall(function()
                            local pc = Workspace.Data.IncinerationRoom:FindFirstChild("PickupCoffins")
                            if pc then
                                for _, v in ipairs(pc:GetChildren()) do
                                    local p = v:FindFirstChild("Main") and v.Main:FindFirstChild("Pickup")
                                    if p then fireproximityprompt(p) end
                                end
                            end
                        end)
                    end
                end)
            end
        end
    })

    GuardTab:CreateToggle({
        Name = "Auto Burn", CurrentValue = false,
        Callback = function(val)
            autoBurn = val
            if val then
                task.spawn(function()
                    while autoBurn and sg.Parent do
                        task.wait(0.3)
                        pcall(function()
                            local bp = Workspace.Data.IncinerationRoom:FindFirstChild("Burn") and Workspace.Data.IncinerationRoom.Burn:FindFirstChild("Burn")
                            if bp then fireproximityprompt(bp) end
                        end)
                    end
                end)
            end
        end
    })

    GuardTab:CreateButton({ Name = "Auto Walk", Callback = function() openAutoWalkGUI(); Notify("Auto Walk", "Glass AutoWalk GUI opened!", 3) end })
    GuardTab:CreateToggle({ Name = "Enable Auto Teleport", CurrentValue = false, Callback = function(v) autoCoffinTP = v end })

    RunService.Heartbeat:Connect(function()
        if not autoCoffinTP or not sg.Parent then return end
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - coffinCF.Position).Magnitude > 65 then root.CFrame = coffinCF * CFrame.new(0, 3, 0) end
    end)

    GuardTab:CreateToggle({
        Name = "Cutscene Remover", CurrentValue = false,
        Callback = function(v)
            HookState.cutsceneEnabled = v
            if v then
                ensureMetaHook()
                pcall(function()
                    local mode = LP.PlayerScripts.Client.GameHandler.GameModeSystem
                    if mode and mode:IsA("LocalScript") then mode.Disabled = true end
                end)
            end
        end
    })

    local function hookDeathRespawn(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then hum.Died:Connect(function() if sg.Parent and HookState.cutsceneEnabled then pcall(function() LP:LoadCharacter() end) end end) end
    end
    if LP.Character then task.spawn(hookDeathRespawn, LP.Character) end
    LP.CharacterAdded:Connect(hookDeathRespawn)

    task.spawn(function()
        while sg.Parent and task.wait(0.5) do
            if HookState.cutsceneEnabled then
                pcall(function()
                    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
                        local n = g.Name:lower()
                        if g:IsA("ScreenGui") and (n:find("death") or n:find("cutscene") or n:find("black") or n:find("fade") or n:find("end") or n:find("tele")) then
                            g:Destroy()
                        end
                    end
                    for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
                        if s:IsA("LocalScript") and not s.Disabled then
                            local ln = s.Name:lower()
                            if ln:find("cutscene") or ln:find("gamemode") or ln:find("handler") or ln:find("system") then s.Disabled = true end
                        end
                    end
                end)
            end
        end
    end)

    local antiAfkLoaded = false
    GuardTab:CreateButton({
        Name = "Anti AFK • NANI & NITHISH",
        Callback = function()
            if antiAfkLoaded then Notify("Anti AFK", "Already active!", 3); return end
            antiAfkLoaded = true
            LP.Idled:Connect(function() pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end) end)
            RunService.Heartbeat:Connect(function()
                if not sg.Parent then return end
                pcall(function()
                    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum:Move(Vector3.new(0, 0, 0), true) end
                end)
            end)
            task.spawn(function()
                while sg.Parent and task.wait(math.random(40, 70)) do
                    pcall(function()
                        local cam = Workspace.CurrentCamera
                        if cam then cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(math.random(-1, 1) * 0.05), 0) end
                        VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new())
                    end)
                end
            end)
            Notify("Anti AFK", "Anti AFK active by NANI & NITHISH!", 4)
        end
    })

    GuardTab:CreateSection("Coffin Room Door Gui")
    GuardTab:CreateButton({ Name = "Coffin Door Remove", Callback = openIncinerationGUI })
end

-- ============================================================
--  MISCELLANEOUS TAB
-- ============================================================
do
    MiscellaneousTab:CreateSection("Hitbox Expander")
    do
        local hbEnabled, hbFriend, hbSize = false, true, Vector3.new(16, 16, 16)
        local hbQueue, hbActive, hbFriends, hbCustom = {}, 0, {}, {}

        local function resetHB(plr)
            local hrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 1; hrp.CanCollide = true end
        end
        local function isProt(plr) return (hbFriend and hbFriends[plr.UserId]) or hbCustom[plr.Name] or false end
        local function detectFriends()
            local c = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                    local ok, isF = pcall(function() return p:IsFriendsWith(LP.UserId) end)
                    if ok and isF then c[p.UserId] = true end
                end
            end
            hbFriends = c
        end
        local function queueHB(list)
            for _, p in ipairs(list) do
                if p ~= LP then if not isProt(p) then hbQueue[p] = true else resetHB(p) end end
            end
        end

        local hbLast = 0
        RunService.Heartbeat:Connect(function()
            if not sg.Parent then return end
            if hbEnabled and hbActive < 2 then
                local todo = {}; for p in pairs(hbQueue) do if p and p.Parent then table.insert(todo, p) end end
                if #todo > 0 then
                    hbQueue = {}; hbActive = hbActive + 1
                    task.spawn(function()
                        for _, p in ipairs(todo) do
                            if p ~= LP and not isProt(p) and p.Character then
                                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                                if hrp then hrp.Size = hbSize; hrp.Transparency = 1; hrp.CanCollide = false end
                            elseif p ~= LP then resetHB(p) end
                        end
                        task.wait(0.1); hbActive = math.max(0, hbActive - 1)
                    end)
                end
            end
            local t = os.time()
            if t - hbLast >= 3 then
                hbLast = t; detectFriends()
                if hbEnabled then
                    local need = {}
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and not isProt(p) and p.Character then
                            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                            if hrp and hrp.Size ~= hbSize then table.insert(need, p) end
                        end
                    end
                    if #need > 0 then queueHB(need) end
                end
            end
        end)

        local function bindHB(p)
            p.CharacterAdded:Connect(function() task.wait(0.3); if sg.Parent and hbEnabled then queueHB({ p }) end end)
        end
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then bindHB(p) end end
        Players.PlayerAdded:Connect(function(p) task.wait(0.5); detectFriends(); bindHB(p); if hbEnabled then queueHB({ p }) end end)
        Players.PlayerRemoving:Connect(function(p) hbFriends[p.UserId] = nil; hbCustom[p.Name] = nil; hbQueue[p] = nil end)

        MiscellaneousTab:CreateToggle({
            Name = "Hitbox Expander", CurrentValue = false,
            Callback = function(v)
                hbEnabled = v
                if v then queueHB(Players:GetPlayers()) else
                    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then resetHB(p) end end
                end
            end
        })
        MiscellaneousTab:CreateToggle({
            Name = "Friend Protection (Hitbox)", CurrentValue = true, TrackActive = false,
            Callback = function(v) hbFriend = v; detectFriends(); if hbEnabled then queueHB(Players:GetPlayers()) end end
        })
        MiscellaneousTab:CreateSlider({
            Name = "Hitbox Size", Range = { 16, 500 }, Increment = 1, CurrentValue = 16,
            Callback = function(v) hbSize = Vector3.new(v, v, v); if hbEnabled then queueHB(Players:GetPlayers()) end end
        })
        MiscellaneousTab:CreateInput({
            Name = "Add Username To Protect", PlaceholderText = "Exact username", RemoveTextAfterFocusLost = false,
            Callback = function(username)
                if username ~= "" then
                    hbCustom[username] = true
                    for _, p in ipairs(Players:GetPlayers()) do if p.Name == username then resetHB(p) end end
                    if hbEnabled then queueHB(Players:GetPlayers()) end
                    Notify("Protected", "Added " .. username, 3)
                end
            end
        })
    end

    MiscellaneousTab:CreateSection("Tp to safe place")
    do
        local autoTP, tpDone, lastPos, hpThresh, maxHp = false, false, nil, 50, 100
        local safePos, platSize, safePlat = Vector3.new(0, 200, 0), Vector3.new(10, 1, 10), nil
        local hpSlider = MiscellaneousTab:CreateSlider({ Name = "Health Threshold", Range = { 1, maxHp }, Increment = 1, CurrentValue = hpThresh, Callback = function(v) hpThresh = v end })

        MiscellaneousTab:CreateToggle({
            Name = "Auto Safe TP", CurrentValue = false,
            Callback = function(v)
                autoTP = v
                if v then tpDone = false else
                    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    if tpDone and lastPos and hrp then hrp.CFrame = CFrame.new(lastPos) end
                    if safePlat and safePlat.Parent then safePlat:Destroy(); safePlat = nil end
                    tpDone = false
                end
            end
        })

        RunService.Heartbeat:Connect(function()
            if not sg.Parent then return end
            local char = LP.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum then return end
            if hum.MaxHealth ~= maxHp then
                maxHp = hum.MaxHealth; hpSlider:UpdateRange({ 1, math.max(1, maxHp) })
                if hpThresh > maxHp then hpThresh = maxHp; hpSlider:UpdateValue(maxHp) end
            end
            if autoTP then
                if hum.Health > hpThresh then lastPos = hrp.Position end
                if hum.Health <= hpThresh and not tpDone then
                    tpDone = true
                    safePlat = Instance.new("Part"); safePlat.Size = platSize; safePlat.Anchored = true
                    safePlat.Position = safePos - Vector3.new(0, platSize.Y / 2 + 0.5, 0)
                    safePlat.BrickColor = BrickColor.new("Really black"); safePlat.Parent = Workspace
                    hrp.CFrame = CFrame.new(safePos)
                end
            end
        end)

        local lastGround, spacePlat, trackGround = nil, nil, true
        RunService.Heartbeat:Connect(function()
            if not sg.Parent or not trackGround then return end
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp and hrp.Position.Y < 5000 then lastGround = hrp.CFrame end
        end)

        MiscellaneousTab:CreateToggle({
            Name = "Tp To Safe Place", CurrentValue = false,
            Callback = function(v)
                local char = LP.Character or LP.CharacterAdded:Wait()
                local hrp = char:WaitForChild("HumanoidRootPart", 5); if not hrp then return end
                if v then
                    trackGround = false
                    local target = Vector3.new(0, 1000000000, 0)
                    spacePlat = Instance.new("Part"); spacePlat.Anchored = true; spacePlat.Size = Vector3.new(200, 5, 200)
                    spacePlat.Position = target - Vector3.new(0, 4, 0); spacePlat.BrickColor = BrickColor.new("Bright blue")
                    spacePlat.Material = Enum.Material.Plastic; spacePlat.Name = "UltraSpacePlatform"; spacePlat.Parent = Workspace
                    hrp.CFrame = CFrame.new(target + Vector3.new(0, 3, 0)); hrp.Velocity = Vector3.zero
                else
                    if lastGround then hrp.CFrame = lastGround + Vector3.new(0, 2, 0); hrp.Velocity = Vector3.zero end
                    if spacePlat and spacePlat.Parent then spacePlat:Destroy() end
                    spacePlat = nil; trackGround = true
                end
            end
        })
    end

    do
        local fmConns = {}
        local function addFM(p)
            if not p.Character or p.Character:FindFirstChild("FrontmanHighlight") then return end
            local hl = Instance.new("Highlight"); hl.Name = "FrontmanHighlight"
            hl.FillColor = Color3.fromRGB(255, 255, 0); hl.OutlineColor = Color3.fromRGB(255, 215, 0)
            hl.FillTransparency = 0.3; hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = p.Character
        end
        local function remFM(p)
            local hl = p.Character and p.Character:FindFirstChild("FrontmanHighlight"); if hl then hl:Destroy() end
        end
        local function scanFM()
            for _, p in ipairs(Players:GetPlayers()) do remFM(p); if p:GetAttribute("IsFrontman") then addFM(p) end end
        end
        MiscellaneousTab:CreateToggle({
            Name = "Frontman Highlighter", CurrentValue = false,
            Callback = function(v)
                if v then
                    scanFM()
                    local function hook(p)
                        table.insert(fmConns, p:GetAttributeChangedSignal("IsFrontman"):Connect(scanFM))
                        table.insert(fmConns, p.CharacterAdded:Connect(function() task.wait(0.5); if p:GetAttribute("IsFrontman") then addFM(p) end end))
                    end
                    for _, p in ipairs(Players:GetPlayers()) do hook(p) end
                    table.insert(fmConns, Players.PlayerAdded:Connect(hook))
                else
                    for _, p in ipairs(Players:GetPlayers()) do remFM(p) end
                    for _, c in ipairs(fmConns) do pcall(function() c:Disconnect() end) end
                    fmConns = {}
                end
            end
        })
    end

    MiscellaneousTab:CreateSection("Attach To Player GUI")
    MiscellaneousTab:CreateButton({
        Name = "Follow Player GUI",
        Callback = function() Notify("Loading", "Opening Follow Player • NANI & NITHISH...", 2.5); task.spawn(openFollowPlayerGUI) end
    })

    MiscellaneousTab:CreateSection("Wins Farm")
    local farmOn = false
    MiscellaneousTab:CreateToggle({ Name = "Enable Farm (Player & Guard)", CurrentValue = false, Callback = function(v) farmOn = v end })
    task.spawn(function()
        while sg.Parent and task.wait(0.1) do
            if farmOn then pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExtraLifePurchase"):InvokeServer() end) end
        end
    end)

    MiscellaneousTab:CreateSection("Flying")
    local flying, flySpeed, flyAccel = false, 50, 1
    local function startFlyLoop()
        task.spawn(function()
            local char = LP.Character or LP.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart", 5); local hum = char:WaitForChild("Humanoid", 5)
            if not hrp or not hum then return end
            local bv = Instance.new("BodyVelocity"); bv.MaxForce = Vector3.new(1e5, 1e5, 1e5); bv.Velocity = Vector3.zero; bv.Parent = hrp
            local bg = Instance.new("BodyGyro"); bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5); bg.CFrame = hrp.CFrame; bg.Parent = hrp
            local curVel, hoverY = Vector3.zero, hrp.Position.Y
            while flying and sg.Parent and hrp.Parent do
                local cam = Workspace.CurrentCamera
                if cam then
                    local moveDir = hum.MoveDirection
                    local vertical = moveDir.Magnitude < 0.05 and ((hoverY - hrp.Position.Y) * 2) or (moveDir.Magnitude * math.sin(cam.CFrame.LookVector.Y) * flySpeed)
                    if moveDir.Magnitude >= 0.05 then hoverY = hrp.Position.Y end
                    curVel = curVel:Lerp((moveDir * flySpeed) + Vector3.new(0, vertical, 0), flyAccel)
                    bv.Velocity = curVel; bg.CFrame = CFrame.new(hrp.Position, hrp.Position + cam.CFrame.LookVector)
                end
                RunService.RenderStepped:Wait()
            end
            bv:Destroy(); bg:Destroy()
        end)
    end
    MiscellaneousTab:CreateToggle({ Name = "Enable Fly", CurrentValue = false, Callback = function(v) flying = v; if v then startFlyLoop() end end })
    MiscellaneousTab:CreateSlider({ Name = "Max Speed", Range = { 0, 500 }, Increment = 5, Suffix = " Speed", CurrentValue = 50, Callback = function(v) flySpeed = v end })
    MiscellaneousTab:CreateSlider({ Name = "Acceleration", Range = { 0.05, 1 }, Increment = 0.05, Suffix = " Smooth", CurrentValue = 1, Callback = function(v) flyAccel = v end })

    MiscellaneousTab:CreateSection("Graphics & Performance")
    do
        local savedWorld = {}
        local function saveObj(obj)
            if savedWorld[obj] then return end
            local d = {}
            if obj:IsA("BasePart") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
                d.Transparency = obj.Transparency; d.Material = obj.Material; d.Reflectance = obj.Reflectance
            end
            if obj:IsA("Decal") or obj:IsA("Texture") then d.Transparency = obj.Transparency end
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Beam") then d.Enabled = obj.Enabled end
            savedWorld[obj] = d
        end
        MiscellaneousTab:CreateToggle({
            Name = "SUPER ULTRA MODE (Max FPS)", CurrentValue = false,
            Callback = function(v)
                if v then
                    for _, obj in ipairs(Workspace:GetDescendants()) do saveObj(obj) end
                    Lighting.GlobalShadows = false; Lighting.FogEnd = 99999999; Lighting.Brightness = 1
                    Lighting.EnvironmentDiffuseScale = 0; Lighting.EnvironmentSpecularScale = 0
                    for _, eff in ipairs(Lighting:GetChildren()) do if eff:IsA("PostEffect") then eff.Enabled = false end end
                    for _, obj in ipairs(Workspace:GetDescendants()) do
                        if obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency = 1
                        elseif obj:IsA("Part") or obj:IsA("MeshPart") or obj:IsA("UnionOperation") then
                            obj.Material = Enum.Material.SmoothPlastic; obj.Reflectance = 0
                            local ln = obj.Name:lower()
                            obj.Transparency = (ln:match("floor") or ln:match("base") or ln:match("ground") or (obj.CanCollide and obj.Size.Y < 5)) and 0 or 1
                        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Beam") then obj.Enabled = false end
                    end
                    if LP.Character then
                        for _, x in ipairs(LP.Character:GetDescendants()) do if x:IsA("Accessory") or x:IsA("Hat") then x:Destroy() end end
                        for _, p in ipairs(LP.Character:GetChildren()) do if p:IsA("Part") then p.Color = Color3.fromRGB(0, 0, 0) end end
                    end
                else
                    for obj, d in pairs(savedWorld) do
                        if obj and obj.Parent then for prop, val in pairs(d) do pcall(function() obj[prop] = val end) end end
                    end
                    Lighting.GlobalShadows = true; Lighting.FogEnd = 100000; Lighting.Brightness = 2
                    Lighting.EnvironmentDiffuseScale = 1; Lighting.EnvironmentSpecularScale = 1
                    Notify("Super Ultra OFF", "Graphics reset!", 3)
                end
            end
        })

        local fullBright = false
        local origLight = { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient }
        local function applyBright()
            Lighting.Brightness = 10; Lighting.ClockTime = 12; Lighting.FogEnd = 999999
            Lighting.GlobalShadows = false; Lighting.Ambient = THEME.WHITE
        end
        MiscellaneousTab:CreateToggle({
            Name = "Full Brightness", CurrentValue = false,
            Callback = function(v)
                fullBright = v
                if v then applyBright() else for k, val in pairs(origLight) do Lighting[k] = val end end
            end
        })
        RunService.RenderStepped:Connect(function() if fullBright and sg.Parent then applyBright() end end)
    end
end

-- ============================================================
--  DETECTIVE TAB
-- ============================================================
do
    local DetMod, extraLifeUsed = { running = false }, false
    local function getInstancesRoot()
        local cur = Workspace
        for _, n in ipairs({ "Data", "Detective", "Evidence", "Instances" }) do
            cur = cur:FindFirstChild(n); if not cur then return nil end
        end
        return cur
    end

    DetectiveTab:CreateSection("Auto Evidence Collector")
    DetectiveTab:CreateToggle({
        Name = "Auto Collect Evidence", CurrentValue = false,
        Callback = function(v)
            if not v then DetMod.running = false; return end
            if DetMod.running then return end
            DetMod.running = true
            task.spawn(function()
                local root = getInstancesRoot(); if not root then DetMod.running = false; return end
                local orig = nil
                for _, folder in ipairs(root:GetChildren()) do
                    if not DetMod.running or not sg.Parent then break end
                    local ppart = folder:FindFirstChild("PPart")
                    local prompt = ppart and ppart:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt and prompt.Enabled and prompt.Parent and prompt.Parent:IsA("BasePart") then
                        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            if not orig then orig = hrp.CFrame end
                            pcall(function() hrp.CFrame = CFrame.new(prompt.Parent.Position + Vector3.new(0, 3, 0)) end)
                            task.wait(0.09)
                            pcall(function() if prompt.HoldDuration > 0 then fireproximityprompt(prompt, prompt.HoldDuration) else fireproximityprompt(prompt) end end)
                            task.wait(0.18)
                        end
                        task.wait(0.1)
                    end
                end
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if orig and hrp then pcall(function() hrp.CFrame = orig end) end
                DetMod.running = false
            end)
        end
    })

    DetectiveTab:CreateButton({
        Name = "Submit Evidence",
        Callback = function()
            pcall(function()
                local prompt = Workspace.Data.Detective.Boat["Speedy Bowrider"].RearPart.Attachment.ProximityPrompt
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if not prompt or not hrp then return end
                local origCF = hrp.CFrame
                local origDist, origEn, origLOS, origHold = prompt.MaxActivationDistance, prompt.Enabled, prompt.RequiresLineOfSight, prompt.HoldDuration
                prompt.MaxActivationDistance = 50; prompt.Enabled = true; prompt.RequiresLineOfSight = false; prompt.HoldDuration = 0.5
                hrp.CFrame = CFrame.new(prompt.Parent.Parent.Position + Vector3.new(0, 2, 0))
                task.wait(0.2); pcall(function() fireproximityprompt(prompt, 0.5) end); task.wait(0.6)
                prompt.MaxActivationDistance = origDist; prompt.Enabled = origEn; prompt.RequiresLineOfSight = origLOS; prompt.HoldDuration = origHold
                hrp.CFrame = origCF
            end)
        end
    })

    DetectiveTab:CreateButton({
        Name = "Activate Extra Life",
        Callback = function()
            if extraLifeUsed then return end
            pcall(function() ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ExtraLifePurchase"):InvokeServer() end)
            extraLifeUsed = true
        end
    })

    DetectiveTab:CreateButton({
        Name = "Teleport To Boat",
        Callback = function()
            local char = LP.Character
            if char then char:WaitForChild("HumanoidRootPart", 5).CFrame = CFrame.new(-2908.92, -786.00, 15485.87) end
        end
    })
end

-- ============================================================
--  GAMEMODE TAB
-- ============================================================
do
    GamemodeTab:CreateSection("Red Light & Green Light")
    task.spawn(function()
        while sg.Parent and task.wait(1) do
            if not HookState.rlglRemote then
                local map = Workspace:FindFirstChild("Map")
                local rlgl = map and map:FindFirstChild("RedLightGreenLight")
                local ev = rlgl and rlgl:FindFirstChild("Remotes") and rlgl.Remotes:FindFirstChild("RemoteEvent")
                if ev then HookState.rlglRemote = ev; if HookState.rlglBlocking then ensureMetaHook() end end
            end
        end
    end)
    GamemodeTab:CreateToggle({ Name = "Godmode RLGL", CurrentValue = false, Callback = function(v) HookState.rlglBlocking = v; if v then ensureMetaHook() end end })

    GamemodeTab:CreateSection("Rebellion")
    GamemodeTab:CreateButton({
        Name = "TP to FRONTMAN ROOM",
        Callback = function()
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(7945.63, 120.43, 3618.87) end
        end
    })

    GamemodeTab:CreateSection("Hide & Seek")
    local hsEspOn = false
    local function applyHS(plr)
        if plr == LP or not hsEspOn or not plr.Character then return end
        local char = plr.Character
        if char:FindFirstChild("ESPHighlight") then char.ESPHighlight:Destroy() end
        local col = char:FindFirstChild("Vest_red") and Color3.fromRGB(255, 0, 0) or (char:FindFirstChild("Vest_blue") and Color3.fromRGB(0, 0, 255) or THEME.WHITE)
        local hl = Instance.new("Highlight"); hl.Name = "ESPHighlight"
        hl.FillColor = col; hl.FillTransparency = 0.5; hl.OutlineColor = col; hl.OutlineTransparency = 0; hl.Parent = char
    end
    GamemodeTab:CreateToggle({
        Name = "Red/Blue Esp", CurrentValue = false,
        Callback = function(v)
            hsEspOn = v
            for _, p in ipairs(Players:GetPlayers()) do
                if v then applyHS(p)
                else local hl = p.Character and p.Character:FindFirstChild("ESPHighlight"); if hl then hl:Destroy() end end
            end
        end
    })
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then p.CharacterAdded:Connect(function() task.wait(1); if sg.Parent then applyHS(p) end end) end end
    Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() task.wait(1); if sg.Parent then applyHS(p) end end) end)

    local exitConn, exitHL = nil, {}
    local function applyExitESP()
        local map = Workspace:FindFirstChild("Map")
        local doors = map and map:FindFirstChild("HideNSeek") and map.HideNSeek:FindFirstChild("Elements") and map.HideNSeek.Elements:FindFirstChild("ExitDoors")
        if not doors then return end
        for _, v in ipairs(doors:GetChildren()) do
            if (v:IsA("Model") or v:IsA("Part")) and not exitHL[v] then
                local hl = Instance.new("Highlight"); hl.Name = "CustomHighlight"
                hl.FillColor = Color3.fromRGB(255, 0, 0); hl.FillTransparency = 0.5
                hl.OutlineColor = THEME.WHITE; hl.OutlineTransparency = 0; hl.Parent = v; exitHL[v] = hl
            end
        end
    end
    GamemodeTab:CreateToggle({
        Name = "Exit Doors ESP", CurrentValue = false,
        Callback = function(v)
            if exitConn then exitConn:Disconnect(); exitConn = nil end
            if v then
                applyExitESP(); exitConn = Workspace.DescendantAdded:Connect(function() task.wait(0.2); applyExitESP() end)
            else
                for _, hl in pairs(exitHL) do pcall(function() hl:Destroy() end) end; exitHL = {}
            end
        end
    })

    GamemodeTab:CreateSection("Jump Rope")
    GamemodeTab:CreateButton({
        Name = "TP TO END",
        Callback = function()
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(-60.38, 144.82, -7.07) end
        end
    })

    GamemodeTab:CreateSection("Glass Bridge")
    local glassEspOn = false
    local function addGlassHL(part, isSafe)
        if not part or not part.Parent then return end
        local old = part:FindFirstChild("GlassHighlight"); if old then old:Destroy() end
        local hl = Instance.new("Highlight"); hl.Name = "GlassHighlight"
        hl.FillColor = isSafe and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
        hl.FillTransparency = 0.4; hl.OutlineColor = THEME.WHITE; hl.OutlineTransparency = 0
        hl.Adornee = part; hl.Parent = part
        task.spawn(function()
            while glassEspOn and sg.Parent and hl.Parent do
                hl.FillTransparency = 0.3 + 0.2 * math.sin(tick() * 5); task.wait(0.05)
            end
        end)
    end
    local function scanGlass()
        local map = Workspace:FindFirstChild("Map")
        local glasses = map and map:FindFirstChild("Glass") and map.Glass:FindFirstChild("Glasses")
        if not glasses then return false end
        for _, obj in ipairs(glasses:GetChildren()) do if obj:IsA("BasePart") then addGlassHL(obj, obj.CanCollide) end end
        return true
    end
    GamemodeTab:CreateToggle({
        Name = "Glass ESP", CurrentValue = false,
        Callback = function(v)
            glassEspOn = v
            if v then
                if not scanGlass() then
                    task.spawn(function()
                        local ok = pcall(function() Workspace:WaitForChild("Map", 30):WaitForChild("Glass", 30):WaitForChild("Glasses", 30) end)
                        if ok and glassEspOn and sg.Parent then task.wait(2); scanGlass() end
                    end)
                end
            else
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("Highlight") and obj.Name == "GlassHighlight" then obj:Destroy() end
                end
            end
        end
    })

    GamemodeTab:CreateSection("Sky Squid")
    local antiFall, lastSafePos = false, nil
    task.spawn(function()
        while sg.Parent and task.wait(0.2) do
            if antiFall then
                local char = LP.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local hit = Workspace:FindPartOnRay(Ray.new(root.Position, Vector3.new(0, -6, 0)), char)
                    if hit and hit.CanCollide and not hit.Name:lower():find("kill") then lastSafePos = root.Position end
                end
            end
        end
    end)
    task.spawn(function()
        while sg.Parent and task.wait(0.15) do
            if antiFall and LP.Character then
                local char = LP.Character
                pcall(function() local fd = char:FindFirstChild("FallDamage"); if fd then fd:Destroy() end end)
                pcall(function()
                    for _, v in ipairs(char:GetDescendants()) do if v:IsA("HingeConstraint") or v:IsA("BallSocketConstraint") then v.Enabled = false end end
                    for _, v in ipairs(Workspace:GetDescendants()) do
                        if v:IsA("TouchTransmitter") and v.Parent and v.Parent.Name:lower():find("kill") then v.Parent.CanTouch = false end
                    end
                end)
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    pcall(function() root.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0) end)
                    if lastSafePos and root.Position.Y < lastSafePos.Y - 15 then root.CFrame = CFrame.new(lastSafePos + Vector3.new(0, 2, 0)) end
                end
            end
        end
    end)
    GamemodeTab:CreateToggle({ Name = "Anti Fall", CurrentValue = false, Callback = function(v) antiFall = v end })

    local godTouch, godConns = {}, {}
    local function isMyWeapon(part) return LP.Character and part:IsDescendantOf(LP.Character) and part.Parent and part.Parent:IsA("Tool") end
    GamemodeTab:CreateToggle({
        Name = "Godmode (Jump one time)", CurrentValue = false,
        Callback = function(v)
            if v then
                local char = LP.Character or LP.CharacterAdded:Wait()
                local hum = char:WaitForChild("Humanoid", 5); if not hum then return end
                hum.MaxHealth = math.huge; hum.Health = hum.MaxHealth
                godConns.Health = hum.HealthChanged:Connect(function(h) if h < hum.MaxHealth then hum.Health = hum.MaxHealth end end)
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.CanTouch and not isMyWeapon(obj) then godTouch[obj] = true; obj.CanTouch = false end
                end
                godConns.Desc = Workspace.DescendantAdded:Connect(function(obj)
                    task.wait(); if obj:IsA("BasePart") and obj.CanTouch and not isMyWeapon(obj) then godTouch[obj] = true; obj.CanTouch = false end
                end)
                for _, obj in ipairs(char:GetDescendants()) do if obj:IsA("RemoteEvent") or obj:IsA("BindableEvent") then obj:Destroy() end end
                godConns.CharEv = char.DescendantAdded:Connect(function(obj) if obj:IsA("RemoteEvent") or obj:IsA("BindableEvent") then obj:Destroy() end end)
                godConns.Void = RunService.Heartbeat:Connect(function()
                    local r = char:FindFirstChild("HumanoidRootPart")
                    if r and r.Position.Y < -10 then r.CFrame = CFrame.new(0, 50, 0) end
                end)
                godConns.Fall = hum.StateChanged:Connect(function(_, new) if new == Enum.HumanoidStateType.Freefall then hum:ChangeState(Enum.HumanoidStateType.Physics) end end)
            else
                for p in pairs(godTouch) do if p and p:IsDescendantOf(Workspace) then p.CanTouch = true end end; godTouch = {}
                for _, c in pairs(godConns) do pcall(function() c:Disconnect() end) end; godConns = {}
                if LP.Character then
                    local r, h = LP.Character:FindFirstChild("HumanoidRootPart"), LP.Character:FindFirstChildOfClass("Humanoid")
                    if r then r.Velocity = Vector3.zero; r.RotVelocity = Vector3.zero end
                    if h then h:SetStateEnabled(Enum.HumanoidStateType.Freefall, true); h:SetStateEnabled(Enum.HumanoidStateType.Running, true); h:ChangeState(Enum.HumanoidStateType.GettingUp) end
                end
            end
        end
    })
end

-- ============================================================
--  TELEPORT TAB
-- ============================================================
do
    TeleportTab:CreateSection("Locations")
    local normalLocations = {
        { "Sniper Room", CFrame.new(-12141.4541, -730.498535, -2957.66406, -0.180338055, -2.98282621e-09, 0.98360467, -6.66433975e-09, 1, 1.81067872e-09, -0.98360467, -6.22854168e-09, -0.180338055) },
        { "Lobby",       CFrame.new(8037.88623, 89.01297, 3716.98755, 0.989010394, 2.00211296e-08, -0.147845939, -3.05174623e-08, 1, -6.87266564e-08, 0.147845939, 7.24832603e-08, 0.989010394) },
        { "Coffin Room", CFrame.new(8115.72949, 81.5116348, 3563.58252, 0.999861181, 4.8363944e-09, 0.0166631918, -4.61536453e-09, 1, -1.33030325e-08, -0.0166631918, 1.32242786e-08, 0.999861181) },
        { "Kitchen",     CFrame.new(8196.88086, 100.611847, 3641.15967, 0.0568975545, -1.63478759e-08, -0.998380005, 8.93332341e-09, 1, -1.58652931e-08, 0.998380005, -8.01615485e-09, 0.0568975545) },
        { "Island",      CFrame.new(-2855.55933, -785.993164, 15511.7393, -0.419365525, 3.11538741e-08, 0.907817483, -2.97939575e-08, 1, -4.80806293e-08, -0.907817483, -4.72108326e-08, -0.419365525) },
    }
    for _, loc in ipairs(normalLocations) do
        local name, cf = loc[1], loc[2]
        TeleportTab:CreateButton({ Name = "Teleport to " .. name, Callback = function() local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if hrp then hrp.CFrame = cf end end })
    end

    TeleportTab:CreateSection("Gamemode")
    local gamemodes = {
        { "Red Light Green Light", CFrame.new(-12203.375, -790.695312, -3007.31567) },
        { "Honeycomb",             CFrame.new(48.0107231, 26.2989159, 3139.28125, 0.577934206, -3.13240811e-08, 0.816083372, 1.06247038e-08, 1, 3.08592263e-08, -0.816083372, -9.16395759e-09, 0.577934206) },
        { "PENTATHLON",            CFrame.new(-2750.47, 95.31, -4947.26) },
        { "Hide n Seek",           CFrame.new(-792.37, 8.42, 339.92) },
        { "Mingle",                CFrame.new(-821.12, 35.15, 1555.95) },
        { "Jump Rope",             CFrame.new(94.34, 119.73, -4.28) },
        { "Tug Of War",            CFrame.new(-658.71, 42.43, 2620.33) },
        { "Rock Paper Scissors",   CFrame.new(1283.39, 286.68, 588.87) },
        { "Glass Bridge",          CFrame.new(1280.43, 101.68, -1091.62) },
        { "Sky Squid Platform 1",  CFrame.new(510.28, 287.33, 76.86) },
        { "Sky Squid Platform 2",  CFrame.new(498.37, 287.29, 158.14) },
        { "Sky Squid Platform 3",  CFrame.new(495.70, 287.35, 258.99) },
    }
    for _, gm in ipairs(gamemodes) do
        local name, cf = gm[1], gm[2]
        TeleportTab:CreateButton({ Name = name, Callback = function() local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if hrp then hrp.CFrame = cf end end })
    end
end

Notify("Squid Game X", "v2.1 Ready! Tap SG anytime • NANI & NITHISH", 5)
