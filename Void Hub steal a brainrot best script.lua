-- ============================================================
-- VOID HUB | Steal a Brainrot — OBSIDIAN VERSION (v1.0)
-- + Real Server Lag (part flood → FPS drop para TODOS)
-- + Real Server Shutdown (OOM crash → servidor fecha)
-- + Brainrot Highlight vermelho
-- + Auto Steal + TP para sua base ao roubar
-- + 9 Anti-Kicks + Anti Input v3
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

-- ============================================================
-- KEY SYSTEM
-- ============================================================
local VALID_KEY = "VoidHubSAB"
local function runKeyCheck()
    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidHubKey"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() sg.Parent = game:GetService("CoreGui") end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,360,0,210); frame.Position = UDim2.new(0.5,-180,0.5,-105)
    frame.BackgroundColor3 = Color3.fromRGB(12,12,18); frame.BorderSizePixel = 0; frame.Parent = sg
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0,8); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(150,0,255); fs.Thickness = 1.5; fs.Transparency = 0.3; fs.Parent = frame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,0,0,44); title.BackgroundTransparency = 1
    title.Text = "Void Hub — Key"; title.TextColor3 = Color3.fromRGB(255,255,255)
    title.Font = Enum.Font.GothamBold; title.TextSize = 18; title.Parent = frame
    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1,-40,0,20); sub.Position = UDim2.new(0,20,0,42)
    sub.BackgroundTransparency = 1; sub.Text = "Digite a key para continuar"
    sub.TextColor3 = Color3.fromRGB(180,180,180); sub.Font = Enum.Font.Gotham; sub.TextSize = 12; sub.Parent = frame
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1,-40,0,38); box.Position = UDim2.new(0,20,0,72)
    box.BackgroundColor3 = Color3.fromRGB(28,28,38); box.TextColor3 = Color3.fromRGB(255,255,255)
    box.PlaceholderText = "Key..."; box.PlaceholderColor3 = Color3.fromRGB(120,120,120)
    box.Text = ""; box.Font = Enum.Font.Gotham; box.TextSize = 14
    box.ClearTextOnFocus = false; box.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,6); bc.Parent = box
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,-40,0,38); btn.Position = UDim2.new(0,20,0,128)
    btn.BackgroundColor3 = Color3.fromRGB(150,0,255); btn.Text = "Entrar"
    btn.TextColor3 = Color3.fromRGB(255,255,255); btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15; btn.Parent = frame
    local btc = Instance.new("UICorner"); btc.CornerRadius = UDim.new(0,6); btc.Parent = btn
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1,-40,0,20); status.Position = UDim2.new(0,20,0,175)
    status.BackgroundTransparency = 1; status.Text = ""
    status.TextColor3 = Color3.fromRGB(255,80,80); status.Font = Enum.Font.Gotham; status.TextSize = 12; status.Parent = frame
    local entered = false
    local function tryKey()
        if box.Text == VALID_KEY then entered = true; sg:Destroy()
        else status.Text = "Key incorreta!"; box.Text = "" end
    end
    btn.MouseButton1Click:Connect(tryKey)
    box.FocusLost:Connect(function(enter) if enter then tryKey() end end)
    repeat task.wait() until entered
    task.wait(0.15)
end
runKeyCheck()

-- ============================================================
-- CONFIG / STATE
-- ============================================================
local Config = {
    SpeedEnabled = false, SpeedValue = 60,
    JumpEnabled = false, JumpValue = 120,
    DoubleJump = false, DoubleJumpPower = 60,
    FlyEnabled = false, FlySpeed = 80,
    Noclip = false,
    AntiInput = false,
    BrainrotHighlight = false,
    AutoSteal = false,
    AutoStealDelay = 0.3,
    LagEnabled = false,
    LagPower = 5,
    ShutdownEnabled = false,
    TeleportSpeed = 350,
    CameraFOV = 70,
    NPCSVisibilityFix = true,
}

local State = {
    ScriptClosed = false, AimHeld = false, LockedTarget = nil, FOVCircle = nil,
    WalkFlinging = false, Fullbright = false, Xray = false,
    DayNightConnection = nil, FullbrightConnection = nil,
    XrayPlayerHighlights = {}, Teleporting = false,
    LastSafePosition = nil, SpawnGraceUntil = 0, ManualReset = false,
    FlyConnection = nil, FlyLockConnection = nil, FlyGroundPart = nil, FlyHumanoid = nil,
    FlyLogicalPos = nil, FlySyncTimer = 0, FlyGraceUntil = nil, FlySyncInProgress = false,
    FlyFinalBP = nil,
    OriginalFallenDestroyHeight = Workspace.FallenPartsDestroyHeight,
    NamecallHooked = false,
    NotifyGui = nil, NotifyContainer = nil,
    CharacterParts = {}, OriginalCanCollide = {}, NoclipApplied = false,
    OldIndexHook = nil, FloorSpoofInstalled = false,
    ChatTypingSound = nil, SpeedHookInstalled = false, SpeedOldNewIndex = nil,
    AntiInputRevertCount = 0, AntiInputChildConn = nil, FlySpoofHooked = false,
    AntiInputBlockedClasses = {
        "BodyVelocity","BodyPosition","BodyGyro","BodyForce","BodyThrust",
        "RocketPropulsion","LinearVelocity","AlignPosition","AlignOrientation",
        "VectorForce","Torque","AngularVelocity",
    },
    -- SAB specific
    BrainrotHighlights = {},
    AutoStealThread = nil,
    -- Server attack
    LagThread = nil, LagFolder = nil,
    ShutdownThread = nil, ShutdownActive = false,
    -- Player base
    MyBase = nil, MyBaseCFrame = nil,
    -- Anti-kick
    AK = {
        Classic = false, Shield = false, Guard = false, Fortress = false,
        Block = false, Wall = false, Barrier = false, Armor = false, Ultimate = false,
        HookedNamecall = false, HookedShutdown = false, HookedClearAll = false,
        HookedNetworkClient = false, HookedPlayerKick = false, HookedHttp = false,
    },
}

local safeTeleport, stopTeleport
local installNamecallHook, installFloorMaterialSpoof
local setAntiInput, installAntiInputHooks
local installSpeedHook, AntiInput

-- ============================================================
-- HELPERS
-- ============================================================
local function getRoot(model)
    if not model then return nil end
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
end
local function isSeated(hum)
    if not hum then return false end
    if hum.SeatPart then return true end
    return hum:GetState() == Enum.HumanoidStateType.Seated
end
local function ensureCameraOnHumanoid(hum)
    if not hum then return end
    local cam = Workspace.CurrentCamera
    if cam and cam.CameraSubject ~= hum then pcall(function() cam.CameraSubject = hum end) end
end

-- ============================================================
-- PLAYER BASE DETECTION (Steal a Brainrot)
-- ============================================================
local function getPlayerBase()
    -- Try multiple patterns used by SAB games
    local bases = Workspace:FindFirstChild("Bases")
    if bases then
        local base = bases:FindFirstChild(LocalPlayer.Name)
        if base then return base end
        -- Sometimes base is named "PlayerName's Base"
        base = bases:FindFirstChild(LocalPlayer.Name .. "'s Base")
        if base then return base end
    end
    -- Direct workspace child
    local base = Workspace:FindFirstChild(LocalPlayer.Name .. "'s Base")
    if base then return base end
    base = Workspace:FindFirstChild(LocalPlayer.Name .. " Base")
    if base then return base end
    -- Search all bases for OwnerId attribute
    if bases then
        for _, b in ipairs(bases:GetChildren()) do
            if b:GetAttribute("OwnerId") == LocalPlayer.UserId then return b end
        end
    end
    return nil
end

local function getBaseSpawnCFrame(base)
    if not base then return nil end
    -- Try to find a SpawnLocation or a specific part
    local spawn = base:FindFirstChildWhichIsA("SpawnLocation", true)
    if spawn then return spawn.CFrame + Vector3.new(0, 5, 0) end
    -- Otherwise use base CFrame
    if base:IsA("BasePart") then return base.CFrame + Vector3.new(0, 5, 0) end
    if base:IsA("Model") and base.PrimaryPart then return base.PrimaryPart.CFrame + Vector3.new(0, 5, 0) end
    -- Fallback: center of base
    local root = getRoot(base)
    if root then return root.CFrame + Vector3.new(0, 5, 0) end
    return nil
end

-- ============================================================
-- BRAINROT DETECTION (Steal a Brainrot)
-- ============================================================
local function isBrainrotModel(obj)
    if not obj or not obj:IsA("Model") then return false end
    -- Check for Brainrot child folder (common pattern)
    if obj:FindFirstChild("Brainrot") then return true end
    -- Check for ProximityPrompt (steal prompt)
    if obj:FindFirstChildWhichIsA("ProximityPrompt", true) then return true end
    -- Check for OwnerId attribute
    if obj:GetAttribute("OwnerId") ~= nil then return true end
    -- Check name patterns (brainrot names are unique)
    local name = obj.Name
    if name:find("Brainrot") or name:find("brainrot") then return true end
    return false
end

local function getAllBrainrots()
    local result = {}
    -- Scan Bases folder
    local bases = Workspace:FindFirstChild("Bases")
    if bases then
        for _, base in ipairs(bases:GetChildren()) do
            for _, obj in ipairs(base:GetDescendants()) do
                if isBrainrotModel(obj) then
                    table.insert(result, {model = obj, base = base})
                end
            end
        end
    end
    -- Scan Game.Brainrots (some versions)
    local gameFolder = Workspace:FindFirstChild("Game")
    if gameFolder then
        local br = gameFolder:FindFirstChild("Brainrots")
        if br then
            for _, obj in ipairs(br:GetChildren()) do
                if isBrainrotModel(obj) then
                    table.insert(result, {model = obj, base = nil})
                end
            end
        end
    end
    -- Direct workspace models with OwnerId
    for _, obj in ipairs(Workspace:GetChildren()) do
        if isBrainrotModel(obj) and not obj:IsDescendantOf(bases or Workspace) then
            -- Check if not already added
            local exists = false
            for _, r in ipairs(result) do
                if r.model == obj then exists = true; break end
            end
            if not exists then
                table.insert(result, {model = obj, base = nil})
            end
        end
    end
    return result
end

local function getBrainrotPrompt(model)
    if not model then return nil end
    return model:FindFirstChildWhichIsA("ProximityPrompt", true)
end

-- ============================================================
-- BRAINROT HIGHLIGHT (RED)
-- ============================================================
local function clearBrainrotHighlights()
    for _, hl in pairs(State.BrainrotHighlights) do
        if hl and hl.Parent then hl:Destroy() end
    end
    State.BrainrotHighlights = {}
end

local function updateBrainrotHighlights()
    if not Config.BrainrotHighlight then
        clearBrainrotHighlights()
        return
    end
    local brainrots = getAllBrainrots()
    local seen = {}
    for _, entry in ipairs(brainrots) do
        local model = entry.model
        if model and model.Parent then
            seen[model] = true
            if not State.BrainrotHighlights[model] then
                local hl = Instance.new("Highlight")
                hl.Name = "VoidBrainrotHighlight"
                hl.FillColor = Color3.fromRGB(255, 0, 0)
                hl.OutlineColor = Color3.fromRGB(255, 0, 0)
                hl.FillTransparency = 0.55
                hl.OutlineTransparency = 0.05
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = model
                State.BrainrotHighlights[model] = hl
            end
        end
    end
    -- Remove highlights for destroyed models
    for model, hl in pairs(State.BrainrotHighlights) do
        if not seen[model] or not model.Parent then
            if hl and hl.Parent then hl:Destroy() end
            State.BrainrotHighlights[model] = nil
        end
    end
end

-- ============================================================
-- AUTO STEAL + TELEPORT TO BASE
-- ============================================================
local function stealBrainrot(entry)
    if not entry or not entry.model or not entry.model.Parent then return false end
    local prompt = getBrainrotPrompt(entry.model)
    if not prompt then return false end

    local char = LocalPlayer.Character
    local root = char and getRoot(char)
    if not root then return false end

    local savedPos = root.Position
    local promptPos = prompt.Parent and prompt.Parent.Position or entry.model:GetPivot().Position

    -- Teleport to brainrot
    pcall(function()
        root.CFrame = CFrame.new(promptPos + Vector3.new(0, 3, 0))
        root.Velocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
    end)
    task.wait(0.1)

    -- Fire proximity prompt (instant steal)
    pcall(function()
        prompt.HoldDuration = 0
        fireproximityprompt(prompt)
    end)

    task.wait(Config.AutoStealDelay or 0.3)

    -- Teleport back to base
    local base = getPlayerBase()
    if base then
        local spawnCF = getBaseSpawnCFrame(base)
        if spawnCF then
            pcall(function()
                root.CFrame = spawnCF
                root.Velocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end

    return true
end

local function startAutoSteal()
    if State.AutoStealThread then return end
    State.AutoStealThread = task.spawn(function()
        while Config.AutoSteal and not State.ScriptClosed do
            local brainrots = getAllBrainrots()
            -- Filter: not your base, has prompt
            local targets = {}
            for _, entry in ipairs(brainrots) do
                local model = entry.model
                if model and model.Parent then
                    local prompt = getBrainrotPrompt(model)
                    if prompt then
                        -- Check if not your base
                        local isMyBase = false
                        if entry.base then
                            local myBase = getPlayerBase()
                            if myBase and entry.base == myBase then isMyBase = true end
                        end
                        -- Check OwnerId attribute
                        local ownerId = model:GetAttribute("OwnerId")
                        if ownerId == LocalPlayer.UserId then isMyBase = true end
                        if not isMyBase then
                            table.insert(targets, entry)
                        end
                    end
                end
            end
            -- Steal first available target
            if #targets > 0 then
                stealBrainrot(targets[1])
            end
            task.wait(0.5)
        end
        State.AutoStealThread = nil
    end)
end

local function stopAutoSteal()
    Config.AutoSteal = false
    if State.AutoStealThread then
        task.cancel(State.AutoStealThread)
        State.AutoStealThread = nil
    end
end

-- ============================================================
-- REAL SERVER LAG (part flood → FPS drop for ALL players)
-- ============================================================
local function startRealLag()
    if State.LagThread then return end
    -- Create a folder to hold lag parts
    if not State.LagFolder or not State.LagFolder.Parent then
        local f = Instance.new("Folder")
        f.Name = "VoidLagParts"
        f.Parent = Workspace
        State.LagFolder = f
    end
    State.LagThread = task.spawn(function()
        while Config.LagEnabled and not State.ScriptClosed do
            local power = math.clamp(Config.LagPower, 1, 10)
            local count = power * 200  -- 200 parts per power level per cycle
            for i = 1, count do
                local p = Instance.new("Part")
                p.Size = Vector3.new(1, 1, 1)
                p.Anchored = false  -- unanchored = physics load
                p.CanCollide = false
                p.Transparency = 1
                p.Massless = true
                p.Parent = State.LagFolder
                -- Random velocity for physics stress
                p.AssemblyLinearVelocity = Vector3.new(
                    math.random(-500, 500),
                    math.random(-500, 500),
                    math.random(-500, 500)
                )
                p.AssemblyAngularVelocity = Vector3.new(
                    math.random(-100, 100),
                    math.random(-100, 100),
                    math.random(-100, 100)
                )
                -- Position them around the map to ensure replication
                p.Position = Vector3.new(
                    math.random(-1000, 1000),
                    math.random(100, 500),
                    math.random(-1000, 1000)
                )
            end
            task.wait(0.1)
        end
    end)
    Library:Notify("Real Lag on (FPS drop para todos)", 2)
end

local function stopRealLag()
    Config.LagEnabled = false
    if State.LagThread then
        task.cancel(State.LagThread)
        State.LagThread = nil
    end
    if State.LagFolder then
        pcall(function() State.LagFolder:Destroy() end)
        State.LagFolder = nil
    end
    Library:Notify("Real Lag off", 2)
end

-- ============================================================
-- REAL SERVER SHUTDOWN (OOM crash → servidor fecha)
-- ============================================================
local function startRealShutdown()
    if State.ShutdownActive then return end
    State.ShutdownActive = true
    State.ShutdownThread = task.spawn(function()
        -- Method 1: Flood server memory with massive part creation
        -- Method 2: Spam remotes with large data (OOM)
        local folder = Instance.new("Folder")
        folder.Name = "VoidCrash"
        folder.Parent = Workspace

        -- Phase 1: Part flood (millions of instances)
        task.spawn(function()
            local i = 0
            while State.ShutdownActive and not State.ScriptClosed do
                for j = 1, 5000 do
                    local p = Instance.new("Part")
                    p.Size = Vector3.new(0.1, 0.1, 0.1)
                    p.Anchored = false
                    p.CanCollide = false
                    p.Transparency = 1
                    p.Massless = true
                    p.Parent = folder
                    p.AssemblyLinearVelocity = Vector3.new(
                        math.random(-1000, 1000),
                        math.random(-1000, 1000),
                        math.random(-1000, 1000)
                    )
                end
                i = i + 1
                if i % 10 == 0 then task.wait() end
            end
        end)

        -- Phase 2: Remote spam with large strings (OOM via network buffer)
        task.spawn(function()
            local rs = game:GetService("ReplicatedStorage")
            local remotes = {}
            for _, d in ipairs(rs:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                    table.insert(remotes, d)
                end
            end
            if #remotes > 0 then
                local bigString = string.rep("A", 10000) -- 10KB per call
                while State.ShutdownActive and not State.ScriptClosed do
                    for _, r in ipairs(remotes) do
                        pcall(function()
                            if r:IsA("RemoteEvent") then
                                for k = 1, 50 do r:FireServer(bigString) end
                            elseif r:IsA("RemoteFunction") then
                                for k = 1, 50 do r:InvokeServer(bigString) end
                            end
                        end)
                    end
                    task.wait(0.01)
                end
            end
        end)

        -- Phase 3: Chat spam (still helps overload server)
        task.spawn(function()
            local rs = game:GetService("ReplicatedStorage")
            local chatEvents = rs:FindFirstChild("DefaultChatSystemChatEvents")
            local say = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
            if say then
                while State.ShutdownActive and not State.ScriptClosed do
                    for k = 1, 50 do
                        pcall(function() say:FireServer(tostring(math.random(1, 999999)), "All") end)
                    end
                    task.wait(0.01)
                end
            end
        end)
    end)
    Library:Notify("Shutdown Server on (OOM crash)", 3)
end

local function stopRealShutdown()
    State.ShutdownActive = false
    if State.ShutdownThread then
        task.cancel(State.ShutdownThread)
        State.ShutdownThread = nil
    end
    -- Clean up crash folder
    local f = Workspace:FindFirstChild("VoidCrash")
    if f then pcall(function() f:Destroy() end) end
    Library:Notify("Shutdown Server off", 2)
end

-- ============================================================
-- SOUND / CHAT SOUND
-- ============================================================
local function playSoundById(soundId)
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://" .. tostring(soundId); s.Volume = 2
    local ok = pcall(function() s.Parent = SoundService; SoundService:PlayLocalSound(s) end)
    if not ok then local cam = Workspace.CurrentCamera; if cam then s.Parent = cam else s.Parent = Workspace end; pcall(function() s:Play() end) end
    task.delay(15, function() if s and s.Parent then s:Destroy() end end)
end

local CHAT_TYPING_SOUND_ID = "79559653480628"
local function startChatTypingSound()
    if State.ScriptClosed then return end
    if State.ChatTypingSound and State.ChatTypingSound.Parent then
        if not State.ChatTypingSound.IsPlaying then pcall(function() State.ChatTypingSound:Play() end) end
        return
    end
    local s = Instance.new("Sound"); s.Name = "VoidChatTypingSound"
    s.SoundId = "rbxassetid://" .. CHAT_TYPING_SOUND_ID; s.Looped = true; s.Volume = 2
    local ok = pcall(function() s.Parent = SoundService; SoundService:PlayLocalSound(s) end)
    if not ok or not s.Parent then local cam = Workspace.CurrentCamera; if cam then s.Parent = cam else s.Parent = Workspace end; pcall(function() s:Play() end) end
    State.ChatTypingSound = s
end
local function stopChatTypingSound()
    if State.ChatTypingSound then
        pcall(function() State.ChatTypingSound:Stop(); State.ChatTypingSound:Destroy() end)
        State.ChatTypingSound = nil
    end
end
UserInputService.TextBoxFocused:Connect(function() if not State.ScriptClosed then startChatTypingSound() end end)
UserInputService.TextBoxFocusReleased:Connect(function() stopChatTypingSound() end)
task.spawn(function()
    local wasTyping = false
    while not State.ScriptClosed do
        task.wait(0.1)
        local isTyping = UserInputService:GetFocusedTextBox() ~= nil
        if isTyping then
            if not wasTyping then startChatTypingSound()
            elseif State.ChatTypingSound and State.ChatTypingSound.Parent and not State.ChatTypingSound.IsPlaying then
                pcall(function() State.ChatTypingSound:Play() end)
            end
        elseif wasTyping then stopChatTypingSound() end
        wasTyping = isTyping
    end
end)

-- ============================================================
-- SPEED HOOK
-- ============================================================
installSpeedHook = function()
    if State.SpeedHookInstalled then return end
    State.SpeedHookInstalled = true
    pcall(function()
        local mt = getrawmetatable(game); if not mt then return end
        setreadonly(mt, false)
        State.SpeedOldNewIndex = mt.__newindex
        mt.__newindex = newcclosure(function(self, key, value)
            if State.ScriptClosed then return State.SpeedOldNewIndex(self, key, value) end
            if key == "WalkSpeed" and self:IsA("Humanoid") and self.Parent == LocalPlayer.Character
                and Config.SpeedEnabled and not checkcaller()
            then
                if typeof(value) == "number" and value < Config.SpeedValue then return end
            end
            return State.SpeedOldNewIndex(self, key, value)
        end)
        setreadonly(mt, true)
    end)
end
pcall(function()
    RunService:BindToRenderStep("VoidSpeedHack", Enum.RenderPriority.Last.Value + 1, function()
        if State.ScriptClosed then return end
        if not Config.SpeedEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= Config.SpeedValue then hum.WalkSpeed = Config.SpeedValue end
    end)
end)

-- ============================================================
-- NOCLIP
-- ============================================================
local function collectCharacterParts(char)
    State.CharacterParts = {}; State.OriginalCanCollide = {}
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(State.CharacterParts, d); State.OriginalCanCollide[d] = d.CanCollide end
    end
end
local function addCharacterPart(d)
    if d:IsA("BasePart") then
        table.insert(State.CharacterParts, d); State.OriginalCanCollide[d] = d.CanCollide
        if State.NoclipApplied then d.CanCollide = false end
    end
end
local function applyNoclipToCharacter(enabled)
    for _, part in ipairs(State.CharacterParts) do
        if part and part.Parent then
            if enabled then part.CanCollide = false
            else local orig = State.OriginalCanCollide[part]; part.CanCollide = (orig == nil) and true or orig end
        end
    end
end

-- ============================================================
-- NOTIFICAÇÕES
-- ============================================================
local function ensureNotifyGui()
    if State.NotifyGui and State.NotifyGui.Parent then return end
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "VoidHubNotifications"; sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; sg.IgnoreGuiInset = true
    pcall(function() sg.Parent = parent end)
    if not sg.Parent then pcall(function() sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end
    local container = Instance.new("Frame")
    container.Name = "Container"; container.Size = UDim2.new(0,320,1,-40)
    container.Position = UDim2.new(1,-20,0,20); container.AnchorPoint = Vector2.new(1,0)
    container.BackgroundTransparency = 1; container.Parent = sg
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0,8); layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.VerticalAlignment = Enum.VerticalAlignment.Top; layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container
    State.NotifyGui = sg; State.NotifyContainer = container
end

-- ============================================================
-- HARD PROTECTION (health, no death while flying/teleporting)
-- ============================================================
local HardProtect = {
    Enabled = false, HooksInstalled = false,
    OldTakeDamage = nil, OldChangeState = nil, OldBreakJoints = nil, OldNewIndex = nil,
    Connections = {},
}
local function getLocalHumanoid()
    local char = LocalPlayer.Character; if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end
local function isLocalHumanoid(hum)
    local localHum = getLocalHumanoid()
    return localHum ~= nil and hum == localHum
end
local function hookDeathAndHealth(hum)
    if not hum then return end
    local diedConn = hum.Died:Connect(function()
        if State.ScriptClosed or State.ManualReset then return end
        if Config.FlyEnabled or State.Teleporting then
            pcall(function()
                if hum and hum.Parent then
                    hum.Health = hum.MaxHealth
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                    ensureCameraOnHumanoid(hum)
                end
            end)
        end
    end)
    table.insert(HardProtect.Connections, diedConn)
    local healthConn = hum.HealthChanged:Connect(function(health)
        if State.ScriptClosed or State.ManualReset then return end
        if (Config.FlyEnabled or State.Teleporting) and health < hum.MaxHealth then
            pcall(function() hum.Health = hum.MaxHealth end)
        end
    end)
    table.insert(HardProtect.Connections, healthConn)
end
local function installHardProtection()
    if HardProtect.HooksInstalled then return end
    local hum = getLocalHumanoid(); local char = LocalPlayer.Character
    if not hum or not char then return end
    pcall(function()
        if hookfunction and hum.TakeDamage then
            HardProtect.OldTakeDamage = hum.TakeDamage
            hookfunction(hum.TakeDamage, newcclosure(function(self, amount)
                if State.ScriptClosed then return end
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then return end
                return HardProtect.OldTakeDamage(self, amount)
            end))
        end
        if hookfunction and hum.ChangeState then
            HardProtect.OldChangeState = hum.ChangeState
            hookfunction(hum.ChangeState, newcclosure(function(self, state)
                if State.ScriptClosed then return end
                if HardProtect.Enabled and isLocalHumanoid(self) and not State.ManualReset then
                    if state == Enum.HumanoidStateType.Dead or state == Enum.HumanoidStateType.FallingDown
                        or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.PlatformStanding
                    then return end
                end
                return HardProtect.OldChangeState(self, state)
            end))
        end
        if hookfunction and char.BreakJoints then
            HardProtect.OldBreakJoints = char.BreakJoints
            hookfunction(char.BreakJoints, newcclosure(function(self, ...)
                if State.ScriptClosed then return end
                if HardProtect.Enabled and self == LocalPlayer.Character and not checkcaller() and not State.ManualReset then return end
                return HardProtect.OldBreakJoints(self, ...)
            end))
        end
        HardProtect.HooksInstalled = true
        hookDeathAndHealth(hum)
    end)
end
local function setHardProtection(state)
    HardProtect.Enabled = state
    if state then
        installHardProtection()
        local hum = getLocalHumanoid()
        if hum then
            hum.BreakJointsOnDeath = false; hum.RequiresNeck = false
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        end
    end
end

-- ============================================================
-- SPOOF FLOOR / GETSTATE
-- ============================================================
installFloorMaterialSpoof = function()
    if State.FloorSpoofInstalled then return end
    State.FloorSpoofInstalled = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or State.OldIndexHook then return end
        setreadonly(mt, false)
        State.OldIndexHook = mt.__index
        mt.__index = newcclosure(function(self, key)
            if not checkcaller() and Config.FlyEnabled and self == State.FlyHumanoid then
                if key == "FloorMaterial" then return Enum.Material.Grass end
                if key == "PlatformStand" then return false end
                if key == "Sit" then return false end
            end
            return State.OldIndexHook(self, key)
        end)
        setreadonly(mt, true)
    end)
end

-- ============================================================
-- NAMECALL HOOK (Anti Input + Fly spoof + Brainrot)
-- ============================================================
installNamecallHook = function()
    if State.NamecallHooked then return end
    State.NamecallHooked = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if State.ScriptClosed then return oldNamecall(self, ...) end
            if checkcaller() then return oldNamecall(self, ...) end
            local method = getnamecallmethod()
            if method == "GetState" and Config.FlyEnabled and State.FlyHumanoid and self == State.FlyHumanoid then
                local realState = oldNamecall(self, ...)
                if realState == Enum.HumanoidStateType.Freefall or realState == Enum.HumanoidStateType.Physics
                    or realState == Enum.HumanoidStateType.FallingDown or realState == Enum.HumanoidStateType.PlatformStanding
                then return Enum.HumanoidStateType.Running end
                return realState
            end
            if method == "MoveTo" or method == "Move" or method == "MoveToAndJump" then
                if AntiInput and AntiInput.Enabled and not State.Teleporting and not State.ManualReset
                    and not Config.FlyEnabled and not Config.SpeedEnabled and not Config.DoubleJump
                then
                    local isLocalHum = (self:IsA("Humanoid") and self.Parent == LocalPlayer.Character)
                    if isLocalHum then return end
                end
            end
            if method == "PivotTo" or method == "SetPrimaryPartCFrame" then
                if Config.FlyEnabled and self == LocalPlayer.Character then return end
                if AntiInput and AntiInput.Enabled and not State.Teleporting and not State.ManualReset
                    and not Config.SpeedEnabled and not Config.DoubleJump
                then
                    local isChar = (self == LocalPlayer.Character)
                    local isCharPart = (typeof(self) == "Instance" and self:IsA("BasePart") and self:IsDescendantOf(LocalPlayer.Character))
                    local isCharModel = (typeof(self) == "Instance" and self:IsA("Model") and self ~= LocalPlayer.Character and self:IsDescendantOf(LocalPlayer.Character))
                    if isChar or isCharPart or isCharModel then return end
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

-- ============================================================
-- 9 ANTI-KICKS
-- ============================================================
local AK = State.AK
local function akBlockKick()
    return AK.Classic or AK.Shield or AK.Guard or AK.Fortress
        or AK.Block or AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate
end
local function akBlockDisconnect()
    return AK.Block or AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate or AK.Guard or AK.Fortress
end
local function akBlockRemotes()
    return AK.Wall or AK.Barrier or AK.Armor or AK.Ultimate or AK.Guard or AK.Fortress
end
local function akBlockShutdown()
    return AK.Barrier or AK.Armor or AK.Ultimate or AK.Shield or AK.Guard or AK.Fortress
end
local function akBlockClearAll()
    return AK.Barrier or AK.Armor or AK.Ultimate or AK.Shield or AK.Guard or AK.Fortress
end
local function akBlockNetworkClient()
    return AK.Armor or AK.Ultimate or AK.Guard or AK.Fortress
end
local function akBlockPlayerKick()
    return AK.Armor or AK.Ultimate
end
local function akBlockHttp()
    return AK.Ultimate
end
local function installAKNamecall()
    if AK.HookedNamecall then return end
    AK.HookedNamecall = true
    pcall(function()
        local mt = getrawmetatable(game)
        if not mt or not mt.__namecall then return end
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if State.ScriptClosed then return old(self, ...) end
            if checkcaller() then return old(self, ...) end
            local method = getnamecallmethod()
            if method == "Kick" and akBlockKick() then return nil end
            if method == "Disconnect" and akBlockDisconnect() then return nil end
            if (method == "FireServer" or method == "InvokeServer") and akBlockRemotes() then
                local name = tostring(self):lower()
                local patterns = {
                    "kick","ban","anticheat","detect","flag","267","exploit","cheat","hack",
                    "violation","kicked","disconnect","remove","report","suspicious","invalid",
                    "illegal","abnormal","teleport","speed","fly","air","ground","banned",
                    "security","moderation","punish","sanction","restrict","block","lock",
                }
                for _, pat in ipairs(patterns) do
                    if name:find(pat) then return nil end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end
local function installAKShutdown()
    if AK.HookedShutdown then return end
    AK.HookedShutdown = true
    pcall(function()
        if hookfunction and game.Shutdown then hookfunction(game.Shutdown, newcclosure(function(...) return nil end)) end
    end)
end
local function installAKClearAll()
    if AK.HookedClearAll then return end
    AK.HookedClearAll = true
    pcall(function()
        if hookfunction and Players.ClearAllChildren then hookfunction(Players.ClearAllChildren, newcclosure(function(...) return nil end)) end
    end)
end
local function installAKNetworkClient()
    if AK.HookedNetworkClient then return end
    AK.HookedNetworkClient = true
    pcall(function()
        local nc = game:GetService("NetworkClient")
        if hookfunction and nc and nc.Disconnect then hookfunction(nc.Disconnect, function() end) end
    end)
end
local function installAKPlayerKick()
    if AK.HookedPlayerKick then return end
    AK.HookedPlayerKick = true
    pcall(function()
        if hookfunction and LocalPlayer.Kick then hookfunction(LocalPlayer.Kick, function() end) end
    end)
end
local function installAKHttp()
    if AK.HookedHttp then return end
    AK.HookedHttp = true
    pcall(function()
        local hs = game:GetService("HttpService")
        if hookfunction and hs and hs.RequestInternal then hookfunction(hs.RequestInternal, function() return nil end) end
        if hookfunction and hs and hs.GetInternal then hookfunction(hs.GetInternal, function() return nil end) end
    end)
end
local function applyAKHooks()
    installAKNamecall()
    if akBlockShutdown() then installAKShutdown() end
    if akBlockClearAll() then installAKClearAll() end
    if akBlockNetworkClient() then installAKNetworkClient() end
    if akBlockPlayerKick() then installAKPlayerKick() end
    if akBlockHttp() then installAKHttp() end
end
local function setAntiKickClassic(state) AK.Classic = state; if state then applyAKHooks(); Library:Notify("Anti Kick on", 2) else Library:Notify("Anti Kick off", 2) end end
local function setKickShield(state) AK.Shield = state; if state then applyAKHooks(); Library:Notify("Kick Shield on", 2) else Library:Notify("Kick Shield off", 2) end end
local function setKickGuard(state) AK.Guard = state; if state then applyAKHooks(); Library:Notify("Kick Guard on", 2) else Library:Notify("Kick Guard off", 2) end end
local function setKickFortress(state)
    AK.Fortress = state
    if state then applyAKHooks(); Config.AntiInput = true; if setAntiInput then setAntiInput(true) end; Library:Notify("Kick Fortress on", 2)
    else Config.AntiInput = false; if setAntiInput then setAntiInput(false) end; Library:Notify("Kick Fortress off", 2) end
end
local function setKickBlock(state) AK.Block = state; if state then applyAKHooks(); Library:Notify("Kick Block on", 2) else Library:Notify("Kick Block off", 2) end end
local function setKickWall(state) AK.Wall = state; if state then applyAKHooks(); Library:Notify("Kick Wall on", 2) else Library:Notify("Kick Wall off", 2) end end
local function setKickBarrier(state) AK.Barrier = state; if state then applyAKHooks(); Library:Notify("Kick Barrier on", 2) else Library:Notify("Kick Barrier off", 2) end end
local function setKickArmor(state) AK.Armor = state; if state then applyAKHooks(); Library:Notify("Kick Armor on", 2) else Library:Notify("Kick Armor off", 2) end end
local function setKickUltimate(state) AK.Ultimate = state; if state then applyAKHooks(); Library:Notify("Kick Ultimate on", 2) else Library:Notify("Kick Ultimate off", 2) end end

-- ============================================================
-- ANTI INPUT v3
-- ============================================================
AntiInput = { Enabled = false, OldNewIndex = nil, Hooked = false }
local function destroyCharacterMovers(char)
    if not char then return end
    if Config.FlyEnabled then return end
    for _, d in ipairs(char:GetDescendants()) do
        local cn = d.ClassName
        for _, blocked in ipairs(State.AntiInputBlockedClasses) do
            if cn == blocked then pcall(function() d:Destroy() end); break end
        end
    end
end
local function attachAntiInputChildListener(char)
    if State.AntiInputChildConn then pcall(function() State.AntiInputChildConn:Disconnect() end); State.AntiInputChildConn = nil end
    if not char then return end
    State.AntiInputChildConn = char.DescendantAdded:Connect(function(d)
        if not AntiInput.Enabled then return end
        if State.Teleporting or State.ManualReset then return end
        if Config.FlyEnabled then return end
        if Config.SpeedEnabled or Config.DoubleJump then return end
        local cn = d.ClassName
        for _, blocked in ipairs(State.AntiInputBlockedClasses) do
            if cn == blocked then
                task.defer(function() if d and d.Parent then pcall(function() d:Destroy() end) end end)
                break
            end
        end
    end)
end
installAntiInputHooks = function()
    if AntiInput.Hooked then return end
    pcall(function()
        local mt = getrawmetatable(game)
        if mt and not AntiInput.OldNewIndex then
            setreadonly(mt, false)
            AntiInput.OldNewIndex = mt.__newindex
            mt.__newindex = newcclosure(function(self, key, value)
                if State.ScriptClosed then return AntiInput.OldNewIndex(self, key, value) end
                if AntiInput.Enabled and not checkcaller() then
                    if (key == "CFrame" or key == "Position") and self:IsA("BasePart")
                        and self:IsDescendantOf(LocalPlayer.Character)
                    then
                        if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        if State.ManualReset or State.Teleporting then
                            return AntiInput.OldNewIndex(self, key, value)
                        end
                        if tick() < State.SpawnGraceUntil then return AntiInput.OldNewIndex(self, key, value) end
                        if typeof(value) == "CFrame" or typeof(value) == "Vector3" then
                            local pos = (typeof(value) == "CFrame") and value.Position or value
                            local dist = (pos - self.Position).Magnitude
                            if dist > 3 then return end
                        end
                    end
                    if (key == "WalkSpeed" or key == "JumpPower") and self:IsA("Humanoid")
                        and self.Parent == LocalPlayer.Character
                        and not Config.SpeedEnabled and not Config.JumpEnabled
                    then
                        if typeof(value) == "number" and (
                            (key == "WalkSpeed" and value < 16) or (key == "JumpPower" and value < 50)
                        ) then return end
                    end
                end
                return AntiInput.OldNewIndex(self, key, value)
            end)
            setreadonly(mt, true)
        end
    end)
    AntiInput.Hooked = true
end
setAntiInput = function(state)
    AntiInput.Enabled = state
    if state then
        installAntiInputHooks(); installNamecallHook()
        local char = LocalPlayer.Character
        if char then
            local root = getRoot(char)
            if root then State.LastSafePosition = root.Position end
            attachAntiInputChildListener(char); destroyCharacterMovers(char)
        end
    else
        State.LastSafePosition = nil
        if State.AntiInputChildConn then pcall(function() State.AntiInputChildConn:Disconnect() end); State.AntiInputChildConn = nil end
    end
end

RunService.Heartbeat:Connect(function(dt)
    if State.ScriptClosed then return end
    if not AntiInput.Enabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root or not root.Parent then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return end
    if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then
        State.LastSafePosition = root.Position; return
    end
    if tick() < State.SpawnGraceUntil then State.LastSafePosition = root.Position; return end
    if State.Teleporting or State.ManualReset then State.LastSafePosition = root.Position; return end
    if State.LastSafePosition then
        local dist = (root.Position - State.LastSafePosition).Magnitude
        local frameRatio = math.clamp(dt / (1/60), 0.5, 3)
        local maxAllowed = 10 * frameRatio
        if dist > maxAllowed then
            State.AntiInputRevertCount = (State.AntiInputRevertCount or 0) + 1
            pcall(function()
                root.CFrame = CFrame.new(State.LastSafePosition)
                root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero
            end)
            if State.AntiInputRevertCount >= 60 then State.AntiInputRevertCount = 0 end
            return
        end
    end
    State.LastSafePosition = root.Position
    destroyCharacterMovers(char)
end)

pcall(function()
    RunService:BindToRenderStep("VoidAntiInputPin", Enum.RenderPriority.Last.Value + 1, function()
        if State.ScriptClosed then return end
        if not AntiInput.Enabled then return end
        if Config.SpeedEnabled or Config.FlyEnabled or Config.DoubleJump then return end
        if State.Teleporting or State.ManualReset then return end
        if tick() < State.SpawnGraceUntil then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root or not root.Parent then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return end
        if State.LastSafePosition then
            local dist = (root.Position - State.LastSafePosition).Magnitude
            if dist > 15 then
                pcall(function()
                    root.CFrame = CFrame.new(State.LastSafePosition)
                    root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
                end)
            end
        end
    end)
end)

-- ============================================================
-- FLY (adapted)
-- ============================================================
local FlyKeys = {W=false, A=false, S=false, D=false, E=false, Shift=false, Space=false}
local function destroyFlyGround()
    if State.FlyGroundPart then pcall(function() State.FlyGroundPart:Destroy() end); State.FlyGroundPart = nil end
end
local function enforceFlyProtection()
    if State.ScriptClosed or not Config.FlyEnabled then return end
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
    State.FlyHumanoid = hum
    ensureCameraOnHumanoid(hum)
    if not HardProtect.Enabled or not HardProtect.HooksInstalled then setHardProtection(true) end
    installFloorMaterialSpoof()
    pcall(function() Workspace.FallenPartsDestroyHeight = -math.huge end)
    pcall(function() hum.BreakJointsOnDeath = false; hum.RequiresNeck = false end)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
    end)
    if hum.PlatformStand then pcall(function() hum.PlatformStand = false end) end
    pcall(function()
        local s = hum:GetState()
        if s == Enum.HumanoidStateType.Dead or s == Enum.HumanoidStateType.Freefall or s == Enum.HumanoidStateType.Physics
            or s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.PlatformStanding
        then hum:ChangeState(Enum.HumanoidStateType.Running) end
    end)
    if not root.Anchored and not State.FlySyncInProgress and not State.FlyFinalBP then
        pcall(function() root.Anchored = true end)
    end
end
local function stopFly()
    local savedPos = State.FlyLogicalPos
    destroyFlyGround()
    State.FlyHumanoid = nil
    State.FlyLogicalPos = nil
    State.FlySyncTimer = 0
    if State.FlyConnection then pcall(function() State.FlyConnection:Disconnect() end); State.FlyConnection = nil end
    if State.FlyLockConnection then pcall(function() State.FlyLockConnection:Disconnect() end); State.FlyLockConnection = nil end
    pcall(function() Workspace.FallenPartsDestroyHeight = State.OriginalFallenDestroyHeight end)
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            if savedPos then
                pcall(function()
                    root.Anchored = false
                    root.CFrame = CFrame.new(savedPos)
                    root.Velocity = Vector3.zero
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
                if State.FlyFinalBP then pcall(function() State.FlyFinalBP:Destroy() end) end
                local bp = Instance.new("BodyPosition")
                bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bp.Position = savedPos
                bp.P = 50000; bp.D = 1000
                bp.Parent = root
                State.FlyFinalBP = bp
                State.FlyGraceUntil = tick() + 10
                task.delay(10, function()
                    if bp and bp.Parent then pcall(function() bp:Destroy() end) end
                    State.FlyFinalBP = nil; State.FlyGraceUntil = nil
                end)
            else
                pcall(function() root.Anchored = false end)
            end
        end
        if hum then
            ensureCameraOnHumanoid(hum)
            if not Config.AntiFallAll then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                end)
            end
        end
    end
end
local function startFly()
    if State.FlyFinalBP then pcall(function() State.FlyFinalBP:Destroy() end); State.FlyFinalBP = nil end
    stopFly()
    local char = LocalPlayer.Character; if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    State.FlyHumanoid = hum
    ensureCameraOnHumanoid(hum)
    installFloorMaterialSpoof(); enforceFlyProtection()
    State.FlyLogicalPos = root.Position
    State.FlySyncTimer = 0
    root.Anchored = true
    root.Velocity = Vector3.zero
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    State.FlyConnection = RunService.RenderStepped:Connect(function(dt)
        if State.ScriptClosed or not Config.FlyEnabled then return end
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not root.Parent or not hum then return end
        State.FlyHumanoid = hum
        ensureCameraOnHumanoid(hum); enforceFlyProtection()
        local cam = Workspace.CurrentCamera; if not cam then return end
        local moveDir = Vector3.zero
        if FlyKeys.W then moveDir += cam.CFrame.LookVector end
        if FlyKeys.S then moveDir -= cam.CFrame.LookVector end
        if FlyKeys.A then moveDir -= cam.CFrame.RightVector end
        if FlyKeys.D then moveDir += cam.CFrame.RightVector end
        if FlyKeys.E then moveDir += Vector3.new(0,1,0) end
        if FlyKeys.Shift then moveDir -= Vector3.new(0,1,0) end
        if FlyKeys.Space and not FlyKeys.E then moveDir += Vector3.new(0,1,0) end
        local step = Vector3.zero
        if moveDir.Magnitude > 0 then
            step = moveDir.Unit * Config.FlySpeed * dt
        else
            local t = tick()
            step = Vector3.new(math.sin(t*7)*0.02, math.cos(t*9)*0.02, math.sin(t*11)*0.02)
        end
        if not State.FlyLogicalPos then State.FlyLogicalPos = root.Position end
        State.FlyLogicalPos = State.FlyLogicalPos + step
        local look = cam.CFrame.LookVector
        if not State.FlySyncInProgress then
            root.CFrame = CFrame.lookAt(State.FlyLogicalPos, State.FlyLogicalPos + look)
            root.Velocity = Vector3.zero
            root.AssemblyLinearVelocity = Vector3.zero
        end
        State.LastSafePosition = State.FlyLogicalPos
        pcall(function()
            if hum:GetState() ~= Enum.HumanoidStateType.Running then
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
        State.FlySyncTimer = (State.FlySyncTimer or 0) + dt
        if State.FlySyncTimer >= 0.5 and not State.FlySyncInProgress then
            State.FlySyncTimer = 0
            State.FlySyncInProgress = true
            task.spawn(function()
                if not root or not root.Parent or not Config.FlyEnabled then
                    State.FlySyncInProgress = false; return
                end
                local curLook = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or root.CFrame.LookVector
                local targetCF = CFrame.lookAt(State.FlyLogicalPos, State.FlyLogicalPos + curLook)
                root.Anchored = false
                task.wait()
                if not root or not root.Parent or not Config.FlyEnabled then
                    if root and root.Parent then pcall(function() root.Anchored = true end) end
                    State.FlySyncInProgress = false; return
                end
                root.CFrame = targetCF
                task.wait()
                if root and root.Parent and Config.FlyEnabled then
                    pcall(function() root.Anchored = true end)
                end
                State.FlySyncInProgress = false
            end)
        end
    end)
    State.FlyLockConnection = RunService.Heartbeat:Connect(function()
        if State.ScriptClosed or not Config.FlyEnabled then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or not State.FlyLogicalPos then return end
        if State.FlySyncInProgress or not root.Anchored then return end
        local currentPos = root.Position
        local logicalPos = State.FlyLogicalPos
        local dist = (currentPos - logicalPos).Magnitude
        if dist > 0.5 then
            pcall(function()
                local look = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or root.CFrame.LookVector
                root.CFrame = CFrame.lookAt(logicalPos, logicalPos + look)
                root.Velocity = Vector3.zero
                root.AssemblyLinearVelocity = Vector3.zero
            end)
        end
    end)
end

UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = true end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = true end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = true end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = true end
    if input.KeyCode == Enum.KeyCode.E then FlyKeys.E = true end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then FlyKeys.W = false end
    if input.KeyCode == Enum.KeyCode.A then FlyKeys.A = false end
    if input.KeyCode == Enum.KeyCode.S then FlyKeys.S = false end
    if input.KeyCode == Enum.KeyCode.D then FlyKeys.D = false end
    if input.KeyCode == Enum.KeyCode.E then FlyKeys.E = false end
    if input.KeyCode == Enum.KeyCode.Space then FlyKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then FlyKeys.Shift = false end
end)

pcall(function()
    if State.FlySpoofHooked then return end
    local mt = getrawmetatable(game)
    if not mt then return end
    setreadonly(mt, false)
    local old = mt.__newindex
    mt.__newindex = newcclosure(function(self, key, value)
        if State.ScriptClosed then return old(self, key, value) end
        local blockActive = Config.FlyEnabled or (State.FlyGraceUntil and tick() < State.FlyGraceUntil)
        if not checkcaller() and blockActive
            and self:IsA("BasePart") and self:IsDescendantOf(LocalPlayer.Character)
            and not State.Teleporting and not State.ManualReset
        then
            if key == "CFrame" or key == "Position" then return end
            if key == "Anchored" then return end
        end
        return old(self, key, value)
    end)
    setreadonly(mt, true)
    State.FlySpoofHooked = true
end)

-- ============================================================
-- DOUBLE JUMP
-- ============================================================
local djAirJumps = 0; local djLastGroundTime = 0
RunService.Heartbeat:Connect(function()
    if State.ScriptClosed then return end
    if not Config.DoubleJump then djAirJumps = 0; return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then djAirJumps = 0; return end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.Landed or st == Enum.HumanoidStateType.Seated
        or st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming or st == Enum.HumanoidStateType.Dead
    then djAirJumps = 0; djLastGroundTime = tick() end
end)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or State.ScriptClosed then return end
    if input.KeyCode ~= Enum.KeyCode.Space then return end
    if not Config.DoubleJump then return end
    if Config.FlyEnabled then return end
    if State.Teleporting or State.ManualReset then return end
    if tick() - djLastGroundTime < 0.12 then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    local st = hum:GetState()
    if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then return end
    if djAirJumps >= 1 then return end
    djAirJumps = djAirJumps + 1
    local power = Config.DoubleJumpPower or 60
    if Config.JumpEnabled and Config.JumpValue and Config.JumpValue > power then power = Config.JumpValue end
    if hum.UseJumpPower and hum.JumpPower and hum.JumpPower > power then power = hum.JumpPower end
    root.Velocity = Vector3.new(root.Velocity.X, math.max(power, 50), root.Velocity.Z)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end)

-- ============================================================
-- TELEPORTE SUAVE
-- ============================================================
local Teleport = {Active = false, Connection = nil, Tween = nil}
stopTeleport = function()
    Teleport.Active = false; State.Teleporting = false
    if Teleport.Tween then pcall(function() Teleport.Tween:Cancel() end); Teleport.Tween = nil end
    if Teleport.Connection then pcall(function() Teleport.Connection:Disconnect() end); Teleport.Connection = nil end
end
safeTeleport = function(targetCFrame, speed)
    if State.ScriptClosed or not targetCFrame then return false end
    speed = speed or Config.TeleportSpeed or 350
    local char = LocalPlayer.Character; if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    local startPos = root.Position; local goalPos = targetCFrame.Position
    local totalDist = (goalPos - startPos).Magnitude
    if totalDist < 1 then return true end
    local wasAntiInput = AntiInput.Enabled
    if wasAntiInput then setAntiInput(false) end
    stopTeleport()
    State.Teleporting = true; Teleport.Active = true
    if not HardProtect.Enabled then setHardProtection(true) end
    local tweenSpeed = 80
    local duration = math.clamp(totalDist / tweenSpeed, 0.12, 2.5)
    local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    Teleport.Tween = tween; tween:Play()
    local finished = false; local conn
    conn = tween.Completed:Connect(function()
        if finished then return end
        finished = true; if conn then conn:Disconnect() end
        if State.ScriptClosed then return end
        pcall(function()
            root.CFrame = targetCFrame
            root.Velocity = Vector3.zero; root.AssemblyLinearVelocity = Vector3.zero
            char:PivotTo(targetCFrame); State.LastSafePosition = goalPos
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
        stopTeleport()
        if wasAntiInput then setAntiInput(true) end
    end)
    Teleport.Connection = conn
    return true
end

-- ============================================================
-- CHARACTER ADDED
-- ============================================================
LocalPlayer.CharacterAdded:Connect(function(newChar)
    if State.ScriptClosed then return end
    if State.FlyFinalBP then pcall(function() State.FlyFinalBP:Destroy() end); State.FlyFinalBP = nil end
    State.LastSafePosition = nil; State.Teleporting = false; State.ManualReset = false
    State.SpawnGraceUntil = tick() + 2.5; State.FlyHumanoid = nil; State.FlyLogicalPos = nil
    State.FlySyncTimer = 0; State.FlySyncInProgress = false; State.FlyGraceUntil = nil
    State.AntiInputRevertCount = 0
    destroyFlyGround(); collectCharacterParts(newChar)
    newChar.DescendantAdded:Connect(addCharacterPart)
    task.wait(0.5)
    local root = newChar:FindFirstChild("HumanoidRootPart")
    local hum = newChar:FindFirstChildOfClass("Humanoid")
    if root then State.LastSafePosition = root.Position end
    if hum then ensureCameraOnHumanoid(hum) end
    HardProtect.HooksInstalled = false
    HardProtect.OldTakeDamage = nil; HardProtect.OldChangeState = nil; HardProtect.OldBreakJoints = nil
    for _, c in ipairs(HardProtect.Connections) do pcall(function() c:Disconnect() end) end
    HardProtect.Connections = {}
    if HardProtect.Enabled or Config.FlyEnabled then setHardProtection(true) end
    AntiInput.Hooked = false
    if AntiInput.Enabled then
        installAntiInputHooks(); installNamecallHook(); attachAntiInputChildListener(newChar)
        if root then State.LastSafePosition = root.Position end
    end
    if Config.FlyEnabled then
        task.wait(0.2); setHardProtection(true)
        if hum then State.FlyHumanoid = hum end
        installFloorMaterialSpoof(); enforceFlyProtection(); startFly()
    end
end)

-- ============================================================
-- LOOPS PRINCIPAIS
-- ============================================================
RunService.Stepped:Connect(function()
    if State.ScriptClosed then return end
    pcall(function()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

RunService.RenderStepped:Connect(function()
    if State.ScriptClosed then return end
    pcall(function()
        Camera = Workspace.CurrentCamera
        if Camera and Config.CameraFOV then Camera.FieldOfView = Config.CameraFOV end
        if Camera then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and Config.FlyEnabled and Camera.CameraSubject ~= hum then
                Camera.CameraSubject = hum
            end
        end
        updateBrainrotHighlights()
        if Config.FlyEnabled then enforceFlyProtection() end
    end)
end)

RunService.Heartbeat:Connect(function()
    if State.ScriptClosed then return end
    pcall(function()
        local char = LocalPlayer.Character; if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and Config.SpeedEnabled then
            if hum.WalkSpeed ~= Config.SpeedValue then hum.WalkSpeed = Config.SpeedValue end
        end
        if hum and Config.JumpEnabled then
            hum.UseJumpPower = true; hum.JumpPower = Config.JumpValue
        end
        if hum and not State.ManualReset then
            if (HardProtect.Enabled or Config.FlyEnabled) and hum.Health < hum.MaxHealth then
                pcall(function() hum.Health = hum.MaxHealth end)
            end
        end
        local wantNoclip = (Config.Noclip or State.WalkFlinging) and hum and not hum.SeatPart and hum:GetState() ~= Enum.HumanoidStateType.Seated
        if wantNoclip ~= State.NoclipApplied then State.NoclipApplied = wantNoclip; applyNoclipToCharacter(wantNoclip) end
        if Config.FlyEnabled then
            enforceFlyProtection()
            if hum then
                pcall(function()
                    if hum:GetState() ~= Enum.HumanoidStateType.Running then
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end
        end
    end)
end)

-- ============================================================
-- UI
-- ============================================================
local Window = Library:CreateWindow({
    Title = "Void Hub", Footer = "Steal a Brainrot",
    ToggleKeybind = Enum.KeyCode.RightControl,
    Center = true, AutoShow = true, NotifySide = "Right",
    Resizable = true, ShowCustomCursor = true,
})
local Tabs = {
    Brainrot  = Window:AddTab("Brainrot", "box"),
    Player    = Window:AddTab("Player", "user"),
    Client    = Window:AddTab("Client", "settings"),
    Commands  = Window:AddTab("Server", "terminal"),
    AntiKicks = Window:AddTab("Anti Kicks", "shield"),
}

-- TAB BRAINROT
local BRLeft  = Tabs.Brainrot:AddLeftGroupbox("Brainrot")
local BRRight = Tabs.Brainrot:AddRightGroupbox("Steal")
BRLeft:AddToggle("BrainrotHighlight", {
    Text = "Brainrot Highlight (Vermelho)",
    Default = false,
    Callback = function(v) Config.BrainrotHighlight = v end,
})
BRLeft:AddButton({
    Text = "TP para minha Base",
    Func = function()
        local base = getPlayerBase()
        if base then
            local cf = getBaseSpawnCFrame(base)
            if cf then safeTeleport(cf, Config.TeleportSpeed) end
        else
            Library:Notify("Base nao encontrada!", 3)
        end
    end,
})
BRRight:AddToggle("AutoSteal", {
    Text = "Auto Steal (rouba e volta pra base)",
    Default = false,
    Callback = function(v)
        Config.AutoSteal = v
        if v then startAutoSteal() else stopAutoSteal() end
    end,
})
BRRight:AddSlider("AutoStealDelay", {
    Text = "Delay do Steal",
    Default = 0.3, Min = 0.1, Max = 2, Rounding = 2,
    Callback = function(v) Config.AutoStealDelay = v end,
})

-- TAB PLAYER
local PLeft  = Tabs.Player:AddLeftGroupbox("Movimento")
local PRight = Tabs.Player:AddRightGroupbox("Utilidades")
PLeft:AddToggle("SpeedHack", {Text = "Speed Hack", Default = false, Callback = function(v) Config.SpeedEnabled = v; if v then installSpeedHook() end end})
PLeft:AddSlider("SpeedValue", {Text = "Velocidade", Default = 60, Min = 16, Max = 200, Rounding = 0, Callback = function(v) Config.SpeedValue = v end})
PLeft:AddToggle("JumpPower", {Text = "Jump Power", Default = false, Callback = function(v) Config.JumpEnabled = v end})
PLeft:AddSlider("JumpValue", {Text = "Altura do Pulo", Default = 120, Min = 50, Max = 500, Rounding = 0, Callback = function(v) Config.JumpValue = v end})
PLeft:AddToggle("DoubleJump", {Text = "Double Jump", Default = false, Callback = function(v) Config.DoubleJump = v end})
PLeft:AddSlider("DoubleJumpPower", {Text = "Forca do Double Jump", Default = 60, Min = 50, Max = 300, Rounding = 0, Callback = function(v) Config.DoubleJumpPower = v end})
PLeft:AddToggle("Fly", {Text = "Fly [E sobe | SHIFT desce]", Default = false, Callback = function(v)
    Config.FlyEnabled = v
    if v then
        setHardProtection(true)
        installFloorMaterialSpoof(); enforceFlyProtection(); startFly()
        local char = LocalPlayer.Character; local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then State.FlyHumanoid = hum; ensureCameraOnHumanoid(hum) end
        Library:Notify("Fly on", 2)
    else
        stopFly()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                ensureCameraOnHumanoid(hum)
                pcall(function()
                    hum.BreakJointsOnDeath = true; hum.RequiresNeck = true
                    hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                end)
                HardProtect.Enabled = false
            end
        end
        Library:Notify("Fly off", 2)
    end
end})
PLeft:AddSlider("FlySpeed", {Text = "Velocidade do Fly", Default = 80, Min = 20, Max = 300, Rounding = 0, Callback = function(v) Config.FlySpeed = v end})
PLeft:AddToggle("Noclip", {Text = "Noclip", Default = false, Callback = function(v) Config.Noclip = v end})

-- TAB CLIENT
local CLeft  = Tabs.Client:AddLeftGroupbox("Ambiente")
local CRight = Tabs.Client:AddRightGroupbox("Visual")
CLeft:AddToggle("Fullbright", {Text = "Fullbright", Default = false, Callback = function(v)
    if State.FullbrightConnection then State.FullbrightConnection:Disconnect(); State.FullbrightConnection = nil end
    State.Fullbright = v
    if v then
        State.FullbrightConnection = RunService.RenderStepped:Connect(function()
            if State.ScriptClosed then return end
            Lighting.Brightness = 3; Lighting.Ambient = Color3.fromRGB(180,180,180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
            Lighting.FogEnd = 1000000; Lighting.FogStart = 0
            Lighting.GlobalShadows = false; Lighting.ClockTime = 14
        end)
    else
        Lighting.Brightness = 1; Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
        Lighting.FogEnd = 1000; Lighting.GlobalShadows = true
    end
end})

-- TAB SERVER (REAL LAG + REAL SHUTDOWN)
local SLeft  = Tabs.Commands:AddLeftGroupbox("Server Attack")
local SRight = Tabs.Commands:AddRightGroupbox("Utilidades")
SLeft:AddToggle("RealLag", {
    Text = "Real Lag Server (FPS drop para TODOS)",
    Default = false,
    Tooltip = "Spawn de milhares de parts fisicas → FPS baixo para todos os jogadores.",
    Callback = function(v)
        Config.LagEnabled = v
        if v then startRealLag() else stopRealLag() end
    end,
})
SLeft:AddSlider("LagPower", {
    Text = "Lag Power (parts por ciclo)",
    Default = 5, Min = 1, Max = 10, Rounding = 0,
    Callback = function(v) Config.LagPower = v end,
})
SLeft:AddToggle("RealShutdown", {
    Text = "Real Shutdown Server (OOM crash)",
    Default = false,
    Tooltip = "Enche memoria do servidor com parts + remotes → crash.",
    Callback = function(v)
        Config.ShutdownEnabled = v
        if v then startRealShutdown() else stopRealShutdown() end
    end,
})
SRight:AddButton({
    Text = "TP para minha Base",
    Func = function()
        local base = getPlayerBase()
        if base then
            local cf = getBaseSpawnCFrame(base)
            if cf then safeTeleport(cf, Config.TeleportSpeed) end
        else
            Library:Notify("Base nao encontrada!", 3)
        end
    end,
})
SRight:AddButton({Text = "Parar TP", Func = function() stopTeleport(); Library:Notify("TP stopped", 2) end})

-- TAB ANTI KICKS
local AKLeft1 = Tabs.AntiKicks:AddLeftGroupbox("Anti-Kick")
AKLeft1:AddToggle("AntiKickClassic", {Text = "Anti Kick", Default = false, Callback = function(v) setAntiKickClassic(v) end})
AKLeft1:AddToggle("KickShield", {Text = "Kick Shield", Default = false, Callback = function(v) setKickShield(v) end})
AKLeft1:AddToggle("KickGuard", {Text = "Kick Guard", Default = false, Callback = function(v) setKickGuard(v) end})
AKLeft1:AddToggle("KickFortress", {Text = "Kick Fortress", Default = false, Callback = function(v) setKickFortress(v) end})
AKLeft1:AddToggle("KickBlock", {Text = "Kick Block", Default = false, Callback = function(v) setKickBlock(v) end})

local AKLeft2 = Tabs.AntiKicks:AddLeftGroupbox("Anti-Kick Advanced")
AKLeft2:AddToggle("KickWall", {Text = "Kick Wall", Default = false, Callback = function(v) setKickWall(v) end})
AKLeft2:AddToggle("KickBarrier", {Text = "Kick Barrier", Default = false, Callback = function(v) setKickBarrier(v) end})
AKLeft2:AddToggle("KickArmor", {Text = "Kick Armor", Default = false, Callback = function(v) setKickArmor(v) end})
AKLeft2:AddToggle("KickUltimate", {Text = "Kick Ultimate", Default = false, Callback = function(v) setKickUltimate(v) end})

local AKRight = Tabs.AntiKicks:AddRightGroupbox("Anti Input")
AKRight:AddToggle("AntiInput", {Text = "Anti Input v3", Default = false, Callback = function(v) setAntiInput(v) end})

-- ============================================================
-- FINALIZAÇÃO
-- ============================================================
task.spawn(function() while not State.ScriptClosed do task.wait(1) end end)
Library:Notify("Void Hub v1.0 | Steal a Brainrot carregado!", 6)