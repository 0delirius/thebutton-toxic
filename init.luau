--=====================================================================
--  MOON HUB  •  frontend próprio (mobile + PC)
--  Backend preservado: The Button (Bac0nHck) + FlyGuiV3 (XNEOFF)
--=====================================================================
--  Paleta:
--    Base escura azul-noite (contexto: lua, céu noturno, minimalismo)
--    Acento azul-lavanda (contexto: luz da lua, foco, calma)
--    Sucesso verde-menta  •  Perigo coral  •  Texto off-white
--=====================================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local StarterGui       = game:GetService("StarterGui")
local Workspace        = game:GetService("Workspace")

local plr       = Players.LocalPlayer
local PlayerGui = plr:WaitForChild("PlayerGui")

--=====================================================================
--  CONFIG
--=====================================================================
local CONFIG = {
    HubName         = "MOON",
    Version         = "v1.0",
    MusicId         = "rbxassetid://9046862120", -- TROQUE PELA SUA MÚSICA
    MusicVolume     = 0.35,
    LoadingDuration = 4,
    AccentHue       = 0, -- 0 = azul-lavanda padrão
}

--=====================================================================
--  PALETA (contextual)
--=====================================================================
local C = {
    Bg         = Color3.fromRGB(10, 12, 20),   -- céu noturno profundo
    Bg2        = Color3.fromRGB(14, 17, 28),
    Panel      = Color3.fromRGB(18, 22, 36),
    Panel2     = Color3.fromRGB(24, 29, 46),
    Panel3     = Color3.fromRGB(30, 36, 56),
    Stroke     = Color3.fromRGB(46, 54, 82),
    StrokeSoft = Color3.fromRGB(36, 42, 64),
    Text       = Color3.fromRGB(238, 241, 250),
    TextDim    = Color3.fromRGB(138, 148, 176),
    TextMute   = Color3.fromRGB(92, 100, 126),
    Accent     = Color3.fromRGB(124, 158, 255), -- luz da lua
    Accent2    = Color3.fromRGB(180, 202, 255),
    AccentGlow = Color3.fromRGB(96, 128, 224),
    Success    = Color3.fromRGB(126, 224, 170),
    Danger     = Color3.fromRGB(244, 106, 106),
    Warn       = Color3.fromRGB(246, 200, 106),
    Track      = Color3.fromRGB(34, 40, 62),
}

--=====================================================================
--  UTIL
--=====================================================================
local function tw(obj, props, dur, style, dir)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(dur or 0.22, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or C.Stroke
    s.Thickness = thickness or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function pad(parent, t, b, l, r)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingBottom = UDim.new(0, b or t or 0)
    p.PaddingLeft = UDim.new(0, l or t or 0)
    p.PaddingRight = UDim.new(0, r or l or t or 0)
    p.Parent = parent
    return p
end

local function gap(parent, g)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, g or 8)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = parent
    return l
end

local function label(parent, text, size, color, font, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = font or Enum.Font.Gotham
    l.TextSize = size or 14
    l.TextColor3 = color or C.Text
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = parent
    return l
end

--=====================================================================
--  LOADING SCREEN
--=====================================================================
local function createLoadingScreen()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MOON_Loading"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000
    gui.Parent = PlayerGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = C.Bg
    bg.BorderSizePixel = 0
    bg.Parent = gui

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 17, 28)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 10, 18)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 5, 10)),
    })
    grad.Rotation = 135
    grad.Parent = bg

    -- estrelas sutis
    for i = 1, 24 do
        local star = Instance.new("Frame")
        star.Size = UDim2.fromOffset(math.random(1, 2), math.random(1, 2))
        star.Position = UDim2.fromScale(math.random(), math.random())
        star.BackgroundColor3 = Color3.fromRGB(200, 210, 255)
        star.BackgroundTransparency = math.random(40, 85) / 100
        star.BorderSizePixel = 0
        star.Parent = bg
        corner(star, 2)
    end

    local center = Instance.new("Frame")
    center.AnchorPoint = Vector2.new(0.5, 0.5)
    center.Position = UDim2.fromScale(0.5, 0.5)
    center.Size = UDim2.fromOffset(420, 170)
    center.BackgroundTransparency = 1
    center.Parent = bg

    -- lua/logo
    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(1, 0, 0, 78)
    logo.BackgroundTransparency = 1
    logo.Text = CONFIG.HubName
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 72
    logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    logo.TextXAlignment = Enum.TextXAlignment.Center
    logo.Parent = center

    local logoGrad = Instance.new("UIGradient")
    logoGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 180, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 180, 255)),
    })
    logoGrad.Rotation = 90
    logoGrad.Parent = logo

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.new(0, 0, 0, 78)
    sub.Size = UDim2.new(1, 0, 0, 22)
    sub.BackgroundTransparency = 1
    sub.Text = CONFIG.Version .. "   •   carregando"
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 13
    sub.TextColor3 = C.TextDim
    sub.Parent = center

    local barBg = Instance.new("Frame")
    barBg.Position = UDim2.new(0, 50, 0, 126)
    barBg.Size = UDim2.new(1, -100, 0, 6)
    barBg.BackgroundColor3 = C.Panel2
    barBg.BorderSizePixel = 0
    barBg.Parent = center
    corner(barBg, 3)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = C.Accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    corner(barFill, 3)

    local barGrad = Instance.new("UIGradient")
    barGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.AccentGlow),
        ColorSequenceKeypoint.new(1, C.Accent2),
    })
    barGrad.Parent = barFill

    local hint = Instance.new("TextLabel")
    hint.Position = UDim2.new(0, 50, 0, 140)
    hint.Size = UDim2.new(1, -100, 0, 18)
    hint.BackgroundTransparency = 1
    hint.Text = "preparando interface…"
    hint.Font = Enum.Font.Gotham
    hint.TextSize = 11
    hint.TextColor3 = C.TextMute
    hint.Parent = center

    -- música
    local music = Instance.new("Sound")
    music.Name = "MOON_Music"
    music.SoundId = CONFIG.MusicId
    music.Volume = CONFIG.MusicVolume
    music.Looped = true
    music.Parent = gui
    pcall(function() music:Play() end)

    -- barra animada
    tw(barFill, {Size = UDim2.new(1, 0, 1, 0)}, CONFIG.LoadingDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    -- fade out
    task.delay(CONFIG.LoadingDuration + 0.2, function()
        local targets = {bg, center, logo, sub, barBg, barFill, hint}
        for _, o in ipairs(targets) do
            if o:IsA("TextLabel") then
                tw(o, {TextTransparency = 1}, 0.55)
            else
                tw(o, {BackgroundTransparency = 1}, 0.55)
            end
        end
        task.wait(0.65)
        pcall(function() music:Stop() end)
        gui:Destroy()
    end)

    return gui, music
end

--=====================================================================
--  COMPONENTES DE UI
--=====================================================================
local Components = {}

-- Toggle
function Components.Toggle(parent, labelText, default, callback)
    local state = default or false

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundColor3 = C.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)
    stroke(row, C.StrokeSoft, 1, 0.2)

    local lbl = label(row, labelText, 14, C.Text, Enum.Font.Gotham)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.fromOffset(14, 0)

    local sw = Instance.new("TextButton")
    sw.AnchorPoint = Vector2.new(1, 0.5)
    sw.Position = UDim2.new(1, -14, 0.5, 0)
    sw.Size = UDim2.fromOffset(46, 24)
    sw.BackgroundColor3 = C.Track
    sw.BorderSizePixel = 0
    sw.Text = ""
    sw.AutoButtonColor = false
    sw.Parent = row
    corner(sw, 12)
    stroke(sw, C.Stroke, 1, 0.4)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.Position = UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(206, 212, 230)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    corner(knob, 9)

    local function apply(v, silent)
        state = v
        if v then
            tw(sw, {BackgroundColor3 = C.Accent}, 0.16)
            tw(knob, {Position = UDim2.new(1, -21, 0.5, -9), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.16)
        else
            tw(sw, {BackgroundColor3 = C.Track}, 0.16)
            tw(knob, {Position = UDim2.new(0, 3, 0.5, -9), BackgroundColor3 = Color3.fromRGB(206, 212, 230)}, 0.16)
        end
        if not silent and callback then
            local ok, err = pcall(callback, v)
            if not ok then warn("[MOON] Toggle callback error:", err) end
        end
    end

    sw.MouseButton1Click:Connect(function()
        apply(not state)
    end)
    apply(state, true)

    return {
        Frame  = row,
        Set    = function(_, v) apply(v, true) end,
        Value  = function() return state end,
    }
end

-- Button
function Components.Button(parent, title, description, callback, opts)
    opts = opts or {}
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, description and 54 or 40)
    btn.BackgroundColor3 = opts.Color or C.Panel
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    corner(btn, 8)
    stroke(btn, C.StrokeSoft, 1, 0.2)

    local t = label(btn, title, 14, C.Text, Enum.Font.GothamMedium)
    t.Position = UDim2.fromOffset(14, description and 7 or 0)
    t.Size = UDim2.new(1, -28, 0, description and 20 or 40)

    if description and description ~= "" then
        local d = label(btn, description, 11, C.TextDim, Enum.Font.Gotham)
        d.Position = UDim2.fromOffset(14, 27)
        d.Size = UDim2.new(1, -28, 0, 18)
    end

    btn.MouseEnter:Connect(function()
        tw(btn, {BackgroundColor3 = C.Panel3}, 0.14)
    end)
    btn.MouseLeave:Connect(function()
        tw(btn, {BackgroundColor3 = opts.Color or C.Panel}, 0.14)
    end)
    btn.MouseButton1Click:Connect(function()
        tw(btn, {BackgroundColor3 = C.Accent}, 0.08)
        task.delay(0.08, function()
            tw(btn, {BackgroundColor3 = opts.Color or C.Panel}, 0.2)
        end)
        if callback then
            local ok, err = pcall(callback)
            if not ok then warn("[MOON] Button error:", err) end
        end
    end)

    return btn
end

-- Slider
function Components.Slider(parent, labelText, min, max, default, callback)
    local value = default or min

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 54)
    row.BackgroundColor3 = C.Panel
    row.BorderSizePixel = 0
    row.Parent = parent
    corner(row, 8)
    stroke(row, C.StrokeSoft, 1, 0.2)

    local lbl = label(row, labelText, 13, C.Text, Enum.Font.Gotham)
    lbl.Position = UDim2.fromOffset(14, 6)
    lbl.Size = UDim2.new(1, -80, 0, 18)

    local val = label(row, tostring(value), 13, C.Accent2, Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
    val.Position = UDim2.new(1, -70, 6, 0)
    val.Size = UDim2.fromOffset(56, 18)

    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 14, 0, 32)
    track.Size = UDim2.new(1, -28, 0, 6)
    track.BackgroundColor3 = C.Track
    track.BorderSizePixel = 0
    track.Parent = row
    corner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = C.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = track
    corner(knob, 7)

    local function setValue(v, silent)
        v = math.clamp(v, min, max)
        value = v
        local p = (v - min) / (max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        val.Text = string.format("%.2f", v)
        if not silent and callback then
            local ok, err = pcall(callback, v)
            if not ok then warn("[MOON] Slider error:", err) end
        end
    end

    local dragging = false
    local function updateFromX(x)
        local ax = track.AbsolutePosition.X
        local aw = track.AbsoluteSize.X
        local p = math.clamp((x - ax) / aw, 0, 1)
        setValue(min + (max - min) * p)
    end

    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    setValue(value, true)

    return {
        Frame = row,
        Set   = function(_, v) setValue(v, true) end,
        Value = function() return value end,
    }
end

-- Section
function Components.Section(parent, title)
    local s = Instance.new("Frame")
    s.Size = UDim2.new(1, 0, 0, 26)
    s.BackgroundTransparency = 1
    s.Parent = parent

    local t = label(s, title:upper(), 11, C.TextMute, Enum.Font.GothamBold)
    t.Size = UDim2.new(1, 0, 1, 0)
    t.TextXAlignment = Enum.TextXAlignment.Left
    return s
end

--=====================================================================
--  WINDOW
--=====================================================================
local function createWindow()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MOON_Hub"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 100
    gui.Parent = PlayerGui

    -- sombra externa
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.Position = UDim2.fromScale(0.5, 0.5)
    shadow.Size = UDim2.new(1, 0, 1, 0)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://6014261993"
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.5
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(49, 49, 450, 450)
    shadow.ZIndex = 0
    shadow.Parent = gui

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.AnchorPoint = Vector2.new(0.5, 0.5)
    root.Position = UDim2.fromScale(0.5, 0.5)
    root.Size = UDim2.fromOffset(820, 520)
    root.BackgroundColor3 = C.Bg
    root.BorderSizePixel = 0
    root.Parent = gui
    corner(root, 14)
    stroke(root, C.Stroke, 1, 0.3)

    shadow.Size = UDim2.new(0, 820, 0, 520)
    shadow.Position = root.Position

    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = root

    -- HEADER
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 54)
    header.BackgroundTransparency = 1
    header.Parent = root

    local logo = label(header, CONFIG.HubName, 22, C.Text, Enum.Font.GothamBlack)
    logo.Position = UDim2.fromOffset(20, 0)
    logo.Size = UDim2.fromOffset(110, 54)

    local ver = label(header, CONFIG.Version, 10, C.TextMute, Enum.Font.Gotham)
    ver.Position = UDim2.fromOffset(88, 0)
    ver.Size = UDim2.fromOffset(60, 54)

    -- botões do header
    local function headerBtn(text, xOff, color)
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, xOff, 0.5, 0)
        b.Size = UDim2.fromOffset(34, 34)
        b.BackgroundColor3 = C.Panel2
        b.BorderSizePixel = 0
        b.Text = text
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.TextColor3 = color or C.TextDim
        b.AutoButtonColor = false
        b.Parent = header
        corner(b, 8)
        b.MouseEnter:Connect(function()
            tw(b, {BackgroundColor3 = color or C.Panel3}, 0.14)
            tw(b, {TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.14)
        end)
        b.MouseLeave:Connect(function()
            tw(b, {BackgroundColor3 = C.Panel2}, 0.14)
            tw(b, {TextColor3 = color or C.TextDim}, 0.14)
        end)
        return b
    end

    local closeBtn = headerBtn("×", -14, C.Danger)
    local minBtn   = headerBtn("–", -52, C.TextDim)

    -- SIDEBAR
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Position = UDim2.new(0, 0, 0, 54)
    sidebar.Size = UDim2.new(0, 180, 1, -54)
    sidebar.BackgroundColor3 = C.Panel
    sidebar.BorderSizePixel = 0
    sidebar.Parent = root
    corner(sidebar, 0)

    local sbStroke = Instance.new("Frame")
    sbStroke.Position = UDim2.new(1, -1, 0, 0)
    sbStroke.Size = UDim2.new(0, 1, 1, 0)
    sbStroke.BackgroundColor3 = C.StrokeSoft
    sbStroke.BorderSizePixel = 0
    sbStroke.Parent = sidebar

    local sbPad = pad(sidebar, 12, 12, 12, 12)
    local sbGap = gap(sidebar, 4)
    sbGap.Parent = sidebar

    -- CONTENT
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Position = UDim2.new(0, 180, 0, 54)
    content.Size = UDim2.new(1, -180, 1, -54)
    content.BackgroundTransparency = 1
    content.Parent = root

    local contentPad = Instance.new("Frame")
    contentPad.Size = UDim2.new(1, -28, 1, -28)
    contentPad.Position = UDim2.fromOffset(14, 14)
    contentPad.BackgroundTransparency = 1
    contentPad.Parent = content

    -- páginas e tabs
    local pages = {}
    local tabs = {}
    local activeTab = nil
    local activePage = nil

    local function selectTab(name)
        if activeTab == name then return end
        for n, b in pairs(tabs) do
            if n == name then
                tw(b, {BackgroundColor3 = C.Accent}, 0.16)
                tw(b, {TextColor3 = Color3.fromRGB(10, 12, 20)}, 0.16)
            else
                tw(b, {BackgroundColor3 = C.Panel2}, 0.16)
                tw(b, {TextColor3 = C.TextDim}, 0.16)
            end
        end
        if activePage then activePage.Visible = false end
        activeTab = name
        activePage = pages[name]
        if activePage then activePage.Visible = true end
    end

    local function addTab(name, icon)
        local page = Instance.new("Frame")
        page.Name = name
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = contentPad

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 4
        scroll.ScrollBarImageColor3 = C.Stroke
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.ScrollBarImageTransparency = 0.2
        scroll.Parent = page

        gap(scroll, 8)
        pad(scroll, 2, 2, 2, 8)

        pages[name] = page

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 38)
        btn.BackgroundColor3 = C.Panel2
        btn.BorderSizePixel = 0
        btn.Text = "  " .. icon .. "   " .. name
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        btn.TextColor3 = C.TextDim
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.AutoButtonColor = false
        btn.Parent = sidebar
        corner(btn, 8)

        btn.MouseButton1Click:Connect(function() selectTab(name) end)
        tabs[name] = btn

        return scroll
    end

    -- minimizador
    local mini = Instance.new("TextButton")
    mini.Name = "MOON_Minimizer"
    mini.AnchorPoint = Vector2.new(1, 0)
    mini.Position = UDim2.new(1, -20, 0, 20)
    mini.Size = UDim2.fromOffset(56, 56)
    mini.BackgroundColor3 = C.Panel
    mini.BorderSizePixel = 0
    mini.Text = "M"
    mini.Font = Enum.Font.GothamBlack
    mini.TextSize = 22
    mini.TextColor3 = C.Accent
    mini.Visible = false
    mini.Parent = gui
    corner(mini, 28)
    stroke(mini, C.Accent, 1.5, 0.2)

    local function setMinimized(m)
        root.Visible = not m
        shadow.Visible = not m
        mini.Visible = m
    end

    closeBtn.MouseButton1Click:Connect(function()
        tw(root, {BackgroundTransparency = 1}, 0.2)
        tw(shadow, {ImageTransparency = 1}, 0.2)
        task.wait(0.25)
        gui:Destroy()
    end)
    minBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
    mini.MouseButton1Click:Connect(function() setMinimized(false) end)

    -- drag minimizador
    local draggingMini, dragStart, startPos
    mini.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingMini = true
            dragStart = inp.Position
            startPos = mini.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if draggingMini and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            mini.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingMini = false
        end
    end)

    -- drag janela
    local draggingWin, dragStart2, startPos2
    header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingWin = true
            dragStart2 = inp.Position
            startPos2 = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if draggingWin and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart2
            root.Position = UDim2.new(startPos2.X.Scale, startPos2.X.Offset + d.X, startPos2.Y.Scale, startPos2.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingWin = false
        end
    end)

    -- responsivo
    local function updateScale()
        local vp = Workspace.CurrentCamera.ViewportSize
        local s = math.clamp(math.min(vp.X / 980, vp.Y / 660), 0.6, 1.2)
        scale.Scale = s
    end
    updateScale()
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

    -- fade in
    root.BackgroundTransparency = 1
    tw(root, {BackgroundTransparency = 0}, 0.35)

    return {
        Gui       = gui,
        Root      = root,
        Shadow    = shadow,
        AddTab    = addTab,
        SelectTab = selectTab,
        Tabs      = tabs,
        Pages     = pages,
        Colors    = C,
        Components = Components,
    }
end

--=====================================================================
--  BACKEND — THE BUTTON (preservado)
--=====================================================================
local char = plr.Character or plr.CharacterAdded:Wait()
local hum  = char and char:FindFirstChildWhichIsA("Humanoid")

-- atualiza char/hum em respawn
plr.CharacterAdded:Connect(function(c)
    char = c
    task.wait(0.1)
    hum = c:FindFirstChildWhichIsA("Humanoid")
end)

local lastPos

local function clearESP()
    for _, item in pairs(Workspace:GetDescendants()) do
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
            text.TextColor3 = Color3.fromRGB(255, 0, 0)
            text.TextStrokeTransparency = 0
            text.Text = obj.Name .. " : " .. tostring(toolType)
            text.Parent = bgui

            local highlight = Instance.new("Highlight")
            highlight.Name = "ToolHighlight"
            highlight.FillColor = Color3.fromRGB(255, 0, 0)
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
    if not folder and player.Character then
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
        text.TextColor3 = Color3.fromRGB(0, 255, 0)
        text.TextStrokeTransparency = 0
        text.Text = player.Name .. " : " .. tostring(math.floor(player.Character:FindFirstChildWhichIsA("Humanoid").Health))
        text.Parent = bgui

        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHighlight"
        highlight.FillColor = Color3.fromRGB(0, 255, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 1
        highlight.Parent = folder
        highlight.Adornee = player.Character
    end
end

local function clearPlayerESP()
    for _, esp in pairs(Workspace:GetDescendants()) do
        if esp.Name == "PlayerESP_Folder" then esp:Destroy() end
    end
end

local function getItems()
    local c = plr.Character or plr.CharacterAdded:Wait()
    local h = c:FindFirstChildWhichIsA("Humanoid")
    if not h or not h.RootPart then return end
    lastPos = h.RootPart.CFrame
    for _, item in pairs(Workspace:GetChildren()) do
        if item:GetAttribute("ToolType") then
            for _, trigger in pairs(item:GetDescendants()) do
                if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                    h.RootPart.CFrame = trigger.Parent.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.5)
                    fireproximityprompt(trigger, trigger.MaxActivationDistance)
                    task.wait(0.5)
                end
            end
        end
    end
    if lastPos then h.RootPart.CFrame = lastPos end
end

-- estado dos recursos
local state = {
    speedBoost   = false,
    noclip       = false,
    rmvFall      = false,
    itemAura     = false,
    instantItem  = false,
    itemESP      = false,
    playerESP    = false,
    rmvHitCool   = false,
    infJump      = false,
    fly          = false,
    flySpeed     = 1,
}

-- conexões ativas
local conns = {
    tpwalk      = nil,
    noclip      = nil,
    infJump     = nil,
    playerESPUp = nil,
    hitCool     = nil,
    itemAura    = nil,
    instantItem = nil,
    flyLoops    = {},
}

--=====================================================================
--  BACKEND — FLY (FlyGuiV3 preservado + fix do ctrl)
--=====================================================================
local flyState = {
    nowe   = false,
    tpwalking = false,
    ctrl   = {f=0,b=0,l=0,r=0},
    lastctrl = {f=0,b=0,l=0,r=0},
    speed  = 0,
    maxspeed = 50,
    bg     = nil,
    bv     = nil,
    connections = {},
}

-- corrige o bug original: ctrl nunca era atualizado
local function setupFlyControls()
    for _, c in ipairs(flyState.connections) do c:Disconnect() end
    flyState.connections = {}

    local function setDir(dir, val)
        flyState.ctrl[dir] = val
    end

    table.insert(flyState.connections, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.W then setDir("f", 1)
        elseif inp.KeyCode == Enum.KeyCode.S then setDir("b", 1)
        elseif inp.KeyCode == Enum.KeyCode.A then setDir("l", 1)
        elseif inp.KeyCode == Enum.KeyCode.D then setDir("r", 1)
        elseif inp.KeyCode == Enum.KeyCode.Space then setDir("f", 1)
        end
    end))
    table.insert(flyState.connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.W then setDir("f", 0)
        elseif inp.KeyCode == Enum.KeyCode.S then setDir("b", 0)
        elseif inp.KeyCode == Enum.KeyCode.A then setDir("l", 0)
        elseif inp.KeyCode == Enum.KeyCode.D then setDir("r", 0)
        elseif inp.KeyCode == Enum.KeyCode.Space then setDir("f", 0)
        end
    end))
end

local function stopFly()
    flyState.nowe = false
    flyState.tpwalking = false

    for _, c in ipairs(flyState.connections) do c:Disconnect() end
    flyState.connections = {}

    for _, t in ipairs(conns.flyLoops) do
        if t.Disconnect then pcall(function() t:Disconnect() end) end
    end
    conns.flyLoops = {}

    pcall(function()
        local c = plr.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then
            for _, st in ipairs({
                Enum.HumanoidStateType.Climbing,
                Enum.HumanoidStateType.FallingDown,
                Enum.HumanoidStateType.Flying,
                Enum.HumanoidStateType.Freefall,
                Enum.HumanoidStateType.GettingUp,
                Enum.HumanoidStateType.Jumping,
                Enum.HumanoidStateType.Landed,
                Enum.HumanoidStateType.Physics,
                Enum.HumanoidStateType.PlatformStanding,
                Enum.HumanoidStateType.Ragdoll,
                Enum.HumanoidStateType.Running,
                Enum.HumanoidStateType.RunningNoPhysics,
                Enum.HumanoidStateType.Seated,
                Enum.HumanoidStateType.StrafingNoPhysics,
                Enum.HumanoidStateType.Swimming,
            }) do
                h:SetStateEnabled(st, true)
            end
            h:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
            h.PlatformStand = false
        end
        if c and c:FindFirstChild("Animate") then
            c.Animate.Disabled = false
        end
    end)

    if flyState.bg then flyState.bg:Destroy() flyState.bg = nil end
    if flyState.bv then flyState.bv:Destroy() flyState.bv = nil end
end

local function startFly()
    local c = plr.Character
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return end

    flyState.nowe = true
    flyState.speed = 0
    flyState.ctrl = {f=0,b=0,l=0,r=0}
    flyState.lastctrl = {f=0,b=0,l=0,r=0}

    -- tpwalk
    flyState.tpwalking = true
    for i = 1, state.flySpeed do
        task.spawn(function()
            local hb = RunService.Heartbeat
            local cc = plr.Character or plr.CharacterAdded:Wait()
            local hh = cc and cc:FindFirstChildWhichIsA("Humanoid")
            while flyState.tpwalking and hh and hh.Parent do
                hb:Wait()
                if hh.MoveDirection.Magnitude > 0 then
                    cc:TranslateBy(hh.MoveDirection)
                end
            end
        end)
    end

    if c:FindFirstChild("Animate") then
        c.Animate.Disabled = true
    end

    for _, v in ipairs(h:GetPlayingAnimationTracks()) do
        pcall(function() v:AdjustSpeed(0) end)
    end

    -- desabilita estados
    for _, st in ipairs({
        Enum.HumanoidStateType.Climbing,
        Enum.HumanoidStateType.FallingDown,
        Enum.HumanoidStateType.Flying,
        Enum.HumanoidStateType.Freefall,
        Enum.HumanoidStateType.GettingUp,
        Enum.HumanoidStateType.Jumping,
        Enum.HumanoidStateType.Landed,
        Enum.HumanoidStateType.Physics,
        Enum.HumanoidStateType.PlatformStanding,
        Enum.HumanoidStateType.Ragdoll,
        Enum.HumanoidStateType.Running,
        Enum.HumanoidStateType.RunningNoPhysics,
        Enum.HumanoidStateType.Seated,
        Enum.HumanoidStateType.StrafingNoPhysics,
        Enum.HumanoidStateType.Swimming,
    }) do
        h:SetStateEnabled(st, false)
    end
    h:ChangeState(Enum.HumanoidStateType.Swimming)

    setupFlyControls()

    local isR6 = h.RigType == Enum.HumanoidRigType.R6
    local bodyPart = isR6 and c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
    if not bodyPart then return end

    local bg = Instance.new("BodyGyro")
    bg.P = 9e4
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.CFrame = bodyPart.CFrame
    bg.Parent = bodyPart
    flyState.bg = bg

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(0, 0.1, 0)
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Parent = bodyPart
    flyState.bv = bv

    h.PlatformStand = true

    task.spawn(function()
        while flyState.nowe do
            RunService.RenderStepped:Wait()
            local cc = plr.Character
            if not cc or not cc:FindFirstChildOfClass("Humanoid") then break end

            local ctrl = flyState.ctrl
            local maxspeed = flyState.maxspeed
            local speed = flyState.speed

            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = speed + 0.5 + (speed / maxspeed)
                if speed > maxspeed then speed = maxspeed end
            elseif speed ~= 0 then
                speed = speed - 1
                if speed < 0 then speed = 0 end
            end
            flyState.speed = speed

            local cam = Workspace.CurrentCamera
            if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
                bv.Velocity = ((cam.CFrame.LookVector * (ctrl.f + ctrl.b))
                    + ((cam.CFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0).p) - cam.CFrame.p)) * speed
                flyState.lastctrl = {f=ctrl.f,b=ctrl.b,l=ctrl.l,r=ctrl.r}
            elseif speed ~= 0 then
                local lc = flyState.lastctrl
                bv.Velocity = ((cam.CFrame.LookVector * (lc.f + lc.b))
                    + ((cam.CFrame * CFrame.new(lc.l + lc.r, (lc.f + lc.b) * 0.2, 0).p) - cam.CFrame.p)) * speed
            else
                bv.Velocity = Vector3.new(0, 0, 0)
            end

            bg.CFrame = cam.CFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / maxspeed), 0, 0)
        end
    end)
end

--=====================================================================
--  BACKEND — LIGAÇÕES (toggles → lógica)
--=====================================================================
local function setSpeedBoost(v)
    state.speedBoost = v
    if v then
        if conns.tpwalk then conns.tpwalk:Disconnect() end
        conns.tpwalk = RunService.Heartbeat:Connect(function(delta)
            local cc = plr.Character or plr.CharacterAdded:Wait()
            local hh = cc and cc:FindFirstChildWhichIsA("Humanoid")
            if not (cc and hh and hh.Parent) then
                conns.tpwalk:Disconnect()
                return
            end
            if hh.MoveDirection.Magnitude > 0 then
                cc:TranslateBy(hh.MoveDirection * 2.3 * delta * 10)
            end
        end)
    else
        if conns.tpwalk then conns.tpwalk:Disconnect() conns.tpwalk = nil end
    end
end

local function setNoclip(v)
    state.noclip = v
    if v then
        if conns.noclip then conns.noclip:Disconnect() end
        conns.noclip = RunService.Stepped:Connect(function()
            local cc = plr.Character
            if cc then
                for _, ch in ipairs(cc:GetDescendants()) do
                    if ch:IsA("BasePart") and ch.CanCollide then
                        ch.CanCollide = false
                    end
                end
            end
        end)
    else
        if conns.noclip then conns.noclip:Disconnect() conns.noclip = nil end
    end
end

local function setRmvFall(v)
    state.rmvFall = v
    local c = plr.Character
    local fd = c and c:FindFirstChild("FallDamage")
    if fd then fd.Enabled = not v end
end

local function setRmvHitCool(v)
    state.rmvHitCool = v
    if v then
        if conns.hitCool then conns.hitCool:Disconnect() end
        conns.hitCool = (hum or char:FindFirstChildWhichIsA("Humanoid")):GetAttributeChangedSignal("HitCooldown"):Connect(function()
            if state.rmvHitCool then
                (char:FindFirstChildWhichIsA("Humanoid")):SetAttribute("HitCooldown", false)
            end
        end)
    else
        if conns.hitCool then conns.hitCool:Disconnect() conns.hitCool = nil end
    end
end

local function setInfJump(v)
    state.infJump = v
    if v then
        if conns.infJump then conns.infJump:Disconnect() end
        conns.infJump = UserInputService.JumpRequest:Connect(function()
            local cc = plr.Character
            local hh = cc and cc:FindFirstChildWhichIsA("Humanoid")
            if hh then
                hh:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if conns.infJump then conns.infJump:Disconnect() conns.infJump = nil end
    end
end

local function setItemAura(v)
    state.itemAura = v
    if v then
        task.spawn(function()
            while state.itemAura do
                for _, item in pairs(Workspace:GetChildren()) do
                    if item:GetAttribute("ToolType") then
                        for _, trigger in pairs(item:GetDescendants()) do
                            if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                                pcall(function()
                                    fireproximityprompt(trigger, trigger.MaxActivationDistance)
                                end)
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
    end
end

local function setInstantItem(v)
    state.instantItem = v
    if v then
        task.spawn(function()
            while state.instantItem do
                pcall(getItems)
                task.wait(1)
            end
        end)
    end
end

local function setItemESP(v)
    state.itemESP = v
    if v then
        for _, item in pairs(Workspace:GetChildren()) do
            pcall(createESP, item)
        end
    else
        clearESP()
    end
end

local function setPlayerESP(v)
    state.playerESP = v
    if v then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= plr and player.Character and player.Character:FindFirstChildWhichIsA("Humanoid") then
                pcall(createPlayerESP, player)
            end
        end
        if not conns.playerESPUp then
            conns.playerESPUp = RunService.Heartbeat:Connect(function()
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= plr and player.Character then
                        local folder = player.Character:FindFirstChild("PlayerESP_Folder")
                        if folder then
                            local bgui = folder:FindFirstChild("NameESP")
                            if bgui then
                                local text = bgui:FindFirstChild("TextLabel")
                                if text then
                                    local hh = player.Character:FindFirstChildWhichIsA("Humanoid")
                                    if hh then
                                        text.Text = player.Name .. " : " .. tostring(math.floor(hh.Health))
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
        if conns.playerESPUp then conns.playerESPUp:Disconnect() conns.playerESPUp = nil end
    end
end

local function setFly(v)
    state.fly = v
    if v then
        pcall(startFly)
    else
        pcall(stopFly)
    end
end

--=====================================================================
--  BOOT
--=====================================================================
createLoadingScreen()
task.wait(CONFIG.LoadingDuration + 1)

local Win = createWindow()
local Com = Win.Components

local TabMain  = Win.AddTab("Main",  "◆")
local TabFly   = Win.AddTab("Fly",   "✦")
local TabESP   = Win.AddTab("ESP",   "◈")
local TabItems = Win.AddTab("Items", "▣")
local TabMisc  = Win.AddTab("Misc",  "✧")
Win.SelectTab("Main")

--==============================================================
--  ABA MAIN
--==============================================================
Com.Section(TabMain, "Movimento")
Com.Toggle(TabMain, "Speed Boost", false, setSpeedBoost)
Com.Toggle(TabMain, "Noclip",      false, setNoclip)
Com.Toggle(TabMain, "Inf Jump",    false, setInfJump)
Com.Slider(TabMain, "Fly Speed", 1, 10, 1, function(v)
    state.flySpeed = v
    if state.fly then
        pcall(stopFly)
        pcall(startFly)
    end
end)

Com.Section(TabMain, "Utilidades")
Com.Button(TabMain, "FullBright", "Ajusta iluminação do mapa", function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end)
Com.Button(TabMain, "Safe Zone", "Teleporta para área segura e volta", function()
    local cc = plr.Character
    local rp = cc and cc:FindFirstChild("HumanoidRootPart")
    if not rp then return end
    local sz = Workspace:FindFirstChild("SafeZone")
    if not sz then
        sz = Instance.new("Part")
        sz.Name = "SafeZone"
        sz.Size = Vector3.new(50, 1, 50)
        sz.Transparency = 0.5
        sz.Color = Color3.fromRGB(0, 255, 0)
        sz.Anchored = true
        sz.CanCollide = true
        sz.Position = Vector3.new(0, 500, 0)
        sz.Parent = Workspace
    end
    if not getgenv().moon_zone then
        lastPos = rp.CFrame
        rp.CFrame = sz.CFrame + Vector3.new(0, 5, 0)
        getgenv().moon_zone = true
    else
        if lastPos then rp.CFrame = lastPos end
        getgenv().moon_zone = false
    end
end)
Com.Button(TabMain, "Visible Landmines", "Revela minas no campo", function()
    local mf = Workspace:FindFirstChild("Minefield")
    if mf then
        for _, part in ipairs(mf:GetChildren()) do
            if part.Name == "Landmine" then
                part.Transparency = 0
            end
        end
    end
end)

--==============================================================
--  ABA FLY
--==============================================================
Com.Section(TabFly, "Voo")
Com.Toggle(TabFly, "Fly", false, setFly)
Com.Button(TabFly, "Subir", "Segure para subir", function()
    -- UP button original: move CFrame * CFrame.new(0,1,0) enquanto pressionado
    -- implementado via toque: sobe 1 stud por frame por 0.6s (equivalente prático)
    local cc = plr.Character
    local rp = cc and cc:FindFirstChild("HumanoidRootPart")
    if rp then rp.CFrame = rp.CFrame * CFrame.new(0, 1, 0) end
end)
Com.Button(TabFly, "Descer", "Segure para descer", function()
    local cc = plr.Character
    local rp = cc and cc:FindFirstChild("HumanoidRootPart")
    if rp then rp.CFrame = rp.CFrame * CFrame.new(0, -1, 0) end
end)

--==============================================================
--  ABA ESP
--==============================================================
Com.Section(TabESP, "ESP")
Com.Toggle(TabESP, "Items ESP",   false, setItemESP)
Com.Toggle(TabESP, "Players ESP", false, setPlayerESP)

--==============================================================
--  ABA ITEMS
--==============================================================
Com.Section(TabItems, "Coleta")
Com.Toggle(TabItems, "Item Aura",       false, setItemAura)
Com.Toggle(TabItems, "Instant Collect", false, setInstantItem)
Com.Button(TabItems, "Collect All Items", "Teleporta até cada item e coleta", function()
    pcall(getItems)
end)

--==============================================================
--  ABA MISC
--==============================================================
Com.Section(TabMisc, "Status")
Com.Button(TabMisc, "Inf Stamina", "Define stamina como infinita", function()
    local h = plr.Character and plr.Character:FindFirstChildWhichIsA("Humanoid")
    if h then
        h:SetAttribute("MaxStamina", math.huge)
        h:SetAttribute("Stamina", math.huge)
    end
end)
Com.Button(TabMisc, "Inf Inventory Size", "Define tamanho do inventário como infinito", function()
    local h = plr.Character and plr.Character:FindFirstChildWhichIsA("Humanoid")
    if h then
        h:SetAttribute("InventorySize", math.huge)
    end
end)

Com.Section(TabMisc, "Combate")
Com.Toggle(TabMisc, "Remove Hit Cooldown", false, setRmvHitCool)
Com.Toggle(TabMisc, "Remove FallDamage",   false, setRmvFall)

--==============================================================
--  WORKSPACE LISTENER (novos itens → ESP)
--==============================================================
Workspace.ChildAdded:Connect(function(obj)
    if state.itemESP then
        pcall(createESP, obj)
    end
end)

--==============================================================
--  NOTIFICAÇÃO INICIAL
--==============================================================
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "MOON " .. CONFIG.Version,
        Text  = "Hub carregado com sucesso.",
        Duration = 4,
    })
end)
