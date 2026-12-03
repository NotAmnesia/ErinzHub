--[[
    ErinzHub
    Powered by Aether UI
]]

-- Load Aether UI Library
local Aether = loadstring(game:HttpGet("https://raw.githubusercontent.com/NotAmnesia/ErinzHub/main/Aether.lua"))()

local Window = Aether:CreateWindow({
    Name = "ErinzHub",
    Size = UDim2.new(0, 540, 0, 400)
})

-- ==================== MAIN TAB ====================
local MainTab = Window:CreateTab("Main")

MainTab:CreateSection("Welcome")
MainTab:CreateLabel("ErinzHub • Custom Aether UI")
MainTab:CreateLabel("Made with ❤️")

MainTab:CreateSection("Quick Actions")
MainTab:CreateButton({
    Name = "Notify Test",
    Callback = function()
        Aether:Notify({
            Title = "ErinzHub",
            Content = "Everything is working perfectly!",
            Duration = 3
        })
    end
})

MainTab:CreateButton({
    Name = "Print Hello",
    Callback = function()
        print("[ErinzHub] Hello from Aether UI!")
    end
})

-- ==================== PLAYER TAB ====================
local PlayerTab = Window:CreateTab("Player")

PlayerTab:CreateSection("Character")

local walkspeed = 16
PlayerTab:CreateSlider({
    Name = "WalkSpeed",
    Min = 16,
    Max = 200,
    CurrentValue = 16,
    Callback = function(Value)
        walkspeed = Value
        local char = game.Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = Value
        end
    end
})

local jumppower = 50
PlayerTab:CreateSlider({
    Name = "JumpPower",
    Min = 50,
    Max = 200,
    CurrentValue = 50,
    Callback = function(Value)
        jumppower = Value
        local char = game.Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.JumpPower = Value
        end
    end
})

PlayerTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(Value)
        getgenv().InfJump = Value
        if Value then
            game:GetService("UserInputService").JumpRequest:Connect(function()
                if getgenv().InfJump then
                    local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
                    if hum then
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end)
        end
    end
})

PlayerTab:CreateButton({
    Name = "Reset Character",
    Callback = function()
        game.Players.LocalPlayer.Character:BreakJoints()
    end
})

-- ==================== VISUALS TAB ====================
local VisualsTab = Window:CreateTab("Visuals")

VisualsTab:CreateSection("ESP")

VisualsTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Callback = function(Value)
        -- Placeholder for ESP logic
        Aether:Notify({
            Title = "ESP",
            Content = Value and "Player ESP enabled" or "Player ESP disabled",
            Duration = 2
        })
    end
})

VisualsTab:CreateToggle({
    Name = "Box ESP",
    CurrentValue = false,
    Callback = function(Value)
        Aether:Notify({
            Title = "ESP",
            Content = Value and "Box ESP enabled" or "Box ESP disabled",
            Duration = 2
        })
    end
})

VisualsTab:CreateToggle({
    Name = "Name Tags",
    CurrentValue = false,
    Callback = function(Value)
        Aether:Notify({
            Title = "ESP",
            Content = Value and "Name Tags enabled" or "Name Tags disabled",
            Duration = 2
        })
    end
})

-- ==================== MISC TAB ====================
local MiscTab = Window:CreateTab("Misc")

MiscTab:CreateSection("Utilities")

MiscTab:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
    end
})

MiscTab:CreateButton({
    Name = "Server Hop",
    Callback = function()
        Aether:Notify({
            Title = "Server Hop",
            Content = "Looking for a new server...",
            Duration = 3
        })
        -- Basic server hop can be added here
    end
})

MiscTab:CreateDropdown({
    Name = "Theme Accent",
    Options = {"Purple", "Blue", "Green", "Red", "Pink"},
    CurrentOption = "Purple",
    Callback = function(Option)
        Aether:Notify({
            Title = "Theme",
            Content = "Selected: " .. Option .. " (restart required for full effect)",
            Duration = 3
        })
    end
})

MiscTab:CreateSection("Info")
MiscTab:CreateLabel("Aether UI • Custom library")
MiscTab:CreateLabel("ErinzHub v1.0")
MiscTab:CreateLabel("GitHub: NotAmnesia/ErinzHub")

-- Final notification
Aether:Notify({
    Title = "ErinzHub Loaded",
    Content = "Welcome! Enjoy the custom Aether UI.",
    Duration = 4
})

print("[ErinzHub] Successfully loaded with Aether UI")
