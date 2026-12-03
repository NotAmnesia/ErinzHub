--[[
    Sakura UI Library
    Soft Japanese-inspired UI • Mobile friendly
]]

local Sakura = {}
Sakura.__index = Sakura

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Theme = {
    Background = Color3.fromRGB(255, 248, 250),
    Secondary  = Color3.fromRGB(255, 235, 242),
    Tertiary   = Color3.fromRGB(255, 220, 230),
    Accent     = Color3.fromRGB(255, 145, 175),
    AccentDark = Color3.fromRGB(235, 110, 150),
    Text       = Color3.fromRGB(70, 40, 55),
    TextLight  = Color3.fromRGB(140, 100, 120),
    Stroke     = Color3.fromRGB(255, 200, 215),
    White      = Color3.fromRGB(255, 255, 255),
    Leaf       = Color3.fromRGB(255, 180, 200)
}

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then obj[k] = v end
    end
    if props and props.Parent then obj.Parent = props.Parent end
    return obj
end

local function Tween(obj, props, duration, style, dir)
    local t = TweenService:Create(obj, TweenInfo.new(duration or 0.28, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function isTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function MakeDraggable(frame, handle)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function CreateFloatingPetals(parent, count)
    for i = 1, count do
        local petal = Create("Frame", {
            BackgroundColor3 = Theme.Leaf,
            BackgroundTransparency = 0.4 + math.random() * 0.35,
            Size = UDim2.new(0, math.random(6, 11), 0, math.random(8, 13)),
            Position = UDim2.new(math.random(), 0, -0.1 - math.random() * 0.2, 0),
            Rotation = math.random(0, 360),
            BorderSizePixel = 0,
            ZIndex = 0,
            Active = false,
            Parent = parent
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = petal })
        task.spawn(function()
            while petal and petal.Parent do
                local duration = 11 + math.random() * 6
                local targetX = math.clamp(petal.Position.X.Scale + (math.random() - 0.5) * 0.4, -0.05, 1.05)
                Tween(petal, {
                    Position = UDim2.new(targetX, 0, 1.25, 0),
                    Rotation = petal.Rotation + math.random(-120, 120)
                }, duration, Enum.EasingStyle.Linear)
                task.wait(duration)
                petal.Position = UDim2.new(math.random(), 0, -0.15, 0)
                petal.Rotation = math.random(0, 360)
            end
        end)
    end
end

function Sakura:Notify(options)
    options = options or {}
    local title = options.Title or "Sakura"
    local content = options.Content or ""
    local duration = options.Duration or 3.2
    local notif = Create("Frame", {
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(0, 260, 0, 68),
        Position = UDim2.new(1, 30, 1, -90),
        Parent = self.ScreenGui,
        ClipsDescendants = true
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = notif })
    Create("UIStroke", { Color = Theme.Stroke, Thickness = 1.1, Parent = notif })
    Create("Frame", { BackgroundColor3 = Theme.Accent, Size = UDim2.new(0, 4, 1, 0), BorderSizePixel = 0, Parent = notif })
    Create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 10), Size = UDim2.new(1, -26, 0, 20),
        Font = Enum.Font.GothamBold, Text = "🌸  " .. title, TextColor3 = Theme.Text, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = notif
    })
    Create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 32), Size = UDim2.new(1, -26, 0, 28),
        Font = Enum.Font.Gotham, Text = content, TextColor3 = Theme.TextLight, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = notif
    })
    Tween(notif, { Position = UDim2.new(1, -280, 1, -90) }, 0.4, Enum.EasingStyle.Back)
    task.delay(duration, function()
        Tween(notif, { Position = UDim2.new(1, 40, 1, -90) }, 0.3)
        task.wait(0.35)
        notif:Destroy()
    end)
end

function Sakura:CreateWindow(options)
    options = options or {}
    local name = options.Name or "Sakura"
    local isMobile = isTouch()
    local size = options.Size or (isMobile and UDim2.new(0, 340, 0, 420) or UDim2.new(0, 520, 0, 380))

    if self.ScreenGui then self.ScreenGui:Destroy() end

    self.ScreenGui = Create("ScreenGui", {
        Name = "SakuraUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true, Parent = CoreGui
    })

    local Main = Create("Frame", {
        Name = "Main", BackgroundColor3 = Theme.Background, Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Parent = self.ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = Main })
    Create("UIStroke", { Color = Theme.Stroke, Thickness = 1.3, Parent = Main })
    Tween(Main, { Size = size }, 0.45, Enum.EasingStyle.Back)

    local PetalLayer = Create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true,
        ZIndex = 0, Active = false, Parent = Main
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = PetalLayer })
    CreateFloatingPetals(PetalLayer, isMobile and 8 or 12)

    local topHeight = isMobile and 52 or 46
    local TopBar = Create("Frame", {
        BackgroundColor3 = Theme.Secondary, Size = UDim2.new(1, 0, 0, topHeight), BorderSizePixel = 0, Parent = Main
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 14), Parent = TopBar })
    Create("Frame", {
        BackgroundColor3 = Theme.Secondary, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14),
        BorderSizePixel = 0, Parent = TopBar
    })

    Create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -70, 1, 0),
        Font = Enum.Font.GothamBold, Text = "🌸  " .. name, TextColor3 = Theme.Text,
        TextSize = isMobile and 15 or 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = TopBar
    })

    local CloseBtn = Create("TextButton", {
        BackgroundColor3 = Theme.Tertiary,
        Position = UDim2.new(1, isMobile and -44 or -38, 0.5, isMobile and -14 or -12),
        Size = UDim2.new(0, isMobile and 28 or 24, 0, isMobile and 28 or 24),
        Font = Enum.Font.GothamBold, Text = "×", TextColor3 = Theme.AccentDark,
        TextSize = isMobile and 20 or 17, Parent = TopBar
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = CloseBtn })
    CloseBtn.MouseEnter:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = Theme.Accent, TextColor3 = Theme.White }, 0.18)
    end)
    CloseBtn.MouseLeave:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = Theme.Tertiary, TextColor3 = Theme.AccentDark }, 0.18)
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        Tween(Main, { Size = UDim2.new(0, 0, 0, 0) }, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        task.wait(0.28)
        self.ScreenGui:Destroy()
    end)

    MakeDraggable(Main, TopBar)

    local sideWidth = isMobile and 100 or 120
    local Sidebar = Create("Frame", {
        BackgroundColor3 = Theme.Secondary, Size = UDim2.new(0, sideWidth, 1, -topHeight),
        Position = UDim2.new(0, 0, 0, topHeight), BorderSizePixel = 0, Parent = Main
    })

    local TabContainer = Create("ScrollingFrame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -8), Position = UDim2.new(0, 0, 0, 4),
        CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
        BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = Sidebar
    })
    Create("UIListLayout", { Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = TabContainer })

    local Content = Create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, -(sideWidth + 10), 1, -(topHeight + 8)),
        Position = UDim2.new(0, sideWidth + 8, 0, topHeight + 6), Parent = Main
    })
    local Pages = Create("Folder", { Name = "Pages", Parent = Content })

    self.Main = Main
    self.Tabs = {}
    self.CurrentTab = nil
    self.IsMobile = isMobile

    local Window = {}

    function Window:CreateTab(tabName)
        local tabH = isMobile and 40 or 34
        local TabBtn = Create("TextButton", {
            Name = tabName, BackgroundColor3 = Theme.Tertiary, BackgroundTransparency = 1,
            Size = UDim2.new(0, sideWidth - 12, 0, tabH), Font = Enum.Font.GothamMedium,
            Text = "  " .. tabName, TextColor3 = Theme.TextLight, TextSize = isMobile and 13 or 12,
            TextXAlignment = Enum.TextXAlignment.Left, Parent = TabContainer
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 9), Parent = TabBtn })

        local Page = Create("ScrollingFrame", {
            Name = tabName, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
            CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarThickness = 4, ScrollBarImageColor3 = Theme.Accent,
            Visible = false, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = Pages
        })
        local Layout = Create("UIListLayout", {
            Padding = UDim.new(0, isMobile and 10 or 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page
        })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6), Parent = Page
        })
        Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 16)
        end)

        local function Select()
            for _, t in pairs(self.Tabs) do
                Tween(t.Button, { BackgroundTransparency = 1 }, 0.15)
                t.Button.TextColor3 = Theme.TextLight
                t.Page.Visible = false
            end
            Tween(TabBtn, { BackgroundTransparency = 0 }, 0.2)
            TabBtn.TextColor3 = Theme.Text
            Page.Visible = true
            self.CurrentTab = tabName
        end

        TabBtn.MouseButton1Click:Connect(Select)
        TabBtn.MouseEnter:Connect(function()
            if self.CurrentTab ~= tabName then Tween(TabBtn, { BackgroundTransparency = 0.5 }, 0.12) end
        end)
        TabBtn.MouseLeave:Connect(function()
            if self.CurrentTab ~= tabName then Tween(TabBtn, { BackgroundTransparency = 1 }, 0.12) end
        end)

        table.insert(self.Tabs, { Button = TabBtn, Page = Page, Name = tabName })
        if #self.Tabs == 1 then Select() end
        TabContainer.CanvasSize = UDim2.new(0, 0, 0, #self.Tabs * (tabH + 5))

        local Tab = {}

        function Tab:CreateSection(text)
            local s = Create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, isMobile and 26 or 22), Parent = Page })
            Create("TextLabel", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBold,
                Text = "✿  " .. text, TextColor3 = Theme.AccentDark, TextSize = isMobile and 14 or 13,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = s
            })
            return s
        end

        function Tab:CreateLabel(text)
            return Create("TextLabel", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, isMobile and 20 or 17),
                Font = Enum.Font.Gotham, Text = text, TextColor3 = Theme.TextLight,
                TextSize = isMobile and 13 or 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = Page
            })
        end

        function Tab:CreateButton(options)
            options = options or {}
            local name = options.Name or "Button"
            local callback = options.Callback or function() end
            local Btn = Create("TextButton", {
                BackgroundColor3 = Theme.Tertiary, Size = UDim2.new(1, 0, 0, isMobile and 44 or 36),
                Font = Enum.Font.GothamMedium, Text = name, TextColor3 = Theme.Text,
                TextSize = isMobile and 14 or 13, AutoButtonColor = false, Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Btn })
            Create("UIStroke", { Color = Theme.Stroke, Thickness = 1, Parent = Btn })
            Btn.MouseEnter:Connect(function()
                Tween(Btn, { BackgroundColor3 = Theme.Accent, TextColor3 = Theme.White }, 0.18)
            end)
            Btn.MouseLeave:Connect(function()
                Tween(Btn, { BackgroundColor3 = Theme.Tertiary, TextColor3 = Theme.Text }, 0.18)
            end)
            Btn.MouseButton1Click:Connect(function() task.spawn(callback) end)
            return Btn
        end

        function Tab:CreateToggle(options)
            options = options or {}
            local name = options.Name or "Toggle"
            local default = options.CurrentValue or false
            local callback = options.Callback or function() end

            local Holder = Create("TextButton", {
                BackgroundColor3 = Theme.Tertiary, Size = UDim2.new(1, 0, 0, isMobile and 46 or 38),
                Text = "", AutoButtonColor = false, Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Holder })

            Create("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -70, 1, 0),
                Font = Enum.Font.Gotham, Text = name, TextColor3 = Theme.Text,
                TextSize = isMobile and 14 or 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder
            })

            local ToggleBg = Create("Frame", {
                BackgroundColor3 = default and Theme.Accent or Color3.fromRGB(230, 210, 220),
                Position = UDim2.new(1, isMobile and -56 or -50, 0.5, isMobile and -12 or -10),
                Size = UDim2.new(0, isMobile and 44 or 38, 0, isMobile and 24 or 20), Parent = Holder
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ToggleBg })

            local Circle = Create("Frame", {
                BackgroundColor3 = Theme.White,
                Position = default and UDim2.new(1, isMobile and -22 or -18, 0.5, isMobile and -10 or -8) or UDim2.new(0, 2, 0.5, isMobile and -10 or -8),
                Size = UDim2.new(0, isMobile and 20 or 16, 0, isMobile and 20 or 16), Parent = ToggleBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Circle })

            local enabled = default
            local function Set(state)
                enabled = state
                Tween(ToggleBg, { BackgroundColor3 = enabled and Theme.Accent or Color3.fromRGB(230, 210, 220) }, 0.2)
                Tween(Circle, {
                    Position = enabled and UDim2.new(1, isMobile and -22 or -18, 0.5, isMobile and -10 or -8) or UDim2.new(0, 2, 0.5, isMobile and -10 or -8)
                }, 0.2)
                task.spawn(function() callback(enabled) end)
            end

            Holder.MouseButton1Click:Connect(function() Set(not enabled) end)
            return { Set = Set, Get = function() return enabled end }
        end

        function Tab:CreateSlider(options)
            options = options or {}
            local name = options.Name or "Slider"
            local min = options.Min or 0
            local max = options.Max or 100
            local default = options.CurrentValue or min
            local callback = options.Callback or function() end

            local Holder = Create("Frame", {
                BackgroundColor3 = Theme.Tertiary, Size = UDim2.new(1, 0, 0, isMobile and 62 or 52), Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Holder })

            Create("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(0.6, 0, 0, 18),
                Font = Enum.Font.Gotham, Text = name, TextColor3 = Theme.Text,
                TextSize = isMobile and 14 or 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = Holder
            })

            local ValueLabel = Create("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(0.6, 0, 0, 6), Size = UDim2.new(0.4, -12, 0, 18),
                Font = Enum.Font.GothamBold, Text = tostring(default), TextColor3 = Theme.AccentDark,
                TextSize = isMobile and 14 or 13, TextXAlignment = Enum.TextXAlignment.Right, Parent = Holder
            })

            local BarBg = Create("Frame", {
                BackgroundColor3 = Color3.fromRGB(240, 220, 228),
                Position = UDim2.new(0, 12, 0, isMobile and 36 or 32),
                Size = UDim2.new(1, -24, 0, isMobile and 10 or 7), Parent = Holder
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = BarBg })

            local Fill = Create("Frame", {
                BackgroundColor3 = Theme.Accent, Size = UDim2.new((default - min) / (max - min), 0, 1, 0), Parent = BarBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })

            local Hit = Create("TextButton", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 16),
                Position = UDim2.new(0, 0, 0, -8), Text = "", Parent = BarBg
            })

            local sliding = false
            local function Update(input)
                local rel = math.clamp((input.Position.X - BarBg.AbsolutePosition.X) / BarBg.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * rel)
                Fill.Size = UDim2.new(rel, 0, 1, 0)
                ValueLabel.Text = tostring(val)
                task.spawn(function() callback(val) end)
            end

            Hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    Update(input)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end)

            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    Update(input)
                end
            end)

            return {
                Set = function(val)
                    val = math.clamp(val, min, max)
                    local rel = (val - min) / (max - min)
                    Fill.Size = UDim2.new(rel, 0, 1, 0)
                    ValueLabel.Text = tostring(val)
                    callback(val)
                end
            }
        end

        return Tab
    end

    return setmetatable({ Tabs = self.Tabs }, { __index = Window })
end

return Sakura
