-- [Atlanta UI - Linoria API Compatible]
-- Designed to work like your original Linoria setup

local library = {
    flags = {},
    connections = {},
    font = Enum.Font.Code,
}

local flags = library.flags
local themes = {
    preset = {
        outline = Color3.fromRGB(10, 10, 10),
        inline = Color3.fromRGB(45, 45, 45),
        accent = Color3.fromRGB(96, 120, 190),
        high_contrast = Color3.fromRGB(20, 20, 20),
        low_contrast = Color3.fromRGB(30, 30, 30),
        text = Color3.fromRGB(180, 180, 180),
    }
}

-- Core
function library:Create(class, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    return obj
end

function library:tween(obj, props)
    game:GetService("TweenService"):Create(obj, TweenInfo.new(0.25, Enum.EasingStyle.Quad), props):Play()
end

-- Panel System (Atlanta Style)
function library:panel(cfg)
    local items = {}
    local sgui = library:Create("ScreenGui", {Parent = gethui(), ResetOnSpawn = false, DisplayOrder = 999999})

    items.main_holder = library:Create("Frame", {
        Parent = sgui, Size = cfg.size or UDim2.fromOffset(680, 720),
        Position = cfg.position or UDim2.fromOffset(300, 100),
        BackgroundColor3 = themes.preset.outline, BorderSizePixel = 0, Active = true
    })

    -- Dragging
    local dragging, dragStart, startPos
    items.main_holder.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = items.main_holder.Position
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            items.main_holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    items.main_holder.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    items.window_inline = library:Create("Frame", {Parent = items.main_holder, Size = UDim2.new(1,-2,1,-2), Position = UDim2.new(0,1,0,1), BackgroundColor3 = themes.preset.accent, BorderSizePixel = 0})
    items.window_holder = library:Create("Frame", {Parent = items.window_inline, Size = UDim2.new(1,-2,1,-2), Position = UDim2.new(0,1,0,1), BackgroundColor3 = themes.preset.low_contrast, BorderSizePixel = 0})

    items.title = library:Create("TextLabel", {
        Parent = items.window_holder, Size = UDim2.new(1,0,0,35), Text = cfg.name or "Reath X",
        TextColor3 = themes.preset.accent, BackgroundTransparency = 1, Font = library.font, TextSize = 15,
        Position = UDim2.new(0,12,0,6), TextXAlignment = Enum.TextXAlignment.Left
    })

    items.holder = library:Create("Frame", {
        Parent = items.window_holder, Position = UDim2.new(0,10,0,45), Size = UDim2.new(1,-20,1,-65), BackgroundTransparency = 1
    })

    return {items = items}
end

-- Linoria Style API
function library:CreateWindow(cfg)
    local Window = { Tabs = {} }

    local panel = library:panel({ name = cfg.Title or "Reath X", size = cfg.Size or UDim2.fromOffset(680, 720) })

    function Window:AddTab(name)
        local Tab = { Groupboxes = {} }

        local tabButton = library:Create("TextButton", {
            Parent = panel.items.holder,
            Size = UDim2.new(0, 110, 0, 35),
            BackgroundColor3 = themes.preset.low_contrast,
            Text = name,
            TextColor3 = themes.preset.text,
            Font = library.font,
            TextSize = 14,
            BorderSizePixel = 0,
        })

        local container = library:Create("Frame", {
            Parent = panel.items.holder,
            Size = UDim2.new(1,-20,1,-80),
            Position = UDim2.new(0,10,0,55),
            BackgroundTransparency = 1,
            Visible = false,
        })

        Tab.Container = container

        function Tab:Show()
            for _, t in pairs(Window.Tabs) do t.Container.Visible = false end
            container.Visible = true
        end

        tabButton.MouseButton1Click:Connect(function() Tab:Show() end)

        function Tab:AddLeftGroupbox(title)
            return Tab:AddGroupbox(title, "Left")
        end

        function Tab:AddRightGroupbox(title)
            return Tab:AddGroupbox(title, "Right")
        end

        function Tab:AddGroupbox(title, side)
            local Groupbox = {}

            local groupFrame = library:Create("Frame", {
                Parent = container,
                Size = UDim2.new(0.48, 0, 1, 0),
                BackgroundColor3 = themes.preset.low_contrast,
                BorderSizePixel = 0,
                Position = side == "Left" and UDim2.new(0,0,0,0) or UDim2.new(0.52,0,0,0),
            })

            library:Create("TextLabel", {
                Parent = groupFrame,
                Size = UDim2.new(1,0,0,28),
                Text = title,
                TextColor3 = themes.preset.accent,
                BackgroundTransparency = 1,
                Font = library.font,
                TextSize = 14,
                Position = UDim2.new(0,8,0,4),
                TextXAlignment = Enum.TextXAlignment.Left
            })

            local content = library:Create("Frame", {
                Parent = groupFrame,
                Position = UDim2.new(0,8,0,36),
                Size = UDim2.new(1,-16,1,-45),
                BackgroundTransparency = 1,
            })

            Groupbox.Container = content

            setmetatable(Groupbox, {__index = library.Groupbox})
            return Groupbox
        end

        Window.Tabs[name] = Tab
        if not Window.CurrentTab then Tab:Show(); Window.CurrentTab = Tab end

        return Tab
    end

    return Window
end

-- Groupbox Methods
library.Groupbox = {}

function library.Groupbox:AddToggle(name, options)
    options = options or {}
    local flag = options.Flag or name
    flags[flag] = options.Default or false

    local toggle = library:Create("TextButton", {
        Parent = self.Container,
        Size = UDim2.new(1,0,0,32),
        BackgroundTransparency = 1,
        Text = ""
    })

    library:Create("TextLabel", {
        Parent = toggle,
        Size = UDim2.new(1,-50,1,0),
        Position = UDim2.new(0,10,0,0),
        Text = options.Text or name,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        TextColor3 = themes.preset.text,
        Font = library.font,
        TextSize = 13,
    })

    local check = library:Create("Frame", {
        Parent = toggle,
        Size = UDim2.new(0,26,0,26),
        Position = UDim2.new(1,-34,0.5,-13),
        BackgroundColor3 = flags[flag] and themes.preset.accent or themes.preset.inline,
        BorderSizePixel = 1,
    })

    toggle.MouseButton1Click:Connect(function()
        flags[flag] = not flags[flag]
        library:tween(check, {BackgroundColor3 = flags[flag] and themes.preset.accent or themes.preset.inline})
        if options.Callback then options.Callback(flags[flag]) end
    end)

    return {Value = flags[flag], SetValue = function(_, v) flags[flag] = v end}
end

function library.Groupbox:AddButton(options)
    local btn = library:Create("TextButton", {
        Parent = self.Container,
        Size = UDim2.new(1,0,0,34),
        Text = options.Text or "Button",
        BackgroundColor3 = themes.preset.accent,
        TextColor3 = Color3.new(1,1,1),
        Font = library.font,
        TextSize = 13,
        BorderSizePixel = 0,
    })
    btn.MouseButton1Click:Connect(options.Func or function() end)
end

function library.Groupbox:AddLabel(text)
    return library:Create("TextLabel", {
        Parent = self.Container,
        Size = UDim2.new(1,0,0,22),
        Text = text,
        TextColor3 = themes.preset.text,
        BackgroundTransparency = 1,
        Font = library.font,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end

-- Expose like Linoria
getgenv().Library = library
getgenv().Toggles = flags
getgenv().Options = {}

return library
