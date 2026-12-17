--=====================================================================
--  MOON HUB  •  Frontend exclusivo + Backend literal dos scripts
--  Backend: The Button (Bac0nHck) + FlyGuiV3 (XNEOFF) — sem reescrita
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
    Nome         = "MOON",
    Versao       = "v2.1",
    MusicaId     = "rbxassetid://9046862120", -- TROQUE PELA SUA MÚSICA
    VolumeMusica = 0.35,
    DuracaoLoad  = 4,
}

--=====================================================================
--  PALETA LUNAR
--=====================================================================
local C = {
    Fundo       = Color3.fromRGB(6, 8, 15),
    Fundo2      = Color3.fromRGB(10, 13, 22),
    Painel      = Color3.fromRGB(14, 18, 31),
    Painel2     = Color3.fromRGB(20, 25, 42),
    Painel3     = Color3.fromRGB(27, 33, 55),
    Borda       = Color3.fromRGB(42, 50, 76),
    BordaSuave  = Color3.fromRGB(31, 37, 57),
    Texto       = Color3.fromRGB(238, 241, 250),
    TextoDim    = Color3.fromRGB(136, 146, 174),
    TextoMudo   = Color3.fromRGB(84, 92, 118),
    Luar        = Color3.fromRGB(126, 160, 255),
    LuarClaro   = Color3.fromRGB(180, 202, 255),
    LuarBrilho  = Color3.fromRGB(96, 128, 224),
    Prata       = Color3.fromRGB(220, 226, 240),
    Sucesso     = Color3.fromRGB(126, 224, 170),
    Perigo      = Color3.fromRGB(244, 106, 106),
    Trilho      = Color3.fromRGB(28, 34, 54),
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

local function twLoop(obj, props, dur, style, dir)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(dur or 1, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut, -1, true),
        props
    )
    t:Play()
    return t
end

local function canto(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function borda(p, cor, esp, trans)
    local s = Instance.new("UIStroke")
    s.Color = cor or C.Borda
    s.Thickness = esp or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

local function texto(p, txt, tam, cor, fonte, alin)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = txt
    l.Font = fonte or Enum.Font.Gotham
    l.TextSize = tam or 14
    l.TextColor3 = cor or C.Texto
    l.TextXAlignment = alin or Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = p
    return l
end

--=====================================================================
--  ESTRELAS
--=====================================================================
local function criarEstrelas(parent, quantidade, opacidadeMax)
    for _ = 1, quantidade do
        local e = Instance.new("Frame")
        e.Size = UDim2.fromOffset(math.random(1, 2), math.random(1, 2))
        e.Position = UDim2.fromScale(math.random(), math.random())
        e.BackgroundColor3 = Color3.fromRGB(200, 212, 255)
        local baseTrans = math.random(50, 85) / 100
        e.BackgroundTransparency = baseTrans
        e.BorderSizePixel = 0
        e.ZIndex = 1
        e.Parent = parent
        canto(e, 2)
        task.delay(math.random() * 2, function()
            twLoop(e, {BackgroundTransparency = math.clamp(baseTrans - (opacidadeMax or 0.25), 0, 1)}, math.random(15, 30) / 10)
        end)
    end
end

--=====================================================================
--  LUA CRESCENTE
--=====================================================================
local function criarLua(parent, tamanho, corFundo)
    local outer = Instance.new("Frame")
    outer.AnchorPoint = Vector2.new(0.5, 0.5)
    outer.Position = UDim2.fromScale(0.5, 0.5)
    outer.Size = UDim2.fromOffset(tamanho, tamanho)
    outer.BackgroundColor3 = C.LuarClaro
    outer.BorderSizePixel = 0
    outer.Parent = parent
    canto(outer, tamanho / 2)

    local inner = Instance.new("Frame")
    inner.AnchorPoint = Vector2.new(0.5, 0.5)
    inner.Position = UDim2.new(0.5, math.floor(tamanho * 0.2), 0.5, -math.floor(tamanho * 0.08))
    inner.Size = UDim2.fromOffset(math.floor(tamanho * 0.88), math.floor(tamanho * 0.88))
    inner.BackgroundColor3 = corFundo or C.Fundo
    inner.BorderSizePixel = 0
    inner.Parent = parent
    canto(inner, math.floor(tamanho * 0.44))
    return outer, inner
end

--=====================================================================
--  TELA DE CARREGAMENTO
--=====================================================================
local function criarLoading()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MOON_Carregando"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000
    gui.Parent = PlayerGui

    local fundo = Instance.new("Frame")
    fundo.Size = UDim2.fromScale(1, 1)
    fundo.BackgroundColor3 = C.Fundo
    fundo.BorderSizePixel = 0
    fundo.Parent = gui

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(11, 14, 24)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(6, 8, 14)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 4, 8)),
    })
    grad.Rotation = 135
    grad.Parent = fundo

    criarEstrelas(fundo, 36, 0.3)

    local centro = Instance.new("Frame")
    centro.AnchorPoint = Vector2.new(0.5, 0.5)
    centro.Position = UDim2.fromScale(0.5, 0.5)
    centro.Size = UDim2.fromOffset(460, 200)
    centro.BackgroundTransparency = 1
    centro.ZIndex = 2
    centro.Parent = fundo

    local luaContainer = Instance.new("Frame")
    luaContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    luaContainer.Position = UDim2.new(0.5, 0, 0, 12)
    luaContainer.Size = UDim2.fromOffset(56, 56)
    luaContainer.BackgroundTransparency = 1
    luaContainer.Parent = centro

    local luaOuter, luaInner = criarLua(luaContainer, 30, C.Fundo)
    twLoop(luaOuter, {BackgroundTransparency = 0.25}, 1.6)

    local anel = Instance.new("Frame")
    anel.AnchorPoint = Vector2.new(0.5, 0.5)
    anel.Position = UDim2.fromScale(0.5, 0.5)
    anel.Size = UDim2.fromOffset(54, 54)
    anel.BackgroundTransparency = 1
    anel.Parent = luaContainer
    canto(anel, 27)
    borda(anel, C.Luar, 1.5, 0.5)
    local anelGrad = Instance.new("UIGradient")
    anelGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.LuarClaro),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, C.LuarBrilho),
    })
    anelGrad.Parent = anel

    local logo = Instance.new("TextLabel")
    logo.Position = UDim2.fromOffset(0, 40)
    logo.Size = UDim2.new(1, 0, 0, 76)
    logo.BackgroundTransparency = 1
    logo.Text = CONFIG.Nome
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 64
    logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    logo.TextXAlignment = Enum.TextXAlignment.Center
    logo.ZIndex = 2
    logo.Parent = centro

    local logoGrad = Instance.new("UIGradient")
    logoGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.LuarClaro),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, C.LuarClaro),
    })
    logoGrad.Rotation = 90
    logoGrad.Parent = logo

    local sub = texto(centro, CONFIG.Versao .. "   •   preparando o luar…", 13, C.TextoDim, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    sub.Position = UDim2.fromOffset(0, 114)
    sub.Size = UDim2.new(1, 0, 0, 20)

    local barraBg = Instance.new("Frame")
    barraBg.Position = UDim2.new(0, 70, 0, 150)
    barraBg.Size = UDim2.new(1, -140, 0, 4)
    barraBg.BackgroundColor3 = C.Painel2
    barraBg.BorderSizePixel = 0
    barraBg.Parent = centro
    canto(barraBg, 2)

    local barraFill = Instance.new("Frame")
    barraFill.Size = UDim2.new(0, 0, 1, 0)
    barraFill.BackgroundColor3 = C.Luar
    barraFill.BorderSizePixel = 0
    barraFill.Parent = barraBg
    canto(barraFill, 2)

    local barraGrad = Instance.new("UIGradient")
    barraGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.LuarBrilho),
        ColorSequenceKeypoint.new(0.5, C.LuarClaro),
        ColorSequenceKeypoint.new(1, C.LuarBrilho),
    })
    barraGrad.Offset = Vector2.new(-1, 0)
    barraGrad.Parent = barraFill
    twLoop(barraGrad, {Offset = Vector2.new(1, 0)}, 1.2)

    local dica = texto(centro, "aguarde…", 11, C.TextoMudo, Enum.Font.Gotham, Enum.TextXAlignment.Center)
    dica.Position = UDim2.fromOffset(0, 164)
    dica.Size = UDim2.new(1, 0, 0, 16)

    local musica = Instance.new("Sound")
    musica.Name = "MOON_Musica"
    musica.SoundId = CONFIG.MusicaId
    musica.Volume = CONFIG.VolumeMusica
    musica.Looped = true
    musica.Parent = gui
    pcall(function() musica:Play() end)

    tw(barraFill, {Size = UDim2.new(1, 0, 1, 0)}, CONFIG.DuracaoLoad, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    task.delay(CONFIG.DuracaoLoad + 0.25, function()
        local alvos = {fundo, centro, logo, sub, barraBg, barraFill, dica, luaContainer, luaOuter, luaInner, anel}
        for _, o in ipairs(alvos) do
            if o:IsA("TextLabel") then
                tw(o, {TextTransparency = 1}, 0.55)
            else
                tw(o, {BackgroundTransparency = 1}, 0.55)
            end
        end
        task.wait(0.65)
        pcall(function() musica:Stop() end)
        gui:Destroy()
    end)

    return gui, musica
end

--=====================================================================
--  COMPONENTES
--=====================================================================
local Comp = {}

function Comp.Secao(parent, titulo)
    local s = Instance.new("Frame")
    s.Size = UDim2.new(1, 0, 0, 28)
    s.BackgroundTransparency = 1

    local barra = Instance.new("Frame")
    barra.Position = UDim2.new(0, 0, 0, 7)
    barra.Size = UDim2.fromOffset(3, 14)
    barra.BackgroundColor3 = C.Luar
    barra.BorderSizePixel = 0
    barra.Parent = s
    canto(barra, 2)

    local t = texto(s, string.upper(titulo), 11, C.LuarClaro, Enum.Font.GothamBold)
    t.Position = UDim2.fromOffset(12, 0)
    t.Size = UDim2.new(1, -12, 1, 0)
    return s
end

function Comp.Toggle(parent, titulo, padrao, callback)
    local estado = padrao or false

    local linha = Instance.new("Frame")
    linha.Size = UDim2.new(1, 0, 0, 44)
    linha.BackgroundColor3 = C.Painel
    linha.BorderSizePixel = 0
    canto(linha, 9)
    local st = borda(linha, C.BordaSuave, 1, 0.25)

    local sombra = Instance.new("Frame")
    sombra.Size = UDim2.new(1, 0, 0, 16)
    sombra.Position = UDim2.new(0, 0, 1, -16)
    sombra.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    sombra.BackgroundTransparency = 0.94
    sombra.BorderSizePixel = 0
    sombra.ZIndex = 1
    sombra.Parent = linha
    canto(sombra, 9)

    local rot = texto(linha, titulo, 14, C.Texto, Enum.Font.Gotham)
    rot.Position = UDim2.fromOffset(14, 0)
    rot.Size = UDim2.new(1, -70, 1, 0)
    rot.ZIndex = 2

    local sw = Instance.new("TextButton")
    sw.AnchorPoint = Vector2.new(1, 0.5)
    sw.Position = UDim2.new(1, -14, 0.5, 0)
    sw.Size = UDim2.fromOffset(46, 24)
    sw.BackgroundColor3 = C.Trilho
    sw.BorderSizePixel = 0
    sw.Text = ""
    sw.AutoButtonColor = false
    sw.ZIndex = 2
    sw.Parent = linha
    canto(sw, 12)
    local swSt = borda(sw, C.Borda, 1, 0.35)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.Position = UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = C.Prata
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = sw
    canto(knob, 9)

    local function aplicar(v, silencioso)
        estado = v
        if v then
            tw(sw, {BackgroundColor3 = C.Luar}, 0.16)
            tw(swSt, {Color = C.LuarClaro, Transparency = 0.1}, 0.16)
            tw(knob, {Position = UDim2.new(1, -21, 0.5, -9), BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            tw(linha, {BackgroundColor3 = C.Painel2}, 0.16)
            tw(st, {Color = C.LuarBrilho, Transparency = 0.55}, 0.16)
        else
            tw(sw, {BackgroundColor3 = C.Trilho}, 0.16)
            tw(swSt, {Color = C.Borda, Transparency = 0.35}, 0.16)
            tw(knob, {Position = UDim2.new(0, 3, 0.5, -9), BackgroundColor3 = C.Prata}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            tw(linha, {BackgroundColor3 = C.Painel}, 0.16)
            tw(st, {Color = C.BordaSuave, Transparency = 0.25}, 0.16)
        end
        if not silencioso and callback then
            callback(v)
        end
    end

    sw.MouseButton1Click:Connect(function() aplicar(not estado) end)
    aplicar(estado, true)

    return {
        Frame   = linha,
        Definir = function(_, v) aplicar(v, true) end,
        Valor   = function() return estado end,
    }
end

function Comp.Botao(parent, titulo, descricao, callback, opts)
    opts = opts or {}
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, descricao and 56 or 42)
    btn.BackgroundColor3 = opts.Cor or C.Painel
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    canto(btn, 9)
    local st = borda(btn, C.BordaSuave, 1, 0.25)

    local t = texto(btn, titulo, 14, C.Texto, Enum.Font.GothamMedium)
    t.Position = UDim2.fromOffset(14, descricao and 8 or 0)
    t.Size = UDim2.new(1, -28, 0, descricao and 20 or 42)

    if descricao and descricao ~= "" then
        local d = texto(btn, descricao, 11, C.TextoDim, Enum.Font.Gotham)
        d.Position = UDim2.fromOffset(14, 28)
        d.Size = UDim2.new(1, -28, 0, 18)
    end

    btn.MouseEnter:Connect(function()
        tw(btn, {BackgroundColor3 = C.Painel3}, 0.14)
        tw(st, {Color = C.LuarBrilho, Transparency = 0.45}, 0.14)
    end)
    btn.MouseLeave:Connect(function()
        tw(btn, {BackgroundColor3 = opts.Cor or C.Painel}, 0.14)
        tw(st, {Color = C.BordaSuave, Transparency = 0.25}, 0.14)
    end)
    btn.MouseButton1Click:Connect(function()
        tw(btn, {BackgroundColor3 = C.Luar}, 0.08)
        task.delay(0.08, function()
            tw(btn, {BackgroundColor3 = opts.Cor or C.Painel}, 0.2)
        end)
        if callback then callback() end
    end)

    return btn
end

function Comp.Slider(parent, titulo, min, max, padrao, callback)
    local valor = padrao or min

    local linha = Instance.new("Frame")
    linha.Size = UDim2.new(1, 0, 0, 56)
    linha.BackgroundColor3 = C.Painel
    linha.BorderSizePixel = 0
    canto(linha, 9)
    borda(linha, C.BordaSuave, 1, 0.25)

    local rot = texto(linha, titulo, 13, C.Texto, Enum.Font.Gotham)
    rot.Position = UDim2.fromOffset(14, 6)
    rot.Size = UDim2.new(1, -84, 0, 18)

    local val = texto(linha, string.format("%.2f", valor), 13, C.LuarClaro, Enum.Font.GothamMedium, Enum.TextXAlignment.Right)
    val.Position = UDim2.new(1, -72, 6, 0)
    val.Size = UDim2.fromOffset(58, 18)

    local trilho = Instance.new("Frame")
    trilho.Position = UDim2.new(0, 14, 0, 32)
    trilho.Size = UDim2.new(1, -28, 0, 6)
    trilho.BackgroundColor3 = C.Trilho
    trilho.BorderSizePixel = 0
    trilho.Parent = linha
    canto(trilho, 3)

    local preencher = Instance.new("Frame")
    preencher.Size = UDim2.new((valor - min) / (max - min), 0, 1, 0)
    preencher.BackgroundColor3 = C.Luar
    preencher.BorderSizePixel = 0
    preencher.Parent = trilho
    canto(preencher, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(16, 16)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((valor - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = trilho
    canto(knob, 8)

    local function definir(v, silencioso)
        v = math.clamp(v, min, max)
        valor = v
        local p = (v - min) / (max - min)
        preencher.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        val.Text = string.format("%.2f", v)
        if not silencioso and callback then callback(v) end
    end

    local arrastando = false
    local function deX(x)
        local ax = trilho.AbsolutePosition.X
        local aw = trilho.AbsoluteSize.X
        local p = math.clamp((x - ax) / aw, 0, 1)
        definir(min + (max - min) * p)
    end

    trilho.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastando = true
            deX(inp.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if arrastando and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            deX(inp.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastando = false
        end
    end)

    definir(valor, true)

    return {
        Frame   = linha,
        Definir = function(_, v) definir(v, true) end,
        Valor   = function() return valor end,
    }
end

--=====================================================================
--  JANELA
--=====================================================================
local function criarJanela()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MOON_Hub"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 100
    gui.Parent = PlayerGui

    local sombraExt = Instance.new("ImageLabel")
    sombraExt.Name = "SombraExt"
    sombraExt.AnchorPoint = Vector2.new(0.5, 0.5)
    sombraExt.Position = UDim2.fromScale(0.5, 0.5)
    sombraExt.Size = UDim2.fromOffset(860, 560)
    sombraExt.BackgroundTransparency = 1
    sombraExt.Image = "rbxassetid://6014261993"
    sombraExt.ImageColor3 = Color3.fromRGB(0, 0, 0)
    sombraExt.ImageTransparency = 0.45
    sombraExt.ScaleType = Enum.ScaleType.Slice
    sombraExt.SliceCenter = Rect.new(49, 49, 450, 450)
    sombraExt.ZIndex = 0
    sombraExt.Parent = gui

    local wrapper = Instance.new("Frame")
    wrapper.Name = "Wrapper"
    wrapper.AnchorPoint = Vector2.new(0.5, 0.5)
    wrapper.Position = UDim2.fromScale(0.5, 0.5)
    wrapper.Size = UDim2.fromOffset(820, 520)
    wrapper.BackgroundTransparency = 1
    wrapper.Parent = gui

    local escala = Instance.new("UIScale")
    escala.Scale = 1
    escala.Parent = wrapper

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = C.Fundo
    root.BorderSizePixel = 0
    root.Parent = wrapper
    canto(root, 14)
    borda(root, C.Borda, 1, 0.35)

    local rootGrad = Instance.new("UIGradient")
    rootGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(11, 14, 24)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 7, 12)),
    })
    rootGrad.Rotation = 135
    rootGrad.Parent = root

    criarEstrelas(root, 28, 0.25)

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 56)
    header.BackgroundColor3 = C.Fundo2
    header.BorderSizePixel = 0
    header.ZIndex = 5
    header.Parent = root
    canto(header, 14)

    local linhaHeader = Instance.new("Frame")
    linhaHeader.Position = UDim2.new(0, 0, 1, -1)
    linhaHeader.Size = UDim2.new(1, 0, 0, 1)
    linhaHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    linhaHeader.BorderSizePixel = 0
    linhaHeader.Parent = header
    local lg = Instance.new("UIGradient")
    lg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(0.5, C.LuarClaro),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
    })
    lg.Parent = linhaHeader

    local luaHeaderContainer = Instance.new("Frame")
    luaHeaderContainer.Position = UDim2.fromOffset(20, 14)
    luaHeaderContainer.Size = UDim2.fromOffset(28, 28)
    luaHeaderContainer.BackgroundTransparency = 1
    luaHeaderContainer.ZIndex = 6
    luaHeaderContainer.Parent = header
    criarLua(luaHeaderContainer, 22, C.Fundo2)

    local logo = Instance.new("TextLabel")
    logo.Position = UDim2.fromOffset(58, 0)
    logo.Size = UDim2.fromOffset(120, 56)
    logo.BackgroundTransparency = 1
    logo.Text = CONFIG.Nome
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 22
    logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    logo.TextXAlignment = Enum.TextXAlignment.Left
    logo.ZIndex = 6
    logo.Parent = header
    local logoGrad = Instance.new("UIGradient")
    logoGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.LuarClaro),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, C.LuarClaro),
    })
    logoGrad.Rotation = 90
    logoGrad.Parent = logo

    local pill = Instance.new("Frame")
    pill.Position = UDim2.fromOffset(118, 20)
    pill.Size = UDim2.fromOffset(50, 16)
    pill.BackgroundColor3 = C.Painel2
    pill.BorderSizePixel = 0
    pill.ZIndex = 6
    pill.Parent = header
    canto(pill, 8)
    local pillTxt = texto(pill, CONFIG.Versao, 9, C.TextoDim, Enum.Font.GothamMedium, Enum.TextXAlignment.Center)
    pillTxt.Size = UDim2.fromScale(1, 1)
    pillTxt.ZIndex = 7

    local function botaoHeader(txt, xOff, corHover)
        local b = Instance.new("TextButton")
        b.AnchorPoint = Vector2.new(1, 0.5)
        b.Position = UDim2.new(1, xOff, 0.5, 0)
        b.Size = UDim2.fromOffset(34, 34)
        b.BackgroundColor3 = C.Painel2
        b.BorderSizePixel = 0
        b.Text = txt
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.TextColor3 = C.TextoDim
        b.AutoButtonColor = false
        b.ZIndex = 7
        b.Parent = header
        canto(b, 8)
        b.MouseEnter:Connect(function()
            tw(b, {BackgroundColor3 = corHover or C.Painel3}, 0.14)
            tw(b, {TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.14)
        end)
        b.MouseLeave:Connect(function()
            tw(b, {BackgroundColor3 = C.Painel2}, 0.14)
            tw(b, {TextColor3 = C.TextoDim}, 0.14)
        end)
        return b
    end

    local btnFechar = botaoHeader("×", -14, C.Perigo)
    local btnMin    = botaoHeader("–", -52, C.LuarBrilho)

    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Position = UDim2.fromOffset(0, 56)
    sidebar.Size = UDim2.new(0, 180, 1, -56)
    sidebar.BackgroundColor3 = C.Painel
    sidebar.BorderSizePixel = 0
    sidebar.ZIndex = 5
    sidebar.Parent = root
    canto(sidebar, 0)

    local sepVertical = Instance.new("Frame")
    sepVertical.Position = UDim2.new(1, -1, 0, 0)
    sepVertical.Size = UDim2.new(0, 1, 1, 0)
    sepVertical.BackgroundColor3 = C.BordaSuave
    sepVertical.BorderSizePixel = 0
    sepVertical.Parent = sidebar

    local indicador = Instance.new("Frame")
    indicador.Name = "Indicador"
    indicador.Position = UDim2.fromOffset(0, 12)
    indicador.Size = UDim2.fromOffset(3, 38)
    indicador.BackgroundColor3 = C.Luar
    indicador.BorderSizePixel = 0
    indicador.ZIndex = 7
    indicador.Parent = sidebar
    canto(indicador, 2)

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Position = UDim2.fromOffset(180, 56)
    content.Size = UDim2.new(1, -180, 1, -56)
    content.BackgroundTransparency = 1
    content.ZIndex = 4
    content.Parent = root

    local contentPad = Instance.new("Frame")
    contentPad.Size = UDim2.new(1, -28, 1, -28)
    contentPad.Position = UDim2.fromOffset(14, 14)
    contentPad.BackgroundTransparency = 1
    contentPad.Parent = content

    local paginas, tabs = {}, {}
    local tabAtiva, paginaAtiva = nil, nil
    local ordemTabs = {}

    local function selecionarTab(nome)
        if tabAtiva == nome then return end
        for n, b in pairs(tabs) do
            if n == nome then
                tw(b, {BackgroundColor3 = C.Painel3}, 0.16)
                tw(b, {TextColor3 = C.Texto}, 0.16)
            else
                tw(b, {BackgroundColor3 = C.Painel}, 0.16)
                tw(b, {TextColor3 = C.TextoDim}, 0.16)
            end
        end
        local idx = 0
        for i, n in ipairs(ordemTabs) do
            if n == nome then idx = i break end
        end
        local y = 12 + (idx - 1) * 42
        tw(indicador, {Position = UDim2.fromOffset(0, y)}, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

        if paginaAtiva then paginaAtiva.Visible = false end
        tabAtiva = nome
        paginaAtiva = paginas[nome]
        if paginaAtiva then paginaAtiva.Visible = true end
    end

    local function adicionarTab(nome, icone)
        local pagina = Instance.new("Frame")
        pagina.Name = nome
        pagina.Size = UDim2.new(1, 0, 1, 0)
        pagina.BackgroundTransparency = 1
        pagina.Visible = false
        pagina.Parent = contentPad

        local scroll = Instance.new("ScrollingFrame")
        scroll.Size = UDim2.new(1, 0, 1, 0)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 0
        scroll.CanvasPosition = Vector2.zero
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.ScrollingDirection = Enum.ScrollingDirection.Y
        scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
        scroll.Parent = pagina

        local y = 0
        local function adicionarItem(item)
            item.Position = UDim2.fromOffset(0, y)
            item.Parent = scroll
            y = y + item.Size.Y.Offset + 8
            scroll.CanvasSize = UDim2.new(0, 0, 0, y)
            return item
        end

        paginas[nome] = pagina
        pagina._adicionar = adicionarItem

        local idx = #ordemTabs + 1
        table.insert(ordemTabs, nome)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 38)
        btn.Position = UDim2.fromOffset(0, 12 + (idx - 1) * 42)
        btn.BackgroundColor3 = C.Painel
        btn.BorderSizePixel = 0
        btn.Text = "  " .. icone .. "   " .. nome
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        btn.TextColor3 = C.TextoDim
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.AutoButtonColor = false
        btn.ZIndex = 6
        btn.Parent = sidebar
        canto(btn, 8)

        btn.MouseEnter:Connect(function()
            if tabAtiva ~= nome then tw(btn, {BackgroundColor3 = C.Painel2}, 0.14) end
        end)
        btn.MouseLeave:Connect(function()
            if tabAtiva ~= nome then tw(btn, {BackgroundColor3 = C.Painel}, 0.14) end
        end)
        btn.MouseButton1Click:Connect(function() selecionarTab(nome) end)
        tabs[nome] = btn

        return pagina
    end

    local mini = Instance.new("TextButton")
    mini.Name = "MOON_Mini"
    mini.AnchorPoint = Vector2.new(1, 0)
    mini.Position = UDim2.new(1, -24, 0, 24)
    mini.Size = UDim2.fromOffset(58, 58)
    mini.BackgroundColor3 = C.Painel
    mini.BorderSizePixel = 0
    mini.Text = ""
    mini.AutoButtonColor = false
    mini.Visible = false
    mini.ZIndex = 200
    mini.Parent = gui
    canto(mini, 29)
    borda(mini, C.Luar, 1.5, 0.2)

    local halo = Instance.new("Frame")
    halo.AnchorPoint = Vector2.new(0.5, 0.5)
    halo.Position = UDim2.fromScale(0.5, 0.5)
    halo.Size = UDim2.fromScale(1, 1)
    halo.BackgroundTransparency = 1
    halo.ZIndex = 199
    halo.Parent = mini
    canto(halo, 29)
    borda(halo, C.Luar, 1.5, 0.6)
    twLoop(halo, {Size = UDim2.fromScale(1.35, 1.35)}, 1.6)

    local luaMiniContainer = Instance.new("Frame")
    luaMiniContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    luaMiniContainer.Position = UDim2.fromScale(0.5, 0.5)
    luaMiniContainer.Size = UDim2.fromOffset(30, 30)
    luaMiniContainer.BackgroundTransparency = 1
    luaMiniContainer.ZIndex = 201
    luaMiniContainer.Parent = mini
    criarLua(luaMiniContainer, 22, C.Painel)

    local function minimizar(m)
        wrapper.Visible = not m
        sombraExt.Visible = not m
        mini.Visible = m
    end

    btnFechar.MouseButton1Click:Connect(function()
        tw(root, {BackgroundTransparency = 1}, 0.2)
        tw(sombraExt, {ImageTransparency = 1}, 0.2)
        task.wait(0.25)
        gui:Destroy()
    end)
    btnMin.MouseButton1Click:Connect(function() minimizar(true) end)
    mini.MouseButton1Click:Connect(function() minimizar(false) end)

    local arrastandoMini, inicioMini, posMini
    mini.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastandoMini = true
            inicioMini = inp.Position
            posMini = mini.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if arrastandoMini and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - inicioMini
            mini.Position = UDim2.new(posMini.X.Scale, posMini.X.Offset + d.X, posMini.Y.Scale, posMini.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastandoMini = false
        end
    end)

    local arrastandoJanela, inicioJanela, posJanela
    header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastandoJanela = true
            inicioJanela = inp.Position
            posJanela = wrapper.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if arrastandoJanela and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - inicioJanela
            wrapper.Position = UDim2.new(posJanela.X.Scale, posJanela.X.Offset + d.X, posJanela.Y.Scale, posJanela.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            arrastandoJanela = false
        end
    end)

    local function atualizarEscala()
        local vp = Workspace.CurrentCamera.ViewportSize
        local s = math.clamp(math.min(vp.X / 980, vp.Y / 660), 0.55, 1.2)
        escala.Scale = s
    end
    atualizarEscala()
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(atualizarEscala)

    root.BackgroundTransparency = 1
    tw(root, {BackgroundTransparency = 0}, 0.35)

    return {
        Gui = gui,
        Root = root,
        AdicionarTab = adicionarTab,
        SelecionarTab = selecionarTab,
        Comp = Comp,
    }
end

--=====================================================================
--  BACKEND LITERAL — THE BUTTON (Bac0nHck)
--=====================================================================
local players = game:GetService("Players")
local plrB = players.LocalPlayer
local char = plrB.Character or plrB.CharacterAdded:Wait()
local hum = char and char:FindFirstChildWhichIsA("Humanoid")

local lastPos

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
    for _, esp in pairs(workspace:GetDescendants()) do
        if esp.Name == "PlayerESP_Folder" then
            esp:Destroy()
        end
    end
end

-- // Get Items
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

--=====================================================================
--  BACKEND LITERAL — FLY GUI V3 (XNEOFF)
--=====================================================================
local speaker = game:GetService("Players").LocalPlayer
local chr = game.Players.LocalPlayer.Character
local humFly = chr and chr:FindFirstChildWhichIsA("Humanoid")
local nowe = false
local speeds = 1

-- toggle fly (equivalente ao onof.MouseButton1Down original)
local function flyToggle()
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
        local plr = game.Players.LocalPlayer
        local torso = plr.Character.Torso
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
            plr.Character.Humanoid.PlatformStand = true
        end
        while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
            game:GetService("RunService").RenderStepped:Wait()

            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = speed+.5+(speed/maxspeed)
                if speed > maxspeed then
                    speed = maxspeed
                end
            elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
                speed = speed-1
                if speed < 0 then
                    speed = 0
                end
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
        plr.Character.Humanoid.PlatformStand = false
        game.Players.LocalPlayer.Character.Animate.Disabled = false
        tpwalking = false
    else
        local plr = game.Players.LocalPlayer
        local UpperTorso = plr.Character.UpperTorso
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
            plr.Character.Humanoid.PlatformStand = true
        end
        while nowe == true or game:GetService("Players").LocalPlayer.Character.Humanoid.Health == 0 do
            wait()

            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = speed+.5+(speed/maxspeed)
                if speed > maxspeed then
                    speed = maxspeed
                end
            elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
                speed = speed-1
                if speed < 0 then
                    speed = 0
                end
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
        plr.Character.Humanoid.PlatformStand = false
        game.Players.LocalPlayer.Character.Animate.Disabled = false
        tpwalking = false
    end
end

-- CharacterAdded original do FlyGuiV3
game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function(char)
    wait(0.7)
    game.Players.LocalPlayer.Character.Humanoid.PlatformStand = false
    game.Players.LocalPlayer.Character.Animate.Disabled = false
end)

--=====================================================================
--  LIGAÇÕES (gatilhos adaptados para a UI MOON)
--=====================================================================

-- The Button: SpeedBoost (corpo original do OnChanged)
local function setSpeedBoost(v)
    if v then
        local delta = RunService.Heartbeat:Wait()
        tpwalk = RunService.Heartbeat:Connect(function(delta)
            local char = plr.Character or plr.CharacterAdded:Wait()
            local hum = char and char:FindFirstChildWhichIsA("Humanoid")
            if not (char and hum and hum.Parent) then
                tpwalk:Disconnect()
                return
            end

            if hum.MoveDirection.Magnitude > 0 then
                char:TranslateBy(hum.MoveDirection * 2.3 * delta * 10)
            end
        end)
    else
        if tpwalk then
            tpwalk:Disconnect()
        end
    end
end

-- The Button: Noclip (corpo original)
local Noclipping = nil
local function setNoclip(v)
    if v then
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
        if Noclipping then
            Noclipping:Disconnect()
        end
    end
end

-- The Button: RmvFallDamage (corpo original)
local function setRmvFall(v)
    local falldamage = char:FindFirstChild("FallDamage")
    if falldamage then
        falldamage.Enabled = not v
    end
end

-- The Button: RmvHitCooldown (corpo original do OnChanged)
local function setRmvHitCool(v)
    hum:GetAttributeChangedSignal("HitCooldown"):Connect(function()
        if v then
            hum:SetAttribute("HitCooldown", false)
        end
    end)
end

-- The Button: InfJump (corpo original do OnChanged)
local infJump
infJumpDebounce = false
local function setInfJump(v)
    if v then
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
end

-- The Button: ItemAura (corpo original)
local function setItemAura(v)
    if v then
        while v do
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
end

-- The Button: InstantItem (corpo original)
local function setInstantItem(v)
    while v do
        getItems()
        task.wait(1)
    end
end

-- The Button: ItemESP (corpo original do OnChanged)
local function setItemESP(v)
    if v then
        for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
            createESP(item)
        end
    else
        clearESP()
    end
end

-- The Button: PlayerESP (corpo original do OnChanged)
local playerESPUpdate
local function setPlayerESP(v)
    if v then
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
end

-- The Button: FullBright (corpo original)
local function fullBright()
    game:GetService("Lighting").Brightness = 2
    game:GetService("Lighting").ClockTime = 14
    game:GetService("Lighting").FogEnd = 100000
    game:GetService("Lighting").GlobalShadows = false
    game:GetService("Lighting").OutdoorAmbient = Color3.fromRGB(128, 128, 128)
end

-- The Button: SafeZone (corpo original)
getgenv().zone = false
local function safeZone()
    local char = game.Players.LocalPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")

    if not rootPart then return end

    local safeZone = workspace:FindFirstChild("SafeZone")
    if not safeZone then
        safeZone = Instance.new("Part")
        safeZone.Name = "SafeZone"
        safeZone.Size = Vector3.new(50, 1, 50)
        safeZone.Transparency = 0.5
        safeZone.Color = Color3.fromRGB(0, 255, 0)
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
        if lastPos then
            rootPart.CFrame = lastPos
        end
        getgenv().zone = false
    end
end

-- The Button: Visible Landmines (corpo original)
local function visibleLandmines()
    local mineField = game:GetService("Workspace"):FindFirstChild("Minefield")
    if mineField then
        for _, part in pairs(mineField:GetChildren()) do
            if part.Name == "Landmine" then
                part.Transparency = 0
            end
        end
    end
end

-- The Button: Inf Stamina (corpo original)
local function infStamina()
    hum:SetAttribute("MaxStamina", math.huge)
    hum:SetAttribute("Stamina", math.huge)
end

-- The Button: Inf Inventory Size (corpo original)
local function infInventory()
    hum:SetAttribute("InventorySize", math.huge)
end

-- The Button: Workspace.ChildAdded do ItemESP (corpo original)
game:GetService("Workspace").ChildAdded:Connect(function(obj)
    if state and state.itemESP then
        createESP(obj)
    end
end)

-- estado compartilhado para o listener acima
state = {
    itemESP = false,
}

--=====================================================================
--  BOOT
--=====================================================================
criarLoading()
task.wait(CONFIG.DuracaoLoad + 1)

local Win = criarJanela()
local Com = Win.Comp

local pagMov  = Win.AdicionarTab("Movimento", "◆")
local pagVis  = Win.AdicionarTab("Visual",    "✦")
local pagCol  = Win.AdicionarTab("Coleta",    "◈")
local pagUtil = Win.AdicionarTab("Utilidades","▣")
local pagComb = Win.AdicionarTab("Combate",   "✧")
Win.SelecionarTab("Movimento")

--==============================================================
--  MOVIMENTO
--==============================================================
pagMov._adicionar(Com.Secao(pagMov, "Movimento"))
pagMov._adicionar(Com.Toggle(pagMov, "Speed Boost", false, setSpeedBoost))
pagMov._adicionar(Com.Toggle(pagMov, "Noclip", false, setNoclip))
pagMov._adicionar(Com.Toggle(pagMov, "Pulo Infinito", false, setInfJump))
pagMov._adicionar(Com.Toggle(pagMov, "Fly", false, function(v)
    flyToggle()
end))
pagMov._adicionar(Com.Slider(pagMov, "Velocidade do Fly", 1, 10, 1, function(v)
    speeds = v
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
end))
pagMov._adicionar(Com.Botao(pagMov, "Subir", "Segure para subir", function()
    -- UP original: MouseButton1Down + MouseEnter
    local tis
    local upBtn = pagMov._upBtn
    if not upBtn then
        upBtn = Instance.new("TextButton")
        upBtn.Visible = false
        upBtn.Parent = pagMov
        pagMov._upBtn = upBtn
    end
    local tis2 = upBtn.MouseEnter:Connect(function()
        while true do
            wait()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,1,0)
        end
    end)
    upBtn.MouseButton1Up:Connect(function()
        if tis2 then tis2:Disconnect() end
    end)
end))
pagMov._adicionar(Com.Botao(pagMov, "Descer", "Segure para descer", function()
    local downBtn = pagMov._downBtn
    if not downBtn then
        downBtn = Instance.new("TextButton")
        downBtn.Visible = false
        downBtn.Parent = pagMov
        pagMov._downBtn = downBtn
    end
    local dis = downBtn.MouseEnter:Connect(function()
        while true do
            wait()
            game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0,-1,0)
        end
    end)
    downBtn.MouseButton1Up:Connect(function()
        if dis then dis:Disconnect() end
    end)
end))

--==============================================================
--  VISUAL
--==============================================================
pagVis._adicionar(Com.Secao(pagVis, "Visual"))
pagVis._adicionar(Com.Botao(pagVis, "FullBright", "Ajusta iluminação do mapa", fullBright))
pagVis._adicionar(Com.Toggle(pagVis, "ESP de Itens", false, function(v)
    state.itemESP = v
    setItemESP(v)
end))
pagVis._adicionar(Com.Toggle(pagVis, "ESP de Jogadores", false, setPlayerESP))
pagVis._adicionar(Com.Botao(pagVis, "Minas Visíveis", "Revela minas no campo", visibleLandmines))

--==============================================================
--  COLETA
--==============================================================
pagCol._adicionar(Com.Secao(pagCol, "Coleta"))
pagCol._adicionar(Com.Toggle(pagCol, "Aura de Itens", false, setItemAura))
pagCol._adicionar(Com.Toggle(pagCol, "Coleta Instantânea", false, setInstantItem))
pagCol._adicionar(Com.Botao(pagCol, "Coletar Tudo", "Teleporta até cada item e coleta", getItems))

--==============================================================
--  UTILIDADES
--==============================================================
pagUtil._adicionar(Com.Secao(pagUtil, "Utilidades"))
pagUtil._adicionar(Com.Botao(pagUtil, "Zona Segura", "Teleporta para área segura e volta", safeZone))
pagUtil._adicionar(Com.Botao(pagUtil, "Stamina Infinita", "Define stamina como infinita", infStamina))
pagUtil._adicionar(Com.Botao(pagUtil, "Inventário Infinito", "Define tamanho do inventário como infinito", infInventory))

--==============================================================
--  COMBATE
--==============================================================
pagComb._adicionar(Com.Secao(pagComb, "Combate"))
pagComb._adicionar(Com.Toggle(pagComb, "Remover Recarga de Golpe", false, setRmvHitCool))
pagComb._adicionar(Com.Toggle(pagComb, "Remover Dano de Queda", false, setRmvFall))

--==============================================================
--  NOTIFICAÇÃO
--==============================================================
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "MOON " .. CONFIG.Versao,
        Text  = "Hub carregado com sucesso.",
        Duration = 4,
    })
end)
