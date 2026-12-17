--!nonstrict
-- ==========================================================
-- MOON HUB v2.0 — Interface Minimalista Técnica
-- Backend 1: The Button (baconhackoff) — 100% preservado
-- Backend 2: FLY GUI V3 (Xneo) — 100% preservado
-- Execução: Delta / loadstring / Mobile
-- Backlog completo implementado
-- ==========================================================

-- [0] Guard contra dupla execução
if getgenv().MOON_HUB and type(getgenv().MOON_HUB.Destroy) == "function" then
    pcall(getgenv().MOON_HUB.Destroy)
end

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local Stats            = game:GetService("Stats")
local Lighting         = game:GetService("Lighting")
local CollectionService= game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local plr = LocalPlayer

-- ==========================================================
-- [1] AMBIENTE SEGURO / EXECUTOR
-- ==========================================================
local ExecutorName = "unknown"
do
    local ok, name = pcall(function()
        if type(identifyexecutor) == "function" then return identifyexecutor() end
    end)
    if ok and type(name) == "string" and name ~= "" then ExecutorName = name end
end

local function safeParent()
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then return h end
    end
    if type(syn) == "table" and type(syn.protect_gui) == "function" then return CoreGui end
    local ok, pg = pcall(function() return LocalPlayer:WaitForChild("PlayerGui") end)
    if ok and pg then return pg end
    return CoreGui
end
local ParentGui = safeParent()

local function protectGui(gui)
    if type(syn) == "table" and type(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    elseif type(protect_gui) == "function" then
        pcall(protect_gui, gui)
    end
end

-- ==========================================================
-- [2] PERSISTÊNCIA (writefile/readfile com fallback)
-- ==========================================================
local CONFIG_FILE = "moon_hub_config.json"
local Persist = {}

local function hasFileAPI()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

function Persist.load()
    if not hasFileAPI() then return nil end
    local ok, data = pcall(function()
        if isfile(CONFIG_FILE) then
            return game:GetService("HttpService"):JSONDecode(readfile(CONFIG_FILE))
        end
    end)
    if ok and type(data) == "table" then return data end
    return nil
end

function Persist.save(tbl)
    if not hasFileAPI() then return end
    pcall(function()
        writefile(CONFIG_FILE, game:GetService("HttpService"):JSONEncode(tbl))
    end)
end

-- ==========================================================
-- [3] LOCALE pt/en
-- ==========================================================
local Locale = {
    pt = {
        brand = "MOON", subtitle = "Hub de módulos · preparando o ambiente",
        splash = { "Iniciando o MOON...", "Preparando os módulos...", "Verificando o ambiente...", "Quase pronto..." },
        tabs = { Movimento = "Movimento", Itens = "Itens", Visual = "Visual", Personagem = "Personagem", Mapa = "Mapa" },
        sections = {
            flight = "MÓDULOS DE VOO", movement = "MOVIMENTAÇÃO",
            collect = "COLETA", highlights = "DESTAQUES",
            protect = "PROTEÇÕES E ATRIBUTOS", env = "AMBIENTE",
            diag = "DIAGNÓSTICO",
        },
        modules = {
            fly = "Voo Livre", flyDesc = "modo de voo com aceleração (R6 e R15)",
            up = "Subir", down = "Descer", speed = "Velocidade do Voo",
            speedBoost = "Corrida Rápida", speedBoostDesc = "aumenta a velocidade de deslocamento",
            noclip = "Atravessar Paredes", noclipDesc = "desativa colisão do personagem",
            infJump = "Pulo Infinito", infJumpDesc = "permite pular sem parar",
            itemAura = "Ímã de Itens", itemAuraDesc = "aciona prompts de itens próximos",
            instantItem = "Coleta Automática", instantItemDesc = "coleta em ciclo contínuo",
            collectAll = "Pegar Tudo Agora", collectAllDesc = "teleporta até cada item e coleta",
            itemESP = "Ver Itens", itemESPDesc = "destaca itens com ToolType no mapa",
            playerESP = "Ver Jogadores", playerESPDesc = "mostra nome e vida sobre os jogadores",
            landmines = "Mostrar Minas", landminesDesc = "revela as minas do campo",
            fallDmg = "Sem Dano de Queda", fallDmgDesc = "desativa o dano ao cair",
            hitCooldown = "Sem Recarga de Golpe", hitCooldownDesc = "remove o cooldown de ataque",
            stamina = "Stamina Infinita", staminaDesc = "define MaxStamina e Stamina ao máximo",
            inventory = "Mochila Infinita", inventoryDesc = "aumenta o limite do inventário",
            fullBright = "Brilho Total", fullBrightDesc = "iluminação máxima e sem sombras",
            safeZone = "Área Segura", safeZoneDesc = "vai para zona segura e retorna",
            diagLog = "Log de erros", diagLogDesc = "captura erros internos dos módulos",
            theme = "Tema Moonlight", themeDesc = "alterna entre escuro e claro suave",
        },
        action = "AÇÃO", ok = "OK", online = "MOON ONLINE",
        toggleOn = "ativado", toggleOff = "desativado", ran = "executado",
    },
    en = {
        brand = "MOON", subtitle = "Module hub · preparing environment",
        splash = { "Starting MOON...", "Preparing modules...", "Checking environment...", "Almost ready..." },
        tabs = { Movimento = "Movement", Itens = "Items", Visual = "Visual", Personagem = "Character", Mapa = "Map" },
        sections = {
            flight = "FLIGHT MODULES", movement = "MOVEMENT",
            collect = "COLLECTION", highlights = "HIGHLIGHTS",
            protect = "PROTECTIONS & ATTRIBUTES", env = "ENVIRONMENT",
            diag = "DIAGNOSTICS",
        },
        modules = {
            fly = "Free Flight", flyDesc = "flight mode with acceleration (R6 & R15)",
            up = "Up", down = "Down", speed = "Flight Speed",
            speedBoost = "Speed Boost", speedBoostDesc = "increases movement speed",
            noclip = "Wall Walk", noclipDesc = "disables character collision",
            infJump = "Infinite Jump", infJumpDesc = "allows endless jumping",
            itemAura = "Item Aura", itemAuraDesc = "triggers nearby item prompts",
            instantItem = "Auto Collect", instantItemDesc = "collects in continuous loop",
            collectAll = "Collect All Now", collectAllDesc = "teleports to each item and collects",
            itemESP = "See Items", itemESPDesc = "highlights ToolType items",
            playerESP = "See Players", playerESPDesc = "shows name and health above players",
            landmines = "Show Mines", landminesDesc = "reveals field mines",
            fallDmg = "No Fall Damage", fallDmgDesc = "disables fall damage",
            hitCooldown = "No Hit Cooldown", hitCooldownDesc = "removes attack cooldown",
            stamina = "Infinite Stamina", staminaDesc = "sets MaxStamina and Stamina to max",
            inventory = "Infinite Backpack", inventoryDesc = "raises inventory limit",
            fullBright = "Full Bright", fullBrightDesc = "maximum lighting, no shadows",
            safeZone = "Safe Zone", safeZoneDesc = "goes to safe area and back",
            diagLog = "Error log", diagLogDesc = "captures internal module errors",
            theme = "Moonlight Theme", themeDesc = "switches dark/soft light",
        },
        action = "RUN", ok = "OK", online = "MOON ONLINE",
        toggleOn = "enabled", toggleOff = "disabled", ran = "executed",
    }
}

local Lang = "pt"
local function L(key)
    local pack = Locale[Lang] or Locale.pt
    return pack[key] or (Locale.pt[key] or key)
end
local function LM(key)
    local pack = Locale[Lang] or Locale.pt
    return (pack.modules and pack.modules[key]) or (Locale.pt.modules[key] or key)
end

-- ==========================================================
-- [4] TEMA (Dark + Moonlight)
-- ==========================================================
local Themes = {
    Dark = {
        Bg        = Color3.fromRGB(11, 11, 15),
        Surface   = Color3.fromRGB(19, 19, 25),
        Surface2  = Color3.fromRGB(25, 25, 33),
        Hover     = Color3.fromRGB(31, 31, 40),
        Border    = Color3.fromRGB(40, 40, 52),
        Text      = Color3.fromRGB(240, 240, 246),
        Muted     = Color3.fromRGB(138, 138, 154),
        Accent    = Color3.fromRGB(92, 168, 255),
        Ok        = Color3.fromRGB(63, 185, 80),
        Warn      = Color3.fromRGB(210, 153, 34),
        Err       = Color3.fromRGB(248, 81, 73),
        Moon      = Color3.fromRGB(176, 196, 245),
        GridAlpha = 0.972,
    },
    Moonlight = {
        Bg        = Color3.fromRGB(238, 241, 248),
        Surface   = Color3.fromRGB(250, 251, 255),
        Surface2  = Color3.fromRGB(242, 245, 252),
        Hover     = Color3.fromRGB(228, 233, 245),
        Border    = Color3.fromRGB(204, 212, 230),
        Text      = Color3.fromRGB(28, 32, 46),
        Muted     = Color3.fromRGB(110, 118, 138),
        Accent    = Color3.fromRGB(64, 128, 220),
        Ok        = Color3.fromRGB(46, 150, 70),
        Warn      = Color3.fromRGB(170, 120, 20),
        Err       = Color3.fromRGB(200, 60, 55),
        Moon      = Color3.fromRGB(86, 108, 170),
        GridAlpha = 0.94,
    },
}

local ThemeName = "Dark"
local T = {}
for k, v in pairs(Themes.Dark) do T[k] = v end
local function applyTheme(name)
    ThemeName = name
    local src = Themes[name] or Themes.Dark
    for k, v in pairs(src) do T[k] = v end
end

T.Mono = Enum.Font.Code
T.UI   = Enum.Font.GothamMedium

local TFast   = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local TSlide  = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local BASE_W, BASE_H = 740, 470

-- ==========================================================
-- [5] HELPERS UI
-- ==========================================================
local Connections = {}
local function track(conn)
    if conn then table.insert(Connections, conn) end
    return conn
end

local function mk(class, props, kids)
    local i = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then pcall(function() i[k] = v end) end
    end
    if kids then for _, c in ipairs(kids) do c.Parent = i end end
    if props.Parent then i.Parent = props.Parent end
    return i
end
local function corner(p, r) mk("UICorner", { CornerRadius = UDim.new(0, r), Parent = p }) end
local function stroke(p, c, t, tr)
    mk("UIStroke", { Color = c, Thickness = t or 1, Transparency = tr or 0, Parent = p })
end

local function makeResponsive(root, baseW, baseH)
    local cam = workspace.CurrentCamera
    local function update()
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local s = math.clamp(math.min(vp.X / (baseW * 1.40), vp.Y / (baseH * 1.40)), 0.64, 1)
        local sc = root:FindFirstChildOfClass("UIScale") or mk("UIScale", { Parent = root })
        sc.Scale = s
    end
    update()
    if cam then
        track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(update))
    end
end

-- Ícone de lua crescente geométrica
local function buildMoonIcon(parent, size, color)
    local holder = mk("Frame", {
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Parent = parent,
    })
    local main = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = color,
        BorderSizePixel = 0, Parent = holder,
    })
    corner(main, size)
    local cut = mk("Frame", {
        Size = UDim2.fromScale(0.86, 0.86),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.72, 0.36),
        BackgroundColor3 = T.Bg, BorderSizePixel = 0, Parent = holder,
    })
    corner(cut, size)
    return holder
end

-- ==========================================================
-- [6] MÉTRICAS
-- ==========================================================
local fpsCounter, fpsValue = 0, 60
local function getMemoryMB()
    local ok, res = pcall(function()
        if Stats and Stats.GetTotalMemoryUsageMb then return Stats.GetTotalMemoryUsageMb() end
    end)
    if ok and type(res) == "number" then return res end
    return math.floor((collectgarbage("count") / 1024) * 10) / 10
end
local function getPing()
    local ok, p = pcall(function() return LocalPlayer:GetNetworkPing() end)
    if ok and type(p) == "number" then return math.floor(p * 1000) end
    local ok2, p2 = pcall(function()
        local item = Stats.Network.ServerStatsItem["Data Ping"]
        return item and item:GetValue()
    end)
    if ok2 and type(p2) == "number" then return math.floor(p2) end
    return -1
end

-- ==========================================================
-- [7] ESTADO + LOG DE DIAGNÓSTICO
-- ==========================================================
local State = {
    SpeedBoost = false, Noclip = false, RmvFallDamage = false,
    ItemAura = false, InstantItem = false, ItemESP = false,
    PlayerESP = false, RmvHitCooldown = false, InfJump = false,
    Fly = false, FlySpeed = 1,
    DiagLog = false, Theme = "Dark", Lang = "pt",
}
local DiagLogs = {}
local function diagPush(msg)
    if not State.DiagLog then return end
    table.insert(DiagLogs, ("%s · %s"):format(os.date("%H:%M:%S"), tostring(msg)))
    if #DiagLogs > 40 then table.remove(DiagLogs, 1) end
    if State._onDiag then State._onDiag() end
end

-- ==========================================================
-- [8] BACKEND 1 — The Button (lógica original + respawn)
-- ==========================================================
local Options = {
    SpeedBoost = { Value = false }, Noclip = { Value = false },
    RmvFallDamage = { Value = false }, ItemAura = { Value = false },
    InstantItem = { Value = false }, ItemESP = { Value = false },
    PlayerESP = { Value = false }, RmvHitCooldown = { Value = false },
    InfJump = { Value = false },
}

local function runBackend1()
    local players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local plr = players.LocalPlayer
    local char = plr.Character or plr.CharacterAdded:Wait()
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")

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
            if esp.Name == "PlayerESP_Folder" then esp:Destroy() end
        end
    end

    local lastPos
    local function getItems()
        local c = game.Players.LocalPlayer.Character
        local h = c and c:FindFirstChildWhichIsA("Humanoid")
        if not h or not h.RootPart then return end
        lastPos = h.RootPart.CFrame
        for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
            if item:GetAttribute("ToolType") then
                for _, trigger in pairs(item:GetDescendants()) do
                    if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                        h.RootPart.CFrame = trigger.Parent.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.5)
                        if fireproximityprompt then pcall(fireproximityprompt, trigger, trigger.MaxActivationDistance) end
                        task.wait(0.5)
                    end
                end
            end
        end
        h.RootPart.CFrame = lastPos
    end

    local infJump, infJumpDebounce
    local function updateInfJump()
        if Options.InfJump.Value then
            if infJump then infJump:Disconnect() end
            infJumpDebounce = false
            infJump = UserInputService.JumpRequest:Connect(function()
                if not infJumpDebounce then
                    infJumpDebounce = true
                    local c = plr.Character
                    local h = c and c:FindFirstChildWhichIsA("Humanoid")
                    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
                    task.wait()
                    infJumpDebounce = false
                end
            end)
            track(infJump)
        else
            if infJump then infJump:Disconnect(); infJump = nil end
            infJumpDebounce = false
        end
    end

    local playerESPUpdate
    local function updatePlayerESP()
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
                track(playerESPUpdate)
            end
        else
            clearPlayerESP()
            if playerESPUpdate then playerESPUpdate:Disconnect(); playerESPUpdate = nil end
        end
    end

    local Noclipping
    local function updateNoclip()
        if Options.Noclip.Value then
            local function NoclipLoop()
                local c = plr.Character
                if c then
                    for _, child in pairs(c:GetDescendants()) do
                        if child:IsA("BasePart") and child.CanCollide == true then
                            child.CanCollide = false
                        end
                    end
                end
            end
            Noclipping = RunService.Stepped:Connect(NoclipLoop)
            track(Noclipping)
        else
            if Noclipping then Noclipping:Disconnect(); Noclipping = nil end
        end
    end

    local function updateItemAura()
        if Options.ItemAura.Value then
            task.spawn(function()
                while Options.ItemAura.Value do
                    for _, item in pairs(game:GetService("Workspace"):GetChildren()) do
                        if item:GetAttribute("ToolType") then
                            for _, trigger in pairs(item:GetDescendants()) do
                                if trigger:IsA("ProximityPrompt") and trigger.Name == "DropPrompt" then
                                    if fireproximityprompt then pcall(fireproximityprompt, trigger, trigger.MaxActivationDistance) end
                                end
                            end
                        end
                    end
                    task.wait(0.3)
                end
            end)
        end
    end

    local function updateInstantItem()
        task.spawn(function()
            while Options.InstantItem.Value do
                getItems()
                task.wait(1)
            end
        end)
    end

    local tpwalk
    local function updateSpeedBoost()
        if Options.SpeedBoost.Value then
            if tpwalk then tpwalk:Disconnect() end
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
            track(tpwalk)
        else
            if tpwalk then tpwalk:Disconnect(); tpwalk = nil end
        end
    end

    local function updateFall()
        local c = plr.Character
        local falldamage = c and c:FindFirstChild("FallDamage")
        if falldamage then falldamage.Enabled = not Options.RmvFallDamage.Value end
    end

    local function updateHitCooldown()
        local c = plr.Character
        local h = c and c:FindFirstChildWhichIsA("Humanoid")
        if h then
            track(h:GetAttributeChangedSignal("HitCooldown"):Connect(function()
                if Options.RmvHitCooldown.Value then h:SetAttribute("HitCooldown", false) end
            end))
        end
    end

    local function updateItemESP()
        if Options.ItemESP.Value then
            for _, item in pairs(game:GetService("Workspace"):GetChildren()) do createESP(item) end
        else
            clearESP()
        end
    end

    track(game:GetService("Workspace").ChildAdded:Connect(function(obj)
        if Options.ItemESP.Value then createESP(obj) end
    end))

    -- otimização: também escuta DescendantAdded para prompts/atributos dinâmicos
    track(game:GetService("Workspace").DescendantAdded:Connect(function(desc)
        if Options.ItemESP.Value and desc.Parent and desc.Parent:GetAttribute("ToolType") then
            createESP(desc.Parent)
        end
    end))

    local function fullBright()
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    end

    getgenv().zone = false
    local function safeZone()
        local c = plr.Character
        local rootPart = c and c:FindFirstChild("HumanoidRootPart")
        if not rootPart then return end
        local safeZonePart = workspace:FindFirstChild("SafeZone")
        if not safeZonePart then
            safeZonePart = Instance.new("Part")
            safeZonePart.Name = "SafeZone"
            safeZonePart.Size = Vector3.new(50, 1, 50)
            safeZonePart.Transparency = 0.5
            safeZonePart.Color = Color3.fromRGB(0, 255, 0)
            safeZonePart.Anchored = true
            safeZonePart.CanCollide = true
            safeZonePart.Position = Vector3.new(0, 500, 0)
            safeZonePart.Parent = workspace
        end
        if not getgenv().zone then
            lastPos = rootPart.CFrame
            rootPart.CFrame = safeZonePart.CFrame + Vector3.new(0, 5, 0)
            getgenv().zone = true
        else
            if lastPos then rootPart.CFrame = lastPos end
            getgenv().zone = false
        end
    end

    local function visibleLandmines()
        local mineField = workspace:FindFirstChild("Minefield")
        if mineField then
            for _, part in pairs(mineField:GetChildren()) do
                if part.Name == "Landmine" then part.Transparency = 0 end
            end
        end
    end

    local function infStamina()
        local c = plr.Character
        local h = c and c:FindFirstChildWhichIsA("Humanoid")
        if h then
            h:SetAttribute("MaxStamina", math.huge)
            h:SetAttribute("Stamina", math.huge)
        end
    end

    local function infInventory()
        local c = plr.Character
        local h = c and c:FindFirstChildWhichIsA("Humanoid")
        if h then h:SetAttribute("InventorySize", math.huge) end
    end

    -- reaplicação no respawn
    local function reapplyOnCharacter(newChar)
        task.wait(0.35)
        local h = newChar:FindFirstChildWhichIsA("Humanoid")
        if not h then return end
        if Options.RmvHitCooldown.Value then
            h:SetAttribute("HitCooldown", false)
        end
        if Options.RmvFallDamage.Value then
            local fd = newChar:FindFirstChild("FallDamage")
            if fd then fd.Enabled = false end
        end
        if Options.InfJump.Value then
            updateInfJump()
        end
        if Options.PlayerESP.Value then
            updatePlayerESP()
        end
    end

    track(plr.CharacterAdded:Connect(reapplyOnCharacter))

    State.Backend1 = {
        setSpeedBoost = function(v) Options.SpeedBoost.Value = v; updateSpeedBoost() end,
        setNoclip = function(v) Options.Noclip.Value = v; updateNoclip() end,
        setRmvFallDamage = function(v) Options.RmvFallDamage.Value = v; updateFall() end,
        setItemAura = function(v) Options.ItemAura.Value = v; updateItemAura() end,
        setInstantItem = function(v) Options.InstantItem.Value = v; updateInstantItem() end,
        setItemESP = function(v) Options.ItemESP.Value = v; updateItemESP() end,
        setPlayerESP = function(v) Options.PlayerESP.Value = v; updatePlayerESP() end,
        setRmvHitCooldown = function(v) Options.RmvHitCooldown.Value = v; updateHitCooldown() end,
        setInfJump = function(v) Options.InfJump.Value = v; updateInfJump() end,
        collectAll = getItems,
        fullBright = fullBright,
        safeZone = safeZone,
        visibleLandmines = visibleLandmines,
        infStamina = infStamina,
        infInventory = infInventory,
    }
end

-- ==========================================================
-- [9] BACKEND 2 — FLY GUI V3 (lógica original + respawn)
-- ==========================================================
local function runBackend2()
    local speaker = LocalPlayer
    local speeds = 1
    local nowe = false
    local tpwalking = false

    local function stopFly()
        nowe = false
        tpwalking = false
        local c = speaker.Character
        if c then
            local h = c:FindFirstChildWhichIsA("Humanoid")
            if h then
                for _, st in pairs({
                    Enum.HumanoidStateType.Climbing, Enum.HumanoidStateType.FallingDown,
                    Enum.HumanoidStateType.Flying, Enum.HumanoidStateType.Freefall,
                    Enum.HumanoidStateType.GettingUp, Enum.HumanoidStateType.Jumping,
                    Enum.HumanoidStateType.Landed, Enum.HumanoidStateType.Physics,
                    Enum.HumanoidStateType.PlatformStanding, Enum.HumanoidStateType.Ragdoll,
                    Enum.HumanoidStateType.Running, Enum.HumanoidStateType.RunningNoPhysics,
                    Enum.HumanoidStateType.Seated, Enum.HumanoidStateType.StrafingNoPhysics,
                    Enum.HumanoidStateType.Swimming,
                }) do
                    h:SetStateEnabled(st, true)
                end
                h:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
                h.PlatformStand = false
            end
            if c:FindFirstChild("Animate") then c.Animate.Disabled = false end
        end
    end

    local function startFly()
        nowe = true
        local char = speaker.Character
        if not char then return end
        local hum = char:FindFirstChildWhichIsA("Humanoid")
        if not hum then return end

        for i = 1, speeds do
            task.spawn(function()
                local hb = RunService.Heartbeat
                tpwalking = true
                local chr = speaker.Character
                local h = chr and chr:FindFirstChildWhichIsA("Humanoid")
                while tpwalking and hb:Wait() and chr and h and h.Parent do
                    if h.MoveDirection.Magnitude > 0 then
                        chr:TranslateBy(h.MoveDirection)
                    end
                end
            end)
        end

        if char:FindFirstChild("Animate") then char.Animate.Disabled = true end
        for _, v in next, hum:GetPlayingAnimationTracks() do v:AdjustSpeed(0) end

        for _, st in pairs({
            Enum.HumanoidStateType.Climbing, Enum.HumanoidStateType.FallingDown,
            Enum.HumanoidStateType.Flying, Enum.HumanoidStateType.Freefall,
            Enum.HumanoidStateType.GettingUp, Enum.HumanoidStateType.Jumping,
            Enum.HumanoidStateType.Landed, Enum.HumanoidStateType.Physics,
            Enum.HumanoidStateType.PlatformStanding, Enum.HumanoidStateType.Ragdoll,
            Enum.HumanoidStateType.Running, Enum.HumanoidStateType.RunningNoPhysics,
            Enum.HumanoidStateType.Seated, Enum.HumanoidStateType.StrafingNoPhysics,
            Enum.HumanoidStateType.Swimming,
        }) do
            hum:SetStateEnabled(st, false)
        end
        hum:ChangeState(Enum.HumanoidStateType.Swimming)

        local part = hum.RigType == Enum.HumanoidRigType.R6 and char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
        if not part then return end

        local ctrl = {f = 0, b = 0, l = 0, r = 0}
        local lastctrl = {f = 0, b = 0, l = 0, r = 0}
        local maxspeed = 50
        local spd = 0

        local bg = Instance.new("BodyGyro", part)
        bg.P = 9e4
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.cframe = part.CFrame

        local bv = Instance.new("BodyVelocity", part)
        bv.velocity = Vector3.new(0, 0.1, 0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)

        hum.PlatformStand = true

        task.spawn(function()
            while nowe do
                RunService.RenderStepped:Wait()
                if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                    spd = spd + 0.5 + (spd / maxspeed)
                    if spd > maxspeed then spd = maxspeed end
                elseif spd ~= 0 then
                    spd = spd - 1
                    if spd < 0 then spd = 0 end
                end
                if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
                    bv.velocity = ((workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f + ctrl.b)) + ((workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0).p) - workspace.CurrentCamera.CoordinateFrame.p)) * spd
                    lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
                elseif spd ~= 0 then
                    bv.velocity = ((workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f + lastctrl.b)) + ((workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0).p) - workspace.CurrentCamera.CoordinateFrame.p)) * spd
                else
                    bv.velocity = Vector3.new(0, 0, 0)
                end
                bg.cframe = workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * spd / maxspeed), 0, 0)
            end
            bg:Destroy()
            bv:Destroy()
            if speaker.Character then
                local h = speaker.Character:FindFirstChildWhichIsA("Humanoid")
                if h then h.PlatformStand = false end
                if speaker.Character:FindFirstChild("Animate") then speaker.Character.Animate.Disabled = false end
            end
            tpwalking = false
        end)
    end

    local function verticalMove(direction)
        local c = speaker.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local moving = true
        local conn
        conn = RunService.Heartbeat:Connect(function()
            if not moving then conn:Disconnect(); return end
            local cc = speaker.Character
            local r = cc and cc:FindFirstChild("HumanoidRootPart")
            if r then r.CFrame = r.CFrame * CFrame.new(0, direction * 0.5, 0) end
        end)
        track(conn)
        return function() moving = false end
    end

    -- respawn: desliga o voo se o personagem morrer
    track(speaker.CharacterAdded:Connect(function()
        task.wait(0.4)
        if nowe then stopFly() end
    end))

    State.Backend2 = {
        toggleFly = function()
            if nowe then stopFly() else startFly() end
            return nowe
        end,
        setSpeed = function(v)
            speeds = math.max(1, v)
            if nowe then stopFly(); startFly() end
        end,
        getSpeed = function() return speeds end,
        startUp = function() return verticalMove(1) end,
        startDown = function() return verticalMove(-1) end,
        stopFly = stopFly,
    }
end

-- ==========================================================
-- [10] SPLASH (tamanho do painel + leitura clara)
-- ==========================================================
local function runSplash(onDone)
    local gui = mk("ScreenGui", {
        Name = "MOON_Splash", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 99999, Parent = ParentGui,
    })
    protectGui(gui)

    local holder = mk("Frame", {
        Size = UDim2.fromOffset(BASE_W, BASE_H),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Parent = gui,
    })
    makeResponsive(holder, BASE_W, BASE_H)

    local bg = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Bg,
        BorderSizePixel = 0, Parent = holder,
    })
    corner(bg, 10); stroke(bg, T.Border, 1)

    local box = mk("Frame", {
        Size = UDim2.fromOffset(420, 150), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = bg,
    })

    local logo = mk("Frame", { Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, Parent = box })
    buildMoonIcon(logo, 26, T.Moon)

    mk("TextLabel", {
        Size = UDim2.new(1, -48, 0, 26), Position = UDim2.new(0, 48, 0, 0),
        BackgroundTransparency = 1, Text = "MOON", Font = T.UI, TextSize = 20,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = box,
    })
    mk("TextLabel", {
        Size = UDim2.new(1, -48, 0, 14), Position = UDim2.new(0, 48, 0, 24),
        BackgroundTransparency = 1, Text = L("subtitle"), Font = T.Mono,
        TextSize = 11, TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = box,
    })

    local barBg = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 0, 56),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = box,
    })
    corner(barBg, 2)
    local barFill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = barBg,
    })
    corner(barFill, 2)

    local log = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, -72), Position = UDim2.new(0, 0, 0, 72),
        BackgroundTransparency = 1, Text = "", Font = T.Mono, TextSize = 12,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = box,
    })

    task.spawn(function()
        local steps = {
            { L("splash")[1], 0.55 },
            { L("splash")[2], 0.65 },
            { L("splash")[3], 0.65 },
            { L("splash")[4], 0.60 },
        }
        local lines = {}
        for i, step in ipairs(steps) do
            table.insert(lines, "• " .. step[1])
            log.Text = table.concat(lines, "\n")
            TweenService:Create(barFill, TweenInfo.new(step[2], Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
                { Size = UDim2.fromScale(i / #steps, 1) }):Play()
            task.wait(step[2])
        end
        task.wait(0.40)
        TweenService:Create(bg, TSmooth, { BackgroundTransparency = 1 }):Play()
        for _, d in ipairs(box:GetDescendants()) do
            if d:IsA("TextLabel") then
                TweenService:Create(d, TSmooth, { TextTransparency = 1 }):Play()
            elseif d:IsA("Frame") then
                TweenService:Create(d, TSmooth, { BackgroundTransparency = 1 }):Play()
            end
        end
        task.wait(0.40)
        gui:Destroy()
        if onDone then onDone() end
    end)
end

-- ==========================================================
-- [11] UI PRINCIPAL — MOON HUB v2.0
-- ==========================================================
local function buildMain()
    local gui = mk("ScreenGui", {
        Name = "MOON_HUB", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 10000, Parent = ParentGui,
    })
    protectGui(gui)

    -- ===== Toasts discretos =====
    local toastHolder = mk("Frame", {
        Name = "Toasts", Size = UDim2.fromOffset(220, 200),
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1, Parent = gui,
    })
    local toastLayout = mk("UIListLayout", {
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = toastHolder,
    })

    local toastOrder = 0
    local function toast(text, kind)
        toastOrder += 1
        local color = (kind == "ok" and T.Ok) or (kind == "err" and T.Err) or T.Accent
        local t = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = T.Surface, BackgroundTransparency = 0.1,
            LayoutOrder = toastOrder, Parent = toastHolder,
        })
        corner(t, 6); stroke(t, color, 1, 0.4)
        mk("Frame", {
            Size = UDim2.fromOffset(3, 14), Position = UDim2.new(0, 8, 0.5, -7),
            BackgroundColor3 = color, BorderSizePixel = 0, Parent = t,
        })
        mk("TextLabel", {
            Size = UDim2.new(1, -22, 1, 0), Position = UDim2.new(0, 18, 0, 0),
            BackgroundTransparency = 1, Text = text, Font = T.Mono, TextSize = 10,
            TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = t,
        })
        t.Position = UDim2.new(-1, 0, 0, 0)
        TweenService:Create(t, TFast, { Position = UDim2.new(0, 0, 0, 0) }):Play()
        task.delay(1.8, function()
            TweenService:Create(t, TFast, { BackgroundTransparency = 1 }):Play()
            task.wait(0.14)
            t:Destroy()
        end)
    end

    -- ===== FAB (lua real + gesto duplo) =====
    local fab = mk("TextButton", {
        Name = "MOON_FAB", Size = UDim2.fromOffset(44, 44),
        Position = UDim2.new(0, 18, 0, 88),
        BackgroundColor3 = T.Surface, BackgroundTransparency = 0.12,
        Text = "", AutoButtonColor = false, Parent = gui,
    })
    corner(fab, 22); stroke(fab, T.Moon, 1, 0.2)
    buildMoonIcon(fab, 20, T.Moon)

    local fabDragging, fabStart, fabPos, fabInput
    local lastTap = 0
    fab.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            fabDragging = true; fabStart = input.Position; fabPos = fab.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then fabDragging = false end
            end)
        end
    end)
    fab.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            fabInput = input
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if fabDragging and input == fabInput then
            local d = input.Position - fabStart
            fab.Position = UDim2.new(fabPos.X.Scale, fabPos.X.Offset + d.X, fabPos.Y.Scale, fabPos.Y.Offset + d.Y)
        end
    end))

    -- ===== Janela =====
    local window = mk("Frame", {
        Size = UDim2.fromOffset(BASE_W, BASE_H),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = T.Bg, BorderSizePixel = 0,
        ClipsDescendants = true, Parent = gui,
    })
    corner(window, 10); stroke(window, T.Border, 1)
    makeResponsive(window, BASE_W, BASE_H)

    -- grade sutil (identidade MOON)
    for i = 0, 26 do
        mk("Frame", {
            Name = "GridLine",
            Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0, i * 28, 0, 0),
            BackgroundColor3 = T.Text, BackgroundTransparency = T.GridAlpha,
            BorderSizePixel = 0, Parent = window,
        })
    end

    local windowVisible = true
    local function toggleWindow()
        windowVisible = not windowVisible
        window.Visible = windowVisible
        TweenService:Create(fab, TFast, {
            BackgroundColor3 = windowVisible and T.Surface or T.Hover,
            BackgroundTransparency = windowVisible and 0.12 or 0.04,
        }):Play()
    end
    fab.MouseButton1Click:Connect(function()
        local now = os.clock()
        if now - lastTap < 0.30 then
            toggleWindow()
            lastTap = 0
        else
            lastTap = now
            task.delay(0.28, function()
                if lastTap == now then
                    toggleWindow()
                    lastTap = 0
                end
            end)
        end
    end)

    -- Topbar
    local top = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.Bg, BorderSizePixel = 0, Parent = window })
    local dragging, dragStart, startPos, dragInput
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local d = input.Position - dragStart
            window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))

    local logo = mk("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(0, 12, 0.5, -11), BackgroundTransparency = 1, Parent = top })
    buildMoonIcon(logo, 18, T.Moon)

    local brandLabel = mk("TextLabel", {
        Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(0, 40, 0, 0),
        BackgroundTransparency = 1, Text = "MOON", Font = T.UI, TextSize = 15,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = top,
    })
    local badge = mk("Frame", { Size = UDim2.fromOffset(42, 16), Position = UDim2.new(0, 88, 0.5, -8), BackgroundColor3 = T.Surface, Parent = top })
    corner(badge, 4)
    local badgeLabel = mk("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "v2.0",
        Font = T.Mono, TextSize = 9, TextColor3 = T.Muted, Parent = badge,
    })

    -- Seletor de idioma (PT/EN) discreto
    local langBtn = mk("TextButton", {
        Size = UDim2.fromOffset(30, 22), Position = UDim2.new(1, -110, 0.5, -11),
        BackgroundColor3 = T.Surface, Text = "PT", Font = T.Mono, TextSize = 9,
        TextColor3 = T.Muted, AutoButtonColor = false, Parent = top,
    })
    corner(langBtn, 4)

    -- Seletor de tema (Dark/Moonlight) discreto
    local themeBtn = mk("TextButton", {
        Size = UDim2.fromOffset(30, 22), Position = UDim2.new(1, -146, 0.5, -11),
        BackgroundColor3 = T.Surface, Text = "☾", Font = T.UI, TextSize = 12,
        TextColor3 = T.Muted, AutoButtonColor = false, Parent = top,
    })
    corner(themeBtn, 4)

    local function ctrl(txt, xOff, cb)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(32, 28), Position = UDim2.new(1, xOff, 0.5, -14),
            BackgroundColor3 = T.Surface, Text = txt, Font = T.UI, TextSize = 13,
            TextColor3 = T.Muted, AutoButtonColor = false, Parent = top,
        })
        corner(b, 4)
        b.MouseEnter:Connect(function()
            TweenService:Create(b, TFast, { BackgroundColor3 = T.Hover, TextColor3 = T.Text }):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b, TFast, { BackgroundColor3 = T.Surface, TextColor3 = T.Muted }):Play()
        end)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local minimized = false
    ctrl("−", -76, function()
        minimized = not minimized
        if minimized then
            TweenService:Create(window, TSmooth, { Size = UDim2.fromOffset(BASE_W, 38) }):Play()
            for _, ch in ipairs(window:GetChildren()) do
                if ch:IsA("Frame") and ch ~= top and ch.Name ~= "GridLine" then
                    ch.Visible = false
                end
            end
        else
            TweenService:Create(window, TSmooth, { Size = UDim2.fromOffset(BASE_W, BASE_H) }):Play()
            for _, ch in ipairs(window:GetChildren()) do
                if ch:IsA("Frame") and ch ~= top then
                    ch.Visible = true
                end
            end
        end
    end)
    ctrl("×", -42, function()
        window.Visible = false
        windowVisible = false
        TweenService:Create(fab, TFast, { BackgroundColor3 = T.Hover, BackgroundTransparency = 0.04 }):Play()
    end)

    mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = top })

    -- Sidebar
    local side = mk("Frame", {
        Size = UDim2.new(0, 126, 1, -64), Position = UDim2.new(0, 0, 0, 38),
        BackgroundColor3 = T.Surface, BorderSizePixel = 0, Parent = window,
    })
    mk("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = side })

    local activeLine = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 26), Position = UDim2.new(0, 0, 0, 16),
        BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = side,
    })
    corner(activeLine, 1)

    -- Content
    local content = mk("Frame", {
        Size = UDim2.new(1, -127, 1, -65), Position = UDim2.new(0, 127, 0, 38),
        BackgroundTransparency = 1, Parent = window,
    })

    local pages = {}
    local function makePage(name)
        local p = mk("ScrollingFrame", {
            Name = name, Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1, Visible = false,
            BorderSizePixel = 0, ScrollBarThickness = 2,
            ScrollBarImageColor3 = T.Border, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = content,
        })
        mk("UIPadding", {
            PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
            Parent = p,
        })
        mk("UIListLayout", {
            Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = p,
        })
        pages[name] = p
        return p
    end

    local pageMov    = makePage("Movimento")
    local pageItens  = makePage("Itens")
    local pageVisual = makePage("Visual")
    local pagePerso  = makePage("Personagem")
    local pageMapa   = makePage("Mapa")

    local activeTab = "Movimento"
    local tabButtons = {}
    local tabsOrder = {
        { id = "Movimento" },
        { id = "Itens" },
        { id = "Visual" },
        { id = "Personagem" },
        { id = "Mapa" },
    }

    local function setTab(tab, idx)
        if activeTab == tab then return end
        pages[activeTab].Visible = false
        pages[tab].Visible = true
        activeTab = tab
        TweenService:Create(activeLine, TSlide, {
            Position = UDim2.new(0, 0, 0, 16 + (idx - 1) * 42),
        }):Play()
        for k, btn in pairs(tabButtons) do
            local active = (k == tab)
            TweenService:Create(btn, TFast, {
                BackgroundColor3 = active and T.Accent or T.Surface,
                TextColor3 = active and T.Bg or T.Muted,
            }):Play()
        end
    end

    for idx, t in ipairs(tabsOrder) do
        local b = mk("TextButton", {
            Size = UDim2.new(1, -18, 0, 36),
            Position = UDim2.new(0, 10, 0, 12 + (idx - 1) * 42),
            BackgroundColor3 = T.Surface,
            Text = Locale[Lang].tabs[t.id] or t.id, Font = T.UI, TextSize = 12,
            TextColor3 = T.Muted, AutoButtonColor = false, Parent = side,
        })
        corner(b, 6)
        -- hitbox expandida para toque
        mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = b })
        tabButtons[t.id] = b
        b.MouseButton1Click:Connect(function() setTab(t.id, idx) end)
    end

    -- Helpers de UI
    local function addSection(page, title, order)
        mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
            Text = title, Font = T.Mono, TextSize = 9,
            TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = order, Parent = page,
        })
    end

    local function hitArea(btn)
        local hit = mk("Frame", {
            Size = UDim2.new(1, 8, 1, 8), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
            Parent = btn,
        })
        return hit
    end

    local function makeToggle(page, title, desc, getter, setter, order, stateKey)
        local row = mk("Frame", {
            Size = UDim2.new(1, -4, 0, 52),
            BackgroundColor3 = T.Surface, BorderSizePixel = 0,
            LayoutOrder = order, Parent = page,
        })
        corner(row, 7); stroke(row, T.Border, 1)
        mk("TextLabel", {
            Size = UDim2.new(1, -78, 0, 18), Position = UDim2.new(0, 12, 0, 8),
            BackgroundTransparency = 1, Text = title, Font = T.UI, TextSize = 13,
            TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
        })
        if desc and desc ~= "" then
            mk("TextLabel", {
                Size = UDim2.new(1, -78, 0, 14), Position = UDim2.new(0, 12, 0, 27),
                BackgroundTransparency = 1, Text = desc, Font = T.Mono, TextSize = 10,
                TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
        end
        local sw = mk("TextButton", {
            Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -58, 0.5, -12),
            BackgroundColor3 = T.Border, Text = "", AutoButtonColor = false, Parent = row,
        })
        corner(sw, 12)
        local knob = mk("Frame", {
            Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 3, 0.5, -9),
            BackgroundColor3 = T.Muted, BorderSizePixel = 0, Parent = sw,
        })
        corner(knob, 9)
        local function render(state)
            TweenService:Create(sw, TFast, { BackgroundColor3 = state and T.Accent or T.Border }):Play()
            TweenService:Create(knob, TFast, {
                Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = state and T.Text or T.Muted,
            }):Play()
        end
        local function apply(v, silent)
            pcall(function() setter(v) end)
            render(v)
            if stateKey then
                State[stateKey] = v
                Persist.save(State)
            end
            if not silent then
                toast(("%s · %s"):format(title, v and L("toggleOn") or L("toggleOff")), v and "ok" or "muted")
            end
        end
        sw.MouseButton1Click:Connect(function()
            local newState = not getter()
            apply(newState, false)
            local originalSize = row.Size
            row.Size = UDim2.new(originalSize.X.Scale, originalSize.X.Offset, 0, 48)
            TweenService:Create(row, TFast, { Size = originalSize }):Play()
        end)
        render(getter())
        return { row = row, apply = apply }
    end

    local function makeButton(page, title, desc, cb, order)
        local row = mk("Frame", {
            Size = UDim2.new(1, -4, 0, 48),
            BackgroundColor3 = T.Surface, BorderSizePixel = 0,
            LayoutOrder = order, Parent = page,
        })
        corner(row, 7); stroke(row, T.Border, 1)
        mk("TextLabel", {
            Size = UDim2.new(1, -78, 0, 18), Position = UDim2.new(0, 12, 0, 7),
            BackgroundTransparency = 1, Text = title, Font = T.UI, TextSize = 13,
            TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
        })
        if desc and desc ~= "" then
            mk("TextLabel", {
                Size = UDim2.new(1, -78, 0, 14), Position = UDim2.new(0, 12, 0, 25),
                BackgroundTransparency = 1, Text = desc, Font = T.Mono, TextSize = 10,
                TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
        end
        local btn = mk("TextButton", {
            Size = UDim2.fromOffset(56, 24), Position = UDim2.new(1, -68, 0.5, -12),
            BackgroundColor3 = T.Accent, Text = L("action"), Font = T.Mono, TextSize = 10,
            TextColor3 = T.Bg, AutoButtonColor = false, Parent = row,
        })
        corner(btn, 5)
        btn.MouseButton1Click:Connect(function()
            local ok, err = pcall(cb)
            if not ok then
                diagPush("erro: " .. tostring(err))
                toast(tostring(err), "err")
            else
                toast(("%s · %s"):format(title, L("ran")), "ok")
            end
            btn.Text = L("ok")
            task.delay(0.6, function() btn.Text = L("action") end)
        end)
        return row
    end

    local b1 = State.Backend1 or {}
    local b2 = State.Backend2 or {}

    -- ===== ABA MOVIMENTO =====
    addSection(pageMov, L("sections").flight, 1)

    local flyRow = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 52), BackgroundColor3 = T.Surface,
        BorderSizePixel = 0, LayoutOrder = 2, Parent = pageMov,
    })
    corner(flyRow, 7); stroke(flyRow, T.Border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -78, 0, 18), Position = UDim2.new(0, 12, 0, 8),
        BackgroundTransparency = 1, Text = LM("fly"), Font = T.UI, TextSize = 13,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = flyRow,
    })
    mk("TextLabel", {
        Size = UDim2.new(1, -78, 0, 14), Position = UDim2.new(0, 12, 0, 27),
        BackgroundTransparency = 1, Text = LM("flyDesc"), Font = T.Mono, TextSize = 10,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = flyRow,
    })
    local flySwitch = mk("TextButton", {
        Size = UDim2.fromOffset(46, 24), Position = UDim2.new(1, -58, 0.5, -12),
        BackgroundColor3 = T.Border, Text = "", AutoButtonColor = false, Parent = flyRow,
    })
    corner(flySwitch, 12)
    local flyKnob = mk("Frame", {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = T.Muted, BorderSizePixel = 0, Parent = flySwitch,
    })
    corner(flyKnob, 9)
    local function renderFly(state)
        TweenService:Create(flySwitch, TFast, { BackgroundColor3 = state and T.Accent or T.Border }):Play()
        TweenService:Create(flyKnob, TFast, {
            Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
            BackgroundColor3 = state and T.Text or T.Muted,
        }):Play()
    end
    flySwitch.MouseButton1Click:Connect(function()
        local ok, newState = pcall(function() return b2.toggleFly and b2.toggleFly() end)
        if not ok then diagPush("fly: " .. tostring(newState)) end
        renderFly(newState == true)
        State.Fly = (newState == true)
        Persist.save(State)
        toast(("%s · %s"):format(LM("fly"), State.Fly and L("toggleOn") or L("toggleOff")), State.Fly and "ok" or "muted")
    end)

    local subirDescer = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 44), BackgroundTransparency = 1,
        LayoutOrder = 3, Parent = pageMov,
    })
    local stopUp, stopDown
    local function makeHold(label, xPos, onStart)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(92, 36), Position = UDim2.new(0, xPos, 0, 4),
            BackgroundColor3 = T.Surface, Text = label, Font = T.UI, TextSize = 12,
            TextColor3 = T.Text, AutoButtonColor = false, Parent = subirDescer,
        })
        corner(b, 6); stroke(b, T.Border, 1)
        b.MouseButton1Down:Connect(function() pcall(onStart) end)
        local function stop()
            if stopUp then stopUp(); stopUp = nil end
            if stopDown then stopDown(); stopDown = nil end
        end
        b.MouseButton1Up:Connect(stop)
        b.MouseLeave:Connect(stop)
    end
    makeHold(LM("up"), 0, function() if b2.startUp then stopUp = b2.startUp() end end)
    makeHold(LM("down"), 100, function() if b2.startDown then stopDown = b2.startDown() end end)

    local flySpeedLabel
    local function setFlySpeed(v, silent)
        State.FlySpeed = math.max(1, v)
        if b2.setSpeed then pcall(b2.setSpeed, State.FlySpeed) end
        if flySpeedLabel then flySpeedLabel.Text = tostring(State.FlySpeed) end
        Persist.save(State)
        if not silent then toast(("%s · %d"):format(LM("speed"), State.FlySpeed), "muted") end
    end
    local spdRow = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 46), BackgroundColor3 = T.Surface,
        BorderSizePixel = 0, LayoutOrder = 4, Parent = pageMov,
    })
    corner(spdRow, 7); stroke(spdRow, T.Border, 1)
    mk("TextLabel", {
        Size = UDim2.new(0, 130, 1, 0), Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1, Text = LM("speed"), Font = T.UI, TextSize = 12,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = spdRow,
    })
    local minusBtn = mk("TextButton", {
        Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -126, 0.5, -14),
        BackgroundColor3 = T.Bg, Text = "−", Font = T.UI, TextSize = 15,
        TextColor3 = T.Text, AutoButtonColor = false, Parent = spdRow,
    })
    corner(minusBtn, 5); stroke(minusBtn, T.Border, 1)
    flySpeedLabel = mk("TextLabel", {
        Size = UDim2.fromOffset(44, 28), Position = UDim2.new(1, -94, 0.5, -14),
        BackgroundTransparency = 1, Text = tostring(State.FlySpeed), Font = T.Mono,
        TextSize = 13, TextColor3 = T.Text, Parent = spdRow,
    })
    local plusBtn = mk("TextButton", {
        Size = UDim2.fromOffset(30, 28), Position = UDim2.new(1, -46, 0.5, -14),
        BackgroundColor3 = T.Bg, Text = "+", Font = T.UI, TextSize = 15,
        TextColor3 = T.Text, AutoButtonColor = false, Parent = spdRow,
    })
    corner(plusBtn, 5); stroke(plusBtn, T.Border, 1)
    minusBtn.MouseButton1Click:Connect(function() setFlySpeed(State.FlySpeed - 1) end)
    plusBtn.MouseButton1Click:Connect(function() setFlySpeed(State.FlySpeed + 1) end)

    addSection(pageMov, L("sections").movement, 5)
    makeToggle(pageMov, LM("speedBoost"), LM("speedBoostDesc"),
        function() return State.SpeedBoost end,
        function(v) if b1.setSpeedBoost then b1.setSpeedBoost(v) end end, 6, "SpeedBoost")
    makeToggle(pageMov, LM("noclip"), LM("noclipDesc"),
        function() return State.Noclip end,
        function(v) if b1.setNoclip then b1.setNoclip(v) end end, 7, "Noclip")
    makeToggle(pageMov, LM("infJump"), LM("infJumpDesc"),
        function() return State.InfJump end,
        function(v) if b1.setInfJump then b1.setInfJump(v) end end, 8, "InfJump")

    -- ===== ABA ITENS =====
    addSection(pageItens, L("sections").collect, 1)
    makeToggle(pageItens, LM("itemAura"), LM("itemAuraDesc"),
        function() return State.ItemAura end,
        function(v) if b1.setItemAura then b1.setItemAura(v) end end, 2, "ItemAura")
    makeToggle(pageItens, LM("instantItem"), LM("instantItemDesc"),
        function() return State.InstantItem end,
        function(v) if b1.setInstantItem then b1.setInstantItem(v) end end, 3, "InstantItem")
    makeButton(pageItens, LM("collectAll"), LM("collectAllDesc"),
        function() if b1.collectAll then b1.collectAll() end end, 4)

    -- ===== ABA VISUAL =====
    addSection(pageVisual, L("sections").highlights, 1)
    makeToggle(pageVisual, LM("itemESP"), LM("itemESPDesc"),
        function() return State.ItemESP end,
        function(v) if b1.setItemESP then b1.setItemESP(v) end end, 2, "ItemESP")
    makeToggle(pageVisual, LM("playerESP"), LM("playerESPDesc"),
        function() return State.PlayerESP end,
        function(v) if b1.setPlayerESP then b1.setPlayerESP(v) end end, 3, "PlayerESP")
    makeButton(pageVisual, LM("landmines"), LM("landminesDesc"),
        function() if b1.visibleLandmines then b1.visibleLandmines() end end, 4)

    -- ===== ABA PERSONAGEM =====
    addSection(pagePerso, L("sections").protect, 1)
    makeToggle(pagePerso, LM("fallDmg"), LM("fallDmgDesc"),
        function() return State.RmvFallDamage end,
        function(v) if b1.setRmvFallDamage then b1.setRmvFallDamage(v) end end, 2, "RmvFallDamage")
    makeToggle(pagePerso, LM("hitCooldown"), LM("hitCooldownDesc"),
        function() return State.RmvHitCooldown end,
        function(v) if b1.setRmvHitCooldown then b1.setRmvHitCooldown(v) end end, 3, "RmvHitCooldown")
    makeButton(pagePerso, LM("stamina"), LM("staminaDesc"),
        function() if b1.infStamina then b1.infStamina() end end, 4)
    makeButton(pagePerso, LM("inventory"), LM("inventoryDesc"),
        function() if b1.infInventory then b1.infInventory() end end, 5)

    -- ===== ABA MAPA + DIAGNÓSTICO =====
    addSection(pageMapa, L("sections").env, 1)
    makeButton(pageMapa, LM("fullBright"), LM("fullBrightDesc"),
        function() if b1.fullBright then b1.fullBright() end end, 2)
    makeButton(pageMapa, LM("safeZone"), LM("safeZoneDesc"),
        function() if b1.safeZone then b1.safeZone() end end, 3)

    addSection(pageMapa, L("sections").diag, 4)
    local diagToggle = makeToggle(pageMapa, LM("diagLog"), LM("diagLogDesc"),
        function() return State.DiagLog end,
        function(v) State.DiagLog = v end, 5, "DiagLog")

    local diagBox = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 80), BackgroundColor3 = T.Surface,
        BorderSizePixel = 0, LayoutOrder = 6, Parent = pageMapa,
    })
    corner(diagBox, 6); stroke(diagBox, T.Border, 1)
    local diagText = mk("TextLabel", {
        Size = UDim2.new(1, -16, 1, -12), Position = UDim2.new(0, 8, 0, 6),
        BackgroundTransparency = 1, Text = "—", Font = T.Mono, TextSize = 10,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = diagBox,
    })
    State._onDiag = function()
        diagText.Text = (#DiagLogs > 0) and table.concat(DiagLogs, "\n") or "—"
    end

    -- Tema + idioma
    local function refreshThemeStatic()
        -- aplica tema aos elementos estáticos principais
        local src = Themes[ThemeName] or Themes.Dark
        window.BackgroundColor3 = src.Bg
        top.BackgroundColor3 = src.Bg
        side.BackgroundColor3 = src.Surface
        footer.BackgroundColor3 = src.Surface
        brandLabel.TextColor3 = src.Text
        badgeLabel.TextColor3 = src.Muted
        activeLine.BackgroundColor3 = src.Accent
        fab.BackgroundColor3 = src.Surface
        fabInnerColorize(src.Moon)
    end

    -- Atualiza cor do ícone da lua
    local function fabInnerColorize(color)
        for _, d in ipairs(fab:GetDescendants()) do
            if d:IsA("Frame") and d ~= fab and d.BackgroundColor3 ~= T.Bg then
                d.BackgroundColor3 = color
            end
        end
    end

    themeBtn.MouseButton1Click:Connect(function()
        local nextTheme = (ThemeName == "Dark") and "Moonlight" or "Dark"
        applyTheme(nextTheme)
        State.Theme = nextTheme
        Persist.save(State)
        toast("Tema: " .. nextTheme, "muted")
    end)

    langBtn.MouseButton1Click:Connect(function()
        Lang = (Lang == "pt") and "en" or "pt"
        State.Lang = Lang
        Persist.save(State)
        langBtn.Text = (Lang == "pt") and "PT" or "EN"
        toast("Idioma: " .. Lang:upper(), "muted")
    end)

    -- Footer
    local footer = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 1, -26),
        BackgroundColor3 = T.Surface, BorderSizePixel = 0, Parent = window,
    })
    mk("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = footer })
    local dot = mk("Frame", {
        Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 12, 0.5, -3),
        BackgroundColor3 = T.Ok, BorderSizePixel = 0, Parent = footer,
    })
    corner(dot, 3)
    local statusLabel = mk("TextLabel", {
        Size = UDim2.new(0, 160, 1, 0), Position = UDim2.new(0, 24, 0, 0),
        BackgroundTransparency = 1, Text = L("online"), Font = T.Mono, TextSize = 10,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = footer,
    })
    local metrics = mk("TextLabel", {
        Size = UDim2.new(0, 300, 1, 0), Position = UDim2.new(1, -310, 0, 0),
        BackgroundTransparency = 1, Text = "", Font = T.Mono, TextSize = 10,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = footer,
    })

    pages[activeTab].Visible = true
    local cb = tabButtons[activeTab]
    TweenService:Create(cb, TFast, { BackgroundColor3 = T.Accent, TextColor3 = T.Bg }):Play()

    -- restaura persistência
    local saved = Persist.load()
    if type(saved) == "table" then
        if type(saved.FlySpeed) == "number" then setFlySpeed(saved.FlySpeed, true) end
        if saved.Theme then applyTheme(saved.Theme); State.Theme = saved.Theme end
        if saved.Lang and Locale[saved.Lang] then Lang = saved.Lang; State.Lang = Lang; langBtn.Text = (Lang == "pt") and "PT" or "EN" end
        if saved.DiagLog ~= nil then State.DiagLog = saved.DiagLog == true end
        for _, key in ipairs({ "SpeedBoost", "Noclip", "RmvFallDamage", "ItemAura", "InstantItem", "ItemESP", "PlayerESP", "RmvHitCooldown", "InfJump" }) do
            if saved[key] == true then
                State[key] = true
                local fn = ({
                    SpeedBoost = function(v) if b1.setSpeedBoost then b1.setSpeedBoost(v) end end,
                    Noclip = function(v) if b1.setNoclip then b1.setNoclip(v) end end,
                    RmvFallDamage = function(v) if b1.setRmvFallDamage then b1.setRmvFallDamage(v) end end,
                    ItemAura = function(v) if b1.setItemAura then b1.setItemAura(v) end end,
                    InstantItem = function(v) if b1.setInstantItem then b1.setInstantItem(v) end end,
                    ItemESP = function(v) if b1.setItemESP then b1.setItemESP(v) end end,
                    PlayerESP = function(v) if b1.setPlayerESP then b1.setPlayerESP(v) end end,
                    RmvHitCooldown = function(v) if b1.setRmvHitCooldown then b1.setRmvHitCooldown(v) end end,
                    InfJump = function(v) if b1.setInfJump then b1.setInfJump(v) end end,
                })[key]
                if fn then pcall(fn, true) end
            end
        end
    end

    -- loop de métricas
    local acc = 0
    track(RunService.Heartbeat:Connect(function(dt)
        fpsCounter += 1
        acc += dt
        if acc >= 1 then
            fpsValue = math.floor(fpsCounter / acc)
            fpsCounter = 0; acc = 0
            local mem = getMemoryMB()
            local ping = getPing()
            metrics.Text = ("FPS %d · MEM %.1fMB · PING %s"):format(
                fpsValue, mem, ping >= 0 and (ping .. "ms") or "n/a"
            )
            statusLabel.Text = L("online")
        end
    end))

    -- API global + cleanup completo
    local api = {
        gui = gui,
        fab = fab,
        theme = function(name) applyTheme(name); State.Theme = name; Persist.save(State); refreshThemeStatic() end,
        lang = function(code) if Locale[code] then Lang = code; State.Lang = code; Persist.save(State) end end,
        Destroy = function()
            for _, conn in ipairs(Connections) do
                pcall(function() conn:Disconnect() end)
            end
            table.clear(Connections)
            if State.Backend2 and State.Backend2.stopFly then pcall(State.Backend2.stopFly) end
            pcall(function() gui:Destroy() end)
            getgenv().MOON_HUB = nil
        end,
        Toggle = function()
            toggleWindow()
        end,
    }
    getgenv().MOON_HUB = api
    return api
end

-- ==========================================================
-- [12] BOOTSTRAP
-- ==========================================================
task.spawn(function()
    pcall(runBackend1)
    pcall(runBackend2)
    runSplash(function()
        local ok, err = pcall(buildMain)
        if not ok then
            warn("[MOON] erro ao montar interface: " .. tostring(err))
        end
    end)
end)
