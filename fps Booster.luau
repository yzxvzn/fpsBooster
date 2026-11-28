-- ====================================================================
-- REALTIME MONITOR & FPS BOOSTER by Caramel Project
-- ====================================================================

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Clean up any previous GUI instance when re-executed
if playerGui:FindFirstChild("CaramelMonitorGui") then
    playerGui.CaramelMonitorGui:Destroy()
end

-- ====================================================================
-- 1. FPS BOOSTER LOGIC (EXTREME POTATO / FULL FLAT GRAPHICS)
-- ====================================================================
local fpsConnection = nil

local function stripToFlat(part)
    part.CastShadow = false
    part.Reflectance = 0
    part.Material = Enum.Material.SmoothPlastic
    
    if part:IsA("MeshPart") then
        part.TextureID = ""
        pcall(function()
            part.RenderFidelity = Enum.RenderFidelity.Performance
        end)
    end
end

local blacklistedClasses = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
    Explosion = true,
    Decal = true,
    Texture = true,
    Highlight = true,
    SelectionBox = true,
    SelectionSphere = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true
}

local function enableFPSBooster()
    if fpsConnection then
        fpsConnection:Disconnect()
        fpsConnection = nil
    end

    -- Disable Global Wind (Relieves CPU physics calculations)
    pcall(function()
        Workspace.GlobalWind = Vector3.zero
    end)

    -- Full Flat Lighting (Minimizes GPU lighting pipeline workload)
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 1
    Lighting.ClockTime = 14
    Lighting.Ambient = Color3.fromRGB(160, 160, 160)
    Lighting.OutdoorAmbient = Color3.fromRGB(160, 160, 160)
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    for _, fx in ipairs(Lighting:GetChildren()) do
        if fx:IsA("PostEffect") or fx:IsA("Atmosphere") or fx:IsA("Sky") or fx:IsA("Clouds") then
            fx:Destroy()
        end
    end

    -- Disable Terrain Water Waves & 3D Grass Decoration
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
        terrain.WaterTransparency = 0
        terrain.Decoration = false
    end

    -- Clean Up Existing Heavy Objects in Workspace
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if blacklistedClasses[obj.ClassName] then
            obj:Destroy()
        elseif obj:IsA("BasePart") then
            stripToFlat(obj)
        end
    end

    -- Real-time Listener for Newly Spawned Descendants
    fpsConnection = Workspace.DescendantAdded:Connect(function(obj)
        if blacklistedClasses[obj.ClassName] then
            task.defer(function()
                if obj.Parent then obj:Destroy() end
            end)
        elseif obj:IsA("BasePart") then
            stripToFlat(obj)
        end
    end)
end

local function disableFPSBooster()
    if fpsConnection then
        fpsConnection:Disconnect()
        fpsConnection = nil
    end
end

-- ====================================================================
-- 2. GUI CONSTRUCTION (REALTIME MONITOR by Caramel Project)
-- ====================================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CaramelMonitorGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Main Panel Frame
local mainPanel = Instance.new("Frame")
mainPanel.Name = "MainPanel"
mainPanel.Size = UDim2.new(0, 220, 0, 125)
mainPanel.Position = UDim2.new(0, 25, 0, 60)
mainPanel.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
mainPanel.BackgroundTransparency = 0.1
mainPanel.BorderSizePixel = 0
mainPanel.Active = true
mainPanel.Draggable = true -- Allows smooth dragging across the viewport
mainPanel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 9)
panelCorner.Parent = mainPanel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Transparency = 0.88
panelStroke.Thickness = 1
panelStroke.Parent = mainPanel

local panelPadding = Instance.new("UIPadding")
panelPadding.PaddingTop = UDim.new(0, 10)
panelPadding.PaddingBottom = UDim.new(0, 10)
panelPadding.PaddingLeft = UDim.new(0, 12)
panelPadding.PaddingRight = UDim.new(0, 12)
panelPadding.Parent = mainPanel

-- Header Title: Realtime Monitor by Caramel Project
local headerLabel = Instance.new("TextLabel")
headerLabel.Name = "HeaderLabel"
headerLabel.Size = UDim2.new(1, 0, 0, 16)
headerLabel.BackgroundTransparency = 1
headerLabel.Font = Enum.Font.GothamBold
headerLabel.TextSize = 11
headerLabel.TextXAlignment = Enum.TextXAlignment.Left
headerLabel.RichText = true
headerLabel.Text = '<font color="#FFFFFF">Realtime Monitor</font> <font color="#8B929A">by Caramel Project</font>'
headerLabel.Parent = mainPanel

-- Separator Divider Line
local separator = Instance.new("Frame")
separator.Name = "Separator"
separator.Size = UDim2.new(1, 0, 0, 1)
separator.Position = UDim2.new(0, 0, 0, 21)
separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
separator.BackgroundTransparency = 0.9
separator.BorderSizePixel = 0
separator.Parent = mainPanel

-- Statistics Row Builder
local function createStatRow(name, yPos)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 14)
    row.Position = UDim2.new(0, 0, 0, yPos)
    row.BackgroundTransparency = 1
    row.Parent = mainPanel

    local labelName = Instance.new("TextLabel")
    labelName.Size = UDim2.new(0.5, 0, 1, 0)
    labelName.BackgroundTransparency = 1
    labelName.Font = Enum.Font.GothamMedium
    labelName.TextSize = 12
    labelName.TextColor3 = Color3.fromRGB(139, 146, 154)
    labelName.TextXAlignment = Enum.TextXAlignment.Left
    labelName.Text = name
    labelName.Parent = row

    local labelVal = Instance.new("TextLabel")
    labelVal.Size = UDim2.new(0.5, 0, 1, 0)
    labelVal.Position = UDim2.new(0.5, 0, 0, 0)
    labelVal.BackgroundTransparency = 1
    labelVal.Font = Enum.Font.Code
    labelVal.TextSize = 12
    labelVal.TextColor3 = Color3.fromRGB(242, 243, 245)
    labelVal.TextXAlignment = Enum.TextXAlignment.Right
    labelVal.Text = "..."
    labelVal.Parent = row

    return labelVal
end

local valFps = createStatRow("FPS:", 28)
valFps.TextColor3 = Color3.fromRGB(35, 165, 90) -- Green accent for FPS

local valCpu = createStatRow("CPU:", 45)
local valMem = createStatRow("Memory:", 62)

-- Toggle Booster Mode Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleButton"
toggleBtn.Size = UDim2.new(1, 0, 0, 30)
toggleBtn.Position = UDim2.new(0, 0, 0, 83)
toggleBtn.BackgroundColor3 = Color3.fromRGB(237, 66, 69) -- Red (OFF)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Text = "⚡ Booster Mode: OFF"
toggleBtn.BorderSizePixel = 0
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = mainPanel

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

-- ====================================================================
-- 3. REAL-TIME STATS UPDATER
-- ====================================================================
local frameCount = 0
local lastFpsUpdate = os.clock()
local lastCpuMs = 0

RunService.RenderStepped:Connect(function(deltaTime)
    frameCount = frameCount + 1
    lastCpuMs = deltaTime * 1000
    
    local now = os.clock()
    if now - lastFpsUpdate >= 0.5 then -- Refresh frequency: every 0.5 seconds
        local currentFPS = math.floor(frameCount / (now - lastFpsUpdate))
        valFps.Text = tostring(currentFPS) .. " FPS"
        valCpu.Text = string.format("%.1f ms", lastCpuMs)
        
        local currentMem = math.floor(Stats:GetTotalMemoryUsageMb())
        valMem.Text = tostring(currentMem) .. " MB"
        
        frameCount = 0
        lastFpsUpdate = now
    end
end)

-- ====================================================================
-- 4. BUTTON TOGGLE INTERACTION
-- ====================================================================
local isBoosterActive = false

toggleBtn.MouseButton1Click:Connect(function()
    isBoosterActive = not isBoosterActive
    
    if isBoosterActive then
        toggleBtn.Text = "⚡ Booster Mode: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 165, 90) -- Green (ON)
        valFps.TextColor3 = Color3.fromRGB(87, 242, 135)
        enableFPSBooster()
    else
        toggleBtn.Text = "⚡ Booster Mode: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(237, 66, 69) -- Red (OFF)
        valFps.TextColor3 = Color3.fromRGB(35, 165, 90)
        disableFPSBooster()
    end
end)

print("[Caramel Project] Realtime Monitor & FPS Booster Loaded Successfully!")