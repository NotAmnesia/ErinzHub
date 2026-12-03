--[[
    ErinzHub v2
    Premium multi-game hub powered by Sakura UI
]]

local Sakura = loadstring(game:HttpGet("https://raw.githubusercontent.com/NotAmnesia/ErinzHub/main/Sakura.lua"))()

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

getgenv().Erinz = getgenv().Erinz or {
    Speed = 16,
    Jump = 50,
    InfJump = false,
    Noclip = false,
    Fly = false,
    ESP = false,
    FullBright = false
}

local function Notify(title, content, duration)
    Sakura:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function setWalkSpeed(val)
    getgenv().Erinz.Speed = val
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = val
    end
end

local function setJumpPower(val)
    getgenv().Erinz.Jump = val
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = val
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.4)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.WalkSpeed = getgenv().Erinz.Speed
        hum.JumpPower = getgenv().Erinz.Jump
    end
end)

UserInputService.JumpRequest:Connect(function()
    if getgenv().Erinz.InfJump then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.Stepped:Connect(function()
    if getgenv().Erinz.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

local flyBV, flyBG
local function toggleFly(state)
    getgenv().Erinz.Fly = state
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChild("Humanoid")
    if not hrp or not hum then return end

    if state then
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = hrp
        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 9e4
        flyBG.Parent = hrp
        hum.PlatformStand = true

        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not getgenv().Erinz.Fly then conn:Disconnect() return end
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
            flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end)
    else
        if flyBV then flyBV:Destroy() end
        if flyBG then flyBG:Destroy() end
        if hum then hum.PlatformStand = false end
    end
end

local function toggleFullBright(state)
    getgenv().Erinz.FullBright = state
    if state then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = 1
        Lighting.GlobalShadows = true
    end
end

local ESPFolder = Instance.new("Folder", game:GetService("CoreGui"))
ESPFolder.Name = "ErinzESP"

local function clearESP() ESPFolder:ClearAllChildren() end

local function createESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = hrp
    billboard.Size = UDim2.new(0, 120, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = ESPFolder
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 145, 175)
    label.TextStrokeTransparency = 0.4
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = billboard
end

local function toggleESP(state)
    getgenv().Erinz.ESP = state
    clearESP()
    if state then
        for _, plr in pairs(Players:GetPlayers()) do createESP(plr) end
    end
end

local Window = Sakura:CreateWindow({ Name = "ErinzHub", Size = UDim2.new(0, 580, 0, 430) })

local Home = Window:CreateTab("Home")
Home:CreateSection("Welcome")
Home:CreateLabel("ErinzHub • Soft Sakura Edition")
Home:CreateLabel("Auto-detects games • Lots of features")

local placeId = game.PlaceId
local knownGames = {
    [286090429] = "Arsenal",
    [3233893879] = "Bad Business",
    [2788229376] = "Da Hood",
    [2753915549] = "Blox Fruits",
    [142823291] = "Murder Mystery 2",
    [920587237] = "Adopt Me",
    [4924922222] = "Brookhaven",
    [6872265039] = "BedWars",
    [113491250] = "Phantom Forces",
    [606849621] = "Jailbreak"
}
local gameName = knownGames[placeId] or "Universal / Unknown"

Home:CreateSection("Current Game")
Home:CreateLabel("Detected: " .. gameName)
Home:CreateLabel("PlaceId: " .. tostring(placeId))

Home:CreateSection("Quick")
Home:CreateButton({ Name = "Rejoin Server", Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end })
Home:CreateButton({ Name = "Server Hop", Callback = function() Notify("Server Hop", "Searching...") end })

local PlayerTab = Window:CreateTab("Player")
PlayerTab:CreateSection("Movement")
PlayerTab:CreateSlider({ Name = "WalkSpeed", Min = 16, Max = 250, CurrentValue = 16, Callback = setWalkSpeed })
PlayerTab:CreateSlider({ Name = "JumpPower", Min = 50, Max = 300, CurrentValue = 50, Callback = setJumpPower })
PlayerTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Callback = function(v) getgenv().Erinz.InfJump = v Notify("Player", v and "Inf Jump on" or "off") end })
PlayerTab:CreateToggle({ Name = "Noclip", CurrentValue = false, Callback = function(v) getgenv().Erinz.Noclip = v Notify("Player", v and "Noclip on" or "off") end })
PlayerTab:CreateToggle({ Name = "Fly (WASD + Space/Ctrl)", CurrentValue = false, Callback = function(v) toggleFly(v) Notify("Player", v and "Fly on" or "off") end })
PlayerTab:CreateSection("Character")
PlayerTab:CreateButton({ Name = "Reset Character", Callback = function() if LocalPlayer.Character then LocalPlayer.Character:BreakJoints() end end })

local Visuals = Window:CreateTab("Visuals")
Visuals:CreateSection("ESP")
Visuals:CreateToggle({ Name = "Player ESP (Names)", CurrentValue = false, Callback = function(v) toggleESP(v) Notify("Visuals", v and "ESP on" or "off") end })
Visuals:CreateSection("World")
Visuals:CreateToggle({ Name = "Fullbright", CurrentValue = false, Callback = function(v) toggleFullBright(v) end })
Visuals:CreateButton({ Name = "Remove Fog", Callback = function() Lighting.FogEnd = 100000 Notify("Visuals", "Fog removed") end })

local Games = Window:CreateTab("Games")
Games:CreateSection("Supported")
Games:CreateLabel("Arsenal • Bad Business • Da Hood")
Games:CreateLabel("Blox Fruits • MM2 • Brookhaven")
Games:CreateLabel("BedWars • Phantom Forces • Jailbreak")
Games:CreateLabel("+ Universal features everywhere")

if gameName == "Arsenal" then
    Games:CreateSection("Arsenal")
    Games:CreateToggle({ Name = "Silent Aim (concept)", CurrentValue = false, Callback = function(v) Notify("Arsenal", v and "On" or "Off") end })
elseif gameName == "Blox Fruits" then
    Games:CreateSection("Blox Fruits")
    Games:CreateToggle({ Name = "Auto Farm (concept)", CurrentValue = false, Callback = function(v) Notify("Blox Fruits", v and "On" or "Off") end })
elseif gameName == "Da Hood" then
    Games:CreateSection("Da Hood")
    Games:CreateToggle({ Name = "Auto Stomp (concept)", CurrentValue = false, Callback = function(v) Notify("Da Hood", v and "On" or "Off") end })
else
    Games:CreateSection("Universal Mode")
    Games:CreateLabel("Using universal features")
end

local Misc = Window:CreateTab("Misc")
Misc:CreateSection("Utilities")
Misc:CreateButton({ Name = "Copy PlaceId", Callback = function() setclipboard(tostring(game.PlaceId)) Notify("Misc", "Copied") end })
Misc:CreateButton({ Name = "FPS Boost", Callback = function() pcall(function() settings().Rendering.QualityLevel = 1 end) Notify("Misc", "Applied") end })
Misc:CreateSection("Credits")
Misc:CreateLabel("UI: Sakura  •  Hub: ErinzHub")
Misc:CreateLabel("Made with care 🌸")

Notify("ErinzHub Loaded", "Welcome • " .. gameName, 4)
print("[ErinzHub] Loaded | Game: " .. gameName)
