--[[
    ╔══════════════════════════════════════════════╗
    ║   TOXIC · v2.2                               ║
    ║   by @0delirius                              ║
    ║   dedicated hub · The Button                 ║
    ║   + Fly module (FLY GUI V3 by XNEO)          ║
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
local VERSION = "v2.2"
local BRAND   = "TOXIC"
local HANDLE  = "@0delirius"
local GAME    = "The Button"

-- ═══════════════ THEME · TOXIC (refinado) ═══════════════
-- Adicionados tons de superfície intermediários pra profundidade real.
-- Accent agora é reservado (só onde há estado/foco real).
local T = {
    bg         = Color3.fromRGB(10, 12, 15),
    panel      = Color3.fromRGB(18, 21, 26),
    panelHi    = Color3.fromRGB(24, 28, 34),
    surface    = Color3.fromRGB(22, 26, 32),
    surface2   = Color3.fromRGB(28, 33, 40),
    surface3   = Color3.fromRGB(34, 40, 48),
    elem       = Color3.fromRGB(24, 28, 34),
    elemHi     = Color3.fromRGB(34, 40, 48),
    input      = Color3.fromRGB(14, 17, 21),

    accent     = Color3.fromRGB(96, 212, 146),
    accentDk   = Color3.fromRGB(58, 138, 94),
    accentLt   = Color3.fromRGB(164, 240, 192),
    accentDim  = Color3.fromRGB(46, 92, 66),

    text       = Color3.fromRGB(238, 243, 247),
    sub        = Color3.fromRGB(150, 160, 172),
    subDim     = Color3.fromRGB(92, 102, 116),

    ok         = Color3.fromRGB(96, 212, 146),
    err        = Color3.fromRGB(244, 110, 110),
    warn       = Color3.fromRGB(250, 190, 70),
    border     = Color3.fromRGB(42, 48, 58),
    borderHi   = Color3.fromRGB(64, 74, 90),
    borderLo   = Color3.fromRGB(30, 35, 44),

    font       = Enum.Font.BuilderSansMedium,
    fontBold   = Enum.Font.BuilderSansBold,
}

-- ═══════════════ TWEENS ═══════════════
local TWEEN_OPEN   = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TWEEN_CLOSE  = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local TWEEN_FAST   = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SOFT   = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_ELAST  = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local TWEEN_POP    = TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_FADE   = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_CARD   = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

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
    activeTab = "Main",
    fps = 0, ping = nil,
    dragging = { fb = false, panel = false, fly = false, flyMini = false },
    tabWidgets = {},
    options = {},
    activeFeatures = {},
    tabOrder = { "Main", "Esp", "Misc" },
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

local function mkLabel(parent, text, x, y, w, h, size, color, bold, align)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.new(0, x, 0, y)
    l.Size = UDim2.new(0, w, 0, h)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or T.text
    l.Font = bold and T.fontBold or T.font
    l.TextSize = size or 12
    l.TextXAlignment = align or Enum.TextXAlignment.Left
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

local function mkBadge(parent, text, bg, fg)
    local b = Instance.new("Frame")
    b.Size = UDim2.new(0, 0, 0, 18)
    b.AutomaticSize = Enum.AutomaticSize.X
    b.BackgroundColor3 = bg or T.input
    b.BorderSizePixel = 0
    b.Parent = parent
    corner(b, 9)
    stroke(b, T.borderLo, 1)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = b
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(0, 0, 1, 0)
    l.AutomaticSize = Enum.AutomaticSize.X
    l.Text = text
    l.TextColor3 = fg or T.sub
    l.Font = T.fontBold
    l.TextSize = 9
    l.Parent = b
    return b, l
end

-- ═══════════════ ICONS ═══════════════
local Icons = {}
do
    local function base(parent, size)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0, size, 0, size)
        f.BackgroundTransparency = 1
        f.Parent = parent
        f.Name = "Icon"
        return f
    end
    local function bar(p, x, y, w, h, color)
        local b = Instance.new("Frame")
        b.Size = UDim2.new(0, w, 0, h)
        b.Position = UDim2.new(0, x, 0, y)
        b.BackgroundColor3 = color
        b.BorderSizePixel = 0
        b.Parent = p
        return b
    end

    function Icons.main(parent, size, color)
        local f = base(parent, size)
        for i = 0, 2 do
            bar(f, size * 0.12, size * (0.22 + i * 0.24), size * (0.34 + i * 0.22), 1.5, color)
        end
        return f
    end

    function Icons.esp(parent, size, color)
        local f = base(parent, size)
        local ring = Instance.new("Frame")
        ring.Size = UDim2.new(0, size * 0.62, 0, size * 0.62)
        ring.Position = UDim2.new(0, size * 0.19, 0, size * 0.19)
        ring.BackgroundTransparency = 1
        ring.Parent = f
        corner(ring, size * 0.31)
        stroke(ring, color, 1.5)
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
        local f = base(parent, size)
        for i = 0, 2 do
            bar(f, size * 0.15, size * (0.26 + i * 0.22), size * 0.7, 1.5, color)
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, size * 0.18, 0, size * 0.18)
            dot.Position = UDim2.new(0, size * (0.06 + i * 0.28), 0, size * (0.19 + i * 0.22))
            dot.BackgroundColor3 = color
            dot.BorderSizePixel = 0
            dot.Parent = f
            corner(dot, size * 0.09)
        end
        return f
    end

    function Icons.check(parent, size, color)
        local f = base(parent, size)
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
        local f = base(parent, size)
        local l1 = Instance.new("Frame")
        l1.Size = UDim2.new(0, size * 0.7, 0, 1.6)
        l1.Position = UDim2.new(0, size * 0.15, 0, size * 0.5 - 0.8)
        l1.BackgroundColor3 = color
        l1.BorderSizePixel = 0
        l1.Rotation = 45
        l1.Parent = f
        local l2 = l1:Clone()
        l2.Rotation = -45
        l2.Parent = f
        return f
    end

    function Icons.speed(parent, size, color)
        local f = base(parent, size)
        for i = 0, 1 do
            local l = Instance.new("Frame")
            l.Size = UDim2.new(0, size * 0.28, 0, 1.8)
            l.Position = UDim2.new(0, size * (0.28 + i * 0.28), 0, size * 0.5 - 0.9)
            l.BackgroundColor3 = color
            l.BorderSizePixel = 0
            l.Rotation = -45
            l.Parent = f
            local l2 = Instance.new("Frame")
            l2.Size = UDim2.new(0, size * 0.28, 0, 1.8)
            l2.Position = UDim2.new(0, size * (0.28 + i * 0.28), 0, size * 0.5 - 0.9)
            l2.BackgroundColor3 = color
            l2.BorderSizePixel = 0
            l2.Rotation = 45
            l2.Parent = f
        end
        return f
    end

    function Icons.noclip(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.62, 0, size * 0.62)
        c.Position = UDim2.new(0, size * 0.19, 0, size * 0.19)
        c.BackgroundTransparency = 1
        c.Parent = f
        corner(c, size * 0.08)
        stroke(c, color, 1.4)
        bar(f, size * 0.28, size * 0.49, size * 0.44, 1.8, color)
        local h1 = bar(f, size * 0.55, size * 0.36, size * 0.24, 1.8, color)
        h1.Rotation = 45
        local h2 = bar(f, size * 0.55, size * 0.62, size * 0.24, 1.8, color)
        h2.Rotation = -45
        return f
    end

    function Icons.fall(parent, size, color)
        local f = base(parent, size)
        bar(f, size * 0.49, size * 0.18, 1.8, size * 0.42, color)
        local h1 = bar(f, size * 0.36, size * 0.52, size * 0.24, 1.8, color)
        h1.Rotation = 45
        local h2 = bar(f, size * 0.62, size * 0.52, size * 0.24, 1.8, color)
        h2.Rotation = -45
        local x1 = bar(f, size * 0.35, size * 0.78, size * 0.3, 1.8, color)
        x1.Rotation = 45
        local x2 = bar(f, size * 0.35, size * 0.78, size * 0.3, 1.8, color)
        x2.Rotation = -45
        return f
    end

    function Icons.aura(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.3, 0, size * 0.3)
        c.Position = UDim2.new(0, size * 0.35, 0, size * 0.35)
        c.BackgroundColor3 = color
        c.BorderSizePixel = 0
        c.Parent = f
        corner(c, size * 0.15)
        for i = 0, 3 do
            local ang = i * (math.pi / 2)
            local r = bar(f, size * 0.5 + math.cos(ang) * size * 0.38 - 0.9,
                             size * 0.5 + math.sin(ang) * size * 0.38 - 0.9, 1.8, 1.8, color)
            r.AnchorPoint = Vector2.new(0.5, 0.5)
        end
        return f
    end

    function Icons.instant(parent, size, color)
        local f = base(parent, size)
        local l1 = bar(f, size * 0.42, size * 0.15, size * 0.18, 1.8, color)
        l1.Size = UDim2.new(0, size * 0.16, 0, size * 0.35)
        l1.Rotation = 25
        l1.Position = UDim2.new(0, size * 0.42, 0, size * 0.15)
        local l2 = bar(f, size * 0.5, size * 0.42, size * 0.18, 1.8, color)
        l2.Size = UDim2.new(0, size * 0.16, 0, size * 0.42)
        l2.Rotation = -25
        l2.Position = UDim2.new(0, size * 0.48, 0, size * 0.42)
        return f
    end

    function Icons.collect(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.5, 0, size * 0.5)
        c.Position = UDim2.new(0, size * 0.25, 0, size * 0.25)
        c.BackgroundTransparency = 1
        c.Parent = f
        corner(c, size * 0.08)
        stroke(c, color, 1.4)
        bar(f, size * 0.32, size * 0.5, size * 0.36, 1.8, color)
        local h = bar(f, size * 0.55, size * 0.4, size * 0.2, 1.8, color)
        h.Rotation = -45
        return f
    end

    function Icons.fullbright(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.42, 0, size * 0.42)
        c.Position = UDim2.new(0, size * 0.29, 0, size * 0.29)
        c.BackgroundColor3 = color
        c.BorderSizePixel = 0
        c.Parent = f
        corner(c, size * 0.21)
        for i = 0, 7 do
            local ang = i * (math.pi / 4)
            local ray = bar(f, size * 0.5 + math.cos(ang) * size * 0.36 - 0.9,
                               size * 0.5 + math.sin(ang) * size * 0.36 - 0.9, 1.8, 1.8, color)
            ray.AnchorPoint = Vector2.new(0.5, 0.5)
            ray.Rotation = math.deg(ang)
            ray.Size = UDim2.new(0, size * 0.14, 0, 1.8)
        end
        return f
    end

    function Icons.safe(parent, size, color)
        local f = base(parent, size)
        local s = Instance.new("Frame")
        s.Size = UDim2.new(0, size * 0.5, 0, size * 0.5)
        s.Position = UDim2.new(0, size * 0.25, 0, size * 0.25)
        s.BackgroundTransparency = 1
        s.Parent = f
        corner(s, size * 0.1)
        stroke(s, color, 1.5)
        bar(f, size * 0.4, size * 0.46, size * 0.2, 1.8, color)
        bar(f, size * 0.5 - 0.9, size * 0.38, 1.8, size * 0.24, color)
        return f
    end

    function Icons.mine(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.36, 0, size * 0.36)
        c.Position = UDim2.new(0, size * 0.32, 0, size * 0.32)
        c.BackgroundTransparency = 1
        c.Parent = f
        corner(c, size * 0.18)
        stroke(c, color, 1.5)
        for i = 0, 7 do
            local ang = i * (math.pi / 4)
            local sp = bar(f, size * 0.5 + math.cos(ang) * size * 0.36 - 0.9,
                              size * 0.5 + math.sin(ang) * size * 0.36 - 0.9, 1.8, 1.8, color)
            sp.AnchorPoint = Vector2.new(0.5, 0.5)
            sp.Rotation = math.deg(ang)
            sp.Size = UDim2.new(0, size * 0.12, 0, 1.8)
        end
        return f
    end

    function Icons.espItem(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.7, 0, size * 0.4)
        c.Position = UDim2.new(0, size * 0.15, 0, size * 0.3)
        c.BackgroundTransparency = 1
        c.Parent = f
        corner(c, size * 0.2)
        stroke(c, color, 1.4)
        local d = mkDot(f, size * 0.22, color)
        d.Position = UDim2.new(0, size * 0.39, 0, size * 0.39)
        return f
    end

    function Icons.espPlayer(parent, size, color)
        local f = base(parent, size)
        local head = Instance.new("Frame")
        head.Size = UDim2.new(0, size * 0.32, 0, size * 0.32)
        head.Position = UDim2.new(0, size * 0.34, 0, size * 0.12)
        head.BackgroundTransparency = 1
        head.Parent = f
        corner(head, size * 0.16)
        stroke(head, color, 1.5)
        bar(f, size * 0.24, size * 0.72, size * 0.52, 1.8, color)
        return f
    end

    function Icons.cooldown(parent, size, color)
        local f = base(parent, size)
        local c = Instance.new("Frame")
        c.Size = UDim2.new(0, size * 0.62, 0, size * 0.62)
        c.Position = UDim2.new(0, size * 0.19, 0, size * 0.19)
        c.BackgroundTransparency = 1
        c.Parent = f
        corner(c, size * 0.31)
        stroke(c, color, 1.4)
        bar(f, size * 0.49, size * 0.29, 1.8, size * 0.21, color)
        local h = bar(f, size * 0.49, size * 0.49, size * 0.16, 1.8, color)
        local x1 = bar(f, size * 0.72, size * 0.72, size * 0.22, 1.8, color)
        x1.Rotation = 45
        local x2 = bar(f, size * 0.72, size * 0.72, size * 0.22, 1.8, color)
        x2.Rotation = -45
        return f
    end

    function Icons.jump(parent, size, color)
        local f = base(parent, size)
        bar(f, size * 0.49, size * 0.42, 1.8, size * 0.42, color)
        local h1 = bar(f, size * 0.36, size * 0.42, size * 0.24, 1.8, color)
        h1.Rotation = -45
        local h2 = bar(f, size * 0.62, size * 0.42, size * 0.24, 1.8, color)
        h2.Rotation = 45
        bar(f, size * 0.28, size * 0.84, size * 0.44, 1.8, color)
        return f
    end

    function Icons.stamina(parent, size, color)
        local f = base(parent, size)
        local c1 = Instance.new("Frame")
        c1.Size = UDim2.new(0, size * 0.4, 0, size * 0.4)
        c1.Position = UDim2.new(0, size * 0.14, 0, size * 0.28)
        c1.BackgroundTransparency = 1
        c1.Parent = f
        corner(c1, size * 0.2)
        stroke(c1, color, 1.4)
        local c2 = c1:Clone()
        c2.Position = UDim2.new(0, size * 0.46, 0, size * 0.28)
        c2.Parent = f
        return f
    end

    function Icons.inventory(parent, size, color)
        local f = base(parent, size)
        local grid = Instance.new("Frame")
        grid.Size = UDim2.new(0, size * 0.7, 0, size * 0.7)
        grid.Position = UDim2.new(0, size * 0.15, 0, size * 0.15)
        grid.BackgroundTransparency = 1
        grid.Parent = f
        corner(grid, size * 0.08)
        stroke(grid, color, 1.4)
        for i = 0, 1 do
            bar(f, size * (0.25 + i * 0.28), size * 0.3, 1.8, size * 0.4, color)
            bar(f, size * 0.3, size * (0.3 + i * 0.28), size * 0.4, 1.8, color)
        end
        return f
    end

    function Icons.fly(parent, size, color)
        local f = base(parent, size)
        local body = Instance.new("Frame")
        body.Size = UDim2.new(0, size * 0.16, 0, size * 0.16)
        body.Position = UDim2.new(0, size * 0.42, 0, size * 0.46)
        body.BackgroundColor3 = color
        body.BorderSizePixel = 0
        body.Parent = f
        corner(body, size * 0.08)
        local wl = bar(f, size * 0.10, size * 0.40, size * 0.42, 1.8, color)
        wl.Rotation = -28
        local wr = bar(f, size * 0.50, size * 0.40, size * 0.42, 1.8, color)
        wr.Rotation = 28
        bar(f, size * 0.42, size * 0.66, size * 0.16, 1.8, color)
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

local function rippleAtInput(parent, input)
    local absPos = parent.AbsolutePosition
    local absSize = parent.AbsoluteSize
    local localX = math.clamp(input.Position.X - absPos.X, 0, absSize.X)
    local localY = math.clamp(input.Position.Y - absPos.Y, 0, absSize.Y)

    local r = Instance.new("Frame")
    r.Size = UDim2.new(0, 0, 0, 0)
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.Position = UDim2.new(0, localX, 0, localY)
    r.BackgroundColor3 = T.accentLt
    r.BackgroundTransparency = 0.7
    r.BorderSizePixel = 0
    r.ZIndex = 20
    r.Parent = parent
    corner(r, 999)
    tween(r, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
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
gui.Name = "ToxicMenu"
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
local PANEL_MIN_W = 340
local PANEL_MAX_W = 620
local PANEL_MAX_H = 520
local HEADER_H = 60
local TABS_H = 40
local FOOTER_H = 34
local PANEL_OPEN_OFFSET = 26
local SIDE_MARGIN = 40

local function calcPanelW()
    local vp = S.vpSize
    if vp.X <= 0 then return PANEL_MAX_W end
    return math.clamp(vp.X - SIDE_MARGIN * 2, PANEL_MIN_W, PANEL_MAX_W)
end

local function calcPanelH()
    local vp = S.vpSize
    if vp.Y <= 0 then return PANEL_MAX_H end
    local maxByH = vp.Y - 100
    return math.min(PANEL_MAX_H, math.max(300, maxByH))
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
    if s then tween(s, TWEEN_FAST, { Color = isErr and T.err or T.accentDk }) end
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
corner(splash, 20)
local splashStroke = stroke(splash, T.borderLo, 1)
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
    local sz = math.random(2, 6)
    b.Size = UDim2.new(0, sz, 0, sz)
    b.AnchorPoint = Vector2.new(0.5, 0.5)
    b.Position = UDim2.new(math.random(8, 92) / 100, 0, 1.1, 0)
    b.BackgroundColor3 = T.accentLt
    b.BackgroundTransparency = 0.9
    b.BorderSizePixel = 0
    b.ZIndex = 101
    b.Parent = bubblesHolder
    corner(b, sz)
    local dur = math.random(340, 560) / 100
    tween(b, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Position = UDim2.new(b.Position.X.Scale + (math.random(-8, 8) / 100), 0, -0.1, 0),
        BackgroundTransparency = 1,
    }).Completed:Connect(function() b:Destroy() end)
end

task.spawn(function()
    while bubblesHolder.Parent do
        spawnBubble()
        if math.random() < 0.35 then spawnBubble() end
        task.wait(math.random(28, 65) / 100)
    end
end)

-- orb com anéis concêntricos (profundidade sem imagem)
local orbHalo2 = Instance.new("Frame")
orbHalo2.Size = UDim2.new(0, 96, 0, 96)
orbHalo2.AnchorPoint = Vector2.new(0.5, 0.5)
orbHalo2.Position = UDim2.new(0.5, 0, 0.35, 0)
orbHalo2.BackgroundTransparency = 1
orbHalo2.ZIndex = 100
orbHalo2.Parent = splash
corner(orbHalo2, 48)
stroke(orbHalo2, T.accent, 1, 0.88)

local orbHalo = Instance.new("Frame")
orbHalo.Size = UDim2.new(0, 78, 0, 78)
orbHalo.AnchorPoint = Vector2.new(0.5, 0.5)
orbHalo.Position = UDim2.new(0.5, 0, 0.35, 0)
orbHalo.BackgroundTransparency = 1
orbHalo.ZIndex = 101
orbHalo.Parent = splash
corner(orbHalo, 39)
local orbHaloStroke = stroke(orbHalo, T.accent, 1.2, 0.7)

local orb = Instance.new("Frame")
orb.Size = UDim2.new(0, 58, 0, 58)
orb.AnchorPoint = Vector2.new(0.5, 0.5)
orb.Position = UDim2.new(0.5, 0, 0.35, 0)
orb.BackgroundColor3 = T.accent
orb.BorderSizePixel = 0
orb.ZIndex = 102
orb.Parent = splash
corner(orb, 29)
gradient(orb, T.accentLt, T.accentDk, 135)
local orbStroke = stroke(orb, T.accentLt, 1.5, 0.55)

local orbGlyph = Instance.new("TextLabel")
orbGlyph.Size = UDim2.new(1, 0, 1, 0)
orbGlyph.BackgroundTransparency = 1
orbGlyph.Text = "T"
orbGlyph.TextColor3 = T.bg
orbGlyph.Font = T.fontBold
orbGlyph.TextSize = 26
orbGlyph.ZIndex = 103
orbGlyph.Parent = orb

local splashBrand = Instance.new("TextLabel")
splashBrand.Size = UDim2.new(1, 0, 0, 26)
splashBrand.Position = UDim2.new(0, 0, 0.58, 0)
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
splashSub.Position = UDim2.new(0, 0, 0.58, 30)
splashSub.BackgroundTransparency = 1
splashSub.Text = "dedicated for " .. GAME
splashSub.TextColor3 = T.accentLt
splashSub.Font = T.font
splashSub.TextSize = 10
splashSub.TextTransparency = 1
splashSub.ZIndex = 102
splashSub.Parent = splash

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0, 180, 0, 2)
barBg.AnchorPoint = Vector2.new(0.5, 0.5)
barBg.Position = UDim2.new(0.5, 0, 0.80, 0)
barBg.BackgroundColor3 = T.borderLo
barBg.BorderSizePixel = 0
barBg.ZIndex = 102
barBg.Parent = splash
corner(barBg, 1)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = T.accent
barFill.BorderSizePixel = 0
barFill.ZIndex = 103
barFill.Parent = barBg
corner(barFill, 1)
gradient(barFill, T.accentLt, T.accent, 0)

local splashStatus = Instance.new("TextLabel")
splashStatus.Size = UDim2.new(0, 180, 0, 14)
splashStatus.AnchorPoint = Vector2.new(0.5, 0.5)
splashStatus.Position = UDim2.new(0.5, 0, 0.89, 0)
splashStatus.BackgroundTransparency = 1
splashStatus.Text = "starting…"
splashStatus.TextColor3 = T.subDim
splashStatus.Font = T.font
splashStatus.TextSize = 9
splashStatus.TextTransparency = 1
splashStatus.ZIndex = 102
splashStatus.Parent = splash

local splashVer = Instance.new("TextLabel")
splashVer.Size = UDim2.new(0, 80, 0, 12)
splashVer.AnchorPoint = Vector2.new(1, 1)
splashVer.Position = UDim2.new(1, -14, 1, -12)
splashVer.BackgroundTransparency = 1
splashVer.Text = VERSION
splashVer.TextColor3 = T.subDim
splashVer.Font = T.font
splashVer.TextSize = 8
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
    [0.35] = "loading " .. GAME .. " modules…",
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
        task.delay(0.10, function()
            splashStatus.Text = chosen
            tween(splashStatus, TWEEN_FADE, { TextTransparency = 0 })
        end)
    end
end

local progressT = 0
task.spawn(function()
    local dur = 1.8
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
floatBtn.Size = UDim2.new(0, 44, 0, 44)
floatBtn.Position = UDim2.new(0, 16, 0.5, -22)
floatBtn.BackgroundColor3 = T.accent
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Active = true
floatBtn.ZIndex = 30
floatBtn.Visible = false
floatBtn.Parent = gui
corner(floatBtn, 22)
local floatStroke = stroke(floatBtn, T.accentDk, 1)
gradient3(floatBtn, T.accentLt, T.accent, T.accentDk, 135)

local floatGlyph = Instance.new("TextLabel")
floatGlyph.Size = UDim2.new(1, 0, 1, 0)
floatGlyph.BackgroundTransparency = 1
floatGlyph.Text = "T"
floatGlyph.TextColor3 = T.bg
floatGlyph.Font = T.fontBold
floatGlyph.TextSize = 20
floatGlyph.ZIndex = 31
floatGlyph.Parent = floatBtn

local floatDot = mkDot(gui, 9, T.accent)
floatDot.Position = UDim2.new(0, 49, 0.5, 14)
floatDot.ZIndex = 32
stroke(floatDot, T.panel, 2)

local function pulseFloatBtn()
    tween(floatBtn, TWEEN_POP, { Size = UDim2.new(0, 50, 0, 50) })
    task.delay(0.14, function()
        tween(floatBtn, TWEEN_FAST, { Size = UDim2.new(0, 44, 0, 44) })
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
        local nx = math.clamp(baseX + d.X, 0, vp.X - 44)
        local ny = math.clamp(baseY + d.Y, 0, vp.Y - 44)
        floatBtn.Position = UDim2.new(0, nx, 0, ny)
        floatDot.Position = UDim2.new(0, nx + 35, 0, ny + 37)
    end
end)

-- ═══════════════ TOAST INSTANCE ═══════════════
toast = Instance.new("Frame")
toast.Size = UDim2.new(0, 210, 0, 32)
toast.AnchorPoint = Vector2.new(0.5, 1)
toast.Position = TOAST_HIDE
toast.BackgroundColor3 = T.surface2
toast.BorderSizePixel = 0
toast.Visible = false
toast.ZIndex = 50
toast.Parent = gui
corner(toast, 16)
stroke(toast, T.accentDk, 1, 0.35)

toastText = Instance.new("TextLabel")
toastText.Size = UDim2.new(1, -36, 1, 0)
toastText.Position = UDim2.new(0, 26, 0, 0)
toastText.BackgroundTransparency = 1
toastText.Text = ""
toastText.TextColor3 = T.text
toastText.Font = T.fontBold
toastText.TextSize = 10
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
corner(panel, 18)
stroke(panel, T.borderLo, 1)
gradient(panel, T.panelHi, T.panel, 90)

-- padrão de grade sutil
local gridPattern = Instance.new("Frame")
gridPattern.Size = UDim2.new(1, 0, 1, 0)
gridPattern.BackgroundTransparency = 1
gridPattern.ClipsDescendants = true
gridPattern.ZIndex = 3
gridPattern.Parent = panel
do
    for i = 1, 10 do
        local line = Instance.new("Frame")
        line.Size = UDim2.new(1, 0, 0, 1)
        line.Position = UDim2.new(0, 0, i / 10, 0)
        line.BackgroundColor3 = T.accent
        line.BackgroundTransparency = 0.97
        line.BorderSizePixel = 0
        line.ZIndex = 3
        line.Parent = gridPattern
    end
    for i = 1, 14 do
        local line = Instance.new("Frame")
        line.Size = UDim2.new(0, 1, 1, 0)
        line.Position = UDim2.new(i / 14, 0, 0, 0)
        line.BackgroundColor3 = T.accent
        line.BackgroundTransparency = 0.97
        line.BorderSizePixel = 0
        line.ZIndex = 3
        line.Parent = gridPattern
    end
end

-- partículas ambientais (sob demanda)
local ambientHolder = Instance.new("Frame")
ambientHolder.Size = UDim2.new(1, 0, 1, 0)
ambientHolder.BackgroundTransparency = 1
ambientHolder.ClipsDescendants = true
ambientHolder.ZIndex = 3
ambientHolder.Parent = panel

local function spawnAmbient()
    if not ambientHolder.Parent or not S.panelOpen then return end
    local p = Instance.new("Frame")
    local sz = math.random(2, 3)
    p.Size = UDim2.new(0, sz, 0, sz)
    p.AnchorPoint = Vector2.new(0.5, 0.5)
    p.Position = UDim2.new(math.random(5, 95) / 100, 0, 1.05, 0)
    p.BackgroundColor3 = T.accent
    p.BackgroundTransparency = 0.78
    p.BorderSizePixel = 0
    p.ZIndex = 3
    p.Parent = ambientHolder
    corner(p, sz)
    local dur = math.random(340, 560) / 100
    tween(p, TweenInfo.new(dur, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Position = UDim2.new(p.Position.X.Scale, 0, -0.05, 0),
        BackgroundTransparency = 1,
    }).Completed:Connect(function() p:Destroy() end)
end

task.spawn(function()
    while ambientHolder.Parent do
        if S.panelOpen and not S.splashActive then
            spawnAmbient()
        end
        task.wait(0.55)
    end
end)

-- drag bar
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

-- header logo
local headerLogo = Instance.new("Frame")
headerLogo.Size = UDim2.new(0, 34, 0, 34)
headerLogo.Position = UDim2.new(0, 18, 0.5, -17)
headerLogo.BackgroundColor3 = T.accent
headerLogo.BorderSizePixel = 0
headerLogo.ZIndex = 12
headerLogo.Parent = dragBar
corner(headerLogo, 10)
gradient3(headerLogo, T.accentLt, T.accent, T.accentDk, 135)
local headerLogoStroke = stroke(headerLogo, T.accentLt, 1.2, 0.55)

local headerLogoGlyph = Instance.new("TextLabel")
headerLogoGlyph.Size = UDim2.new(1, 0, 1, 0)
headerLogoGlyph.BackgroundTransparency = 1
headerLogoGlyph.Text = "T"
headerLogoGlyph.TextColor3 = T.bg
headerLogoGlyph.Font = T.fontBold
headerLogoGlyph.TextSize = 17
headerLogoGlyph.ZIndex = 13
headerLogoGlyph.Parent = headerLogo

local brandLabel = mkLabel(panel, BRAND, 62, 10, 200, 22, 18, T.text, true)
brandLabel.ZIndex = 12
local subLabel = mkLabel(panel, "by " .. HANDLE .. "  ·  " .. VERSION, 62, 34, 260, 13, 9, T.subDim, false)
subLabel.ZIndex = 12

-- game badge inline no topo direito
local gameBadgeDot = mkDot(panel, 5, T.accent)
gameBadgeDot.AnchorPoint = Vector2.new(1, 0)
gameBadgeDot.Position = UDim2.new(1, -64, 0, 46)
gameBadgeDot.ZIndex = 13
local gameBadgeLbl = mkLabel(panel, GAME, 0, 0, 90, 14, 9, T.subDim, true, Enum.TextXAlignment.Right)
gameBadgeLbl.AnchorPoint = Vector2.new(1, 0)
gameBadgeLbl.Position = UDim2.new(1, -76, 0, 41)
gameBadgeLbl.ZIndex = 13

-- linha hairline do header (estática, sutil)
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -36, 0, 1)
headerLine.Position = UDim2.new(0, 18, 0, HEADER_H)
headerLine.BackgroundColor3 = T.borderLo
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 14
headerLine.Parent = panel
gradient3(headerLine, T.panel, T.accentDim, T.panel, 0)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -16, 0, 16)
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
    tween(closeBtn, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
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
pressScale(closeBtn, 3)

-- ═══════════════ TABS ═══════════════
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, 0, 0, TABS_H)
tabsBar.Position = UDim2.new(0, 0, 0, HEADER_H + 2)
tabsBar.BackgroundTransparency = 1
tabsBar.BorderSizePixel = 0
tabsBar.ZIndex = 14
tabsBar.Parent = panel

local tabsList = Instance.new("Frame")
tabsList.Size = UDim2.new(1, 0, 1, 0)
tabsList.BackgroundTransparency = 1
tabsList.ZIndex = 15
tabsList.Parent = tabsBar

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.FillDirection = Enum.FillDirection.Horizontal
tabsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabsLayout.Padding = UDim.new(0, 4)
tabsLayout.Parent = tabsList

local tabsPad = Instance.new("UIPadding")
tabsPad.PaddingLeft = UDim.new(0, 18)
tabsPad.PaddingTop = UDim.new(0, 4)
tabsPad.PaddingBottom = UDim.new(0, 4)
tabsPad.Parent = tabsList

local contentHolder = Instance.new("ScrollingFrame")
contentHolder.Size = UDim2.new(1, 0, 1, -HEADER_H - TABS_H - FOOTER_H - 8)
contentHolder.Position = UDim2.new(0, 0, 0, HEADER_H + TABS_H + 8)
contentHolder.BackgroundTransparency = 1
contentHolder.BorderSizePixel = 0
contentHolder.ScrollBarThickness = 2
contentHolder.ScrollBarImageColor3 = T.accent
contentHolder.ScrollBarImageTransparency = 0.6
contentHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
contentHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentHolder.ScrollingDirection = Enum.ScrollingDirection.Y
contentHolder.ZIndex = 14
contentHolder.Parent = panel

local footerLine = Instance.new("Frame")
footerLine.Size = UDim2.new(1, -36, 0, 1)
footerLine.Position = UDim2.new(0, 18, 1, -FOOTER_H)
footerLine.BackgroundColor3 = T.borderLo
footerLine.BorderSizePixel = 0
footerLine.ZIndex = 14
footerLine.Parent = panel

local metricsDot = mkDot(panel, 5, T.ok)
metricsDot.Position = UDim2.new(0, 20, 1, -20)
metricsDot.ZIndex = 15

local metricsLabel = mkLabel(panel, "0 fps  ·  -- ms", 32, 0, 240, 14, 9, T.subDim, false)
metricsLabel.Position = UDim2.new(0, 32, 1, -25)
metricsLabel.ZIndex = 15

local activeCount = mkLabel(panel, "0 / 0 active", 0, 0, 140, 14, 9, T.subDim, false, Enum.TextXAlignment.Center)
activeCount.AnchorPoint = Vector2.new(0.5, 1)
activeCount.Position = UDim2.new(0.5, 0, 1, -25)
activeCount.Size = UDim2.new(0, 140, 0, 14)
activeCount.ZIndex = 15

local statusLabel = mkLabel(panel, "no feature active", 0, 0, 200, 14, 8, T.subDim, false, Enum.TextXAlignment.Right)
statusLabel.AnchorPoint = Vector2.new(1, 1)
statusLabel.Position = UDim2.new(1, -20, 1, -25)
statusLabel.Size = UDim2.new(0, 200, 0, 14)
statusLabel.ZIndex = 15

-- ═══════════════ OPTIONS + ACTIVE TRACKER ═══════════════
local Options = S.options
local activeFeatures = S.activeFeatures
local totalToggles = 0

local function updateStatusLabel()
    local active = {}
    for name, _ in pairs(activeFeatures) do
        table.insert(active, name:lower())
    end
    table.sort(active)

    activeCount.Text = string.format("%d / %d active", #active, totalToggles)
    if #active == 0 then
        activeCount.TextColor3 = T.subDim
        statusLabel.Text = "no feature active"
        tween(statusLabel, TWEEN_FAST, { TextColor3 = T.subDim })
    else
        activeCount.TextColor3 = T.accentLt
        local txt = table.concat(active, ", ")
        if #txt > 28 then txt = table.concat(active, ", "):sub(1, 28) .. "…" end
        statusLabel.Text = txt
        tween(statusLabel, TWEEN_FAST, { TextColor3 = T.accentLt })
    end
end

-- ═══════════════ COMPONENTES ═══════════════
local CARD_H = 80
local CARD_GAP = 10
local GRID_PAD = 18

local function cToggle(parent, x, y, w, label, hint, initial, onChange, iconFn)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(0, w, 0, CARD_H)
    row.Position = UDim2.new(0, x, 0, y)
    row.BackgroundColor3 = T.surface
    row.BorderSizePixel = 0
    row.ZIndex = 15
    row.Parent = parent
    corner(row, 12)
    local rowStroke = stroke(row, T.borderLo, 1)

    -- barra accent fina que só aparece quando ativo
    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 2, 1, -20)
    accentBar.Position = UDim2.new(0, 0, 0, 10)
    accentBar.BackgroundColor3 = T.accent
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 16
    accentBar.Parent = row
    corner(accentBar, 1)
    gradient(accentBar, T.accentLt, T.accent, 90)
    accentBar.BackgroundTransparency = initial and 0 or 1

    -- ícone
    local iconBg = Instance.new("Frame")
    iconBg.Size = UDim2.new(0, 42, 0, 42)
    iconBg.Position = UDim2.new(0, 14, 0.5, -21)
    iconBg.BackgroundColor3 = T.input
    iconBg.BorderSizePixel = 0
    iconBg.ZIndex = 16
    iconBg.Parent = row
    corner(iconBg, 11)
    local iconBgStroke = stroke(iconBg, T.borderLo, 1)

    local icon = (iconFn or Icons.esp)(iconBg, 20, T.accentLt)
    icon.Position = UDim2.new(0.5, -10, 0.5, -10)
    icon.ZIndex = 17

    -- texto
    mkLabel(row, label, 66, 16, w - 130, 18, 12, T.text, true).ZIndex = 16
    if hint and hint ~= "" then
        mkLabel(row, hint, 66, 34, w - 130, 14, 9, T.subDim, false).ZIndex = 16
    end

    -- badge "enabled / disabled" no canto inferior esquerdo do texto
    local stateLbl = mkLabel(row, initial and "enabled" or "disabled", 66, 52, 60, 12, 8, initial and T.accentLt or T.subDim, true)
    stateLbl.ZIndex = 16

    -- toggle
    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 42, 0, 22)
    track.AnchorPoint = Vector2.new(1, 0.5)
    track.Position = UDim2.new(1, -16, 0.5, 0)
    track.BackgroundColor3 = initial and T.accent or T.input
    track.Text = ""
    track.AutoButtonColor = false
    track.Active = true
    track.ZIndex = 16
    track.Parent = row
    corner(track, 11)
    local trackStroke = stroke(track, initial and T.accentDk or T.borderLo, 1)
    if initial then gradient(track, T.accent, T.accentDk, 0) end

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = initial and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
    knob.BackgroundColor3 = T.text
    knob.ZIndex = 17
    knob.Parent = track
    corner(knob, 8)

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
            tween(stateLbl, TWEEN_FAST, { TextColor3 = T.accentLt })
            stateLbl.Text = "enabled"
            tween(iconBgStroke, TWEEN_FAST, { Color = T.accentDim })
        else
            tween(track, TWEEN_FAST, { BackgroundColor3 = T.input })
            local g = track:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
            tween(trackStroke, TWEEN_FAST, { Color = T.borderLo })
            tween(accentBar, TWEEN_FAST, { BackgroundTransparency = 1 })
            tween(stateLbl, TWEEN_FAST, { TextColor3 = T.subDim })
            stateLbl.Text = "disabled"
            tween(iconBgStroke, TWEEN_FAST, { Color = T.borderLo })
        end
        local targetPos = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
        tween(knob, TWEEN_ELAST, { Position = targetPos })
        if fireCallback and onChange then safe(onChange) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            rippleAtInput(row, input)
        end
    end)

    track.MouseButton1Click:Connect(function()
        setState(not state, true)
    end)

    row.MouseEnter:Connect(function()
        tween(rowStroke, TWEEN_FAST, { Color = T.borderHi })
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
        tween(iconBgStroke, TWEEN_FAST, { Color = state and T.accentDim or T.borderHi })
    end)
    row.MouseLeave:Connect(function()
        tween(rowStroke, TWEEN_FAST, { Color = T.borderLo })
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.surface })
        tween(iconBgStroke, TWEEN_FAST, { Color = state and T.accentDim or T.borderLo })
    end)

    return row, setState
end

local function cButton(parent, x, y, w, label, hint, onApply, iconFn)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(0, w, 0, CARD_H)
    row.Position = UDim2.new(0, x, 0, y)
    row.BackgroundColor3 = T.surface
    row.BorderSizePixel = 0
    row.AutoButtonColor = false
    row.Active = true
    row.Text = ""
    row.ZIndex = 15
    row.Parent = parent
    corner(row, 12)
    local rowStroke = stroke(row, T.borderLo, 1)

    local iconBg = Instance.new("Frame")
    iconBg.Size = UDim2.new(0, 42, 0, 42)
    iconBg.Position = UDim2.new(0, 14, 0.5, -21)
    iconBg.BackgroundColor3 = T.input
    iconBg.BorderSizePixel = 0
    iconBg.ZIndex = 16
    iconBg.Parent = row
    corner(iconBg, 11)
    local iconBgStroke = stroke(iconBg, T.borderLo, 1)

    local icon = (iconFn or Icons.esp)(iconBg, 20, T.accentLt)
    icon.Position = UDim2.new(0.5, -10, 0.5, -10)
    icon.ZIndex = 17

    mkLabel(row, label, 66, 16, w - 96, 18, 12, T.text, true).ZIndex = 16
    if hint and hint ~= "" then
        mkLabel(row, hint, 66, 34, w - 96, 14, 9, T.subDim, false).ZIndex = 16
    end
    mkLabel(row, "trigger", 66, 52, 60, 12, 8, T.subDim, true).ZIndex = 16

    local chev = Instance.new("Frame")
    chev.Size = UDim2.new(0, 7, 0, 7)
    chev.AnchorPoint = Vector2.new(0.5, 0.5)
    chev.Position = UDim2.new(1, -20, 0.5, 0)
    chev.BackgroundColor3 = T.accentLt
    chev.BorderSizePixel = 0
    chev.Rotation = 45
    chev.ZIndex = 16
    chev.Parent = row

    row.MouseEnter:Connect(function()
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
        tween(rowStroke, TWEEN_FAST, { Color = T.borderHi })
        tween(iconBgStroke, TWEEN_FAST, { Color = T.accentDim })
    end)
    row.MouseLeave:Connect(function()
        tween(row, TWEEN_FAST, { BackgroundColor3 = T.surface })
        tween(rowStroke, TWEEN_FAST, { Color = T.borderLo })
        tween(iconBgStroke, TWEEN_FAST, { Color = T.borderLo })
    end)

    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            rippleAtInput(row, input)
        end
    end)
    pressScale(row, 2)

    row.MouseButton1Click:Connect(function()
        safe(onApply)
    end)

    return row
end

-- ═══════════════ TABS API ═══════════════
local tabsData = {
    Main = { widgets = {}, title = "Main", icon = Icons.main },
    Esp  = { widgets = {}, title = "Esp",  icon = Icons.esp  },
    Misc = { widgets = {}, title = "Misc", icon = Icons.misc },
}

local function makeTabProxy(tabName)
    local proxy = {}
    proxy.AddToggle = function(self, id, opts)
        local default = (opts and opts.Default) or false
        local title = (opts and opts.Title) or id
        local desc = (opts and opts.Description) or ""
        local iconFn = (opts and opts.Icon) or nil

        if not Options[id] then
            Options[id] = { Value = default }
        else
            Options[id].Value = default
        end
        totalToggles = totalToggles + 1

        table.insert(tabsData[tabName].widgets, {
            kind = "toggle",
            id = id,
            title = title,
            hint = desc,
            default = default,
            callbacks = {},
            icon = iconFn,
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
        local iconFn = (opts and opts.Icon) or nil
        table.insert(tabsData[tabName].widgets, {
            kind = "button",
            title = title,
            hint = desc,
            callback = cb,
            icon = iconFn,
        })
        return { OnChanged = function() end }
    end

    return proxy
end

local Tabs = {
    Main = makeTabProxy("Main"),
    Esp  = makeTabProxy("Esp"),
    Misc = makeTabProxy("Misc"),
}

-- ═══════════════ RENDER ═══════════════
local function renderTab(tabName)
    for _, c in ipairs(contentHolder:GetChildren()) do
        c:Destroy()
    end

    local data = tabsData[tabName]
    local widgets = data.widgets

    for name, tabWidget in pairs(S.tabWidgets) do
        local isActive = (name == tabName)
        tween(tabWidget.lbl, TWEEN_FAST, { TextColor3 = isActive and T.text or T.sub })
        if isActive then
            tabWidget.bg.BackgroundTransparency = 0
        else
            tabWidget.bg.BackgroundTransparency = 1
        end
    end

    local pw = panel.Size.X.Offset
    local cols = (pw >= 480) and 2 or 1
    local innerW = pw - GRID_PAD * 2
    local cardW = (cols == 2) and ((innerW - CARD_GAP) / 2) or innerW

    local curY = 6
    local colIdx = 0
    local createdCards = {}

    for _, w in ipairs(widgets) do
        local x = GRID_PAD + colIdx * (cardW + CARD_GAP)
        local card
        if w.kind == "toggle" then
            local currentValue = Options[w.id] and Options[w.id].Value or w.default
            card = cToggle(contentHolder, x, curY, cardW, w.title, w.hint, currentValue, function()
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
            end, w.icon)
        elseif w.kind == "button" then
            card = cButton(contentHolder, x, curY, cardW, w.title, w.hint, w.callback, w.icon)
        end
        if card then table.insert(createdCards, card) end
        colIdx = colIdx + 1
        if colIdx >= cols then
            colIdx = 0
            curY = curY + CARD_H + CARD_GAP
        end
    end

    -- stagger de entrada
    for i, card in ipairs(createdCards) do
        card.BackgroundTransparency = 1
        local origY = card.Position.Y.Offset
        local origX = card.Position.X.Offset
        card.Position = UDim2.new(0, origX, 0, origY + 8)
        local strokeChild = card:FindFirstChildOfClass("UIStroke")
        if strokeChild then strokeChild.Transparency = 1 end
        task.delay(0.04 + (i - 1) * 0.03, function()
            if not card.Parent then return end
            tween(card, TWEEN_CARD, { BackgroundTransparency = 0, Position = UDim2.new(0, origX, 0, origY) })
            if strokeChild then tween(strokeChild, TWEEN_CARD, { Transparency = 0 }) end
        end)
    end
end

-- ═══════════════ TABS BAR ═══════════════
for _, tabName in ipairs(S.tabOrder) do
    local data = tabsData[tabName]
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 98, 0, 30)
    tabBtn.BackgroundColor3 = T.surface2
    tabBtn.BackgroundTransparency = 1
    tabBtn.BorderSizePixel = 0
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.Active = true
    tabBtn.ZIndex = 16
    tabBtn.Parent = tabsList
    corner(tabBtn, 8)

    local tabIcon = data.icon(tabBtn, 12, T.sub)
    tabIcon.Position = UDim2.new(0, 12, 0.5, -6)
    tabIcon.ZIndex = 17

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 30, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = data.title
    lbl.TextColor3 = T.sub
    lbl.Font = T.fontBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 17
    lbl.Parent = tabBtn

    tabBtn.MouseButton1Click:Connect(function()
        S.activeTab = tabName
        renderTab(tabName)
    end)

    tabBtn.MouseEnter:Connect(function()
        if tabBtn.BackgroundTransparency == 1 then
            tabBtn.BackgroundTransparency = 0.5
        end
    end)
    tabBtn.MouseLeave:Connect(function()
        if S.activeTab ~= tabName then
            tabBtn.BackgroundTransparency = 1
        end
    end)

    S.tabWidgets[tabName] = { bg = tabBtn, lbl = lbl, frame = tabBtn, icon = tabIcon }
end

-- ═══════════════ ABRIR / FECHAR ═══════════════
local function setFloatOpen()
    floatGlyph.Text = "×"
    floatGlyph.TextSize = 22
    local g = floatBtn:FindFirstChildOfClass("UIGradient")
    if g then g:Destroy() end
    floatBtn.BackgroundColor3 = T.surface2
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
    task.spawn(function()
        RunService.RenderStepped:Wait()
        if S.panelOpen then
            tween(panel, TWEEN_OPEN, { Position = cur, Size = UDim2.new(0, calcPanelW(), 0, panel.Size.Y.Offset), BackgroundTransparency = 0 })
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
                renderTab(S.activeTab)
            end
        end)
    end
end)

-- ═══════════════ BOOT SEQUENCE ═══════════════
task.spawn(function()
    while progressT < 1 do task.wait() end
    task.wait(0.15)
    tween(barFill, TWEEN_FAST, { BackgroundColor3 = T.accentLt })
    task.wait(0.12)
    tween(barFill, TWEEN_FAST, { BackgroundColor3 = T.accent })
    task.wait(0.12)

    local floatPos = floatBtn.Position
    local vp = S.vpSize
    local fbx = floatBtn.Position.X.Offset + 22 - vp.X / 2
    local fby = floatPos.Y.Scale * vp.Y + floatPos.Y.Offset + 22 - vp.Y / 2

    local collapse = TweenInfo.new(0.50, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tween(splash, collapse, {
        Size = UDim2.new(0, 44, 0, 44),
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
    tween(orbHalo2, TWEEN_FAST, { BackgroundTransparency = 1 })
    tween(splashStroke, TWEEN_FAST, { Transparency = 1 })

    task.wait(0.55)
    floatBtn.Visible = true
    floatBtn.Size = UDim2.new(0, 0, 0, 0)
    tween(floatBtn, TWEEN_POP, { Size = UDim2.new(0, 44, 0, 44) })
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
    showToast("TOXIC " .. VERSION .. " · ready")
end)

-- ════════════════════════════════════════════════════════════════
--  BACKEND ORIGINAL — The Button
-- ════════════════════════════════════════════════════════════════

local players = game:GetService("Players")
local RunService = game:GetService("RunService")

local function clearESP()
    for _, item in pairs(workspace:GetDescendants()) do
        if item.Name == "ESP_Folder" then item:Destroy() end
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
            text.TextColor3 = Color3.fromRGB(96, 212, 146)
            text.TextStrokeTransparency = 0
            text.Text = obj.Name .. " : " .. tostring(toolType)
            text.Parent = bgui

            local highlight = Instance.new("Highlight")
            highlight.Name = "ToolHighlight"
            highlight.FillColor = Color3.fromRGB(96, 212, 146)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.OutlineTransparency = 1
            highlight.Parent = folder
            highlight.Adornee = obj
            highlight.FillTransparency = 0.7
        end
    end
end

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
        text.TextColor3 = Color3.fromRGB(164, 240, 192)
        text.TextStrokeTransparency = 0
        text.Text = player.Name .. " : " .. tostring(math.floor(player.Character:FindFirstChildWhichIsA("Humanoid").Health))
        text.Parent = bgui

        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.FillColor = Color3.fromRGB(164, 240, 192)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 1
        highlight.Parent = folder
        highlight.Adornee = player.Character
    end
end

local function clearPlayerESP()
    for _, esp in pairs(workspace:GetDescendants()) do
        if esp.Name == "PlayerESP_Folder" then esp:Destroy() end
    end
end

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
    local SpeedBoost = Tabs.Main:AddToggle("SpeedBoost", { Title = "Speed Boost", Default = false, Description = "boosts movement speed", Icon = Icons.speed })
    local Noclip = Tabs.Main:AddToggle("Noclip", { Title = "Noclip", Default = false, Description = "walk through walls", Icon = Icons.noclip })
    local RmvFallDamage = Tabs.Main:AddToggle("RmvFallDamage", { Title = "Remove Fall Damage", Default = false, Description = "no fall damage", Icon = Icons.fall })
    local ItemAura = Tabs.Main:AddToggle("ItemAura", { Title = "Item Aura", Default = false, Description = "auto-pickup nearby items", Icon = Icons.aura })
    local InstantItem = Tabs.Main:AddToggle("InstantItem", { Title = "Instant Collect Items", Default = false, Description = "constantly collects items", Icon = Icons.instant })

    Tabs.Main:AddButton({
        Title = "Collect All Items",
        Description = "teleports to every item and picks it up",
        Callback = function() getItems() end,
        Icon = Icons.collect,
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
        Icon = Icons.fullbright,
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
                safeZone.Color = Color3.fromRGB(96, 212, 146)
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
        Icon = Icons.safe,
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
        Icon = Icons.mine,
    })

    local RmvHitCooldown = Tabs.Misc:AddToggle("RmvHitCooldown", { Title = "Remove Hit Cooldown", Default = false, Description = "no hit cooldown", Icon = Icons.cooldown })
    local InfJump = Tabs.Misc:AddToggle("InfJump", { Title = "Inf Jump", Default = false, Description = "jump infinitely", Icon = Icons.jump })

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

    local ItemESP = Tabs.Esp:AddToggle("ItemESP", { Title = "Items ESP", Default = false, Description = "highlight items on the map", Icon = Icons.espItem })
    local PlayerESP = Tabs.Esp:AddToggle("PlayerESP", { Title = "Players ESP", Default = false, Description = "highlight players with health", Icon = Icons.espPlayer })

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
        Icon = Icons.stamina,
    })

    Tabs.Misc:AddButton({
        Title = "Inf Inventory Size",
        Description = "expands inventory to infinity",
        Callback = function()
            hum:SetAttribute("InventorySize", math.huge)
        end,
        Icon = Icons.inventory,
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

game:GetService("Workspace").ChildAdded:Connect(function(obj)
    if Options.ItemESP and Options.ItemESP.Value then
        createESP(obj)
    end
end)

-- ════════════════════════════════════════════════════════════════
--  FLY MODULE · backend original (FLY GUI V3 by XNEO)
--  + UI padronizada TOXIC compacta (v2.2)
-- ════════════════════════════════════════════════════════════════

speeds = 1
nowe = false

local speaker = Players.LocalPlayer

-- ═══════════════ FLY PANEL (UI compacta TOXIC v2.2) ═══════════
local flyPanel       = nil
local flyMini        = nil
local flySpeedLabel  = nil
local flyOpenState   = false
local flyMinimized   = false
local flyUIHidden    = false

local FLY_W       = 220
local FLY_H       = 186
local FLY_MINI_W  = 82
local FLY_MINI_H  = 30
local FLY_HANDLE_H = 16

-- ─── Handlers de + / − (intocados do XNEO) ───────────────────────
local function flyPlusHandler()
    speeds = speeds + 1
    if nowe == true then
        tpwalking = false
        for i = 1, speeds do
            spawn(function()
                local hb = game:GetService("RunService").Heartbeat
                tpwalking = true
                local chr = game.Players.LocalPlayer.Character
                local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
                while tpwalking and hb:Wait() and chr and hum and hum.Parent do
                    if hum.MoveDirection.Magnitude > 0 then
                        chr:TranslateBy(hum.MoveDirection)
                    end
                end
            end)
        end
    end
end

local function flyMineHandler()
    if speeds == 1 then
        return
    else
        speeds = speeds - 1
        if nowe == true then
            tpwalking = false
            for i = 1, speeds do
                spawn(function()
                    local hb = game:GetService("RunService").Heartbeat
                    tpwalking = true
                    local chr = game.Players.LocalPlayer.Character
                    local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
                    while tpwalking and hb:Wait() and chr and hum and hum.Parent do
                        if hum.MoveDirection.Magnitude > 0 then
                            chr:TranslateBy(hum.MoveDirection)
                        end
                    end
                end)
            end
        end
    end
end

-- ─── UP/DOWN (intocados do XNEO) ─────────────────────────────────
local flyUpConn, flyDownConn
local function flyUpHoldStart()
    flyUpConn = true
    task.spawn(function()
        while flyUpConn do
            task.wait()
            local c = plr.Character
            if c and c:FindFirstChild("HumanoidRootPart") then
                c.HumanoidRootPart.CFrame = c.HumanoidRootPart.CFrame * CFrame.new(0,1,0)
            end
        end
    end)
end
local function flyUpHoldStop()   flyUpConn = nil end
local function flyDownHoldStart()
    flyDownConn = true
    task.spawn(function()
        while flyDownConn do
            task.wait()
            local c = plr.Character
            if c and c:FindFirstChild("HumanoidRootPart") then
                c.HumanoidRootPart.CFrame = c.HumanoidRootPart.CFrame * CFrame.new(0,-1,0)
            end
        end
    end)
end
local function flyDownHoldStop() flyDownConn = nil end

-- ─── Toggle do voo (original intocado) ───────────────────────────
local function flyToggleHandler()
    if nowe == true then
        nowe = false

        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,true)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,true)
        speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
    else
        nowe = true

        for i = 1, speeds do
            spawn(function()
                local hb = game:GetService("RunService").Heartbeat
                tpwalking = true
                local chr = game.Players.LocalPlayer.Character
                local hum = chr and chr:FindFirstChildWhichIsA("Humanoid")
                while tpwalking and hb:Wait() and chr and hum and hum.Parent do
                    if hum.MoveDirection.Magnitude > 0 then
                        chr:TranslateBy(hum.MoveDirection)
                    end
                end
            end)
        end
        game.Players.LocalPlayer.Character.Animate.Disabled = true
        local Char = game.Players.LocalPlayer.Character
        local Hum = Char:FindFirstChildOfClass("Humanoid") or Char:FindFirstChildOfClass("AnimationController")

        for i,v in next, Hum:GetPlayingAnimationTracks() do
            v:AdjustSpeed(0)
        end
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Flying,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Landed,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Running,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics,false)
        speaker.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Swimming,false)
        speaker.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
    end

    if game:GetService("Players").LocalPlayer.Character:FindFirstChildOfClass("Humanoid").RigType == Enum.HumanoidRigType.R6 then
        local plr2 = game.Players.LocalPlayer
        local torso = plr2.Character.Torso
        local flying = true
        local deb = true
        local ctrl = {f = 0, b = 0, l = 0, r = 0}
        local lastctrl = {f = 0, b = 0, l = 0, r = 0}
        local maxspeed = 50
        local speed = 0

        local bg = Instance.new("BodyGyro", torso)
        bg.P = 9e4
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.cframe = torso.CFrame
        local bv = Instance.new("BodyVelocity", torso)
        bv.velocity = Vector3.new(0,0.1,0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        if nowe == true then
            plr2.Character.Humanoid.PlatformStand = true
        end
        while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
            game:GetService("RunService").RenderStepped:Wait()
            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = speed+.5+(speed/maxspeed)
                if speed > maxspeed then speed = maxspeed end
            elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
                speed = speed-1
                if speed < 0 then speed = 0 end
            end
            if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
                bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
                lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
            elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
                bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
            else
                bv.velocity = Vector3.new(0,0,0)
            end
            bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
        end
        ctrl = {f = 0, b = 0, l = 0, r = 0}
        lastctrl = {f = 0, b = 0, l = 0, r = 0}
        speed = 0
        bg:Destroy()
        bv:Destroy()
        plr2.Character.Humanoid.PlatformStand = false
        game.Players.LocalPlayer.Character.Animate.Disabled = false
        tpwalking = false
    else
        local plr2 = game.Players.LocalPlayer
        local UpperTorso = plr2.Character.UpperTorso
        local flying = true
        local deb = true
        local ctrl = {f = 0, b = 0, l = 0, r = 0}
        local lastctrl = {f = 0, b = 0, l = 0, r = 0}
        local maxspeed = 50
        local speed = 0

        local bg = Instance.new("BodyGyro", UpperTorso)
        bg.P = 9e4
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.cframe = UpperTorso.CFrame
        local bv = Instance.new("BodyVelocity", UpperTorso)
        bv.velocity = Vector3.new(0,0.1,0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        if nowe == true then
            plr2.Character.Humanoid.PlatformStand = true
        end
        while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
            wait()
            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = speed+.5+(speed/maxspeed)
                if speed > maxspeed then speed = maxspeed end
            elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
                speed = speed-1
                if speed < 0 then speed = 0 end
            end
            if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
                bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
                lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
            elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
                bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
            else
                bv.velocity = Vector3.new(0,0,0)
            end
            bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/maxspeed),0,0)
        end
        ctrl = {f = 0, b = 0, l = 0, r = 0}
        lastctrl = {f = 0, b = 0, l = 0, r = 0}
        speed = 0
        bg:Destroy()
        bv:Destroy()
        plr2.Character.Humanoid.PlatformStand = false
        game.Players.LocalPlayer.Character.Animate.Disabled = false
        tpwalking = false
    end
end

-- ═══════════════ FLY PANEL BUILD (compacto v2.2) ═══════════════
local function buildFlyPanel()
    if flyPanel then return flyPanel end

    local f = Instance.new("Frame")
    f.Name = "FlyPanel"
    f.Size = UDim2.new(0, FLY_W, 0, FLY_H)
    f.AnchorPoint = Vector2.new(0, 0)
    f.Position = UDim2.new(0.5, 300, 0.5, -93)
    f.BackgroundColor3 = T.panel
    f.BorderSizePixel = 0
    f.Visible = false
    f.ZIndex = 40
    f.Active = true
    f.Parent = gui
    corner(f, 14)
    stroke(f, T.borderLo, 1)
    gradient(f, T.panelHi, T.panel, 90)

    -- ── HANDLE DE DRAG (faixa superior exclusiva, 16px) ──────────
    -- Fica SEPARADO dos botões pra não haver conflito de input.
    local dragHandle = Instance.new("Frame")
    dragHandle.Name = "DragHandle"
    dragHandle.Size = UDim2.new(1, 0, 0, FLY_HANDLE_H)
    dragHandle.Position = UDim2.new(0, 0, 0, 0)
    dragHandle.BackgroundTransparency = 1
    dragHandle.Active = true
    dragHandle.ZIndex = 41
    dragHandle.Parent = f

    -- "grip" visual minimalista (3 pontinhos centrais)
    for i = 0, 2 do
        local grip = Instance.new("Frame")
        grip.Size = UDim2.new(0, 3, 0, 3)
        grip.AnchorPoint = Vector2.new(0.5, 0.5)
        grip.Position = UDim2.new(0.5, -6 + i * 6, 0.5, 0)
        grip.BackgroundColor3 = T.borderHi
        grip.BorderSizePixel = 0
        grip.ZIndex = 42
        grip.Parent = dragHandle
        corner(grip, 1.5)
    end

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        S.dragging.fly = true
        S.dragging.flyStart = input.Position
        S.dragging.flyStartPos = f.Position
        -- feedback visual: acende o handle
        for _, grip in ipairs(dragHandle:GetChildren()) do
            if grip:IsA("Frame") then
                tween(grip, TWEEN_FAST, { BackgroundColor3 = T.accentLt })
            end
        end
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                S.dragging.fly = false
                for _, grip in ipairs(dragHandle:GetChildren()) do
                    if grip:IsA("Frame") then
                        tween(grip, TWEEN_FAST, { BackgroundColor3 = T.borderHi })
                    end
                end
            end
        end)
    end)

    -- ── HEADER (logo dot + título + botões) ──────────────────────
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 32)
    header.Position = UDim2.new(0, 0, 0, FLY_HANDLE_H - 2)
    header.BackgroundTransparency = 1
    header.Active = false   -- não intercepta drag (dragHandle já cobre)
    header.ZIndex = 41
    header.Parent = f

    local dot = mkDot(header, 6, T.accent)
    dot.Position = UDim2.new(0, 12, 0.5, -3)
    dot.ZIndex = 42
    stroke(dot, T.accentLt, 2, 0.5)

    local title = mkLabel(header, "FLY", 24, 0, 40, 32, 11, T.text, true)
    title.ZIndex = 42

    local statusTxt = mkLabel(header, "active", 52, 0, 50, 32, 9, T.accentLt, false)
    statusTxt.ZIndex = 42

    -- botão minimizar
    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 24, 0, 24)
    minBtn.AnchorPoint = Vector2.new(1, 0.5)
    minBtn.Position = UDim2.new(1, -34, 0.5, 0)
    minBtn.BackgroundTransparency = 1
    minBtn.Text = ""
    minBtn.AutoButtonColor = false
    minBtn.Active = true
    minBtn.ZIndex = 42
    minBtn.Parent = header
    corner(minBtn, 6)
    local minIcon = Instance.new("Frame")
    minIcon.Size = UDim2.new(0, 9, 0, 1.5)
    minIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    minIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    minIcon.BackgroundColor3 = T.sub
    minIcon.BorderSizePixel = 0
    minIcon.ZIndex = 43
    minIcon.Parent = minBtn
    corner(minIcon, 1)

    -- botão fechar
    local closeFly = Instance.new("TextButton")
    closeFly.Size = UDim2.new(0, 24, 0, 24)
    closeFly.AnchorPoint = Vector2.new(1, 0.5)
    closeFly.Position = UDim2.new(1, -8, 0.5, 0)
    closeFly.BackgroundTransparency = 1
    closeFly.Text = ""
    closeFly.AutoButtonColor = false
    closeFly.Active = true
    closeFly.ZIndex = 42
    closeFly.Parent = header
    corner(closeFly, 6)
    local closeIcon = Icons.x(closeFly, 9, T.sub)
    closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    closeIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
    closeIcon.ZIndex = 43

    minBtn.MouseEnter:Connect(function()
        tween(minBtn, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
        tween(minIcon, TWEEN_FAST, { BackgroundColor3 = T.accentLt })
    end)
    minBtn.MouseLeave:Connect(function()
        tween(minBtn, TWEEN_FAST, { BackgroundColor3 = T.panel })
        tween(minIcon, TWEEN_FAST, { BackgroundColor3 = T.sub })
    end)
    closeFly.MouseEnter:Connect(function()
        tween(closeFly, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
        for _, ch in ipairs(closeIcon:GetChildren()) do
            if ch:IsA("Frame") then tween(ch, TWEEN_FAST, { BackgroundColor3 = T.err }) end
        end
    end)
    closeFly.MouseLeave:Connect(function()
        tween(closeFly, TWEEN_FAST, { BackgroundColor3 = T.panel })
        for _, ch in ipairs(closeIcon:GetChildren()) do
            if ch:IsA("Frame") then tween(ch, TWEEN_FAST, { BackgroundColor3 = T.sub }) end
        end
    end)

    local headerLine = Instance.new("Frame")
    headerLine.Size = UDim2.new(1, -20, 0, 1)
    headerLine.Position = UDim2.new(0, 10, 0, FLY_HANDLE_H + 30)
    headerLine.BackgroundColor3 = T.borderLo
    headerLine.BorderSizePixel = 0
    headerLine.ZIndex = 41
    headerLine.Parent = f
    gradient(headerLine, T.accentDim, T.borderLo, 0)

    -- ── Row Speed (layout horizontal compacto) ───────────────────
    local speedRow = Instance.new("Frame")
    speedRow.Size = UDim2.new(1, -20, 0, 44)
    speedRow.Position = UDim2.new(0, 10, 0, FLY_HANDLE_H + 36)
    speedRow.BackgroundColor3 = T.surface
    speedRow.BorderSizePixel = 0
    speedRow.ZIndex = 41
    speedRow.Parent = f
    corner(speedRow, 10)
    stroke(speedRow, T.borderLo, 1)

    local speedLbl = mkLabel(speedRow, "speed", 12, 0, 60, 44, 10, T.sub, false)
    speedLbl.ZIndex = 42

    local function mkStepBtn(parent, rightOffset, txt, onClick)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 28, 0, 28)
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, rightOffset, 0.5, 0)
        b.BackgroundColor3 = T.input
        b.Text = ""
        b.AutoButtonColor = false
        b.Active = true
        b.ZIndex = 42
        b.Parent = parent
        corner(b, 7)
        local bs = stroke(b, T.borderLo, 1)
        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.new(1, 0, 1, 0)
        ic.BackgroundTransparency = 1
        ic.Text = txt
        ic.TextColor3 = T.accentLt
        ic.Font = T.fontBold
        ic.TextSize = 15
        ic.ZIndex = 43
        ic.Parent = b
        b.MouseEnter:Connect(function()
            tween(b, TWEEN_FAST, { BackgroundColor3 = T.surface2 })
            tween(bs, TWEEN_FAST, { Color = T.borderHi })
        end)
        b.MouseLeave:Connect(function()
            tween(b, TWEEN_FAST, { BackgroundColor3 = T.input })
            tween(bs, TWEEN_FAST, { Color = T.borderLo })
        end)
        pressScale(b, 2)
        b.MouseButton1Click:Connect(onClick)
        return b
    end

    -- layout: [−] [valor] [+] alinhados à direita
    local plusBtn = mkStepBtn(speedRow, -10, "+", function()
        flyPlusHandler()
        if flySpeedLabel then
            flySpeedLabel.Text = tostring(speeds)
            tween(flySpeedLabel, TWEEN_ELAST, { TextSize = 15 })
            task.delay(0.14, function() tween(flySpeedLabel, TWEEN_FAST, { TextSize = 12 }) end)
        end
    end)

    flySpeedLabel = Instance.new("TextLabel")
    flySpeedLabel.Size = UDim2.new(0, 36, 0, 28)
    flySpeedLabel.AnchorPoint = Vector2.new(1, 0.5)
    flySpeedLabel.Position = UDim2.new(1, -42, 0.5, 0)
    flySpeedLabel.BackgroundColor3 = T.input
    flySpeedLabel.BorderSizePixel = 0
    flySpeedLabel.Text = tostring(speeds)
    flySpeedLabel.TextColor3 = T.text
    flySpeedLabel.Font = T.fontBold
    flySpeedLabel.TextSize = 12
    flySpeedLabel.ZIndex = 42
    flySpeedLabel.Parent = speedRow
    corner(flySpeedLabel, 7)
    stroke(flySpeedLabel, T.borderLo, 1)

    local minusBtn = mkStepBtn(speedRow, -82, "−", function()
        flyMineHandler()
        if flySpeedLabel then
            flySpeedLabel.Text = tostring(speeds)
            tween(flySpeedLabel, TWEEN_ELAST, { TextSize = 15 })
            task.delay(0.14, function() tween(flySpeedLabel, TWEEN_FAST, { TextSize = 12 }) end)
        end
        if speeds == 1 then showToast("speed = 1 (min)", true) end
    end)

    -- ── Row Altitude (horizontal) ────────────────────────────────
    local altRow = Instance.new("Frame")
    altRow.Size = UDim2.new(1, -20, 0, 44)
    altRow.Position = UDim2.new(0, 10, 0, FLY_HANDLE_H + 86)
    altRow.BackgroundColor3 = T.surface
    altRow.BorderSizePixel = 0
    altRow.ZIndex = 41
    altRow.Parent = f
    corner(altRow, 10)
    stroke(altRow, T.borderLo, 1)

    local altLbl = mkLabel(altRow, "altitude", 12, 0, 60, 44, 10, T.sub, false)
    altLbl.ZIndex = 42

    local function mkHoldBtn(rightOffset, txt, holdStart, holdStop)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 46, 0, 28)
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, rightOffset, 0.5, 0)
        b.BackgroundColor3 = T.input
        b.Text = ""
        b.AutoButtonColor = false
        b.Active = true
        b.ZIndex = 42
        b.Parent = altRow
        corner(b, 7)
        local bs = stroke(b, T.borderLo, 1)
        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.new(1, 0, 1, 0)
        ic.BackgroundTransparency = 1
        ic.Text = txt
        ic.TextColor3 = T.accentLt
        ic.Font = T.fontBold
        ic.TextSize = 10
        ic.ZIndex = 43
        ic.Parent = b
        local held = false
        b.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
            if held then return end
            held = true
            tween(b, TWEEN_FAST, { BackgroundColor3 = T.accent })
            tween(bs, TWEEN_FAST, { Color = T.accentDk })
            tween(ic, TWEEN_FAST, { TextColor3 = T.bg })
            holdStart()
        end)
        local function stop()
            if not held then return end
            held = false
            tween(b, TWEEN_FAST, { BackgroundColor3 = T.input })
            tween(bs, TWEEN_FAST, { Color = T.borderLo })
            tween(ic, TWEEN_FAST, { TextColor3 = T.accentLt })
            holdStop()
        end
        b.InputEnded:Connect(stop)
        b.MouseLeave:Connect(stop)
        return b
    end

    mkHoldBtn(-10, "▼", flyDownHoldStart, flyDownHoldStop)
    mkHoldBtn(-60, "▲", flyUpHoldStart,   flyUpHoldStop)

    -- ── Footer ───────────────────────────────────────────────────
    local foot = mkLabel(f, "drag handle · move", 0, 0, FLY_W, 12, 8, T.subDim, false, Enum.TextXAlignment.Center)
    foot.ZIndex = 42
    foot.Position = UDim2.new(0, 0, 1, -14)
    foot.Size = UDim2.new(1, 0, 0, 12)

    -- ── Ações dos botões ─────────────────────────────────────────
    minBtn.MouseButton1Click:Connect(function()
        flyOpenState = false
        flyMinimized = true
        flyUIHidden  = false
        f.Visible = false
        local curPos = f.Position
        if flyMini then
            flyMini.Position = curPos
            flyMini.Visible = true
            flyMini.Size = UDim2.new(0, FLY_MINI_W * 0.9, 0, FLY_MINI_H * 0.9)
            flyMini.BackgroundTransparency = 1
            tween(flyMini, TWEEN_POP, { Size = UDim2.new(0, FLY_MINI_W, 0, FLY_MINI_H), BackgroundTransparency = 0 })
        end
    end)

    closeFly.MouseButton1Click:Connect(function()
        flyOpenState = false
        flyMinimized = false
        flyUIHidden  = true
        f.Visible = false
        if flyMini then flyMini.Visible = false end
        showToast("fly · panel closed (still active)", false)
    end)

    -- ── PÍLULA MINIMIZADA ────────────────────────────────────────
    local mini = Instance.new("Frame")
    mini.Name = "FlyMini"
    mini.Size = UDim2.new(0, FLY_MINI_W, 0, FLY_MINI_H)
    mini.AnchorPoint = Vector2.new(0, 0)
    mini.Position = UDim2.new(0.5, 300, 0.5, -15)
    mini.BackgroundColor3 = T.surface2
    mini.BorderSizePixel = 0
    mini.Visible = false
    mini.Active = true
    mini.ZIndex = 40
    mini.Parent = gui
    corner(mini, FLY_MINI_H / 2)
    stroke(mini, T.accentDk, 1, 0.4)
    gradient(mini, T.panelHi, T.panel, 90)

    local miniDot = mkDot(mini, 5, T.accent)
    miniDot.Position = UDim2.new(0, 9, 0.5, -2.5)
    miniDot.ZIndex = 41
    stroke(miniDot, T.accentLt, 2, 0.5)

    local miniLbl = mkLabel(mini, "FLY", 19, 0, 36, FLY_MINI_H, 9, T.text, true)
    miniLbl.ZIndex = 41

    local miniExpand = Instance.new("TextButton")
    miniExpand.Size = UDim2.new(0, 18, 0, 18)
    miniExpand.AnchorPoint = Vector2.new(1, 0.5)
    miniExpand.Position = UDim2.new(1, -6, 0.5, 0)
    miniExpand.BackgroundColor3 = T.input
    miniExpand.Text = "+"
    miniExpand.TextColor3 = T.accentLt
    miniExpand.Font = T.fontBold
    miniExpand.TextSize = 13
    miniExpand.AutoButtonColor = false
    miniExpand.Active = true
    miniExpand.ZIndex = 42
    miniExpand.Parent = mini
    corner(miniExpand, 5)
    stroke(miniExpand, T.borderLo, 1)

    miniExpand.MouseEnter:Connect(function()
        tween(miniExpand, TWEEN_FAST, { BackgroundColor3 = T.surface3 })
    end)
    miniExpand.MouseLeave:Connect(function()
        tween(miniExpand, TWEEN_FAST, { BackgroundColor3 = T.input })
    end)
    miniExpand.MouseButton1Click:Connect(function()
        if not nowe then return end
        flyMinimized = false
        flyOpenState = true
        flyUIHidden  = false
        mini.Visible = false
        f.Position = mini.Position
        f.Visible = true
        f.Size = UDim2.new(0, FLY_W * 0.9, 0, FLY_H * 0.9)
        f.BackgroundTransparency = 1
        tween(f, TWEEN_POP, { Size = UDim2.new(0, FLY_W, 0, FLY_H), BackgroundTransparency = 0 })
    end)

    -- drag da pílula
    mini.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        if miniExpand.AbsolutePosition and input.Position.X > miniExpand.AbsolutePosition.X then
            return
        end
        S.dragging.flyMini = true
        S.dragging.flyMiniStart = input.Position
        S.dragging.flyMiniStartPos = mini.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then S.dragging.flyMini = false end
        end)
    end)

    flyMini = mini
    return f
end

-- ─── Posicionar / abrir / fechar Fly panel ───────────────────────
local function positionFlyPanel(f)
    local vp = S.vpSize
    if vp.X >= 900 then
        local pw = panel.Size.X.Offset
        local px = panel.Position.X.Offset
        local py = panel.Position.Y.Offset
        local fx = vp.X / 2 + px + pw / 2 + 16
        local fy = vp.Y / 2 + py - FLY_H / 2
        fx = math.clamp(fx, 16, vp.X - FLY_W - 16)
        fy = math.clamp(fy, 16, vp.Y - FLY_H - 16)
        f.Position = UDim2.new(0, fx, 0, fy)
    else
        f.Position = UDim2.new(0.5, -FLY_W / 2, 1, -FLY_H - 100)
    end
end

local function openFlyPanel()
    if not nowe then return end
    local f = buildFlyPanel()
    flyUIHidden = false
    flyMinimized = false
    flyOpenState = true
    if flyMini then flyMini.Visible = false end
    positionFlyPanel(f)
    if flySpeedLabel then flySpeedLabel.Text = tostring(speeds) end
    f.Size = UDim2.new(0, FLY_W * 0.9, 0, FLY_H * 0.9)
    f.BackgroundTransparency = 1
    f.Visible = true
    tween(f, TWEEN_POP, { Size = UDim2.new(0, FLY_W, 0, FLY_H), BackgroundTransparency = 0 })
end

local function closeFlyPanel(hard)
    if flyPanel then flyPanel.Visible = false end
    if flyMini then flyMini.Visible = false end
    flyOpenState = false
    flyMinimized = false
    flyUIHidden  = hard and true or false
end

-- ─── Drag global (Fly + mini) ────────────────────────────────────
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local vp = S.vpSize
    if vp.X <= 0 then return end

    if S.dragging.fly and flyPanel then
        local d = input.Position - S.dragging.flyStart
        local fw = flyPanel.Size.X.Offset
        local fh = flyPanel.Size.Y.Offset
        local baseX = S.dragging.flyStartPos.X.Scale * vp.X + S.dragging.flyStartPos.X.Offset
        local baseY = S.dragging.flyStartPos.Y.Scale * vp.Y + S.dragging.flyStartPos.Y.Offset
        local nx = math.clamp(baseX + d.X, 0, vp.X - fw)
        local ny = math.clamp(baseY + d.Y, 0, vp.Y - fh)
        flyPanel.Position = UDim2.new(0, nx, 0, ny)
    elseif S.dragging.flyMini and flyMini then
        local d = input.Position - S.dragging.flyMiniStart
        local fw = flyMini.Size.X.Offset
        local fh = flyMini.Size.Y.Offset
        local baseX = S.dragging.flyMiniStartPos.X.Scale * vp.X + S.dragging.flyMiniStartPos.X.Offset
        local baseY = S.dragging.flyMiniStartPos.Y.Scale * vp.Y + S.dragging.flyMiniStartPos.Y.Offset
        local nx = math.clamp(baseX + d.X, 0, vp.X - fw)
        local ny = math.clamp(baseY + d.Y, 0, vp.Y - fh)
        flyMini.Position = UDim2.new(0, nx, 0, ny)
    end
end)

-- ─── CharacterAdded reset ────────────────────────────────────────
plr.CharacterAdded:Connect(function(newChar)
    task.wait(0.7)
    if plr.Character then
        local h = plr.Character:FindFirstChildWhichIsA("Humanoid")
        if h then h.PlatformStand = false end
        local an = plr.Character:FindFirstChild("Animate")
        if an then an.Disabled = false end
    end
end)

-- ─── Card Fly na aba Misc ────────────────────────────────────────
local Fly = Tabs.Misc:AddToggle("Fly", {
    Title = "Fly",
    Default = false,
    Description = "free flight · WASD · +panel",
    Icon = Icons.fly,
})

Fly:OnChanged(function()
    if Options.Fly.Value then
        openFlyPanel()
        task.spawn(function()
            flyToggleHandler()
        end)
        showToast("fly · activated")
    else
        task.spawn(function()
            flyToggleHandler()
        end)
        closeFlyPanel(true)
        showToast("fly · deactivated")
    end
end)

-- ─── Reabrir painel Fly pelo card (após fechar com ×) ────────────
local _origRenderTab = renderTab
renderTab = function(tabName)
    _origRenderTab(tabName)
    if tabName ~= "Misc" then return end
    for _, c in ipairs(contentHolder:GetChildren()) do
        if c:IsA("Frame") then
            local lbl = c:FindFirstChildWhichIsA("TextLabel")
            if lbl and lbl.Text == "Fly" then
                local cfgBtn = Instance.new("TextButton")
                cfgBtn.Size = UDim2.new(0, 42, 0, 18)
                cfgBtn.AnchorPoint = Vector2.new(1, 1)
                cfgBtn.Position = UDim2.new(1, -16, 1, -6)
                cfgBtn.BackgroundColor3 = T.input
                cfgBtn.Text = "config"
                cfgBtn.TextColor3 = T.accentLt
                cfgBtn.Font = T.fontBold
                cfgBtn.TextSize = 8
                cfgBtn.AutoButtonColor = false
                cfgBtn.Active = true
                cfgBtn.ZIndex = 17
                cfgBtn.Parent = c
                corner(cfgBtn, 7)
                local cs = stroke(cfgBtn, T.borderLo, 1)
                cfgBtn.MouseEnter:Connect(function()
                    tween(cfgBtn, TWEEN_FAST, { BackgroundColor3 = T.surface3 })
                    tween(cs, TWEEN_FAST, { Color = T.borderHi })
                end)
                cfgBtn.MouseLeave:Connect(function()
                    tween(cfgBtn, TWEEN_FAST, { BackgroundColor3 = T.input })
                    tween(cs, TWEEN_FAST, { Color = T.borderLo })
                end)
                cfgBtn.MouseButton1Click:Connect(function()
                    if Options.Fly and Options.Fly.Value then
                        openFlyPanel()
                    else
                        showToast("enable fly first", true)
                    end
                end)
                break
            end
        end
    end
end
