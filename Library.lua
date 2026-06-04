-- [Atlanta UI - Full Linoria Compatible Version]
-- Made for Reath X - Drop-in replacement for Linoria

local library = {
    flags = {},
    config_flags = {},
    visible_flags = {},
    connections = {},
    font = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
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
        text_outline = Color3.new(0, 0, 0),
    }
}

-- Core Functions
function library:Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    return obj
end

function library:tween(obj, props)
    game:GetService("TweenService"):Create(obj, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

function library:connection(signal, callback)
    local conn = signal:Connect(callback)
    table.insert(library.connections, conn)
    return conn
end

-- ==================== LINORIA COMPATIBLE API ====================

local Window = {}
local Tab = {}
local Groupbox = {}

function library:CreateWindow(cfg)
    cfg = cfg or {}
    local win = { Tabs = {} }

    -- Main Panel (Atlanta Style)
    local panel = library:panel({
        name = cfg.Title or "Reath X",
        size = cfg.Size or UDim2.fromOffset(650, 700),
        position = cfg.Position or UDim2.fromOffset(300, 150),
        open = true,
    })

    win.Holder = panel.items.main_holder

    function win:AddTab(name)
        local tab = {
            Name = name,
            Groupboxes = {},
            Container = nil,
        }

        -- Tab Button
        local tabBtn = library:Create("TextButton", {
            Parent = panel.items.holder,
            Size = UDim2.new(0, 120, 0, 35),
            BackgroundColor3 = themes.preset.low_contrast,
            Text = name,
            TextColor3 = themes.preset.text,
            Font = library.font,
            TextSize = 14,
            BorderSizePixel = 0,
        })

        -- Tab Container
        local container = library:Create("Frame", {
            Parent = panel.items.holder,
            Size = UDim2.new(1, -20, 1, -70),
            Position = UDim2.new(0, 10, 0, 55),
            BackgroundTransparency = 1,
            Visible = false,
        })

        tab.Container = container

        function tab:Show()
            for _, t in pairs(win.Tabs) do
                t.Container.Visible = false
            end
            container.Visible = true
        end

        tabBtn.MouseButton1Click:Connect(function()
            tab:Show()
        end)

        -- Groupbox Support
        function tab:AddLeftGroupbox(title)
            return tab:AddGroupbox(title, "Left")
        end

        function tab:AddRightGroupbox(title)
            return tab:AddGroupbox(title, "Right")
        end

        function tab:AddGroupbox(title, side)
            local gb = {
                Title = title,
                Elements = {},
                Container = nil,
            }

            local group = library:Create("Frame", {
                Parent = container,
                Size = UDim2.new(0.48, 0, 1, 0),
                BackgroundColor3 = themes.preset.low_contrast,
                BorderSizePixel = 0,
                Position = side == "Left" and UDim2.new(0, 0, 0, 0) or UDim2.new(0.52, 0, 0, 0),
            })

            local titleLbl = library:Create("TextLabel", {
                Parent = group,
                Size = UDim2.new(1, 0, 0, 28),
                Text = title,
                TextColor3 = themes.preset.accent,
                BackgroundTransparency = 1,
                Font = library.font,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
            })

            local content = library:Create("Frame", {
                Parent = group,
                Position = UDim2.new(0, 8, 0, 32),
                Size = UDim2.new(1, -16, 1, -40),
                BackgroundTransparency = 1,
            })

            gb.Container = content

            setmetatable(gb, {__index = Groupbox})
            table.insert(tab.Groupboxes, gb)
            return gb
        end

        win.Tabs[name] = tab
        if not win.CurrentTab then
            tab:Show()
            win.CurrentTab = tab
        end

        return tab
    end

    return win
end

-- ==================== GROUPBOX ELEMENTS ====================

function Groupbox:AddToggle(name, options)
    options = options or {}
    local flag = options.Flag or options.Text or name
    flags[flag] = options.Default or false

    local toggleFrame = library:Create("TextButton", {
        Parent = self.Container,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        Text = "",
    })

    local label = library:Create("TextLabel", {
        Parent = toggleFrame,
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        Text = options.Text or name,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        TextColor3 = themes.preset.text,
        Font = library.font,
        TextSize = 13,
    })

    local checkBox = library:Create("Frame", {
        Parent = toggleFrame,
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(1, -32, 0.5, -12),
        BackgroundColor3 = flags[flag] and themes.preset.accent or themes.preset.inline,
        BorderSizePixel = 1,
        BorderColor3 = themes.preset.outline,
    })

    toggleFrame.MouseButton1Click:Connect(function()
        flags[flag] = not flags[flag]
        library:tween(checkBox, {BackgroundColor3 = flags[flag] and themes.preset.accent or themes.preset.inline})
        if options.Callback then options.Callback(flags[flag]) end
    end)

    local toggleObj = {
        Value = flags[flag],
        SetValue = function(self, val)
            flags[flag] = val
            library:tween(checkBox, {BackgroundColor3 = val and themes.preset.accent or themes.preset.inline})
            if options.Callback then options.Callback(val) end
        end
    }

    return toggleObj
end

function Groupbox:AddButton(options)
    local btn = library:Create("TextButton", {
        Parent = self.Container,
        Size = UDim2.new(1, 0, 0, 34),
        Text = options.Text or "Button",
        BackgroundColor3 = themes.preset.accent,
        TextColor3 = Color3.new(1,1,1),
        Font = library.font,
        TextSize = 13,
        BorderSizePixel = 0,
    })

    btn.MouseButton1Click:Connect(options.Func or function() end)
end

function Groupbox:AddLabel(text)
    local lbl = library:Create("TextLabel", {
        Parent = self.Container,
        Size = UDim2.new(1, 0, 0, 20),
        Text = text,
        TextColor3 = themes.preset.text,
        BackgroundTransparency = 1,
        Font = library.font,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return lbl
end

-- Add more elements later if needed (Slider, Dropdown, etc.)

-- ==================== GLOBAL EXPOSE ====================
getgenv().Library = library
getgenv().Toggles = library.flags
getgenv().Options = {} -- for compatibility

return library
