--[[
    ErinzHub • Ro-Cam
    ESP (through walls) + Silent Aim + Aimbot
]]

local Sakura = loadstring(game:HttpGet("https://raw.githubusercontent.com/NotAmnesia/ErinzHub/main/Sakura.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

getgenv().RoCam = getgenv().RoCam or {
    ESP = false,
    Aimbot = false,
    SilentAim = false,
    TeamCheck = true,
    FOV = 120,
    Smoothness = 0.15,
    TargetPart = "Head",
    ShowFOV = true
}

local function Notify(title, content)
    Sakura:Notify({ Title = title, Content = content, Duration = 2.8 })
end

-- ==================== ESP (Through Walls) ====================
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "RoCamESP"
ESPFolder.Parent = CoreGui

local function clearESP()
    ESPFolder:ClearAllChildren()
end

local function createESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = player.Name
    highlight.Adornee = char
    highlight.FillColor = Color3.fromRGB(255, 80, 120)
    highlight.OutlineColor = Color3.fromRGB(255, 180, 200)
    highlight.FillTransparency = 0.55
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = ESPFolder

    local bill = Instance.new("BillboardGui")
    bill.Name = player.Name .. "_Tag"
    bill.Adornee = hrp
    bill.Size = UDim2.new(0, 120, 0, 30)
    bill.StudsOffset = Vector3.new(0, 3.2, 0)
    bill.AlwaysOnTop = true
    bill.Parent = ESPFolder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 160, 190)
    label.TextStrokeTransparency = 0.4
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = bill
end

local function refreshESP()
    clearESP()
    if not getgenv().RoCam.ESP then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if getgenv().RoCam.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                continue
            end
            createESP(player)
        end
    end
end

local function toggleESP(state)
    getgenv().RoCam.ESP = state
    if state then
        refreshESP()
        Notify("ESP", "Through-wall ESP enabled")
    else
        clearESP()
        Notify("ESP", "ESP disabled")
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(1)
        if getgenv().RoCam.ESP then
            refreshESP()
        end
    end)
end)

RunService.Heartbeat:Connect(function()
    if getgenv().RoCam.ESP then
        for _, obj in pairs(ESPFolder:GetChildren()) do
            local name = obj.Name:gsub("_Tag", "")
            local plr = Players:FindFirstChild(name)
            if not plr or not plr.Character or not plr.Character:FindFirstChildOfClass("Humanoid") or plr.Character.Humanoid.Health <= 0 then
                obj:Destroy()
            end
        end
    end
end)

-- ==================== Aimbot + Silent Aim ====================

local FOVCircle = Drawing and Drawing.new("Circle") or nil
if FOVCircle then
    FOVCircle.Thickness = 1
    FOVCircle.NumSides = 64
    FOVCircle.Radius = getgenv().RoCam.FOV
    FOVCircle.Filled = false
    FOVCircle.Color = Color3.fromRGB(255, 145, 175)
    FOVCircle.Transparency = 0.7
    FOVCircle.Visible = false
end

local function getClosestPlayer()
    local closest = nil
    local shortest = getgenv().RoCam.FOV
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if getgenv().RoCam.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
            continue
        end

        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local part = char:FindFirstChild(getgenv().RoCam.TargetPart) or char:FindFirstChild("HumanoidRootPart")
        if not hum or not part or hum.Health <= 0 then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        if distance < shortest then
            shortest = distance
            closest = part
        end
    end

    return closest
end

local aiming = false
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.E then
        aiming = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.E then
        aiming = false
    end
end)

RunService.RenderStepped:Connect(function()
    if FOVCircle then
        FOVCircle.Visible = getgenv().RoCam.ShowFOV and (getgenv().RoCam.Aimbot or getgenv().RoCam.SilentAim)
        FOVCircle.Position = UserInputService:GetMouseLocation()
        FOVCircle.Radius = getgenv().RoCam.FOV
    end

    if not getgenv().RoCam.Aimbot or not aiming then return end

    local target = getClosestPlayer()
    if target and mousemoverel then
        local targetPos = Camera:WorldToViewportPoint(target.Position)
        local mousePos = UserInputService:GetMouseLocation()
        local move = Vector2.new(targetPos.X - mousePos.X, targetPos.Y - mousePos.Y) * (1 - getgenv().RoCam.Smoothness)
        mousemoverel(move.X, move.Y)
    end
end)

-- Silent Aim
pcall(function()
    local mt = getrawmetatable(game)
    local oldIndex = mt.__index
    setreadonly(mt, false)

    mt.__index = newcclosure(function(self, key)
        if getgenv().RoCam.SilentAim and key == "Hit" and self == Mouse then
            local target = getClosestPlayer()
            if target then
                return target.CFrame
            end
        end
        return oldIndex(self, key)
    end)

    setreadonly(mt, true)
end)

-- ==================== UI ====================

local Window = Sakura:CreateWindow({
    Name = "Ro-Cam"
})

local Main = Window:CreateTab("Combat")

Main:CreateSection("ESP")
Main:CreateToggle({
    Name = "Through-Wall ESP",
    CurrentValue = false,
    Callback = function(v)
        toggleESP(v)
    end
})

Main:CreateToggle({
    Name = "Team Check",
    CurrentValue = true,
    Callback = function(v)
        getgenv().RoCam.TeamCheck = v
        if getgenv().RoCam.ESP then refreshESP() end
        Notify("Settings", v and "Team Check on" or "Team Check off")
    end
})

Main:CreateSection("Aimbot")
Main:CreateToggle({
    Name = "Aimbot (RMB / E)",
    CurrentValue = false,
    Callback = function(v)
        getgenv().RoCam.Aimbot = v
        Notify("Aimbot", v and "Enabled - hold RMB or E" or "Disabled")
    end
})

Main:CreateToggle({
    Name = "Silent Aim",
    CurrentValue = false,
    Callback = function(v)
        getgenv().RoCam.SilentAim = v
        Notify("Silent Aim", v and "Enabled" or "Disabled")
    end
})

Main:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = true,
    Callback = function(v)
        getgenv().RoCam.ShowFOV = v
    end
})

Main:CreateSlider({
    Name = "FOV Size",
    Min = 40,
    Max = 300,
    CurrentValue = 120,
    Callback = function(v)
        getgenv().RoCam.FOV = v
        if FOVCircle then FOVCircle.Radius = v end
    end
})

Main:CreateSlider({
    Name = "Smoothness",
    Min = 1,
    Max = 30,
    CurrentValue = 15,
    Callback = function(v)
        getgenv().RoCam.Smoothness = v / 100
    end
})

local Settings = Window:CreateTab("Settings")

Settings:CreateSection("Target")
Settings:CreateButton({
    Name = "Target: Head",
    Callback = function()
        getgenv().RoCam.TargetPart = "Head"
        Notify("Target", "Now aiming at Head")
    end
})
Settings:CreateButton({
    Name = "Target: Torso",
    Callback = function()
        getgenv().RoCam.TargetPart = "HumanoidRootPart"
        Notify("Target", "Now aiming at Torso")
    end
})

Settings:CreateSection("Info")
Settings:CreateLabel("ESP = Highlight (true through walls)")
Settings:CreateLabel("Aimbot → Hold Right Mouse or E")
Settings:CreateLabel("Silent Aim redirects shots")
Settings:CreateLabel("Made for Ro-Cam 🌸")

Notify("Ro-Cam Loaded", "ESP + Aimbot + Silent Aim ready")
print("[ErinzHub] Ro-Cam combat script loaded")
