--[[
    ErinzHub
    Soft Sakura UI • Mobile friendly • Universal features
]]

local Sakura = loadstring(game:HttpGet("https://raw.githubusercontent.com/NotAmnesia/ErinzHub/main/Sakura.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

getgenv().Erinz = getgenv().Erinz or {
    Speed = 16,
    Jump = 50,
    InfJump = false,
    Noclip = false,
    Fly = false,
    ESP = false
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
    task.wait(0.5)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.WalkSpeed = getgenv().Erinz.Speed
        hum.JumpPower = getgenv().Erinz.Jump
    end
end)

UserInputService.JumpRequest:Connect(function()
    if getgenv().Erinz.InfJump then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

RunService.Stepped:Connect(function()
    if getgenv().Erinz.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

local flyBV, flyBG, flyConn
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

        flyConn = RunService.RenderStepped:Connect(function()
            if not getgenv().Erinz.Fly then
                if flyConn then flyConn:Disconnect() end
                return
            end
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end

            flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 55 or Vector3.zero
            flyBG.CFrame = cam.CFrame
        end)
    else
        if flyConn then flyConn:Disconnect() end
        if flyBV then flyBV:Destroy() end
        if flyBG then flyBG:Destroy() end
        if hum then hum.PlatformStand = false end
    end
end

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ErinzESP"
ESPFolder.Parent = CoreGui

local function clearESP()
    ESPFolder:ClearAllChildren()
end

local function createESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local bill = Instance.new("BillboardGui")
    bill.Name = player.Name
    bill.Adornee = hrp
    bill.Size = UDim2.new(0, 100, 0, 28)
    bill.StudsOffset = Vector3.new(0, 2.6, 0)
    bill.AlwaysOnTop = true
    bill.Parent = ESPFolder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 145, 175)
    label.TextStrokeTransparency = 0.5
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = bill
end

local function toggleESP(state)
    getgenv().Erinz.ESP = state
    clearESP()
    if state then
        for _, plr in pairs(Players:GetPlayers()) do
            createESP(plr)
            plr.CharacterAdded:Connect(function()
                task.wait(1)
                if getgenv().Erinz.ESP then
                    createESP(plr)
                end
            end)
        end
    end
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(1)
        if getgenv().Erinz.ESP then
            createESP(plr)
        end
    end)
end)

local Window = Sakura:CreateWindow({
    Name = "ErinzHub"
})

local Home = Window:CreateTab("Home")
Home:CreateSection("Welcome")
Home:CreateLabel("ErinzHub • Mobile friendly")
Home:CreateLabel("Tap the buttons freely 🌸")

Home:CreateSection("Quick")
Home:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})
Home:CreateButton({
    Name = "Test Notification",
    Callback = function()
        Notify("ErinzHub", "Everything is working!", 3)
    end
})

local PlayerTab = Window:CreateTab("Player")
PlayerTab:CreateSection("Movement")

PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Min = 16,
    Max = 200,
    CurrentValue = 16,
    Callback = setWalkSpeed
})

PlayerTab:CreateSlider({
    Name = "JumpPower",
    Min = 50,
    Max = 200,
    CurrentValue = 50,
    Callback = setJumpPower
})

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(v)
        getgenv().Erinz.InfJump = v
        Notify("Player", v and "Infinite Jump on" or "Infinite Jump off")
    end
})

PlayerTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(v)
        getgenv().Erinz.Noclip = v
        Notify("Player", v and "Noclip on" or "Noclip off")
    end
})

PlayerTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Callback = function(v)
        toggleFly(v)
        Notify("Player", v and "Fly on (WASD / Space)" or "Fly off")
    end
})

PlayerTab:CreateSection("Character")
PlayerTab:CreateButton({
    Name = "Reset Character",
    Callback = function()
        if LocalPlayer.Character then
            LocalPlayer.Character:BreakJoints()
        end
    end
})

local Visuals = Window:CreateTab("Visuals")
Visuals:CreateSection("ESP")
Visuals:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Callback = function(v)
        toggleESP(v)
        Notify("Visuals", v and "ESP enabled" or "ESP disabled")
    end
})

Visuals:CreateSection("World")
Visuals:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Callback = function(v)
        if v then
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
        else
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
        Notify("Visuals", v and "Fullbright on" or "Fullbright off")
    end
})

Visuals:CreateButton({
    Name = "Remove Fog",
    Callback = function()
        Lighting.FogEnd = 100000
        Notify("Visuals", "Fog removed")
    end
})

local Misc = Window:CreateTab("Misc")
Misc:CreateSection("Utilities")
Misc:CreateButton({
    Name = "Copy PlaceId",
    Callback = function()
        if setclipboard then
            setclipboard(tostring(game.PlaceId))
            Notify("Misc", "PlaceId copied")
        else
            Notify("Misc", "Clipboard not available")
        end
    end
})

Misc:CreateButton({
    Name = "FPS Boost",
    Callback = function()
        pcall(function()
            settings().Rendering.QualityLevel = 1
        end)
        Notify("Misc", "FPS boost applied")
    end
})

Misc:CreateSection("Info")
Misc:CreateLabel("UI: Sakura (Mobile optimized)")
Misc:CreateLabel("Made with care 🌸")

Notify("ErinzHub Loaded", "Mobile friendly version ready", 3.5)
print("[ErinzHub] Mobile-friendly version loaded")
