--[[
    ███████╗██╗      █████╗ ███████╗██╗  ██╗
    ██╔════╝██║     ██╔══██╗██╔════╝██║  ██║
    █████╗  ██║     ███████║███████╗███████║
    ██╔══╝  ██║     ██╔══██║╚════██║██╔══██║
    ██║     ███████╗██║  ██║███████║██║  ██║
    ╚═╝     ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
    
    FLASH-HUB BY ZEN
    Fitur: FPS Tracker | FPS Booster | Anti Lag | Map Kompress 50%
--]]

-- Variable Utama
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local coreGui = game:GetService("CoreGui")
local lighting = game:GetService("Lighting")
local workspace = game:GetService("Workspace")

-- ========== FPS TRACKER REAL TIME ==========
local fps = 0
local lastTime = tick()
local frameCount = 0

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 100, 0, 30)
fpsLabel.Position = UDim2.new(0, 10, 0, 10)
fpsLabel.BackgroundTransparency = 0.5
fpsLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
fpsLabel.TextScaled = true
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.Text = "FPS: 0"
fpsLabel.BorderSizePixel = 0
fpsLabel.ZIndex = 10

runService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local currentTime = tick()
    if currentTime - lastTime >= 1 then
        fps = frameCount
        frameCount = 0
        lastTime = currentTime
        fpsLabel.Text = "FPS: " .. fps
        -- Warna FPS berdasarkan performa
        if fps >= 60 then
            fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        elseif fps >= 30 then
            fpsLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
        else
            fpsLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
        end
    end
end)

-- ========== FPS BOOSTER REAL FUNCTION ==========
local function fpsBooster()
    -- Matikan efek visual yang berat
    settings().Rendering.QualityLevel = 1
    -- Turunkan render distance
    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = 70
    end
    -- Matikan partikel berlebihan
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
            v.Enabled = false
        end
    end
    -- Optimasi lighting
    lighting.GlobalShadows = false
    lighting.FogEnd = 100
    lighting.FogStart = 50
    lighting.Brightness = 1
    lighting.ClockTime = 12
end

-- ========== ANTI LAG REAL FUNCTION ==========
local function antiLag()
    -- Hapus decals dan texture yang ga penting
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        end
        if v:IsA("MeshPart") or v:IsA("Part") then
            v.Material = Enum.Material.Plastic
            v.Reflectance = 0
        end
    end
    -- Matikan animasi lingkungan yang berat
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("AnimationController") or v:IsA("Animator") then
            pcall(function()
                v:Stop()
            end)
        end
    end
    -- Matikan suara lingkungan (biar ga overload)
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Sound") and not v.Parent:IsA("Tool") then
            v.Volume = 0
            v:Stop()
        end
    end
end

-- ========== MAP KOMPRESS 50% (AUDIO, UI, MAP) ==========
local function compressMap()
    -- === Kompress Audio 50% ===
    local allSounds = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Sound") then
            table.insert(allSounds, v)
        end
    end
    for _, sound in pairs(allSounds) do
        sound.Volume = math.clamp(sound.Volume * 0.5, 0, 0.5)
        sound.PlaybackSpeed = math.clamp(sound.PlaybackSpeed * 0.8, 0.5, 1)
    end
    
    -- === Kompress UI 50% ===
    for _, v in pairs(coreGui:GetDescendants()) do
        if v:IsA("GuiObject") and v ~= fpsLabel then
            v.Size = UDim2.new(v.Size.X.Scale * 0.7, v.Size.X.Offset * 0.7, v.Size.Y.Scale * 0.7, v.Size.Y.Offset * 0.7)
            if v:IsA("TextLabel") or v:IsA("TextButton") then
                v.TextScaled = true
            end
        end
    end
    
    -- === Kompress Map 50% ===
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v.Parent:IsA("Tool") then
            v.Size = Vector3.new(v.Size.X * 0.5, v.Size.Y * 0.5, v.Size.Z * 0.5)
        end
        if v:IsA("Model") then
            local newPos = v.Position * 0.5
            v:SetPrimaryPartCFrame(CFrame.new(newPos))
        end
    end
end

-- ========== GUI KEREN (BISA RESIZE + EXIT) ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlashHubGUI"
screenGui.Parent = coreGui
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Main Frame (Draggable, Resizable)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 450)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -225)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

-- Efek glassmorphism (blur)
local blurEffect = Instance.new("BlurEffect")
blurEffect.Size = 10
blurEffect.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
header.BorderSizePixel = 0
header.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ FLASH-HUB BY ZEN ⚡"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = header

-- Tombol Exit (Real Function)
local exitBtn = Instance.new("TextButton")
exitBtn.Size = UDim2.new(0, 30, 1, -10)
exitBtn.Position = UDim2.new(1, -35, 0, 5)
exitBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
exitBtn.Text = "✕"
exitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
exitBtn.TextSize = 18
exitBtn.Font = Enum.Font.GothamBold
exitBtn.BorderSizePixel = 0
exitBtn.Parent = header
exitBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    fpsLabel:Destroy()
end)

-- Tombol Resize (Mini / Big)
local resizeBtn = Instance.new("TextButton")
resizeBtn.Size = UDim2.new(0, 30, 0, 30)
resizeBtn.Position = UDim2.new(0, 10, 1, -40)
resizeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
resizeBtn.Text = "□"
resizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resizeBtn.TextSize = 18
resizeBtn.Font = Enum.Font.GothamBold
resizeBtn.BorderSizePixel = 0
resizeBtn.Parent = mainFrame

local isBig = true
resizeBtn.MouseButton1Click:Connect(function()
    if isBig then
        tweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 180, 0, 250)
        }):Play()
        isBig = false
    else
        tweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 350, 0, 450)
        }):Play()
        isBig = true
    end
end)

-- Content Frame (Scrollable)
local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -20, 1, -50)
contentFrame.Position = UDim2.new(0, 10, 0, 45)
contentFrame.BackgroundTransparency = 1
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 300)
contentFrame.ScrollBarThickness = 5
contentFrame.Parent = mainFrame

local uiList = Instance.new("UIListLayout")
uiList.Padding = UDim.new(0, 10)
uiList.Parent = contentFrame

-- ========== FITUR BUTTONS ==========
local buttons = {
    {name = "📊 FPS TRACKER", func = function() 
        fpsLabel.Parent = coreGui
        fpsLabel.Visible = not fpsLabel.Visible
    end},
    {name = "⚡ FPS BOOSTER", func = function() fpsBooster() end},
    {name = "🛡️ ANTI LAG", func = function() antiLag() end},
    {name = "🗺️ MAP KOMPRESS 50%", func = function() compressMap() end},
    {name = "🔧 RESET SEMUA", func = function() 
        game:GetService("TeleportService"):Teleport(game.PlaceId)
    end}
}

for _, btnData in pairs(buttons) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    btn.Text = btnData.name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = contentFrame
    btn.MouseButton1Click:Connect(btnData.func)
    
    -- Efek hover
    btn.MouseEnter:Connect(function()
        tweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        tweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            BackgroundColor3 = Color3.fromRGB(40, 40, 55)
        }):Play()
    end)
end

-- ========== DRAG GUI ==========
local dragging = false
local dragInput
local dragStart
local startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

userInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ========== NOTIFIKASI ==========
local function showNotification(text, color)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 250, 0, 40)
    notif.Position = UDim2.new(0.5, -125, 1, -60)
    notif.BackgroundColor3 = color or Color3.fromRGB(30, 30, 40)
    notif.TextColor3 = Color3.fromRGB(255, 255, 255)
    notif.Text = text
    notif.TextSize = 14
    notif.Font = Enum.Font.GothamBold
    notif.BackgroundTransparency = 0.2
    notif.BorderSizePixel = 0
    notif.Parent = screenGui
    
    tweenService:Create(notif, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
        Position = UDim2.new(0.5, -125, 1, -100)
    }):Play()
    
    wait(2)
    tweenService:Create(notif, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
        Position = UDim2.new(0.5, -125, 1, -60)
    }):Play()
    wait(0.5)
    notif:Destroy()
end

-- Override button functions with notifications
for _, btn in pairs(contentFrame:GetChildren()) do
    if btn:IsA("TextButton") then
        local originalFunc = btn.MouseButton1Click
        btn.MouseButton1Click:Connect(function()
            showNotification("✅ " .. btn.Text .. " Activated!", Color3.fromRGB(0, 200, 0))
        end)
    end
end

-- Start FPS Tracker otomatis
fpsLabel.Parent = coreGui

-- Notifikasi siap pakai
showNotification("⚡ FLASH-HUB BY ZEN LOADED ⚡", Color3.fromRGB(255, 70, 70))