-- UnderBoss Main Script
-- Generates 2000 original dialog lines at runtime and provides a boss framework for Roblox
-- Author: Copilot-style generator for Teapokk
-- This LocalScript is intended to be placed in StarterPlayerScripts or a LocalScript context

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

-- ============================
-- Configuration and assets
-- ============================
local config = {}
config.defaultWalkSpeed = 16
config.dialogLinesCount = 2000 -- total generated lines
config.menuMusicId = "rbxassetid://0" -- replace with an actual asset id if desired

-- sound placeholders (you can replace these with your chosen asset IDs)
local soundIds = {
    textBlip = "rbxassetid://5416485881",
    gasterCharge = "rbxassetid://81790357479892",
    gasterFire = "rbxassetid://74342302393664",
    megalovania = "rbxassetid://15689445000",
    death = "rbxassetid://8391420364"
}

-- ============================
-- Utility functions
-- ============================
local function playSound(id, volume, pitch, parent)
    if not id or id == "rbxassetid://0" then return nil end
    local s = Instance.new("Sound")
    s.SoundId = id
    s.Volume = volume or 1
    s.PlaybackSpeed = pitch or 1
    s.Parent = parent or Workspace
    s:Play()
    Debris:AddItem(s, 8)
    return s
end

local function safeDestroy(inst)
    if inst and inst.Parent then
        inst:Destroy()
    end
end

local function makeGuiName(base)
    return "UnderBoss_" .. base
end

-- ============================
-- Dialog Generation (2000 lines)
-- ============================

local function seededRandom(seed)
    -- simple LCG for deterministic but varied text
    local a, c, m = 1664525, 1013904223, 2^32
    local state = seed or os.time()
    return function()
        state = (a * state + c) % m
        return state / m
    end
end

local phraseStarts = {
    "It's a fine day for a fight.", "You entered the arena.", "Now then.", "I won't go easy.", "Prepare yourself.",
    "That's not very nice.", "Ha! Try harder.", "OK.", "Listen to me.", "Just, please be careful."
}
local phraseMiddles = {
    "The ground feels different here.", "You seem determined.", "This won't end well for you.", "You can't dodge forever.",
    "Not all things can be fixed.", "You have to try.", "Focus on your soul.", "Don't lose heart.", "Keep moving.", "Time flows differently."
}
local phraseEnds = {
    "Good luck.", "Let's go.", "Now!", "Too slow.", "Is that all?", "Not bad.", "Again.", "Impossible.", "Stay sharp.", "And... fight."
}

local function generateDialogLines(n)
    local t = {}
    local rnd = seededRandom(1234567)
    for i=1,n do
        local s = phraseStarts[math.floor(rnd()*#phraseStarts)+1]
        local m = phraseMiddles[math.floor(rnd()*#phraseMiddles)+1]
        local e = phraseEnds[math.floor(rnd()*#phraseEnds)+1]
        t[i] = string.format("%d. %s %s %s", i, s, m, e)
    end
    return t
end

local dialogLines = generateDialogLines(config.dialogLinesCount)

-- ============================
-- Simple Pixel Art numeric table utilities
-- We'll provide modest-sized pixel arrays for each boss (original-style but inspired)
-- Not using copyrighted sprites; these are new numeric arrays.
-- ============================

local function colorFromId(id)
    if id == 0 then return nil end
    if id == 1 then return Color3.fromRGB(255,255,255) end
    if id == 2 then return Color3.fromRGB(0,0,0) end
    if id == 3 then return Color3.fromRGB(255,0,0) end
    if id == 4 then return Color3.fromRGB(0,255,255) end
    if id == 5 then return Color3.fromRGB(255,200,100) end
    if id == 6 then return Color3.fromRGB(100,100,255) end
    return Color3.fromRGB(128,128,128)
end

local function renderPixelArt(parentFolder, centerPos, tableArray, pixelSize, zOff)
    pixelSize = pixelSize or 1.2
    zOff = zOff or 12
    local parts = {}
    for y,row in ipairs(tableArray) do
        for x,val in ipairs(row) do
            if val ~= 0 then
                local p = Instance.new("Part")
                p.Size = Vector3.new(pixelSize, pixelSize, 1)
                local width = #row * pixelSize
                local xPos = centerPos.X + ((x - (#row/2)) * pixelSize)
                local yPos = centerPos.Y + (pixelSize * (#tableArray/2 - y))
                p.Position = Vector3.new(xPos, yPos, centerPos.Z + zOff)
                p.Anchored = true
                p.CanCollide = false
                p.Color = colorFromId(val)
                p.Parent = parentFolder
                table.insert(parts, p)
            end
        end
    end
    return parts
end

-- Example small sprites (you can expand these arrays)
local torielSprite = {
    {0,0,1,1,1,0,0},
    {0,1,4,4,4,1,0},
    {1,4,2,2,2,4,1},
    {1,4,2,3,2,4,1},
    {0,1,4,4,4,1,0},
    {0,0,1,1,1,0,0}
}

local sansSprite = {
    {0,0,1,1,1,0,0},
    {0,1,2,2,2,1,0},
    {1,2,2,4,2,2,1},
    {1,2,4,4,4,2,1},
    {0,1,2,2,2,1,0},
    {0,0,1,1,1,0,0}
}

-- ============================
-- Cleanup utility
-- ============================

local function cleanupBattleGui()
    if playerGui:FindFirstChild(makeGuiName("BattleUI")) then
        playerGui[makeGuiName("BattleUI")]:Destroy()
    end
    if Workspace:FindFirstChild("UnderBossArena") then
        Workspace.UnderBossArena:Destroy()
    end
    hum.WalkSpeed = config.defaultWalkSpeed
    hum.PlatformStand = false
end

-- ============================
-- Arena creator
-- ============================

local function createArena(size, floorColor)
    cleanupBattleGui()
    local folder = Instance.new("Folder")
    folder.Name = "UnderBossArena"
    folder.Parent = Workspace

    local center = root.Position
    local floor = Instance.new("Part")
    floor.Size = Vector3.new(size,1,size)
    floor.Position = center - Vector3.new(0,3,0)
    floor.Anchored = true
    floor.Color = floorColor or Color3.fromRGB(30,30,30)
    floor.Parent = folder

    local thickness = 2
    local height = 40
    local half = size/2
    local function makeWall(pos, sizev)
        local w = Instance.new("Part")
        w.Size = sizev
        w.Position = pos
        w.Anchored = true
        w.Transparency = 1
        w.CanCollide = true
        w.Parent = folder
    end

    makeWall(center + Vector3.new(half + thickness/2, height/2 - 3, 0), Vector3.new(thickness, height, size + 10))
    makeWall(center - Vector3.new(half + thickness/2, -height/2 + 3, 0), Vector3.new(thickness, height, size + 10))
    makeWall(center + Vector3.new(0, height/2 - 3, half + thickness/2), Vector3.new(size + 10, height, thickness))
    makeWall(center - Vector3.new(0, -height/2 + 3, half + thickness/2), Vector3.new(size + 10, height, thickness))

    return folder, center
end

-- ============================
-- Simple damage system (distance checks)
-- ============================

local function applyAoE(sourcePos, radius, damage)
    if (root.Position - sourcePos).Magnitude <= radius then
        if hum and hum.Health > 0 then
            hum:TakeDamage(damage)
        end
    end
end

-- ============================
-- Toriel boss implementation (example of a fully realized fight)
-- This includes a custom UI, pixel art render, dialog, and attack routines.
-- ============================

local Toriel = {}

function Toriel:Start()
    cleanupBattleGui()
    local folder, center = createArena(40, Color3.fromRGB(60,10,60))
    local gui = Instance.new("ScreenGui", playerGui)
    gui.Name = makeGuiName("BattleUI")

    -- Toriel themed dialog box
    local dialogFrame = Instance.new("Frame", gui)
    dialogFrame.Size = UDim2.new(0.6,0,0.22,0)
    dialogFrame.Position = UDim2.new(0.2,0,0.68,0)
    dialogFrame.BackgroundColor3 = Color3.fromRGB(30,10,40)
    dialogFrame.BorderSizePixel = 6
    dialogFrame.BorderColor3 = Color3.fromRGB(200,160,120)
    dialogFrame.Name = "TorielDialog"

    local dialogText = Instance.new("TextLabel", dialogFrame)
    dialogText.Size = UDim2.new(0.95,0,0.85,0)
    dialogText.Position = UDim2.new(0.025,0,0.05,0)
    dialogText.BackgroundTransparency = 1
    dialogText.TextColor3 = Color3.fromRGB(240,240,240)
    dialogText.TextScaled = true
    dialogText.Font = Enum.Font.Garamond
    dialogText.TextXAlignment = Enum.TextXAlignment.Left
    dialogText.TextYAlignment = Enum.TextYAlignment.Top
    dialogText.Text = ""

    -- Toriel soul mechanics HUD (a protection meter and item count)
    local hud = Instance.new("Frame", gui)
    hud.Size = UDim2.new(0.28,0,0.12,0)
    hud.Position = UDim2.new(0.02,0,0.02,0)
    hud.BackgroundTransparency = 1

    local shieldBarBack = Instance.new("Frame", hud)
    shieldBarBack.Size = UDim2.new(1,0,0.4,0)
    shieldBarBack.Position = UDim2.new(0,0,0,0)
    shieldBarBack.BackgroundColor3 = Color3.fromRGB(20,80,40)
    shieldBarBack.BorderSizePixel = 2
    shieldBarBack.BorderColor3 = Color3.fromRGB(0,0,0)

    local shieldBar = Instance.new("Frame", shieldBarBack)
    shieldBar.Size = UDim2.new(0.75,0,1,0)
    shieldBar.Position = UDim2.new(0,0,0,0)
    shieldBar.BackgroundColor3 = Color3.fromRGB(100,220,120)

    local itemText = Instance.new("TextLabel", hud)
    itemText.Size = UDim2.new(1,0,0.6,0)
    itemText.Position = UDim2.new(0,0,0.45,0)
    itemText.BackgroundTransparency = 1
    itemText.Text = "Frying Snow: 3"
    itemText.TextColor3 = Color3.fromRGB(255,255,255)
    itemText.TextScaled = true
    itemText.Font = Enum.Font.GothamBold

    -- Toriel pixel art
    local artFolder = Instance.new("Folder", folder)
    artFolder.Name = "TorielArt"
    local artParts = renderPixelArt(artFolder, center + Vector3.new(0,16,12), torielSprite, 1.2, 12)

    -- Battle music
    local music = playSound(config.menuMusicId, 0.45, 1, Workspace)
    if music then music.Name = "BattleMusic" music.Looped = true end

    -- Typing function with blip sounds
    local function typeText(txt)
        dialogText.Text = ""
        for i=1,#txt do
            dialogText.Text = string.sub(txt,1,i)
            local ch = string.sub(txt,i,i)
            if ch ~= ' ' then
                playSound(soundIds.textBlip, 0.18, 1, dialogFrame)
            end
            task.wait(0.03)
        end
    end

    -- Attack routines
    local active = true

    local function healPulse()
        if not active then return end
        typeText("Toriel glows kindly and the healing warmth flows through you.")
        hum.Health = math.min(hum.Health + 20, hum.MaxHealth)
        playSound(soundIds.gasterCharge, 0.6, 1.0)
    end

    local function fireFlameColumn(offsetX)
        if not active then return end
        local flame = Instance.new("Part", folder)
        flame.Size = Vector3.new(3,10,3)
        flame.Position = center + Vector3.new(offsetX, 10, 0)
        flame.Anchored = true
        flame.BrickColor = BrickColor.new("Bright orange")
        flame.Material = Enum.Material.Neon
        playSound(soundIds.gasterFire, 0.8)
        applyAoE(flame.Position, 4, 18)
        Debris:AddItem(flame, 0.9)
    end

    local function torielAttackPattern()
        if not active then return end
        typeText("Toriel prepares a kind but firm attack.")
        for i=1,3 do
            if not active then break end
            fireFlameColumn(-8 + i*8)
            task.wait(0.6)
        end
        task.wait(1.2)
    end

    -- Run a simple loop alternating between attack and respite
    task.spawn(function()
        local idx = 1
        while active do
            typeText(dialogLines[(idx % #dialogLines) + 1])
            task.wait(0.5)
            torielAttackPattern()
            task.wait(0.8)
            healPulse()
            idx = idx + 1
            task.wait(1.2)
        end
    end)

    -- On death cleanup
    hum.Died:Connect(function()
        active = false
        cleanupBattleGui()
        playSound(soundIds.death, 1.2)
        task.delay(2, function()
            if playerGui:FindFirstChild(makeGuiName("BattleUI")) then
                playerGui[makeGuiName("BattleUI")]:Destroy()
            end
        end)
    end)

    -- Simple player-rescue: after 20 seconds, end battle
    task.spawn(function()
        task.wait(60)
        active = false
        cleanupBattleGui()
    end)

end

-- ============================
-- Boss manager orchestrates selection and battle lifecycle
-- ============================

local BossManager = {}
BossManager.current = nil

function BossManager:ShowMenu()
    cleanupBattleGui()
    local gui = Instance.new("ScreenGui", playerGui)
    gui.Name = makeGuiName("MenuUI")
    local bg = Instance.new("Frame", gui)
    bg.Size = UDim2.new(1,0,1,0)
    bg.BackgroundColor3 = Color3.fromRGB(10,10,10)

    local title = Instance.new("TextLabel", bg)
    title.Size = UDim2.new(0.8,0,0.12,0)
    title.Position = UDim2.new(0.1,0,0.04,0)
    title.BackgroundTransparency = 1
    title.Text = "UNDERBOSS - SELECT BOSS"
    title.TextScaled = true
    title.Font = Enum.Font.BurbankSmall
    title.TextColor3 = Color3.fromRGB(255,255,255)

    local function makeButton(text, pos, cb)
        local btn = Instance.new("TextButton", bg)
        btn.Size = UDim2.new(0.25,0,0.08,0)
        btn.Position = pos
        btn.Text = text
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.BackgroundColor3 = Color3.fromRGB(40,40,40)
        btn.TextColor3 = Color3.fromRGB(255,230,120)
        btn.BorderSizePixel = 2
        btn.MouseButton1Click:Connect(function()
            gui:Destroy()
            if cb then cb() end
        end)
    end

    makeButton("Toriel (Full)", UDim2.new(0.15,0,0.25,0), function() Toriel:Start() end)
    makeButton("Papyrus (Soon)", UDim2.new(0.425,0,0.25,0), function() warn("Papyrus not implemented in this commit") end)
    makeButton("Undyne (Soon)", UDim2.new(0.7,0,0.25,0), function() warn("Undyne not implemented in this commit") end)
    makeButton("Asgore (Soon)", UDim2.new(0.15,0,0.4,0), function() warn("Asgore not implemented in this commit") end)
    makeButton("Flowey (Soon)", UDim2.new(0.425,0,0.4,0), function() warn("Flowey not implemented in this commit") end)
    makeButton("Sans (Soon)", UDim2.new(0.7,0,0.4,0), function() warn("Sans not implemented in this commit") end)

end

-- Show menu on script start
BossManager:ShowMenu()

-- Provide simple chat commands
player.Chatted:Connect(function(msg)
    if msg == "/2d" then
        camera.CameraType = Enum.CameraType.Scriptable
        local cframe = CFrame.new(root.Position + Vector3.new(0, 25, 40))
        camera.CFrame = cframe
        warn("2D mode enabled")
    elseif msg == "/3d" then
        camera.CameraType = Enum.CameraType.Custom
        warn("3D mode restored")
    elseif msg == "/cleanup" then
        cleanupBattleGui()
    end
end)
