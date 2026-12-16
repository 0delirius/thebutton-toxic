--[[
    ╔══════════════════════════════════════════════╗
    ║   TOXIC · BUTTON v1.0                        ║
    ║   by @0delirius                              ║
    ║   dedicated hub · The Button                 ║
    ╚══════════════════════════════════════════════╝
]]

-- ═══════════════ SERVICES ═══════════════
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")

local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local hum = char and char:FindFirstChildWhichIsA("Humanoid")

-- ═══════════════ BRAND ═══════════════
local VERSION = "v1.0"
local BRAND   = "TOXIC"
local SUB     = "BUTTON"
local HANDLE  = "@0delirius"
local GAME    = "The Button"

-- ═══════════════ THEME · TOXIC ═══════════════
local T = {
    bg         = Color3.fromRGB(12, 14, 18),
    panel      = Color3.fromRGB(20, 23, 28),
    panelHi    = Color3.fromRGB(26, 30, 36),
    elem       = Color3.fromRGB(24, 28, 34),
    elemHi     = Color3.fromRGB(32, 37, 44),
    input      = Color3.fromRGB(15, 18, 22),

    accent     = Color3.fromRGB(90, 210, 140),
    accentDk   = Color3.fromRGB(55, 140, 90),
    accentLt   = Color3.fromRGB(150, 235, 180),

    text       = Color3.fromRGB(238, 244, 248),
    sub        = Color3.fromRGB(148, 160, 172),
    subDim     = Color3.fromRGB(96, 108, 120),

    ok         = Color3.fromRGB(90, 210, 140),
    err        = Color3.fromRGB(248, 113, 113),
    warn       = Color3.fromRGB(251, 191, 36),
    border     = Color3.fromRGB(44, 50, 62),
    borderHi   = Color3.fromRGB(62, 70, 86),

    font       = Enum.Font.BuilderSansMedium,
    fontBold   = Enum.Font.BuilderSansBold,
}

-- ═══════════════ TWEENS ═══════════════
local TWEEN_OPEN   = TweenInfo.new(0.50, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TWEEN_CLOSE  = TweenInfo.new(0.30, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local TWEEN_FAST   = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SOFT   = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_ELAST  = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.40, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local TWEEN_POP    = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_FADE   = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_CARD   = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- ═══════════════ STATE ═══════════════
local S = {
    panelOpen = false,
    vpSize = Vector2.new(1920, 1080),
    splashActive = true,
    booted = false,
    activeTab = "MAIN",
    fps = 0, ping = nil,
    dragging = { fb = false, panel = false },
    tabWidgets = {},
    tabData = {},
    options = {},
    activeFeatures = {},
}

-- ═══════════════ UTIL ═══════════════
local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[TOXIC] " .. tostring(err)) end
    return ok
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function stroke(p, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

local function gradient(p, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = p
    return g
end

local function gradient3(p, c1, c2, c3, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(0.5, c2),
        ColorSequenceKeypoint.new(1, c3),
    })
    g.Rotation = rot or 0
    g.Parent = p
    return g
end

local function mkLabel(parent, text, x, y, w, h, size, color, bold)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.new(0, x, 0, y)
    l.Size = UDim2.new(0, w, 0, h)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or T.text
    l.Font = bold and T.fontBold or T.font
    l.TextSize = size or 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Active = false
    l.Parent = parent
    return l
end

local function mkDot(parent, size, color)
    local d = Instance.new("Frame")
    d.Size = UDim2.new(0, size, 0, size)
    d.BackgroundColor3 = color
    d.BorderSizePixel = 0
    d.Parent = parent
    corner(d, size)
    return d
end

-- ═══════════════ ICONS ═══════════════
local Icons = {}
do
    local function baseIcon(parent, size)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0, size, 0, size)
        f.BackgroundTransparency = 1
        f.Parent = parent
        f.Name = "Icon"
        return f
    end

    function Icons.main(parent, size, color)
        local f = baseIcon(parent, size)
        for i = 0, 2 do
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, size * (0.4 + i * 0.2), 0, 1.5)
            bar.Position = UDim2.new(0, size * 0.1, 0, size * (0.25 + i * 0.22))
            bar.BackgroundColor3 = color
            bar.BorderSizePixel = 0
            bar.Parent = f
        end
        return f
    end

    function Icons.esp(parent, size, color)
        local f = baseIcon(parent, size)
        local ring = Instance.new("Frame")
        ring.Size = UDim2.new(0, size * 0.62, 0, size * 0.62)
        ring.Position = UDim2.new(0, size * 0.19, 0, size * 0.19)
        ring.BackgroundTransparency = 1
        ring.Parent = f
        corner(ring, size * 0.31)
        stroke(ring, color, 1.6)
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, size * 0.18, 0, size * 0.18)
        dot.Position = UDim2.new(0, size * 0.41, 0, size * 0.41)
        dot.BackgroundColor3 = color
        dot.BorderSizePixel = 0
        dot.Parent = f
        corner(dot, size * 0.09)
        return f
    end

    function Icons.misc(parent, size, color)
        local f = baseIcon(parent, size)
        for i = 0, 2 do
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, size * 0.7, 0, 1.6)
            bar.Position = UDim2.new(0, size * 0.15, 0, size * (0.25 + i * 0.22))
            bar.BackgroundColor3 = color
            bar.BorderSizePixel = 0
            bar.Parent = f
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, size * 0.2, 0, size * 0.2)
            dot.Position = UDim2.new(0, size * (0.05 + i * 0.28), 0, size * (0.18 + i * 0.22))
            dot.BackgroundColor3 = color
            dot.BorderSizePixel = 0
            dot.Parent = f
            corner(dot, size * 0.1)
        end
        return f
    end

    function Icons.check(parent, size, color)
        local f = baseIcon(parent, size)
        local l1 = Instance.new("Frame")
        l1.Size = UDim2.new(0, size * 0.3, 0, 1.8)
        l1.Position = UDim2.new(0, size * 0.18, 0, size * 0.58)
        l1.BackgroundColor3 = color
        l1.BorderSizePixel = 0
        l1.Rotation = 45
        l1.Parent = f
        local l2 = Instance.new("Frame")
        l2.Size = UDim2.new(0, size * 0.5, 0, 1.8)
        l2.Position = UDim2.new(0, size * 0.4, 0, size * 0.48)
        l2.BackgroundColor3 = color
        l2.BorderSizePixel = 0
        l2.Rotation = -45
        l2.Parent = f
        return f
    end

    function Icons.x(parent, size, color)
        local f = baseIcon(parent, size)
        local l1 = Instance.new("Frame")
        l1.Size = UDim2.new(0, size * 0.7, 0, 1.8)
        l1.Position = UDim2.new(0, size * 0.15, 0, size * 0.5 - 0.9)
        l1.BackgroundColor3 = color
        l1.BorderSizePixel = 0
        l1.Rotation = 45
        l1.Parent = f
        local l2 = l1:Clone()
        l2.Rotation = -45
        l2.Parent = f
        return f
    end
end

-- ═══════════════ INTERAÇÕES ═══════════════
local function pressScale(btn, shrink)
    btn.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        tween(btn, TWEEN_SOFT, { Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset - shrink, btn.Size.Y.Scale, btn.Size.Y.Offset - shrink) })
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        tween(btn, TWEEN_FAST, { Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + shrink, btn.Size.Y.Scale, btn.Size.Y.Offset + shrink) })
    end)
end

local function ripple(parent, x, y)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(0, 0, 0, 0)
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.Position = UDim2.new(0, x, 0, y)
    r.BackgroundColor3 = T.accentLt
    r.BackgroundTransparency = 0.55
    r.BorderSizePixel = 0
    r.ZIndex = 6
    r.Parent = parent
    corner(r, 999)
    tween(r, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 70, 0, 70),
        BackgroundTransparency = 1,
    }).Completed:Connect(function()
        r:Destroy()
    end)
end

-- ═══════════════ GUI PARENT + CLEANUP ═══════════════
if getgenv().Toxic_UI then
    pcall(function() getgenv().Toxic_UI:Destroy() end)
end

local function guiParent()
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return plr:WaitForChild("PlayerGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "ToxicButtonMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent()
getgenv().Toxic_UI = gui

-- ═══════════════ VIEWPORT ═══════════════
local function updateViewport()
    local cam = Workspace.CurrentCamera
    if cam then S.vpSize = cam.ViewportSize end
end
updateViewport()

-- ═══════════════ DIMENSÕES ═══════════════
local PANEL_MIN_W = 320
local PANEL_MAX_W = 480
local PANEL_H_MAX = 360
local HEADER_H = 64
local TABS_H = 38
local FOOTER_H = 34
local PANEL_OPEN_OFFSET = 30

local function calcPanelW()
    local vp = S.vpSize
    if vp.X <= 0 then return PANEL_MAX_W end
    return math.clamp(vp.X - 32, PANEL_MIN_W, PANEL_MAX_W)
end

local function calcPanelH()
    local vp = S.vpSize
    if vp.Y <= 0 then return PANEL_H_MAX end
    return math.min(PANEL_H_MAX, vp.Y * 0.62)
end

-- ═══════════════ TOAST ═══════════════
local toastToken, toast, toastIcon, toastText = 0, nil, nil, nil
local TOAST_HIDE = UDim2.new(0.5, 0, 1, -12)
local TOAST_SHOW = UDim2.new(0.5, 0, 1, -24)

local function showToast(msg, isErr)
    if not toast then return end
    toastToken = toastToken + 1
    local my = toastToken
    toastText.Text = msg
    toastText.TextColor3 = isErr and T.err or T.text
    if toastIcon then toastIcon:Destroy() end
    toastIcon = isErr and Icons.x(toast, 10, T.err) or Icons.check(toast, 10, T.ok)
    toastIcon.Position = UDim2.new(0, 12, 0.5, -5)
    toastIcon.ZIndex = 22
    toastIcon.Size = UDim2.new(0, 0, 0, 0)
    tween(toastIcon, TWEEN_POP, { Size = UDim2.new(0, 10, 0, 10) })
    local s = toast:FindFirstChildOfClass("UIStroke")
    if s then tween(s, TWEEN_FAST, { Color = isErr and T.err or T.accent }) end
    toast.Position = TOAST_HIDE
    toast.Visible = true
    tween(toast, TWEEN_POP, { Position = TOAST_SHOW })
    task.delay(1.6, function()
        if toastToken ~= my then return end
        local out = tween(toast, TWEEN_FAST, { Position = TOAST_HIDE })
        out.Completed:Connect(function()
            if toastToken == my then toast.Visible = false end
        end)
    end)
end

-- ═══════════════ SPLASH ═══════════════
local splash = Instance.new("Frame")
splash.Name = "Splash"
splash.Size = UDim2.new(0, calcPanelW(), 0, calcPanelH())
splash.AnchorPoint = Vector2.new(0.5, 0.5)
splash.Position = UDim2.new(0.5, 0, 0.5, 0)
splash.BackgroundColor3 = T.panel
splash.BorderSizePixel = 0
splash.ZIndex = 100
splash.Parent = gui
corner(splash, 18)
local splashStroke = stroke(splash, T.border, 1)
gradient(splash, T.panelHi, T.panel, 90)

local bubblesHolder = Instance.new("Frame")
bubblesHolder.Size = UDim2.new(1, 0, 1, 0)
bubblesHolder.BackgroundTransparency = 1
bubblesHolder.ClipsDescendants = true
bubblesHolder.ZIndex = 101
bubblesHolder.Parent = splash

local function spawnBubble()
    if not bubblesHolder.Parent then return end
    local b = Instance.new("Frame")
    local sz = math.random(3, 10)
    b.Size = UDim2.new(0, sz, 0, sz)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Position = UDim2.new(math.random(8, 92) / 100, 0, 1.1, 0)
    b.BackgroundColor3 = T.accentLt
    b.BackgroundTransparency = 0.86
    b.BorderSizePixel = 0
    b.ZIndex = 101
    b.Parent = bubblesHolder
    corner(b, sz)
    local dur = math.random(280, 480) / 100
    tween(b, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Position = UDim2.new(b.Position.X.Scale + (math.random(-10, 10) / 100), 0, -0.1, 0),
        BackgroundTransparency = 1,
    }).Completed:Connect(function() b:Destroy() end)
end

task.spawn(function()
    while bubblesHolder.Parent do
        spawnBubble()
        if math.random() < 0.4 then spawnBubble() end
        task.wait(math.random(20, 55) / 100)
    end
end)

local orb = Instance.new("Frame")
orb.Size = UDim2.new(0, 64, 0, 64)
orb.AnchorPoint = Vector2.new(0.5, 0.5)
orb.Position = UDim2.new(0.5, 0, 0.35, 0)
orb.BackgroundColor3 = T.accent
orb.BorderSizePixel = 0
orb.ZIndex = 102
orb.Parent = splash
corner(orb, 32)
gradient(orb, T.accentLt, T.accentDk, 135)
local orbStroke = stroke(orb, T.accentLt, 2, 0.4)

local orbHalo = Instance.new("Frame")
orbHalo.Size = UDim2.new(0, 76, 0, 76)
orbHalo.AnchorPoint = Vector2.new(0.5, 0.5)
orbHalo.Position = UDim2.new(0.5, 0, 0.35, 0)
orbHalo.BackgroundTransparency = 1
orbHalo.ZIndex = 101
orbHalo.Parent = splash
corner(orbHalo, 38)
local orbHaloStroke = stroke(orbHalo, T.accent, 1.5, 0.6)

local orbGlyph = Instance.new("TextLabel")
orbGlyph.Size = UDim2.new(1, 0, 1, 0)
orbGlyph.BackgroundTransparency = 1
orbGlyph.Text = "T"
orbGlyph.TextColor3 = T.bg
orbGlyph.Font = T.fontBold
orbGlyph.TextSize = 30
orbGlyph.ZIndex = 103
orbGlyph.Parent = orb

task.spawn(function()
    while orb.Parent do
        tween(orb, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0, 70, 0, 70) })
        tween(orbStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.75 })
        tween(orbHalo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0, 86, 0, 86) })
        tween(orbHaloStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 1 })
        task.wait(1.4)
        if not orb.Parent then break end
        tween(orb, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0, 64, 0, 64) })
        tween(orbStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.4 })
        tween(orbHalo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = UDim2.new(0, 76, 0, 76) })
        tween(orbHaloStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.6 })
        task.wait(1.4)
    end
end)

local splashBrand = Instance.new("TextLabel")
splashBrand.Size = UDim2.new(1, 0, 0, 26)
splashBrand.Position = UDim2.new(0, 0, 0.60, 0)
splashBrand.BackgroundTransparency = 1
splashBrand.Text = BRAND
splashBrand.TextColor3 = T.text
splashBrand.Font = T.fontBold
splashBrand.TextSize = 22
splashBrand.TextTransparency = 1
splashBrand.ZIndex = 102
splashBrand.Parent = splash

local splashSub = Instance.new("TextLabel")
splashSub.Size = UDim2.new(1, 0, 0, 14)
splashSub.Position = UDim2.new(0, 0, 0.60, 30)
splashSub.BackgroundTransparency = 1
splashSub.Text = SUB .. "  ·  " .. GAME
splashSub.TextColor3 = T.accentLt
splashSub.Font = T.font
splashSub.TextSize = 10
splashSub.TextTransparency = 1
splashSub.ZIndex = 102
splashSub.Parent = splash

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 180, 0, 3)
barBg.AnchorPoint = Vector2.new(0.5, 0.5)
barBg.Position = UDim2.new(0.5, 0, 0.80, 0)
barBg.BackgroundColor3 = T.border
barBg.BorderSizePixel = 0
barBg.ZIndex = 102
barBg.Parent = splash
corner(barBg, 2)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = T.accent
barFill.BorderSizePixel = 0
barFill.ZIndex = 103
barFill.Parent = barBg
corner(barFill, 2)
gradient(barFill, T.accentLt, T.accent, 0)

local barGlow = Instance.new("Frame")
barGlow.Size = UDim2.new(0, 8, 0, 8)
barGlow.AnchorPoint = Vector2.new(0.5, 0.5)
barGlow.Position = UDim2.new(0, 0, 0.5, 0)
barGlow.BackgroundColor3 = T.accentLt
barGlow.BorderSizePixel = 0
barGlow.ZIndex = 104
barGlow.Parent = barFill
corner(barGlow, 4)
stroke(barGlow, T.accentLt, 2, 0.5)

local splashStatus = Instance.new("TextLabel")
splashStatus.Size = UDim2.new(0, 180, 0, 14)
splashStatus.AnchorPoint = Vector2.new(0.5, 0.5)
splashStatus.Position = UDim2.new(0.5, 0, 0.89, 0)
splashStatus.BackgroundTransparency = 1
splashStatus.Text = "starting…"
splashStatus.TextColor3 = T.subDim
splashStatus.Font = T.font
splashStatus.TextSize = 10
splashStatus.TextTransparency = 1
splashStatus.ZIndex = 102
splashStatus.Parent = splash

local splashVer = Instance.new("TextLabel")
splashVer.Size = UDim2.new(0, 80, 0, 12)
splashVer.AnchorPoint = Vector2.new(1, 1)
splashVer.Position = UDim2.new(1, -14, 1, -12)
splashVer.BackgroundTransparency = 1
splashVer.Text = SUB .. " " .. VERSION
splashVer.TextColor3 = T.subDim
splashVer.Font = T.font
splashVer.TextSize = 9
splashVer.TextTransparency = 1
splashVer.ZIndex = 102
splashVer.Parent = splash

splash.Size = UDim2.new(0, calcPanelW() * 0.94, 0, calcPanelH() * 0.94)
task.spawn(function()
    tween(splash, TWEEN_OPEN, { Size = UDim2.new(0, calcPanelW(), 0, calcPanelH()) })
    task.wait(0.15)
    tween(splashBrand, TWEEN_FADE, { TextTransparency = 0 })
    tween(splashSub, TWEEN_FADE, { TextTransparency = 0 })
    tween(splashStatus, TWEEN_FADE, { TextTransparency = 0 })
    tween(splashVer, TWEEN_FADE, { TextTransparency = 0.4 })
end)

local statusMessages = {
    [0]    = "starting…",
    [0.35] = "loading button modules…",
    [0.7]  = "syncing…",
    [0.95] = "ready",
}
local lastStatus = ""

local function setStatus(pct)
    local chosen = statusMessages[0]
    for threshold, msg in pairs(statusMessages) do
        if pct >= threshold then chosen = msg end
    end
    if chosen ~= lastStatus then
        lastStatus = chosen
        tween(splashStatus, TWEEN_FAST, { TextTransparency = 1 })
        task.delay(0.12, function()
            splashStatus.Text = chosen
            tween(splashStatus, TWEEN_FADE, { TextTransparency = 0 })
        end)
    end
end

-- progresso (CORRIGIDO: atualiza progressT)
local progressT = 0
task.spawn(function()
    local dur = 1.9
    local start = os.clock()
    while true do
        local elapsed = os.clock() - start
        local pct = math.clamp(elapsed / dur, 0, 1)
        local eased = 1 - (1 - pct) * (1 - pct)
        barFill.Size = UDim2.new(eased, 0, 1, 0)
        progressT = pct
        setStatus(pct)
        if pct >= 1 then break end
        task.wait()
    end
end)

-- ═══════════════ FLOAT BUTTON ═══════════════
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 46, 0, 46)
floatBtn.Position = UDim2.new(0, 16, 0.5, -23)
floatBtn.BackgroundColor3 = T.accent
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Active = true
floatBtn.ZIndex = 30
floatBtn.Visible = false
floatBtn.Parent = gui
corner(floatBtn, 23)
local floatStroke = stroke(floatBtn, T.accentDk, 1)
gradient3(floatBtn, T.accentLt, T.accent, T.accentDk, 135)

local floatGlyph = Instance.new("TextLabel")
floatGlyph.Size = UDim2.new(1, 0, 1, 0)
floatGlyph.BackgroundTransparency = 1
floatGlyph.Text = "T"
floatGlyph.TextColor3 = T.bg
floatGlyph.Font = T.fontBold
floatGlyph.TextSize = 21
floatGlyph.ZIndex = 31
floatGlyph.Parent = floatBtn

local floatDot = mkDot(gui, 10, T.accent)
floatDot.Position = UDim2.new(0, 52, 0.5, 15)
floatDot.ZIndex = 32
stroke(floatDot, T.panel, 2)

task.spawn(function()
    while floatDot.Parent do
        tween(floatDot, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.55 })
        task.wait(1.4)
        if not floatDot.Parent then break end
        tween(floatDot, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0 })
        task.wait(1.4)
    end
end)

local function pulseFloatBtn()
    tween(floatBtn, TWEEN_POP, { Size = UDim2.new(0, 52, 0, 52) })
    task.delay(0.16, function()
        tween(floatBtn, TWEEN_FAST, { Size = UDim2.new(0, 46, 0, 46) })
    end)
end

floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    S.dragging.fb = true
    S.dragging.fbStart = input.Position
    S.dragging.fbStartPos = floatBtn.Position
    input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then S.dragging.fb = false end
    end)
end)

UserInputService.InputChanged:Connect(function(input)
    if not S.dragging.fb then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - S.dragging.fbStart
        local vp = S.vpSize
        if vp.X <= 0 then return end
        local baseX = S.dragging.fbStartPos.X.Scale * vp.X + S.dragging.fbStartPos.X.Offset
        local baseY = S.dragging.fbStartPos.Y.Scale * vp.Y + S.dragging.fbStartPos.Y.Offset
        local nx = math.clamp(baseX + d.X, 0, vp.X - 46)
        local ny = math.clamp(baseY + d.Y, 0, vp.Y - 46)
        floatBtn.Position = UDim2.new(0, nx, 0, ny)
        floatDot.Position = UDim2.new(0, nx + 36, 0, ny + 38)
    end
end)

-- ═══════════════ TOAST INSTANCE ═══════════════
toast = Instance.new("Frame")
toast.Size = UDim2.new(0, 220, 0, 34)
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = TOAST_HIDE
toast.BackgroundColor3 = T.elem
toast.BorderSizePixel = 0
toast.Visible = false
toast.ZIndex = 50
toast.Parent = gui
corner(toast, 17)
stroke(toast, T.accent, 1, 0.4)

toastText = Instance.new("TextLabel")
toastText.Size = UDim2.new(1, -36, 1, 0)
toastText.Position = UDim2.new(0, 28, 0, 0)
toastText.BackgroundTransparency = 1
toastText.Text = ""
toastText.TextColor3 = T.text
toastText.Font = T.fontBold
toastText.TextSize = 11
toastText.TextXAlignment = Enum.TextXAlignment.Left
toastText.ZIndex = 22
toastText.Parent = toast

-- ═══════════════ PANEL ═══════════════
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, calcPanelW(), 0, calcPanelH())
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.BackgroundColor3 = T.panel
panel.Active = true
panel.Visible = false
panel.ZIndex = 2
panel.Parent = gui
corner(panel, 16)
stroke(panel, T.border, 1)
gradient(panel, T.panelHi, T.panel, 90)

local dragBar = Instance.new("Frame")
dragBar.Size = UDim2.new(1, 0, 0, HEADER_H)
dragBar.Position = UDim2.new(0, 0, 0, 0)
dragBar.BackgroundTransparency = 1
dragBar.Active = true
dragBar.ZIndex = 10
dragBar.Parent = panel

dragBar.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    S.dragging.panel = true
    S.dragging.panelStart = input.Position
    S.dragging.panelStartPos = panel.Position
    input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then S.dragging.panel = false end
    end)
end)

UserInputService.InputChanged:Connect(function(input)
    if not S.dragging.panel then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - S.dragging.panelStart
        local vp = S.vpSize
        if vp.X <= 0 then return end
        local pw = panel.Size.X.Offset
        local ph = panel.Size.Y.Offset
        local cx = S.dragging.panelStartPos.X.Offset + d.X
        local cy = S.dragging.panelStartPos.Y.Offset + d.Y
        local maxX = vp.X / 2 - pw / 2
        local maxY = vp.Y / 2 - ph / 2
        cx = math.clamp(cx, -maxX, maxX)
        cy = math.clamp(cy, -maxY, maxY)
        panel.Position = UDim2.new(0.5, cx, 0.5, cy)
    end
end)

-- header
local headerLogo = Instance.new("Frame")
headerLogo.Size = UDim2.new(0, 34, 0, 34)
headerLogo.Position = UDim2.new(0, 18, 0.5, -17)
headerLogo.BackgroundColor3 = T.accent
headerLogo.BorderSizePixel = 0
headerLogo.ZIndex = 12
headerLogo.Parent = dragBar
corner(headerLogo, 10)
gradient3(headerLogo, T.accentLt, T.accent, T.accentDk, 135)
local headerLogoStroke = stroke(headerLogo, T.accentDk, 1, 0.4)

local headerLogoGlyph = Instance.new("TextLabel")
headerLogoGlyph.Size = UDim2.new(1, 0, 1, 0)
headerLogoGlyph.BackgroundTransparency = 1
headerLogoGlyph.Text = "T"
headerLogoGlyph.TextColor3 = T.bg
headerLogoGlyph.Font = T.fontBold
headerLogoGlyph.TextSize = 17
headerLogoGlyph.ZIndex = 13
headerLogoGlyph.Parent = headerLogo

local brandLabel = mkLabel(panel, BRAND, 62, 12, 140, 22, 18, T.text, true)
brandLabel.ZIndex = 12
local subLabel = mkLabel(panel, SUB .. "  ·  by " .. HANDLE .. "  ·  " .. VERSION, 62, 36, 260, 14, 9, T.subDim, false)
subLabel.ZIndex = 12

-- badge "game" no canto do header (info específica do jogo)
local gameBadge = Instance.new("Frame")
gameBadge.Size = UDim2.new(0, 90, 0, 18)
gameBadge.Position = UDim2.new(1, -110, 0, 46)
gameBadge.BackgroundColor3 = T.input
gameBadge.BorderSizePixel = 0
gameBadge.ZIndex = 12
gameBadge.Parent = panel
corner(gameBadge, 9)
stroke(gameBadge, T.border, 1)
local gameBadgeDot = mkDot(gameBadge, 5, T.accent)
gameBadgeDot.Position = UDim2.new(0, 8, 0.5, -2.5)
gameBadgeDot.ZIndex = 13
local gameBadgeLbl = mkLabel(gameBadge, GAME, 18, 0, 68, 18, 8, T.subDim, false)
gameBadgeLbl.ZIndex = 13
gameBadgeLbl.Font = T.fontBold

-- linha glow do header
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(0, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 0, HEADER_H)
headerLine.BackgroundColor3 = T.accent
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 3
headerLine.Parent = panel
gradient3(headerLine, T.panel, T.accent, T.panel, 0)
task.spawn(function()
    while headerLine.Parent do
        tween(headerLine, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.3 })
        task.wait(2.4)
        if not headerLine.Parent then break end
        tween(headerLine, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 0.7 })
        task.wait(2.4)
    end
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -16, 0, 18)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = ""
closeBtn.AutoButtonColor = false
closeBtn.Active = true
closeBtn.ZIndex = 20
closeBtn.Parent = panel
corner(closeBtn, 14)

local closeIcon = Icons.x(closeBtn, 12, T.sub)
closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
closeIcon.ZIndex = 21

closeBtn.MouseEnter:Connect(function()
    tween(closeBtn, TWEEN_FAST, { BackgroundColor3 = T.elem })
    for _, f in ipairs(closeIcon:GetChildren()) do
        if f:IsA("Frame") then tween(f, TWEEN_FAST, { BackgroundColor3 = T.err }) end
    end
end)
closeBtn.MouseLeave:Connect(function()
    tween(closeBtn, TWEEN_FAST, { BackgroundColor3 = T.panel })
    for _, f in ipairs(closeIcon:GetChildren()) do
        if f:IsA("Frame") then tween(f, TWEEN_FAST, { BackgroundColor3 = T.sub }) end
    end
end)
pressScale(closeBtn, 4)

-- ═══════════════ TABS (horizontal) ═══════════════
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, 0, 0, TABS_H)
tabsBar.Position = UDim2.new(0, 0, 0, HEADER_H)
tabsBar.BackgroundColor3 = T.panel
tabsBar.BackgroundTransparency = 0.35
tabsBar.BorderSizePixel = 0
tabsBar.ZIndex = 4
tabsBar.Parent = panel

local tabsList = Instance.new("Frame")
tabsList.Size = UDim2.new(1, 0, 1, 0)
tabsList.BackgroundTransparency = 1
tabsList.ZIndex = 5
tabsList.Parent = tabsBar

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.FillDirection = Enum.FillDirection.Horizontal
tabsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabsLayout.Padding = UDim.new(0, 8)
tabsLayout.Parent = tabsList

local tabsPad = Instance.new("UIPadding")
tabsPad.PaddingLeft = UDim.new(0, 18)
tabsPad.Parent = tabsList

-- content holder
local contentHolder = Instance.new("ScrollingFrame")
contentHolder.Size = UDim2.new(1, 0, 1, -HEADER_H - TABS_H - FOOTER_H - 4)
contentHolder.Position = UDim2.new(0, 0, 0, HEADER_H + TABS_H + 2)
contentHolder.BackgroundTransparency = 1
contentHolder.BorderSizePixel = 0
contentHolder.ScrollBarThickness = 2
contentHolder.ScrollBarImageColor3 = T.accent
contentHolder.ScrollBarImageTransparency = 0.5
contentHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
contentHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentHolder.ScrollingDirection = Enum.ScrollingDirection.Y
contentHolder.ZIndex = 3
contentHolder.Parent = panel

-- footer
local footerLine = Instance.new("Frame")
footerLine.Size = UDim2.new(1, -32, 0, 1)
footerLine.Position = UDim2.new(0, 16, 1, -32)
footerLine.BackgroundColor3 = T.border
footerLine.BorderSizePixel = 0
footerLine.Parent = panel
gradient(footerLine, T.borderHi, T.border, 0)

local metricsDot = mkDot(panel, 6, T.ok)
metricsDot.Position = UDim2.new(0, 18, 1, -21)
metricsDot.ZIndex = 5
local metricsDotHalo = stroke(metricsDot, T.accentLt, 2, 0.7)

local metricsLabel = mkLabel(panel, "0 fps  ·  -- ms", 30, 0, 220, 16, 9, T.subDim, false)
metricsLabel.Position = UDim2.new(0, 30, 1, -26)
metricsLabel.ZIndex = 5

local statusLabel = mkLabel(panel, "all off", 0, 0, 140, 16, 8, T.subDim, false)
statusLabel.Position = UDim2.new(1, -156, 1, -26)
statusLabel.TextXAlignment = Enum.TextXAlignment.Right
statusLabel.ZIndex = 5

-- ═══════════════ OPTIONS + ACTIVE TRACKER ═══════════════
local Options = S.options
local activeFeatures = S.activeFeatures

local function updateStatusLabel()
    local active = {}
    for name, _ in pairs(activeFeatures) do
        table.insert(active, name:lower())
    end
    table.sort(active)
    if #active == 0 then
        statusLabel.Text = "all off"
        tween(statusLabel, TWEEN_FAST, { TextColor3 = T.subDim })
    else
        local txt = "active: " .. table.concat(active, ", ")
        if #txt > 28 then txt = "active: " .. #active .. " toggles" end
        statusLabel.Text = txt
        tween(statusLabel, TWEEN_FAST, { TextColor3 = T.accentLt })
    end
end

-- ═══════════════ COMPONENTES ═══════════════
local function cSection(parent, y, txt, iconFn)
    local padX = 18
    local offsetX = 0
    if iconFn then
        local icon = iconFn(parent, 10, T.accentLt)
        icon.Position = UDim2.new(0, padX, 0, y + 2)
        icon.ZIndex = 5
        offsetX = 16
    end
    local lbl = mkLabel(parent, txt, padX + offsetX, y, 200, 14, 9, T.accentLt, true)
    lbl.ZIndex = 5
    return y + 22
end

local function cToggle(parent, y, label, hint, initial, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -36, 0, 48)
    row.Position = UDim2.new(0, 18, 0, y)
    row.BackgroundColor3 = T.elem
    row.BorderSizePixel = 0
    row.ZIndex = 4
    row.Parent = parent
    corner(row, 10)
    local rowStroke = stroke(row, T.border, 1)

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 3, 1, 0)
    accentBar.Position = UDim2.new(0, 0, 0, 0)
    accentBar.BackgroundColor3 = T.accent
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 5
    accentBar.Parent = row
    gradient(accentBar, T.accentLt, T.accent, 90)
    accentBar.BackgroundTransparency = initial and 0 or 1

    mkLabel(row, label, 14, 6, 260, 16, 12, T.text, true).ZIndex = 6
    if hint and hint ~= "" then
        mkLabel(row, hint, 14, 24, 260, 12, 8, T.subDim, false).ZIndex = 6
    end

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 42, 0, 22)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -12, 0.5, 0)
    track.BackgroundColor3 = initial and T.accent or T.input
    track.Text = ""
    track.AutoButtonColor = false
    track.Active = true
    track.ZIndex = 6
    track.Parent = row
    corner(track, 11)
    local trackStroke = stroke(track, initial and T.accentDk or T.border, 1)
    if initial then gradient(track, T.accent, T.accentDk, 0) end

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = initial and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
    knob.BackgroundColor3 = T.text
    knob.ZIndex = 7
    knob.Parent = track
    corner(knob, 8)
    local knobGlow = stroke(knob, T.accentLt, 2, initial and 0.3 or 1)

    local state = initial

    local function setState(newState, fireCallback)
        if state == newState then return end
        state = newState
        if state then
            tween(track, TWEEN_FAST, { BackgroundColor3 = T.accent })
            if not track:FindFirstChildOfClass("UIGradient") then
                gradient(track, T.accent, T.accentDk, 0)
            end
            tween(trackStroke, TWEEN_FAST, { Color = T.accentDk })
            tween(accentBar, TWEEN_FAST, { BackgroundTransparency = 0 })
        else
            tween(track, TWEEN_FAST, { BackgroundColor3 = T.input })
            local g = track:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
            tween(trackStroke, TWEEN_FAST, { Color = T.border })
            tween(accentBar, TWEEN_FAST, { BackgroundTransparency = 1 })
        end
        local targetPos = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
        tween(knob, TWEEN_ELAST, { Position = targetPos })
        tween(knobGlow, TWEEN_FAST, { Transparency = state and 0.3 or 1 })
        if fireCallback and onChange then safe(onChange) end
    end

    track.MouseButton1Click:Connect(function()
        local px, py = track.AbsolutePosition.X - track.Parent.AbsolutePosition.X + 21,
                        track.AbsolutePosition.Y - track.Parent.AbsolutePosition.Y + 11
        ripple(row, px, py)
        setState(not state, true)
    end)

    return row, setState
end

local function cButton(parent, y, label, hint, onApply)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -36, 0, 46)
    row.Position = UDim2.new(0, 18, 0, y)
    row.BackgroundColor3 = T.elem
    row.BorderSizePixel = 0
    row.AutoButtonColor = false
    row.Active = true
    row.Text = ""
    row.ZIndex = 4
    row.Parent = parent
    corner(row, 10)
    local rowStroke = stroke(row, T.border, 1)

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 3, 1, 0)
    accentBar.Position = UDim2.new(0, 0, 0, 0)
    accentBar.BackgroundColor3 = T.accent
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 5
    accentBar.Parent = row
    gradient(accentBar, T.accentLt, T.accent, 90)

    mkLabel(row, label, 14, 8, 260, 16, 12, T.text, true).ZIndex = 6
    if hint and hint ~= "" then
        mkLabel(row, hint, 14, 26, 260, 12, 8, T.subDim, false).ZIndex = 6
    end

    local chev = Instance.new("Frame")
    chev.Size = UDim2.new(0, 8, 0, 8)
    chev.AnchorPoint = Vector2.new(0.5, 0.5)
    chev.Position = UDim2.new(1, -18, 0.5, 0)
    chev.BackgroundColor3 = T.accentLt
    chev.BorderSizePixel = 0
    chev.Rotation = 45
    chev.ZIndex = 6
    chev.Parent = row

    row.MouseEnter:Connect(function()
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.elemHi })
        tween(rowStroke, TWEEN_FAST, { Color = T.borderHi })
    end)
    row.MouseLeave:Connect(function()
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.elem })
        tween(rowStroke, TWEEN_FAST, { Color = T.border })
    end)
    pressScale(row, 3)

    row.MouseButton1Click:Connect(function()
        ripple(row, row.AbsoluteSize.X / 2, row.AbsoluteSize.Y / 2)
        safe(onApply)
    end)

    return row
end

-- ═══════════════ TABS API (compatível com Fluent) ═══════════════
local tabsData = {
    Main = { widgets = {}, title = "MAIN", icon = Icons.main },
    Esp  = { widgets = {}, title = "ESP",  icon = Icons.esp  },
    Misc = { widgets = {}, title = "MISC", icon = Icons.misc },
}
local tabOrder = { "Main", "Esp", "Misc" }

local function makeTabProxy(tabName)
    local proxy = {}
    proxy.AddToggle = function(self, id, opts)
        local default = (opts and opts.Default) or false
        local title = (opts and opts.Title) or id
        local desc = (opts and opts.Description) or ""

        if not Options[id] then
            Options[id] = { Value = default }
        else
            Options[id].Value = default
        end

        table.insert(tabsData[tabName].widgets, {
            kind = "toggle",
            id = id,
            title = title,
            hint = desc,
            default = default,
            callbacks = {},
        })

        local handle = {}
        handle.OnChanged = function(self2, fn)
            for _, t in ipairs(tabsData[tabName].widgets) do
                if t.kind == "toggle" and t.id == id then
                    table.insert(t.callbacks, fn)
                    break
                end
            end
        end
        return handle
    end

    proxy.AddButton = function(self, opts)
        local title = (opts and opts.Title) or "Button"
        local desc = (opts and opts.Description) or ""
        local cb = (opts and opts.Callback) or function() end
        table.insert(tabsData[tabName].widgets, {
            kind = "button",
            title = title,
            hint = desc,
            callback = cb,
        })
        return { OnChanged = function() end }
    end

    proxy.AddParagraph = function(self, opts)
        return {}
    end

    return proxy
end

local Tabs = {
    Main = makeTabProxy("Main"),
    Esp  = makeTabProxy("Esp"),
    Misc = makeTabProxy("Misc"),
}

-- ═══════════════ RENDER DO CONTEÚDO ═══════════════
local function renderTab(tabName)
    for _, c in ipairs(contentHolder:GetChildren()) do
        c:Destroy()
    end

    local data = tabsData[tabName]
    local widgets = data.widgets
    local y = 8

    for name, tabWidget in pairs(S.tabWidgets) do
        local isActive = (name == tabName)
        tween(tabWidget.bg, TWEEN_FAST, { BackgroundColor3 = isActive and T.accent or T.elem })
        tween(tabWidget.lbl, TWEEN_FAST, { TextColor3 = isActive and T.bg or T.sub })
    end

    for _, w in ipairs(widgets) do
        if w.kind == "toggle" then
            local currentValue = Options[w.id] and Options[w.id].Value or w.default
            local row, setter = cToggle(contentHolder, y, w.title, w.hint, currentValue, function()
                Options[w.id].Value = not Options[w.id].Value
                for _, cb in ipairs(w.callbacks) do
                    safe(cb)
                end
                if Options[w.id].Value then
                    activeFeatures[w.id] = true
                else
                    activeFeatures[w.id] = nil
                end
                updateStatusLabel()
            end)
            y = y + 56
        elseif w.kind == "button" then
            cButton(contentHolder, y, w.title, w.hint, w.callback)
            y = y + 54
        end
    end
end

-- ═══════════════ TABS BAR ═══════════════
for _, tabName in ipairs(tabOrder) do
    local data = tabsData[tabName]
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 88, 0, 26)
    tabBtn.BackgroundColor3 = T.elem
    tabBtn.BorderSizePixel = 0
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.Active = true
    tabBtn.ZIndex = 6
    tabBtn.Parent = tabsList
    corner(tabBtn, 13)
    stroke(tabBtn, T.border, 1)

    local tabIcon = data.icon(tabBtn, 10, T.sub)
    tabIcon.Position = UDim2.new(0, 12, 0.5, -5)
    tabIcon.ZIndex = 7

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -26, 1, 0)
    lbl.Position = UDim2.new(0, 26, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = data.title
    lbl.TextColor3 = T.sub
    lbl.Font = T.fontBold
    lbl.TextSize = 9
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 7
    lbl.Parent = tabBtn

    tabBtn.MouseButton1Click:Connect(function()
        S.activeTab = tabName
        renderTab(tabName)
    end)

    S.tabWidgets[tabName] = { bg = tabBtn, lbl = lbl, frame = tabBtn }
end

-- ═══════════════ ABRIR / FECHAR ═══════════════
local function setFloatOpen()
    floatGlyph.Text = "×"
    floatGlyph.TextSize = 22
    local g = floatBtn:FindFirstChildOfClass("UIGradient")
    if g then g:Destroy() end
    floatBtn.BackgroundColor3 = T.elem
    tween(floatGlyph, TWEEN_FAST, { TextColor3 = T.text })
    tween(floatStroke, TWEEN_FAST, { Color = T.border })
    floatDot.Visible = false
end

local function setFloatClosed()
    floatGlyph.Text = "T"
    floatGlyph.TextSize = 20
    if not floatBtn:FindFirstChildOfClass("UIGradient") then
        gradient3(floatBtn, T.accentLt, T.accent, T.accentDk, 135)
    end
    floatBtn.BackgroundColor3 = T.accent
    tween(floatGlyph, TWEEN_FAST, { TextColor3 = T.bg })
    tween(floatStroke, TWEEN_FAST, { Color = T.accentDk })
    floatDot.Visible = true
end

local function animOpenPanel()
    local cur = panel.Position
    local openPos = UDim2.new(cur.X.Scale, cur.X.Offset, cur.Y.Scale, cur.Y.Offset + PANEL_OPEN_OFFSET)
    panel.Position = openPos
    panel.Size = UDim2.new(0, calcPanelW() * 0.96, 0, calcPanelH() * 0.96)
    panel.BackgroundTransparency = 1
    panel.Visible = true
    headerLine.Size = UDim2.new(0, 0, 0, 1)
    task.spawn(function()
        RunService.RenderStepped:Wait()
        if S.panelOpen then
            tween(panel, TWEEN_OPEN, { Position = cur, Size = UDim2.new(0, calcPanelW(), 0, panel.Size.Y.Offset), BackgroundTransparency = 0 })
            tween(headerLine, TWEEN_OPEN, { Size = UDim2.new(1, 0, 0, 1) })
        end
    end)
end

local function animClosePanel()
    local cur = panel.Position
    local closePos = UDim2.new(cur.X.Scale, cur.X.Offset, cur.Y.Scale, cur.Y.Offset + PANEL_OPEN_OFFSET)
    local t = tween(panel, TWEEN_CLOSE, { Position = closePos, Size = UDim2.new(0, calcPanelW() * 0.96, 0, panel.Size.Y.Offset * 0.96), BackgroundTransparency = 1 })
    t.Completed:Connect(function()
        if not S.panelOpen then
            panel.Visible = false
            panel.Position = cur
            panel.BackgroundTransparency = 0
        end
    end)
end

local function setOpen(state)
    if state == S.panelOpen then return end
    S.panelOpen = state
    if state then
        animOpenPanel()
        setFloatOpen()
    else
        animClosePanel()
        setFloatClosed()
    end
    pulseFloatBtn()
end

closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

floatBtn.MouseButton1Click:Connect(function()
    if S.splashActive then return end
    setOpen(not S.panelOpen)
end)

-- ═══════════════ MÉTRICAS ═══════════════
local fpsStart = os.clock()
local fpsCount = 1
local statAcc = 0

local function tickFPS()
    fpsCount = fpsCount + 1
    local now = os.clock()
    local e = now - fpsStart
    if e >= 0.5 then
        S.fps = math.floor(fpsCount / e + 0.5)
        fpsCount = 0
        fpsStart = now
    end
end

RunService.Heartbeat:Connect(function(dt)
    tickFPS()
    statAcc = statAcc + dt
    if statAcc < 0.5 then return end
    statAcc = 0
    local ping = nil
    local ok, v = pcall(function() if plr.GetNetworkPing then return plr:GetNetworkPing() end end)
    if ok and type(v) == "number" and v > 0 then
        ping = v < 1 and math.floor(v * 1000 + 0.5) or math.floor(v + 0.5)
    end
    metricsLabel.Text = string.format("%d fps  ·  %s", S.fps, ping and (ping .. " ms") or "-- ms")
    local dotColor = S.fps >= 50 and T.ok or (S.fps >= 30 and T.warn or T.err)
    tween(metricsDot, TWEEN_SMOOTH, { BackgroundColor3 = dotColor })
end)

-- ═══════════════ VIEWPORT CHANGE ═══════════════
task.spawn(function()
    local cam = Workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            updateViewport()
            if not S.splashActive then
                local w, h = calcPanelW(), calcPanelH()
                panel.Size = UDim2.new(0, w, 0, h)
            end
        end)
    end
end)

-- ═══════════════ BOOT SEQUENCE (FIX) ═══════════════
task.spawn(function()
    while progressT < 1 do task.wait() end
    task.wait(0.15)
    tween(barFill, TWEEN_FAST, { BackgroundColor3 = T.accentLt })
    task.wait(0.14)
    tween(barFill, TWEEN_FAST, { BackgroundColor3 = T.accent })
    task.wait(0.14)

    local floatPos = floatBtn.Position
    local vp = S.vpSize
    local fbx = floatBtn.Position.X.Offset + 23 - vp.X / 2
    local fby = floatPos.Y.Scale * vp.Y + floatPos.Y.Offset + 23 - vp.Y / 2

    local collapse = TweenInfo.new(0.50, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tween(splash, collapse, {
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(0.5, fbx, 0.5, fby),
    })
    tween(orbGlyph, collapse, { TextTransparency = 1 })
    tween(splashBrand, TWEEN_FAST, { TextTransparency = 1 })
    tween(splashSub, TWEEN_FAST, { TextTransparency = 1 })
    tween(barBg, TWEEN_FAST, { BackgroundTransparency = 1 })
    tween(barFill, TWEEN_FAST, { BackgroundTransparency = 1 })
    tween(splashStatus, TWEEN_FAST, { TextTransparency = 1 })
    tween(splashVer, TWEEN_FAST, { TextTransparency = 1 })
    tween(orb, TWEEN_FAST, { BackgroundTransparency = 1 })
    tween(orbStroke, TWEEN_FAST, { Transparency = 1 })
    tween(orbHalo, TWEEN_FAST, { BackgroundTransparency = 1 })
    tween(orbHaloStroke, TWEEN_FAST, { Transparency = 1 })
    tween(splashStroke, TWEEN_FAST, { Transparency = 1 })

    task.wait(0.55)
    floatBtn.Visible = true
    floatBtn.Size = UDim2.new(0, 0, 0, 0)
    tween(floatBtn, TWEEN_POP, { Size = UDim2.new(0, 46, 0, 46) })
    floatGlyph.TextTransparency = 1
    tween(floatGlyph, TWEEN_FADE, { TextTransparency = 0 })
    floatDot.Visible = false
    task.delay(0.22, function() floatDot.Visible = true end)

    splash:Destroy()
    S.splashActive = false
    S.booted = true

    renderTab("Main")
    updateStatusLabel()

    task.wait(0.4)
    showToast("TOXIC " .. SUB .. " " .. VERSION .. " · ready")
end)

-- ════════════════════════════════════════════════════════════════
--  BACKEND ORIGINAL — The Button (lógica intacta)
-- ════════════════════════════════════════════════════════════════

local players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- // Item ESP
local function clearESP()
    for _, item in pairs(workspace:GetDescendants()) do
        if item.Name == "ESP_Folder" then
            item:Destroy()
        end
    end
end

local function createESP(obj)
    local toolType = obj:GetAttribute("ToolType")

    if toolType and obj then
        local folder = obj:FindFirstChild("ESP_Folder")
        if not folder then
            folder = Instance.new("Folder")
            folder.Name = "ESP_Folder"
            folder.Parent = obj

            local bgui = Instance.new("BillboardGui")
            bgui.Name = "NameESP"
            bgui.Size = UDim2.new(0, 200, 0, 50)
            bgui.StudsOffset = Vector3.new(0, 3, 0)
            bgui.Enabled = true
            bgui.AlwaysOnTop = true
            bgui.Parent = folder
            bgui.Adornee = obj

            local text = Instance.new("TextLabel")
            text.Size = UDim2.new(1, 0, 1, 0)
            text.BackgroundTransparency = 1
            text.TextColor3 = Color3.fromRGB(90, 210, 140)
            text.TextStrokeTransparency = 0
            text.Text = obj.Name .. " : " .. tostring(toolType)
            text.Parent = bgui

            local highlight = Instance.new("Highlight")
            highlight.Name = "ToolHighlight"
            highlight.FillColor = Color3.fromRGB(90, 210, 140)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.OutlineTransparency = 1
            highlight.Parent = folder
            highlight.Adornee = obj
            highlight.FillTransparency = 0.7
        end
    end
end

-- // Players ESP
local function createPlayerESP(player)
    local folder = player.Character and player.Character:FindFirstChild("PlayerESP_Folder")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "PlayerESP_Folder"
        folder.Parent = player.Character

        local bgui = Instance.new("BillboardGui")
        bgui.Name = "NameESP"
        bgui.Size = UDim2.new(0, 200, 0, 50)
        bgui.StudsOffset = Vector3.new(0, 3, 0)
        bgui.Enabled = true
        bgui.AlwaysOnTop = true
        bgui.Parent = folder
        bgui.Adornee = player.Character

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.TextColor3 = Color3.fromRGB(150, 235, 180)
        text.TextStrokeTransparency = 0
        text.Text = player.Name .. " : " .. tostring(math.floor(player.Character:FindFirstChildWhichIsA("Humanoid").Health))
        text.Parent = bgui

        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.FillColor = Color3.fromRGB(150, 235, 180)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 1
        highlight.Parent = folder
        highlight.Adornee = player.Character
    end
end

local function clearPlayerESP()
    for _, esp in pairs(workspace:GetDescendants()) do
        if esp.Name == "PlayerESP_Folder" then
            esp:Destroy()
        end
    end
end

-- // Get Items
local lastPos
local function getItems()
    lastPos = char:FindFirstChildWhichIsA("Humanoid").RootPart.CFrame
    for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
        if item:GetAttribute("ToolType") then
            for _, trigger in pairs(item:GetDescendants()) do
                if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                    char:FindFirstChildWhichIsA("Humanoid").RootPart.CFrame = trigger.Parent.CFrame + Vector3.new(0, 3, 0)
                    task.wait(.5)
                    fireproximityprompt(trigger, trigger.MaxActivationDistance)
                    task.wait(.5)
                end
            end
        end
    end
    char:FindFirstChildWhichIsA("Humanoid").RootPart.CFrame = lastPos
end

-- ═══════════════ REGISTRO DE FEATURES ═══════════════
do
    -- MAIN
    local SpeedBoost = Tabs.Main:AddToggle("SpeedBoost", { Title = "Speed Boost", Default = false, Description = "boosts movement speed" })
    local Noclip = Tabs.Main:AddToggle("Noclip", { Title = "Noclip", Default = false, Description = "walk through walls" })
    local RmvFallDamage = Tabs.Main:AddToggle("RmvFallDamage", { Title = "Remove Fall Damage", Default = false, Description = "no fall damage" })
    local ItemAura = Tabs.Main:AddToggle("ItemAura", { Title = "Item Aura", Default = false, Description = "auto-pickup nearby items" })
    local InstantItem = Tabs.Main:AddToggle("InstantItem", { Title = "Instant Collect Items", Default = false, Description = "constantly collects items" })

    Tabs.Main:AddButton({
        Title = "Collect All Items",
        Description = "teleports to every item and picks it up",
        Callback = function() getItems() end,
    })

    Tabs.Main:AddButton({
        Title = "Fullbright",
        Description = "brightens the entire map",
        Callback = function()
            game:GetService("Lighting").Brightness = 2
            game:GetService("Lighting").ClockTime = 14
            game:GetService("Lighting").FogEnd = 100000
            game:GetService("Lighting").GlobalShadows = false
            game:GetService("Lighting").OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        end,
    })

    getgenv().zone = false
    Tabs.Main:AddButton({
        Title = "Safe Zone",
        Description = "teleport to a safe area and back",
        Callback = function()
            local c = game.Players.LocalPlayer.Character
            local rootPart = c and c:FindFirstChild("HumanoidRootPart")
            if not rootPart then return end

            local safeZone = workspace:FindFirstChild("SafeZone")
            if not safeZone then
                safeZone = Instance.new("Part")
                safeZone.Name = "SafeZone"
                safeZone.Size = Vector3.new(50, 1, 50)
                safeZone.Transparency = 0.5
                safeZone.Color = Color3.fromRGB(90, 210, 140)
                safeZone.Anchored = true
                safeZone.CanCollide = true
                safeZone.Position = Vector3.new(0, 500, 0)
                safeZone.Parent = workspace
            end

            if not getgenv().zone then
                lastPos = rootPart.CFrame
                rootPart.CFrame = safeZone.CFrame + Vector3.new(0, 5, 0)
                getgenv().zone = true
            else
                if lastPos then rootPart.CFrame = lastPos end
                getgenv().zone = false
            end
        end,
    })

    Tabs.Main:AddButton({
        Title = "Visible Landmines",
        Description = "reveals every landmine in the map",
        Callback = function()
            local mineField = game:GetService("Workspace"):FindFirstChild("Minefield")
            if mineField then
                for _, part in pairs(mineField:GetChildren()) do
                    if part.Name == "Landmine" then part.Transparency = 0 end
                end
            end
        end,
    })

    -- MISC
    local RmvHitCooldown = Tabs.Misc:AddToggle("RmvHitCooldown", { Title = "Remove Hit Cooldown", Default = false, Description = "no hit cooldown" })
    local InfJump = Tabs.Misc:AddToggle("InfJump", { Title = "Inf Jump", Default = false, Description = "jump infinitely" })

    local infJump
    infJumpDebounce = false
    InfJump:OnChanged(function()
        if Options.InfJump.Value then
            if infJump then infJump:Disconnect() end
            infJumpDebounce = false
            infJump = game:GetService("UserInputService").JumpRequest:Connect(function()
                if not infJumpDebounce then
                    infJumpDebounce = true
                    plr.Character:FindFirstChildWhichIsA("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
                    wait()
                    infJumpDebounce = false
                end
            end)
        else
            if infJump then infJump:Disconnect() end
            infJumpDebounce = false
        end
    end)

    -- ESP
    local ItemESP = Tabs.Esp:AddToggle("ItemESP", { Title = "Items ESP", Default = false, Description = "highlight items on the map" })
    local PlayerESP = Tabs.Esp:AddToggle("PlayerESP", { Title = "Players ESP", Default = false, Description = "highlight players with health" })

    local playerESPUpdate
    PlayerESP:OnChanged(function()
        if Options.PlayerESP.Value then
            for _, player in pairs(players:GetPlayers()) do
                if player ~= plr and player.Character and player.Character:FindFirstChildWhichIsA("Humanoid") then
                    createPlayerESP(player)
                end
            end
            if not playerESPUpdate then
                playerESPUpdate = RunService.Heartbeat:Connect(function()
                    for _, player in pairs(players:GetPlayers()) do
                        if player ~= plr and player.Character then
                            local folder = player.Character:FindFirstChild("PlayerESP_Folder")
                            if folder then
                                local bgui = folder:FindFirstChild("NameESP")
                                if bgui then
                                    local text = bgui:FindFirstChild("TextLabel")
                                    if text then
                                        local humanoid = player.Character:FindFirstChildWhichIsA("Humanoid")
                                        if humanoid then
                                            text.Text = player.Name .. " : " .. tostring(math.floor(humanoid.Health))
                                            if player:GetAttribute("Ghost") and text.TextColor3 ~= Color3.fromRGB(0, 255, 255) then
                                                text.TextColor3 = Color3.fromRGB(0, 255, 255)
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end
        else
            clearPlayerESP()
            if playerESPUpdate then
                playerESPUpdate:Disconnect()
                playerESPUpdate = nil
            end
        end
    end)

    RmvHitCooldown:OnChanged(function()
        hum:GetAttributeChangedSignal("HitCooldown"):Connect(function()
            if Options.RmvHitCooldown.Value then
                hum:SetAttribute("HitCooldown", false)
            end
        end)
    end)

    Tabs.Misc:AddButton({
        Title = "Inf Stamina",
        Description = "sets stamina to maximum",
        Callback = function()
            hum:SetAttribute("MaxStamina", math.huge)
            hum:SetAttribute("Stamina", math.huge)
        end,
    })

    Tabs.Misc:AddButton({
        Title = "Inf Inventory Size",
        Description = "expands inventory to infinity",
        Callback = function()
            hum:SetAttribute("InventorySize", math.huge)
        end,
    })

    local Noclipping = nil
    Noclip:OnChanged(function()
        if Options.Noclip.Value then
            local function NoclipLoop()
                if plr.Character ~= nil then
                    for _, child in pairs(plr.Character:GetDescendants()) do
                        if child:IsA("BasePart") and child.CanCollide == true then
                            child.CanCollide = false
                        end
                    end
                end
            end
            Noclipping = RunService.Stepped:Connect(NoclipLoop)
        else
            if Noclipping then Noclipping:Disconnect() end
        end
    end)

    InstantItem:OnChanged(function()
        while Options.InstantItem.Value do
            getItems()
            task.wait(1)
        end
    end)

    ItemAura:OnChanged(function()
        if Options.ItemAura.Value then
            while Options.ItemAura.Value do
                for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
                    if item:GetAttribute("ToolType") then
                        for _, trigger in pairs(item:GetDescendants()) do
                            if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                                fireproximityprompt(trigger, trigger.MaxActivationDistance)
                            end
                        end
                    end
                end
                task.wait(.3)
            end
        end
    end)

    SpeedBoost:OnChanged(function()
        if Options.SpeedBoost.Value then
            local delta = RunService.Heartbeat:Wait()
            tpwalk = RunService.Heartbeat:Connect(function(delta)
                local c = plr.Character or plr.CharacterAdded:Wait()
                local h = c and c:FindFirstChildWhichIsA("Humanoid")
                if not (c and h and h.Parent) then
                    tpwalk:Disconnect()
                    return
                end
                if h.MoveDirection.Magnitude > 0 then
                    c:TranslateBy(h.MoveDirection * 2.3 * delta * 10)
                end
            end)
        else
            if tpwalk then tpwalk:Disconnect() end
        end
    end)

    RmvFallDamage:OnChanged(function()
        local falldamage = char:FindFirstChild("FallDamage")
        if falldamage then
            falldamage.Enabled = not Options.RmvFallDamage.Value
        end
    end)

    ItemESP:OnChanged(function()
        if Options.ItemESP.Value then
            for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
                createESP(item)
            end
        else
            clearESP()
        end
    end)
end

-- // New Item ESP listener
game:GetService("Workspace").ChildAdded:Connect(function(obj)
    if Options.ItemESP and Options.ItemESP.Value then
        createESP(obj)
    end
end)
