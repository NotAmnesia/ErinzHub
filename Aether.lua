--[[
    Aether UI Library
    A custom, lightweight UI library for Roblox scripts.
    Created for ErinzHub
]]

local Aether = {}
Aether.__index = Aether

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Theme
local Theme = {
    Background = Color3.fromRGB(18, 18, 24),
    Secondary = Color3.fromRGB(28, 28, 36),
    Tertiary = Color3.fromRGB(38, 38, 48),
    Accent = Color3.fromRGB(130, 90, 255),      -- Soft purple
    AccentHover = Color3.fromRGB(155, 120, 255),
    Text = Color3.fromRGB(240, 240, 245),
    TextDark = Color3.fromRGB(160, 160, 175),
    Success = Color3.fromRGB(80, 200, 120),
    Error = Color3.fromRGB(255, 90, 90),
    Stroke = Color3.fromRGB(50, 50, 65)
}

-- Utility
local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if props and props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Tween(obj, props, duration, style, direction)
    local tween = TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.25, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
        props
    )
    tween:Play()
    return tween
end

local function MakeDraggable(frame, handle)
    local dragging, dragInput, dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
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

-- Notification system
function Aether:Notify(options)
    options = options or {}
    local title = options.Title or "Notification"
    local content = options.Content or ""
    local duration = options.Duration or 4

    local notif = Create("Frame", {
        Name = "AetherNotification",
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(0, 280, 0, 70),
        Position = UDim2.new(1, 20, 1, -90),
        Parent = self.ScreenGui,
        ClipsDescendants = true
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = notif })
    Create("UIStroke", { Color = Theme.Stroke, Thickness = 1, Parent = notif })

    local accent = Create("Frame", {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.new(0, 4, 1, 0),
        BorderSizePixel = 0,
        Parent = notif
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 10),
        Size = UDim2.new(1, -30, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = notif
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 34),
        Size = UDim2.new(1, -30, 0, 28),
        Font = Enum.Font.Gotham,
        Text = content,
        TextColor3 = Theme.TextDark,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Parent = notif
    })

    Tween(notif, { Position = UDim2.new(1, -300, 1, -90) }, 0.4)

    task.delay(duration, function()
        Tween(notif, { Position = UDim2.new(1, 20, 1, -90) }, 0.35)
        task.wait(0.4)
        notif:Destroy()
    end)
end

-- Main Window
function Aether:CreateWindow(options)
    options = options or {}
    local name = options.Name or "Aether"
    local size = options.Size or UDim2.new(0, 520, 0, 380)

    -- Clean old
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end

    self.ScreenGui = Create("ScreenGui", {
        Name = "AetherUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = CoreGui
    })

    -- Main Frame
    local Main = Create("Frame", {
        Name = "Main",
        BackgroundColor3 = Theme.Background,
        Size = size,
        Position = UDim2.new(0.5, -size.X.Offset/2, 0.5, -size.Y.Offset/2),
        Parent = self.ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = Main })
    Create("UIStroke", { Color = Theme.Stroke, Thickness = 1.2, Parent = Main })

    -- Top bar
    local TopBar = Create("Frame", {
        Name = "TopBar",
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(1, 0, 0, 42),
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = TopBar })

    -- Fix bottom corners of topbar
    Create("Frame", {
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 1, -14),
        BorderSizePixel = 0,
        Parent = TopBar
    })

    local Title = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(1, -80, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = name,
        TextColor3 = Theme.Text,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = TopBar
    })

    -- Close button
    local CloseBtn = Create("TextButton", {
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -38, 0.5, -12),
        Size = UDim2.new(0, 24, 0, 24),
        Font = Enum.Font.GothamBold,
        Text = "×",
        TextColor3 = Theme.TextDark,
        TextSize = 20,
        Parent = TopBar
    })
    CloseBtn.MouseButton1Click:Connect(function()
        Tween(Main, { Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1 }, 0.3)
        task.wait(0.3)
        self.ScreenGui:Destroy()
    end)
    CloseBtn.MouseEnter:Connect(function()
        CloseBtn.TextColor3 = Theme.Error
    end)
    CloseBtn.MouseLeave:Connect(function()
        CloseBtn.TextColor3 = Theme.TextDark
    end)

    MakeDraggable(Main, TopBar)

    -- Sidebar for tabs
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(0, 130, 1, -42),
        Position = UDim2.new(0, 0, 0, 42),
        BorderSizePixel = 0,
        Parent = Main
    })

    local TabContainer = Create("ScrollingFrame", {
        Name = "TabContainer",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -10),
        Position = UDim2.new(0, 0, 0, 8),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Parent = TabContainer
    })

    -- Content area
    local Content = Create("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -140, 1, -52),
        Position = UDim2.new(0, 138, 0, 48),
        Parent = Main
    })

    local Pages = Create("Folder", {
        Name = "Pages",
        Parent = Content
    })

    self.Main = Main
    self.TabContainer = TabContainer
    self.Pages = Pages
    self.Tabs = {}
    self.CurrentTab = nil

    local Window = {}
    Window.__index = Window

    function Window:CreateTab(tabName, icon)
        local TabBtn = Create("TextButton", {
            Name = tabName,
            BackgroundColor3 = Theme.Tertiary,
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 114, 0, 34),
            Font = Enum.Font.GothamMedium,
            Text = "  " .. tabName,
            TextColor3 = Theme.TextDark,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabContainer
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = TabBtn })

        local Page = Create("ScrollingFrame", {
            Name = tabName,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            Visible = false,
            BorderSizePixel = 0,
            Parent = Pages
        })
        local Layout = Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Page
        })
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 8),
            Parent = Page
        })

        Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            Page.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 12)
        end)

        local function Select()
            for _, t in pairs(self.Tabs) do
                t.Button.BackgroundTransparency = 1
                t.Button.TextColor3 = Theme.TextDark
                t.Page.Visible = false
            end
            TabBtn.BackgroundTransparency = 0
            TabBtn.TextColor3 = Theme.Text
            Page.Visible = true
            self.CurrentTab = tabName
        end

        TabBtn.MouseButton1Click:Connect(Select)
        TabBtn.MouseEnter:Connect(function()
            if self.CurrentTab ~= tabName then
                Tween(TabBtn, { BackgroundTransparency = 0.6 }, 0.15)
            end
        end)
        TabBtn.MouseLeave:Connect(function()
            if self.CurrentTab ~= tabName then
                Tween(TabBtn, { BackgroundTransparency = 1 }, 0.15)
            end
        end)

        local tabData = {
            Button = TabBtn,
            Page = Page,
            Name = tabName
        }
        table.insert(self.Tabs, tabData)

        -- Auto select first tab
        if #self.Tabs == 1 then
            Select()
        end

        -- Update canvas for sidebar
        TabContainer.CanvasSize = UDim2.new(0, 0, 0, #self.Tabs * 38)

        local Tab = {}

        function Tab:CreateSection(text)
            local Section = Create("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 28),
                Parent = Page
            })
            Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = text,
                TextColor3 = Theme.Accent,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Section
            })
            return Section
        end

        function Tab:CreateLabel(text)
            local Label = Create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 22),
                Font = Enum.Font.Gotham,
                Text = text,
                TextColor3 = Theme.TextDark,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Parent = Page
            })
            return Label
        end

        function Tab:CreateButton(options)
            options = options or {}
            local name = options.Name or "Button"
            local callback = options.Callback or function() end

            local Btn = Create("TextButton", {
                BackgroundColor3 = Theme.Tertiary,
                Size = UDim2.new(1, 0, 0, 36),
                Font = Enum.Font.GothamMedium,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Btn })
            Create("UIStroke", { Color = Theme.Stroke, Thickness = 1, Parent = Btn })

            Btn.MouseEnter:Connect(function()
                Tween(Btn, { BackgroundColor3 = Theme.Accent }, 0.2)
            end)
            Btn.MouseLeave:Connect(function()
                Tween(Btn, { BackgroundColor3 = Theme.Tertiary }, 0.2)
            end)
            Btn.MouseButton1Click:Connect(function()
                callback()
            end)

            return Btn
        end

        function Tab:CreateToggle(options)
            options = options or {}
            local name = options.Name or "Toggle"
            local default = options.CurrentValue or false
            local callback = options.Callback or function() end

            local Holder = Create("Frame", {
                BackgroundColor3 = Theme.Tertiary,
                Size = UDim2.new(1, 0, 0, 38),
                Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })

            Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -60, 1, 0),
                Font = Enum.Font.Gotham,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder
            })

            local ToggleBg = Create("Frame", {
                BackgroundColor3 = default and Theme.Accent or Color3.fromRGB(55, 55, 70),
                Position = UDim2.new(1, -48, 0.5, -10),
                Size = UDim2.new(0, 36, 0, 20),
                Parent = Holder
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ToggleBg })

            local Circle = Create("Frame", {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
                Size = UDim2.new(0, 16, 0, 16),
                Parent = ToggleBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Circle })

            local enabled = default

            local function Set(state)
                enabled = state
                Tween(ToggleBg, { BackgroundColor3 = enabled and Theme.Accent or Color3.fromRGB(55, 55, 70) }, 0.2)
                Tween(Circle, { Position = enabled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8) }, 0.2)
                callback(enabled)
            end

            Holder.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Set(not enabled)
                end
            end)

            return {
                Set = Set,
                Get = function() return enabled end
            }
        end

        function Tab:CreateSlider(options)
            options = options or {}
            local name = options.Name or "Slider"
            local min = options.Min or 0
            local max = options.Max or 100
            local default = options.CurrentValue or min
            local callback = options.Callback or function() end

            local Holder = Create("Frame", {
                BackgroundColor3 = Theme.Tertiary,
                Size = UDim2.new(1, 0, 0, 54),
                Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })

            local NameLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 6),
                Size = UDim2.new(0.7, 0, 0, 18),
                Font = Enum.Font.Gotham,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder
            })

            local ValueLabel = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0.7, 0, 0, 6),
                Size = UDim2.new(0.3, -12, 0, 18),
                Font = Enum.Font.GothamMedium,
                Text = tostring(default),
                TextColor3 = Theme.Accent,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Holder
            })

            local BarBg = Create("Frame", {
                BackgroundColor3 = Color3.fromRGB(45, 45, 58),
                Position = UDim2.new(0, 12, 0, 32),
                Size = UDim2.new(1, -24, 0, 6),
                Parent = Holder
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = BarBg })

            local Fill = Create("Frame", {
                BackgroundColor3 = Theme.Accent,
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
                Parent = BarBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })

            local sliding = false
            local function Update(input)
                local rel = math.clamp((input.Position.X - BarBg.AbsolutePosition.X) / BarBg.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * rel)
                Fill.Size = UDim2.new(rel, 0, 1, 0)
                ValueLabel.Text = tostring(val)
                callback(val)
            end

            BarBg.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = true
                    Update(input)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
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

        function Tab:CreateDropdown(options)
            options = options or {}
            local name = options.Name or "Dropdown"
            local items = options.Options or {"Option 1", "Option 2"}
            local default = options.CurrentOption or items[1]
            local callback = options.Callback or function() end

            local Holder = Create("Frame", {
                BackgroundColor3 = Theme.Tertiary,
                Size = UDim2.new(1, 0, 0, 38),
                ClipsDescendants = true,
                Parent = Page
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Holder })

            Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(0.55, 0, 1, 0),
                Font = Enum.Font.Gotham,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder
            })

            local Selected = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0.5, 0, 0, 0),
                Size = UDim2.new(0.45, -28, 1, 0),
                Font = Enum.Font.GothamMedium,
                Text = default,
                TextColor3 = Theme.Accent,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Holder
            })

            local Arrow = Create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -24, 0, 0),
                Size = UDim2.new(0, 20, 1, 0),
                Font = Enum.Font.GothamBold,
                Text = "▾",
                TextColor3 = Theme.TextDark,
                TextSize = 14,
                Parent = Holder
            })

            local open = false
            local DropFrame = Create("Frame", {
                BackgroundColor3 = Theme.Secondary,
                Position = UDim2.new(0, 0, 1, 4),
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = Holder
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = DropFrame })
            Create("UIStroke", { Color = Theme.Stroke, Thickness = 1, Parent = DropFrame })
            local DropLayout = Create("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = DropFrame
            })

            for _, item in ipairs(items) do
                local Opt = Create("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 28),
                    Font = Enum.Font.Gotham,
                    Text = "  " .. item,
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = DropFrame
                })
                Opt.MouseButton1Click:Connect(function()
                    Selected.Text = item
                    callback(item)
                    open = false
                    Tween(Holder, { Size = UDim2.new(1, 0, 0, 38) }, 0.2)
                    DropFrame.Visible = false
                end)
                Opt.MouseEnter:Connect(function()
                    Opt.BackgroundTransparency = 0.85
                    Opt.BackgroundColor3 = Theme.Accent
                end)
                Opt.MouseLeave:Connect(function()
                    Opt.BackgroundTransparency = 1
                end)
            end

            Holder.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    open = not open
                    if open then
                        DropFrame.Visible = true
                        local h = #items * 30 + 6
                        Tween(Holder, { Size = UDim2.new(1, 0, 0, 38 + h) }, 0.25)
                        DropFrame.Size = UDim2.new(1, 0, 0, h)
                    else
                        Tween(Holder, { Size = UDim2.new(1, 0, 0, 38) }, 0.2)
                        task.wait(0.15)
                        DropFrame.Visible = false
                    end
                end
            end)

            return {
                Set = function(opt)
                    Selected.Text = opt
                    callback(opt)
                end
            }
        end

        return Tab
    end

    return setmetatable({ Tabs = self.Tabs }, Window)
end

return Aether
