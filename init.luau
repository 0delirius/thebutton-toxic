--!nonstrict
-- ==========================================================
-- MOON HUB v2.8 — Repaginada visual + correções de drag/FAB/minimizar
-- Backend 1: The Button (baconhackoff) — 100% preservado
-- Backend 2: FLY GUI V3 (Xneo) — 100% preservado
-- Backend 3: Fling — intocado
-- Backend 4: TP para jogador — exclusivo
-- ==========================================================

local SPLASH_MUSIC_ID = "rbxassetid://73141977755863"
local SPLASH_MUSIC_VOLUME = 2.5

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

local LocalPlayer = Players.LocalPlayer
local plr = LocalPlayer

-- ==========================================================
-- AMBIENTE SEGURO
-- ==========================================================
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
-- TEMA MOON v2.8
-- ==========================================================
local T = {
    Bg        = Color3.fromRGB(10, 10, 14),
    Surface   = Color3.fromRGB(18, 18, 24),
    Surface2  = Color3.fromRGB(24, 24, 32),
    Hover     = Color3.fromRGB(30, 30, 40),
    Border    = Color3.fromRGB(36, 36, 48),
    Text      = Color3.fromRGB(240, 240, 246),
    Muted     = Color3.fromRGB(136, 136, 152),
    Accent    = Color3.fromRGB(100, 138, 214),
    Ok        = Color3.fromRGB(63, 185, 80),
    Warn      = Color3.fromRGB(210, 153, 34),
    Err       = Color3.fromRGB(248, 81, 73),
    Moon      = Color3.fromRGB(176, 196, 245),
    Mono      = Enum.Font.Code,
    UI        = Enum.Font.GothamMedium,
}
local TFast   = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TSmooth = TweenInfo.new(0.20, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local TSlide  = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TPulse  = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local TMin    = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local BASE_W, BASE_H = 780, 500
local MIN_H = 44

-- ==========================================================
-- HELPERS
-- ==========================================================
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

local function getViewport(): Vector2
    local cam = workspace.CurrentCamera
    return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end

local function applyResponsive(root)
    local cam = workspace.CurrentCamera
    local function update()
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local s = math.clamp(math.min(vp.X / (BASE_W * 1.40), vp.Y / (BASE_H * 1.40)), 0.64, 1)
        local sc = root:FindFirstChildOfClass("UIScale") or mk("UIScale", { Parent = root })
        sc.Scale = s
    end
    update()
    if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(update) end
end

local function getScale(win: Frame): number
    local sc = win:FindFirstChildOfClass("UIScale")
    return (sc and sc.Scale) or 1
end

local function clampOffset(x: number, y: number, w: number, h: number, vp: Vector2, margin: number): Vector2
    margin = margin or 8
    local minX, minY = margin, margin
    local maxX = math.max(minX, vp.X - w - margin)
    local maxY = math.max(minY, vp.Y - h - margin)
    return Vector2.new(math.clamp(x, minX, maxX), math.clamp(y, minY, maxY))
end

local function currentTopLeft(win: Frame): Vector2
    local ap = win.AbsolutePosition
    local sz = win.AbsoluteSize
    return Vector2.new(ap.X + sz.X * win.AnchorPoint.X, ap.Y + sz.Y * win.AnchorPoint.Y)
end

local function isInside(rectPos: Vector2, rectSize: Vector2, point: Vector2)
    return point.X >= rectPos.X and point.X <= rectPos.X + rectSize.X
       and point.Y >= rectPos.Y and point.Y <= rectPos.Y + rectSize.Y
end

local function tweenCanvasSmooth(scrollFrame: ScrollingFrame, targetY: number, duration: number)
    task.spawn(function()
        local start = scrollFrame.CanvasPosition
        local goal = Vector2.new(start.X, targetY)
        local t0 = os.clock()
        while os.clock() - t0 < duration do
            local a = (os.clock() - t0) / duration
            local eased = 0.5 - 0.5 * math.cos(math.pi * a)
            scrollFrame.CanvasPosition = start:Lerp(goal, eased)
            RunService.Heartbeat:Wait()
        end
        if scrollFrame.Parent then
            scrollFrame.CanvasPosition = goal
        end
    end)
end

local function buildMoonIcon(parent, size, color, pulsing)
    local holder = mk("Frame", {
        Size = UDim2.fromOffset(size, size),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        Parent = parent,
    })
    local main = mk("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Parent = holder,
    })
    corner(main, size)
    main.ZIndex = 1

    local cut = mk("Frame", {
        Size = UDim2.fromScale(0.86, 0.86),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.72, 0.36),
        BackgroundColor3 = T.Bg,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Parent = holder,
    })
    corner(cut, size)
    cut.ZIndex = 2

    if pulsing then
        task.spawn(function()
            while holder.Parent do
                TweenService:Create(main, TPulse, { BackgroundTransparency = 0.45 }):Play()
                task.wait(1.2)
                if not holder.Parent then break end
                TweenService:Create(main, TPulse, { BackgroundTransparency = 0 }):Play()
                task.wait(1.2)
            end
        end)
    end
    return holder
end

-- ==========================================================
-- MÉTRICAS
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
-- ESTADO COMPARTILHADO
-- ==========================================================
local State = {
    SpeedBoost = false, Noclip = false, RmvFallDamage = false,
    ItemAura = false, InstantItem = false, ItemESP = false,
    PlayerESP = false, RmvHitCooldown = false, InfJump = false,
    Fly = false, FlySpeed = 1,
    Fling = false,
}

-- ==========================================================
-- BACKEND 1 — The Button (intocado)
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
            h:GetAttributeChangedSignal("HitCooldown"):Connect(function()
                if Options.RmvHitCooldown.Value then h:SetAttribute("HitCooldown", false) end
            end)
        end
    end

    local function updateItemESP()
        if Options.ItemESP.Value then
            for _, item in pairs(game:GetService("Workspace"):GetChildren()) do createESP(item) end
        else
            clearESP()
        end
    end

    game:GetService("Workspace").ChildAdded:Connect(function(obj)
        if Options.ItemESP.Value then createESP(obj) end
    end)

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
-- BACKEND 2 — FLY GUI V3 (intocado)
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
        return function() moving = false end
    end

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
    }
end

-- ==========================================================
-- BACKEND 3 — Fling (intocado)
-- ==========================================================
local function runBackend3()
    local flinging = false
    local flingDiedConn = nil

    local function getRoot(char)
        return char and char:FindFirstChild("HumanoidRootPart")
    end

    local function stopFling()
        if flingDiedConn then
            pcall(function() flingDiedConn:Disconnect() end)
            flingDiedConn = nil
        end
        flinging = false
        task.wait(0.1)
        local speakerChar = LocalPlayer.Character
        if not speakerChar or not getRoot(speakerChar) then return end
        for _, v in next, speakerChar:GetDescendants() do
            if v:IsA("BasePart") then
                pcall(function()
                    v.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5)
                    v.Massless = false
                    v.Velocity = Vector3.zero
                end)
            elseif v:IsA("BodyAngularVelocity") then
                v:Destroy()
            end
        end
    end

    local function startFling()
        flinging = false
        local speaker = LocalPlayer
        local char = speaker.Character
        if not char then return end

        for _, child in next, char:GetDescendants() do
            if child:IsA("BasePart") then
                pcall(function()
                    child.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
                end)
            end
        end

        task.wait(0.1)
        local root = getRoot(char)
        if not root then return end

        local existing = root:FindFirstChild("MOON_Fling")
        if existing then existing:Destroy() end

        local bambam = Instance.new("BodyAngularVelocity")
        bambam.Name = "MOON_Fling"
        bambam.Parent = root
        bambam.AngularVelocity = Vector3.new(0, 99999, 0)
        bambam.MaxTorque = Vector3.new(0, math.huge, 0)
        bambam.P = math.huge

        for _, v in next, char:GetChildren() do
            if v:IsA("BasePart") then
                pcall(function()
                    v.Massless = true
                    v.Velocity = Vector3.zero
                end)
            end
        end

        flinging = true
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            flingDiedConn = hum.Died:Connect(function()
                stopFling()
            end)
        end

        task.spawn(function()
            repeat
                if not bambam or not bambam.Parent then break end
                pcall(function()
                    bambam.AngularVelocity = Vector3.new(0, 99999, 0)
                end)
                task.wait(0.2)
                if not bambam or not bambam.Parent then break end
                pcall(function()
                    bambam.AngularVelocity = Vector3.new(0, 0, 0)
                end)
                task.wait(0.1)
            until flinging == false
        end)
    end

    State.Backend3 = {
        setFling = function(v)
            if v then startFling() else stopFling() end
        end,
    }
end

-- ==========================================================
-- BACKEND 4 — TP para jogador (exclusivo)
-- ==========================================================
local function runBackend4()
    local savedCFrame = nil

    local function getRoot(character)
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    local function tpTo(targetPlayer)
        if not targetPlayer or targetPlayer == LocalPlayer then return false end
        local myChar = LocalPlayer.Character
        local myRoot = getRoot(myChar)
        if not myRoot then return false end
        local targetChar = targetPlayer.Character
        local targetRoot = getRoot(targetChar)
        if not targetRoot then return false end
        savedCFrame = myRoot.CFrame
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
        return true
    end

    local function returnToStart()
        local myChar = LocalPlayer.Character
        local myRoot = getRoot(myChar)
        if not myRoot or not savedCFrame then return false end
        myRoot.CFrame = savedCFrame
        savedCFrame = nil
        return true
    end

    State.Backend4 = {
        tpTo = tpTo,
        returnToStart = returnToStart,
        hasSaved = function() return savedCFrame ~= nil end,
    }
end

-- ==========================================================
-- SPLASH 2.8s
-- ==========================================================
local function runSplash(onDone)
    local gui = mk("ScreenGui", {
        Name = "MOON_Splash", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 99999, Parent = ParentGui,
    })
    protectGui(gui)

    local music
    if SPLASH_MUSIC_ID ~= "" then
        music = mk("Sound", {
            SoundId = SPLASH_MUSIC_ID,
            Volume = 0,
            Looped = false,
            Parent = gui,
        })
        pcall(function() music:Play() end)
        TweenService:Create(music, TweenInfo.new(0.8, Enum.EasingStyle.Sine), { Volume = SPLASH_MUSIC_VOLUME }):Play()
    end

    local holder = mk("Frame", {
        Size = UDim2.fromOffset(BASE_W, BASE_H),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        Parent = gui,
    })
    applyResponsive(holder)

    local bg = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = T.Bg, BorderSizePixel = 0,
        BackgroundTransparency = 0, Parent = holder,
    })
    corner(bg, 10); stroke(bg, T.Border, 1)

    for i = 0, 27 do
        mk("Frame", {
            Size = UDim2.new(0, 1, 1, 0),
            Position = UDim2.new(0, i * 28, 0, 0),
            BackgroundColor3 = T.Text,
            BackgroundTransparency = 0.975,
            BorderSizePixel = 0, Parent = bg,
        })
    end

    local box = mk("Frame", {
        Size = UDim2.fromOffset(460, 170), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = bg,
    })

    local logo = mk("Frame", {
        Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Parent = box,
    })
    buildMoonIcon(logo, 30, T.Moon, true)

    mk("TextLabel", {
        Size = UDim2.new(1, -56, 0, 28), Position = UDim2.new(0, 56, 0, 0),
        BackgroundTransparency = 1, Text = "MOON", Font = T.UI, TextSize = 24,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = box,
    })
    mk("TextLabel", {
        Size = UDim2.new(1, -56, 0, 14), Position = UDim2.new(0, 56, 0, 28),
        BackgroundTransparency = 1, Text = "Hub de módulos · preparando o ambiente", Font = T.Mono,
        TextSize = 12, TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = box,
    })

    local barBg = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0, 64),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = box,
    })
    corner(barBg, 1)
    local barFill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = T.Accent, BorderSizePixel = 0, Parent = barBg,
    })
    corner(barFill, 1)

    local log = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, -82), Position = UDim2.new(0, 0, 0, 82),
        BackgroundTransparency = 1, Text = "", Font = T.Mono, TextSize = 13,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = box,
    })

    task.spawn(function()
        local steps = {
            { "Iniciando...", 0.55 },
            { "Preparando...", 0.60 },
            { "Verificando...", 0.60 },
            { "Pronto", 0.55 },
        }
        local lines = {}
        for i, step in ipairs(steps) do
            table.insert(lines, "• " .. step[1])
            log.Text = table.concat(lines, "\n")
            TweenService:Create(barFill, TweenInfo.new(step[2], Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
                { Size = UDim2.fromScale(i / #steps, 1) }):Play()
            task.wait(step[2])
        end
        task.wait(0.15)

        if music then
            TweenService:Create(music, TweenInfo.new(0.5, Enum.EasingStyle.Sine), { Volume = 0 }):Play()
        end
        TweenService:Create(bg, TSmooth, { BackgroundTransparency = 1 }):Play()
        for _, d in ipairs(box:GetDescendants()) do
            if d:IsA("TextLabel") then
                TweenService:Create(d, TSmooth, { TextTransparency = 1 }):Play()
            elseif d:IsA("Frame") then
                TweenService:Create(d, TSmooth, { BackgroundTransparency = 1 }):Play()
            end
        end
        task.wait(0.45)
        if music then pcall(function() music:Stop() end) end
        gui:Destroy()
        if onDone then onDone() end
    end)
end

-- ==========================================================
-- UI PRINCIPAL — MOON HUB v2.8
-- ==========================================================
local function buildMain()
    local gui = mk("ScreenGui", {
        Name = "MOON_HUB", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 10000, Parent = ParentGui,
    })
    protectGui(gui)

    -- ===== FAB =====
    local fab = mk("TextButton", {
        Name = "MOON_FAB", Size = UDim2.fromOffset(48, 48),
        Position = UDim2.fromOffset(18, 88),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = T.Surface, BackgroundTransparency = 0.12,
        Text = "", AutoButtonColor = false, Parent = gui,
    })
    corner(fab, 24); stroke(fab, T.Moon, 1, 0.2)
    buildMoonIcon(fab, 20, T.Moon, true)

    local fabDragging = false
    local fabStartCursor = Vector2.zero
    local fabStartTopLeft = Vector2.zero

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local pt = Vector2.new(input.Position.X, input.Position.Y)
        local fpos = Vector2.new(fab.AbsolutePosition.X, fab.AbsolutePosition.Y)
        local fsz  = Vector2.new(fab.AbsoluteSize.X, fab.AbsoluteSize.Y)
        if isInside(fpos, fsz, pt) then
            fabDragging = true
            fabStartCursor = pt
            fabStartTopLeft = fpos
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not fabDragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local d = cur - fabStartCursor
        local vp = getViewport()
        local p = clampOffset(fabStartTopLeft.X + d.X, fabStartTopLeft.Y + d.Y, 48, 48, vp, 8)
        fab.Position = UDim2.fromOffset(p.X, p.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            fabDragging = false
        end
    end)

    -- ===== JANELA =====
    local window = mk("Frame", {
        Size = UDim2.fromOffset(BASE_W, BASE_H),
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = T.Bg, BorderSizePixel = 0,
        ClipsDescendants = true, Parent = gui,
    })
    corner(window, 10); stroke(window, T.Border, 1)
    applyResponsive(window)

    -- Posição inicial centralizada
    task.defer(function()
        task.wait(0.05)
        local vp = getViewport()
        local sz = window.AbsoluteSize
        local center = clampOffset((vp.X - sz.X) / 2, (vp.Y - sz.Y) / 2, sz.X, sz.Y, vp, 8)
        window.Position = UDim2.fromOffset(center.X, center.Y)
    end)

    mk("Frame", {
        Size = UDim2.new(1, -20, 0, 1), Position = UDim2.new(0, 10, 0, 0),
        BackgroundColor3 = T.Moon, BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = window,
    })

    for i = 0, 27 do
        mk("Frame", {
            Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0, i * 28, 0, 0),
            BackgroundColor3 = T.Text, BackgroundTransparency = 0.975,
            BorderSizePixel = 0, Parent = window,
        })
    end

    local windowVisible = true
    fab.MouseButton1Click:Connect(function()
        windowVisible = not windowVisible
        window.Visible = windowVisible
        TweenService:Create(fab, TFast, {
            BackgroundColor3 = windowVisible and T.Surface or T.Hover,
            BackgroundTransparency = windowVisible and 0.12 or 0.04,
        }):Play()
    end)

    -- ===== TOPBAR =====
    local top = mk("Frame", { Size = UDim2.new(1, 0, 0, MIN_H), BackgroundColor3 = T.Bg, BorderSizePixel = 0, Parent = window })

    local dragging = false
    local dragStartCursor = Vector2.zero
    local dragStartTopLeft = Vector2.zero
    local dragStartScale = 1

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local pt = Vector2.new(input.Position.X, input.Position.Y)
        local tpos = Vector2.new(top.AbsolutePosition.X, top.AbsolutePosition.Y)
        local tsz  = Vector2.new(top.AbsoluteSize.X, top.AbsoluteSize.Y)
        if not isInside(tpos, tsz, pt) then return end
        local ctrlRight = tpos.X + tsz.X
        if pt.X > ctrlRight - 130 and pt.Y > tpos.Y + 4 and pt.Y < tpos.Y + tsz.Y - 4 then
            return
        end
        dragging = true
        dragStartCursor = pt
        dragStartTopLeft = currentTopLeft(window)
        dragStartScale = getScale(window)
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local dScreen = cur - dragStartCursor
        local dLayout = dScreen / dragStartScale
        local vp = getViewport()
        local sz = window.AbsoluteSize
        local p = clampOffset(dragStartTopLeft.X + dLayout.X, dragStartTopLeft.Y + dLayout.Y, sz.X, sz.Y, vp, 8)
        window.Position = UDim2.fromOffset(p.X, p.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local logo = mk("Frame", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(0, 16, 0.5, -12),
        BackgroundTransparency = 1, Parent = top,
    })
    buildMoonIcon(logo, 18, T.Moon, true)

    mk("TextLabel", {
        Size = UDim2.new(0, 90, 1, 0), Position = UDim2.new(0, 46, 0, 0),
        BackgroundTransparency = 1, Text = "MOON", Font = T.UI, TextSize = 17,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = top,
    })
    local badge = mk("Frame", {
        Size = UDim2.fromOffset(42, 16), Position = UDim2.new(0, 100, 0.5, -8),
        BackgroundColor3 = T.Surface, Parent = top,
    })
    corner(badge, 4)
    mk("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "v2.8",
        Font = T.Mono, TextSize = 10, TextColor3 = T.Muted, Parent = badge,
    })

    local function ctrl(txt, xOff, cb)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(36, 30), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOff, 0.5, 0),
            BackgroundColor3 = T.Surface, Text = txt, Font = T.UI, TextSize = 14,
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

    -- Guarda posição antes de minimizar para restaurar
    local savedPosBeforeMin = nil
    local minimized = false
    ctrl("−", -86, function()
        minimized = not minimized
        local vp = getViewport()
        if minimized then
            savedPosBeforeMin = window.Position
            for _, ch in ipairs(window:GetChildren()) do
                if ch:IsA("Frame") and ch ~= top then
                    ch.Visible = false
                end
            end
            -- anima o size encolhendo (de baixo p/ cima)
            TweenService:Create(window, TMin, { Size = UDim2.fromOffset(BASE_W, MIN_H) }):Play()
            task.delay(0.18, function()
                local sz = window.AbsoluteSize
                local p = clampOffset(window.Position.X.Offset, window.Position.Y.Offset, sz.X, sz.Y, vp, 8)
                window.Position = UDim2.fromOffset(p.X, p.Y)
            end)
        else
            window.Size = UDim2.fromOffset(BASE_W, BASE_H)
            for _, ch in ipairs(window:GetChildren()) do
                if ch:IsA("Frame") and ch ~= top then
                    ch.Visible = true
                end
            end
            task.defer(function()
                if savedPosBeforeMin then
                    window.Position = savedPosBeforeMin
                    savedPosBeforeMin = nil
                end
                local sz = window.AbsoluteSize
                local p = clampOffset(window.Position.X.Offset, window.Position.Y.Offset, sz.X, sz.Y, vp, 8)
                window.Position = UDim2.fromOffset(p.X, p.Y)
            end)
        end
    end)
    ctrl("×", -44, function()
        window.Visible = false
        windowVisible = false
        TweenService:Create(fab, TFast, { BackgroundColor3 = T.Hover, BackgroundTransparency = 0.04 }):Play()
    end)

    mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = top })

    -- Clamp no resize
    local cam = workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            local vp = cam.ViewportSize
            local wsz = window.AbsoluteSize
            local p = clampOffset(window.Position.X.Offset, window.Position.Y.Offset, wsz.X, wsz.Y, vp, 8)
            window.Position = UDim2.fromOffset(p.X, p.Y)
            local fp = clampOffset(fab.AbsolutePosition.X, fab.AbsolutePosition.Y, 48, 48, vp, 8)
            fab.Position = UDim2.fromOffset(fp.X, fp.Y)
        end)
    end

    -- ===== SIDEBAR =====
    local side = mk("Frame", {
        Size = UDim2.new(0, 148, 1, -74), Position = UDim2.new(0, 0, 0, MIN_H),
        BackgroundColor3 = T.Surface, BorderSizePixel = 0, Parent = window,
    })
    mk("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = side })

    local activeLine = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 32), Position = UDim2.new(0, 0, 0, 16),
        BackgroundColor3 = T.Moon, BorderSizePixel = 0, Parent = side,
    })
    corner(activeLine, 1)

    -- ===== CONTENT =====
    local content = mk("Frame", {
        Size = UDim2.new(1, -149, 1, -75), Position = UDim2.new(0, 149, 0, MIN_H),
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
            PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 20),
            PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18),
            Parent = p,
        })
        mk("UIListLayout", {
            Padding = UDim.new(0, 14),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = p,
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
        { id = "Movimento",  label = "Movimento" },
        { id = "Itens",      label = "Itens" },
        { id = "Visual",     label = "Visual" },
        { id = "Personagem", label = "Personagem" },
        { id = "Mapa",       label = "Mapa" },
    }

    local function setTab(tab, idx)
        if activeTab == tab then return end
        pages[activeTab].Visible = false
        pages[tab].Visible = true
        activeTab = tab
        TweenService:Create(activeLine, TSlide, {
            Position = UDim2.new(0, 0, 0, 16 + (idx - 1) * 48),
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
            Size = UDim2.new(1, -20, 0, 42),
            Position = UDim2.new(0, 12, 0, 13 + (idx - 1) * 48),
            BackgroundColor3 = T.Surface,
            Text = t.label, Font = T.UI, TextSize = 14,
            TextColor3 = T.Muted, AutoButtonColor = false, Parent = side,
        })
        corner(b, 6)
        tabButtons[t.id] = b
        b.MouseButton1Click:Connect(function() setTab(t.id, idx) end)
    end

    local function addSection(page, title, order)
        mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
            Text = title, Font = T.Mono, TextSize = 11,
            TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = order, Parent = page,
        })
    end

    local function makeToggle(page, title, desc, getter, setter, order)
        local row = mk("Frame", {
            Size = UDim2.new(1, -4, 0, 66),
            BackgroundColor3 = T.Surface, BorderSizePixel = 0,
            LayoutOrder = order, Parent = page,
        })
        corner(row, 8); stroke(row, T.Border, 1)
        mk("TextLabel", {
            Size = UDim2.new(1, -94, 0, 18), Position = UDim2.new(0, 18, 0, 12),
            BackgroundTransparency = 1, Text = title, Font = T.UI, TextSize = 15,
            TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
        })
        if desc and desc ~= "" then
            mk("TextLabel", {
                Size = UDim2.new(1, -94, 0, 14), Position = UDim2.new(0, 18, 0, 38),
                BackgroundTransparency = 1, Text = desc, Font = T.Mono, TextSize = 12,
                TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
        end
        local sw = mk("TextButton", {
            Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -62, 0.5, -13),
            BackgroundColor3 = T.Border, Text = "", AutoButtonColor = false, Parent = row,
        })
        corner(sw, 13)
        local knob = mk("Frame", {
            Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 3, 0.5, -10),
            BackgroundColor3 = T.Muted, BorderSizePixel = 0, Parent = sw,
        })
        corner(knob, 10)
        local function render(state)
            TweenService:Create(sw, TFast, { BackgroundColor3 = state and T.Accent or T.Border }):Play()
            TweenService:Create(knob, TFast, {
                Position = state and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
                BackgroundColor3 = state and T.Text or T.Muted,
            }):Play()
        end
        sw.MouseButton1Click:Connect(function()
            local newState = not getter()
            setter(newState)
            render(newState)
        end)
        render(getter())
        return row
    end

    local function makeButton(page, title, desc, cb, order)
        local row = mk("Frame", {
            Size = UDim2.new(1, -4, 0, 62),
            BackgroundColor3 = T.Surface, BorderSizePixel = 0,
            LayoutOrder = order, Parent = page,
        })
        corner(row, 8); stroke(row, T.Border, 1)
        mk("TextLabel", {
            Size = UDim2.new(1, -94, 0, 18), Position = UDim2.new(0, 18, 0, 10),
            BackgroundTransparency = 1, Text = title, Font = T.UI, TextSize = 15,
            TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
        })
        if desc and desc ~= "" then
            mk("TextLabel", {
                Size = UDim2.new(1, -94, 0, 14), Position = UDim2.new(0, 18, 0, 36),
                BackgroundTransparency = 1, Text = desc, Font = T.Mono, TextSize = 12,
                TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
            })
        end
        local btn = mk("TextButton", {
            Size = UDim2.fromOffset(66, 28), Position = UDim2.new(1, -78, 0.5, -14),
            BackgroundColor3 = T.Accent, Text = "AÇÃO", Font = T.Mono, TextSize = 12,
            TextColor3 = T.Bg, AutoButtonColor = false, Parent = row,
        })
        corner(btn, 5)
        btn.MouseButton1Click:Connect(function()
            cb()
            btn.Text = "OK"
            task.delay(0.6, function() btn.Text = "AÇÃO" end)
        end)
        return row
    end

    local b1 = State.Backend1 or {}
    local b2 = State.Backend2 or {}
    local b3 = State.Backend3 or {}
    local b4 = State.Backend4 or {}

    -- ===== ABA MOVIMENTO =====
    addSection(pageMov, "VOO", 1)

    local flyRow = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 66), BackgroundColor3 = T.Surface,
        BorderSizePixel = 0, LayoutOrder = 2, Parent = pageMov,
    })
    corner(flyRow, 8); stroke(flyRow, T.Border, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -94, 0, 18), Position = UDim2.new(0, 18, 0, 12),
        BackgroundTransparency = 1, Text = "Fly", Font = T.UI, TextSize = 15,
        TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = flyRow,
    })
    mk("TextLabel", {
        Size = UDim2.new(1, -94, 0, 14), Position = UDim2.new(0, 18, 0, 38),
        BackgroundTransparency = 1, Text = "voa pelo mapa usando o controle de movimento", Font = T.Mono, TextSize = 12,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = flyRow,
    })
    local flySwitch = mk("TextButton", {
        Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -62, 0.5, -13),
        BackgroundColor3 = T.Border, Text = "", AutoButtonColor = false, Parent = flyRow,
    })
    corner(flySwitch, 13)
    local flyKnob = mk("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 3, 0.5, -10),
        BackgroundColor3 = T.Muted, BorderSizePixel = 0, Parent = flySwitch,
    })
    corner(flyKnob, 10)
    local function renderFly(state)
        TweenService:Create(flySwitch, TFast, { BackgroundColor3 = state and T.Accent or T.Border }):Play()
        TweenService:Create(flyKnob, TFast, {
            Position = state and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
            BackgroundColor3 = state and T.Text or T.Muted,
        }):Play()
    end
    flySwitch.MouseButton1Click:Connect(function()
        local newState = b2.toggleFly and b2.toggleFly()
        renderFly(newState == true)
    end)

    local subirDescer = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 48), BackgroundTransparency = 1,
        LayoutOrder = 3, Parent = pageMov,
    })
    local stopUp, stopDown
    local function makeHold(label, xPos, onStart)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(100, 42), Position = UDim2.new(0, xPos, 0, 3),
            BackgroundColor3 = T.Surface, Text = label, Font = T.UI, TextSize = 14,
            TextColor3 = T.Text, AutoButtonColor = false, Parent = subirDescer,
        })
        corner(b, 6); stroke(b, T.Border, 1)
        b.MouseButton1Down:Connect(function() onStart() end)
        local function stop()
            if stopUp then stopUp(); stopUp = nil end
            if stopDown then stopDown(); stopDown = nil end
        end
        b.MouseButton1Up:Connect(stop)
        b.MouseLeave:Connect(stop)
    end
    makeHold("Subir", 0, function() if b2.startUp then stopUp = b2.startUp() end end)
    makeHold("Descer", 108, function() if b2.startDown then stopDown = b2.startDown() end end)

    local flySpeedLabel
    local function setFlySpeed(v)
        State.FlySpeed = math.max(1, v)
        if b2.setSpeed then b2.setSpeed(State.FlySpeed) end
        if flySpeedLabel then flySpeedLabel.Text = tostring(State.FlySpeed) end
    end
    local spdRow = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 56), BackgroundColor3 = T.Surface,
        BorderSizePixel = 0, LayoutOrder = 4, Parent = pageMov,
    })
    corner(spdRow, 8); stroke(spdRow, T.Border, 1)
    mk("TextLabel", {
        Size = UDim2.new(0, 140, 1, 0), Position = UDim2.new(0, 18, 0, 0),
        BackgroundTransparency = 1, Text = "Fly Speed", Font = T.UI, TextSize = 14,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = spdRow,
    })
    local minusBtn = mk("TextButton", {
        Size = UDim2.fromOffset(34, 32), Position = UDim2.new(1, -140, 0.5, -16),
        BackgroundColor3 = T.Bg, Text = "−", Font = T.UI, TextSize = 16,
        TextColor3 = T.Text, AutoButtonColor = false, Parent = spdRow,
    })
    corner(minusBtn, 5); stroke(minusBtn, T.Border, 1)
    flySpeedLabel = mk("TextLabel", {
        Size = UDim2.fromOffset(48, 32), Position = UDim2.new(1, -104, 0.5, -16),
        BackgroundTransparency = 1, Text = tostring(State.FlySpeed), Font = T.Mono,
        TextSize = 15, TextColor3 = T.Text, Parent = spdRow,
    })
    local plusBtn = mk("TextButton", {
        Size = UDim2.fromOffset(34, 32), Position = UDim2.new(1, -54, 0.5, -16),
        BackgroundColor3 = T.Bg, Text = "+", Font = T.UI, TextSize = 16,
        TextColor3 = T.Text, AutoButtonColor = false, Parent = spdRow,
    })
    corner(plusBtn, 5); stroke(plusBtn, T.Border, 1)
    minusBtn.MouseButton1Click:Connect(function() setFlySpeed(State.FlySpeed - 1) end)
    plusBtn.MouseButton1Click:Connect(function() setFlySpeed(State.FlySpeed + 1) end)

    addSection(pageMov, "MOVIMENTO", 5)
    makeToggle(pageMov, "Speed Boost", "aumenta a velocidade de corrida", function() return State.SpeedBoost end, function(v)
        State.SpeedBoost = v; if b1.setSpeedBoost then b1.setSpeedBoost(v) end
    end, 6)
    makeToggle(pageMov, "Noclip", "atravessa paredes e objetos", function() return State.Noclip end, function(v)
        State.Noclip = v; if b1.setNoclip then b1.setNoclip(v) end
    end, 7)
    makeToggle(pageMov, "Inf Jump", "pulo infinito", function() return State.InfJump end, function(v)
        State.InfJump = v; if b1.setInfJump then b1.setInfJump(v) end
    end, 8)
    makeToggle(pageMov, "Fling", "empurra quem encostar", function() return State.Fling end, function(v)
        State.Fling = v; if b3.setFling then b3.setFling(v) end
    end, 9)

    -- ===== SEÇÃO TELEPORTE =====
    addSection(pageMov, "TELEPORTE", 10)

    local tpPanelOpen = false
    local TP_MAX_HEIGHT = 252
    local tpPanelContainer = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 0), BackgroundTransparency = 1,
        LayoutOrder = 11, ClipsDescendants = true, Parent = pageMov,
    })

    local tpOpenBtn = mk("TextButton", {
        Size = UDim2.new(1, -4, 0, 42), BackgroundColor3 = T.Surface,
        LayoutOrder = 12, Text = "Abrir Teleporte", Font = T.UI, TextSize = 14,
        TextColor3 = T.Text, AutoButtonColor = false, Parent = pageMov,
    })
    corner(tpOpenBtn, 7); stroke(tpOpenBtn, T.Border, 1)

    local tpReturnBtn = mk("TextButton", {
        Size = UDim2.new(1, -4, 0, 42), BackgroundColor3 = T.Surface,
        LayoutOrder = 13, Text = "Voltar para posição original",
        Font = T.UI, TextSize = 14, TextColor3 = T.Text,
        AutoButtonColor = false, Parent = pageMov,
    })
    corner(tpReturnBtn, 7); stroke(tpReturnBtn, T.Border, 1)
    tpReturnBtn.MouseButton1Click:Connect(function()
        if b4.returnToStart then pcall(b4.returnToStart) end
    end)

    local tpList = mk("ScrollingFrame", {
        Size = UDim2.new(1, -4, 0, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Border, CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollingEnabled = true, ClipsDescendants = true, Parent = tpPanelContainer,
    })
    mk("UIPadding", {
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        Parent = tpList,
    })
    mk("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tpList,
    })

    local tpRows = {}
    local function computeTpHeight()
        local n = 0
        for _ in pairs(tpRows) do n += 1 end
        local content = n * 58 + math.max(0, n - 1) * 8 + 16
        return math.min(content, TP_MAX_HEIGHT)
    end

    local function refreshTPList()
        for name, row in pairs(tpRows) do
            local p = Players:FindFirstChild(name)
            if not p or p == LocalPlayer then
                row:Destroy()
                tpRows[name] = nil
            end
        end

        local order = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                order += 1
                local row = tpRows[player.Name]
                if not row then
                    row = mk("Frame", {
                        Size = UDim2.new(1, 0, 0, 58),
                        BackgroundColor3 = T.Surface, BorderSizePixel = 0,
                        LayoutOrder = order, Parent = tpList,
                    })
                    corner(row, 8); stroke(row, T.Border, 1)
                    mk("TextLabel", {
                        Size = UDim2.new(1, -112, 0, 18), Position = UDim2.new(0, 16, 0, 10),
                        BackgroundTransparency = 1, Text = player.Name,
                        Font = T.UI, TextSize = 14, TextColor3 = T.Text,
                        TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
                    })
                    mk("TextLabel", {
                        Size = UDim2.new(1, -112, 0, 14), Position = UDim2.new(0, 16, 0, 34),
                        BackgroundTransparency = 1, Text = "vida: --",
                        Font = T.Mono, TextSize = 11,
                        TextColor3 = T.Muted,
                        TextXAlignment = Enum.TextXAlignment.Left, Parent = row,
                    })
                    local btn = mk("TextButton", {
                        Size = UDim2.fromOffset(72, 28), Position = UDim2.new(1, -82, 0.5, -14),
                        BackgroundColor3 = T.Accent,
                        Text = "Ir", Font = T.Mono, TextSize = 12,
                        TextColor3 = T.Bg, AutoButtonColor = false, Parent = row,
                    })
                    corner(btn, 5)
                    btn.MouseButton1Click:Connect(function()
                        local target = Players:FindFirstChild(player.Name)
                        if target and b4.tpTo then pcall(b4.tpTo, target) end
                    end)
                    tpRows[player.Name] = row
                else
                    row.LayoutOrder = order
                end

                local char = player.Character
                local hum = char and char:FindFirstChildWhichIsA("Humanoid")
                local alive = hum and hum.Health > 0
                local labels = {}
                for _, ch in ipairs(row:GetChildren()) do
                    if ch:IsA("TextLabel") then table.insert(labels, ch) end
                end
                if labels[2] then
                    labels[2].Text = alive and ("vida: " .. math.floor(hum.Health)) or "morto"
                    labels[2].TextColor3 = alive and T.Muted or T.Err
                end
                local btn = row:FindFirstChildWhichIsA("TextButton")
                if btn then
                    btn.BackgroundColor3 = alive and T.Accent or T.Border
                    btn.TextColor3 = alive and T.Bg or T.Muted
                end
            end
        end

        tpList.CanvasSize = UDim2.new(0, 0, 0, order * 58 + math.max(0, order - 1) * 8 + 16)
        if tpPanelOpen then
            local h = computeTpHeight()
            TweenService:Create(tpPanelContainer, TSmooth, { Size = UDim2.new(1, -4, 0, h) }):Play()
            TweenService:Create(tpList, TSmooth, { Size = UDim2.new(1, -4, 0, math.max(0, h - 16)) }):Play()
        end
    end

    tpOpenBtn.MouseButton1Click:Connect(function()
        tpPanelOpen = not tpPanelOpen
        if tpPanelOpen then
            refreshTPList()
            tpOpenBtn.Text = "Fechar Teleporte"
            local h = computeTpHeight()
            TweenService:Create(tpPanelContainer, TSmooth, { Size = UDim2.new(1, -4, 0, h) }):Play()
            TweenService:Create(tpList, TSmooth, { Size = UDim2.new(1, -4, 0, math.max(0, h - 16)) }):Play()
            task.delay(0.08, function()
                if pageMov and pageMov.Parent then
                    local maxY = math.max(0, pageMov.AbsoluteCanvasSize.Y - pageMov.AbsoluteSize.Y)
                    tweenCanvasSmooth(pageMov, maxY, 0.35)
                end
            end)
        else
            tpOpenBtn.Text = "Abrir Teleporte"
            TweenService:Create(tpPanelContainer, TSmooth, { Size = UDim2.new(1, -4, 0, 0) }):Play()
            TweenService:Create(tpList, TSmooth, { Size = UDim2.new(1, -4, 0, 0) }):Play()
        end
    end)

    Players.PlayerAdded:Connect(function()
        if tpPanelOpen then refreshTPList() end
    end)
    Players.PlayerRemoving:Connect(function()
        if tpPanelOpen then refreshTPList() end
    end)
    task.spawn(function()
        while gui.Parent do
            task.wait(1.5)
            if tpPanelOpen then refreshTPList() end
        end
    end)

    -- ===== ABA ITENS =====
    addSection(pageItens, "COLETA", 1)
    makeToggle(pageItens, "Item Aura", "pega itens próximos automaticamente", function() return State.ItemAura end, function(v)
        State.ItemAura = v; if b1.setItemAura then b1.setItemAura(v) end
    end, 2)
    makeToggle(pageItens, "Instant Item", "coleta em ciclo contínuo", function() return State.InstantItem end, function(v)
        State.InstantItem = v; if b1.setInstantItem then b1.setInstantItem(v) end
    end, 3)
    makeButton(pageItens, "Collect All", "teleporta até cada item e coleta", function()
        if b1.collectAll then b1.collectAll() end
    end, 4)

    -- ===== ABA VISUAL =====
    addSection(pageVisual, "ESP", 1)
    makeToggle(pageVisual, "Item ESP", "destaca itens no mapa", function() return State.ItemESP end, function(v)
        State.ItemESP = v; if b1.setItemESP then b1.setItemESP(v) end
    end, 2)
    makeToggle(pageVisual, "Player ESP", "mostra nome e vida dos jogadores", function() return State.PlayerESP end, function(v)
        State.PlayerESP = v; if b1.setPlayerESP then b1.setPlayerESP(v) end
    end, 3)
    makeButton(pageVisual, "Show Landmines", "revela as minas do campo", function()
        if b1.visibleLandmines then b1.visibleLandmines() end
    end, 4)

    -- ===== ABA PERSONAGEM =====
    addSection(pagePerso, "PROTEÇÕES", 1)
    makeToggle(pagePerso, "Remove FallDamage", "sem dano ao cair", function() return State.RmvFallDamage end, function(v)
        State.RmvFallDamage = v; if b1.setRmvFallDamage then b1.setRmvFallDamage(v) end
    end, 2)
    makeToggle(pagePerso, "Remove HitCooldown", "sem pausa entre golpes", function() return State.RmvHitCooldown end, function(v)
        State.RmvHitCooldown = v; if b1.setRmvHitCooldown then b1.setRmvHitCooldown(v) end
    end, 3)
    makeButton(pagePerso, "Inf Stamina", "energia ao máximo", function()
        if b1.infStamina then b1.infStamina() end
    end, 4)
    makeButton(pagePerso, "Inf Inventory", "aumenta o limite da mochila", function()
        if b1.infInventory then b1.infInventory() end
    end, 5)

    -- ===== ABA MAPA =====
    addSection(pageMapa, "AMBIENTE", 1)
    makeButton(pageMapa, "FullBright", "iluminação máxima e sem sombras", function()
        if b1.fullBright then b1.fullBright() end
    end, 2)
    makeButton(pageMapa, "Safe Zone", "vai para zona segura e retorna", function()
        if b1.safeZone then b1.safeZone() end
    end, 3)

    -- ===== FOOTER =====
    local footer = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 30), Position = UDim2.new(0, 0, 1, -30),
        BackgroundColor3 = T.Surface, BorderSizePixel = 0, Parent = window,
    })
    mk("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Border, BorderSizePixel = 0, Parent = footer })
    local dot = mk("Frame", {
        Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = T.Ok, BorderSizePixel = 0, Parent = footer,
    })
    corner(dot, 4)
    task.spawn(function()
        while dot.Parent do
            TweenService:Create(dot, TPulse, { BackgroundTransparency = 0.55 }):Play()
            task.wait(1.2)
            if not dot.Parent then break end
            TweenService:Create(dot, TPulse, { BackgroundTransparency = 0 }):Play()
            task.wait(1.2)
        end
    end)

    mk("TextLabel", {
        Size = UDim2.new(0, 170, 1, 0), Position = UDim2.new(0, 28, 0, 0),
        BackgroundTransparency = 1, Text = "MOON ONLINE", Font = T.Mono, TextSize = 12,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Left, Parent = footer,
    })
    local metrics = mk("TextLabel", {
        Size = UDim2.new(0, 340, 1, 0), Position = UDim2.new(1, -350, 0, 0),
        BackgroundTransparency = 1, Text = "", Font = T.Mono, TextSize = 12,
        TextColor3 = T.Muted, TextXAlignment = Enum.TextXAlignment.Right, Parent = footer,
    })

    pages[activeTab].Visible = true
    local cb = tabButtons[activeTab]
    TweenService:Create(cb, TFast, { BackgroundColor3 = T.Accent, TextColor3 = T.Bg }):Play()

    local acc = 0
    RunService.Heartbeat:Connect(function(dt)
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
        end
    end)

    local api = {
        gui = gui,
        fab = fab,
        Destroy = function()
            if State.Backend3 and State.Backend3.setFling then
                pcall(State.Backend3.setFling, false)
            end
            pcall(function() gui:Destroy() end)
            getgenv().MOON_HUB = nil
        end,
        Toggle = function()
            windowVisible = not windowVisible
            window.Visible = windowVisible
            TweenService:Create(fab, TFast, {
                BackgroundColor3 = windowVisible and T.Surface or T.Hover,
                BackgroundTransparency = windowVisible and 0.12 or 0.04,
            }):Play()
        end,
    }
    getgenv().MOON_HUB = api
    return api
end

-- ==========================================================
-- BOOTSTRAP
-- ==========================================================
task.spawn(function()
    pcall(runBackend1)
    pcall(runBackend2)
    pcall(runBackend3)
    pcall(runBackend4)
    runSplash(function()
        local ok, err = pcall(buildMain)
        if not ok then
            warn("[MOON] erro ao montar interface: " .. tostring(err))
        end
    end)
end)
