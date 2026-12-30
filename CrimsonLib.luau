
--[[
    CRIMSON UI LIBRARY v1.1
    Original design: Crimson GUI v6.0
    Client-side Roblox ModuleScript
]]

local Crimson = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer

-- COLORS
local BG = Color3.fromRGB(17, 8, 11)
local HEADER = Color3.fromRGB(35, 10, 16)
local PANEL = Color3.fromRGB(27, 12, 17)
local RED = Color3.fromRGB(145, 25, 45)
local LIGHTRED = Color3.fromRGB(210, 55, 75)
local WHITE = Color3.fromRGB(255, 230, 235)
local MUTED = Color3.fromRGB(170, 140, 150)

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, parent)
end

local function Stroke(parent, color, thickness)
    Create("UIStroke", {
        Color = color or RED,
        Thickness = thickness or 1
    }, parent)
end

local function Tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        properties
    )

    animation:Play()
    return animation
end

local function ListLayout(parent, padding)
    return Create("UIListLayout", {
        Padding = UDim.new(0, padding or 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, parent)
end

local function UpdateCanvas(frame, layout, extra)
    local function update()
        frame.CanvasSize = UDim2.new(
            0, 0, 0,
            layout.AbsoluteContentSize.Y + (extra or 10)
        )
    end

    layout:GetPropertyChangedSignal(
        "AbsoluteContentSize"
    ):Connect(update)

    update()
end

local function MakeButton(parent, text, height)
    local button = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 35),
        BackgroundColor3 = HEADER,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = false
    }, parent)

    Corner(button, 7)

    button.MouseEnter:Connect(function()
        Tween(button, 0.12, {
            BackgroundColor3 = RED
        })
    end)

    button.MouseLeave:Connect(function()
        Tween(button, 0.12, {
            BackgroundColor3 = HEADER
        })
    end)

    return button
end

-- CREATE WINDOW

function Crimson:CreateWindow(config)
    config = config or {}

    local Window = {}

    local connections = {}
    local destroyed = false

    local function Connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end

    local gui = Create("ScreenGui", {
        Name = "CrimsonGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, Player:WaitForChild("PlayerGui"))

    local normalSize = config.Size or UDim2.fromOffset(500, 350)
    local maxSize = config.MaxSize or UDim2.fromOffset(600, 420)

    local minimizedSize = UDim2.new(
        normalSize.X.Scale,
        normalSize.X.Offset,
        0,
        42
    )

    local main = Create("Frame", {
        Name = "Main",
        Size = normalSize,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = BG,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, gui)

    Corner(main, 12)
    Stroke(main, RED, 1.5)

    -- HEADER

    local header = Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = HEADER,
        BorderSizePixel = 0,
        Active = true
    }, main)

    Corner(header, 12)

    Create("TextLabel", {
        Size = UDim2.new(1, -130, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = config.Name or "CRIMSON GUI",
        TextColor3 = LIGHTRED,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)

    local function HeaderButton(text, x)
        local button = Create("TextButton", {
            Size = UDim2.fromOffset(29, 27),
            Position = UDim2.new(1, x, 0, 7),
            BackgroundColor3 = RED,
            BorderSizePixel = 0,
            Text = text,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            AutoButtonColor = false
        }, header)

        Corner(button, 7)
        return button
    end

    local minimize = HeaderButton("-", -99)
    local maximize = HeaderButton("□", -64)
    local close = HeaderButton("X", -29)

    -- CONTENT

    local content = Create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, 0, 1, -42),
        Position = UDim2.fromOffset(0, 42),
        BackgroundTransparency = 1
    }, main)

    local left = Create("ScrollingFrame", {
        Name = "LeftPanel",
        Size = UDim2.new(0, 150, 1, -16),
        Position = UDim2.fromOffset(9, 8),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = LIGHTRED,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, content)

    Corner(left, 10)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7)
    }, left)

    local tabLayout = ListLayout(left, 6)
    UpdateCanvas(left, tabLayout, 16)

    local right = Create("Frame", {
        Name = "RightPanel",
        Size = UDim2.new(1, -172, 1, -16),
        Position = UDim2.fromOffset(163, 8),
        BackgroundColor3 = Color3.fromRGB(12, 6, 9),
        BorderSizePixel = 0
    }, content)

    Corner(right, 10)

    local tabs = {}
    local selectedTab
    local minimized = false
    local maximized = false

    -- NOTIFICATIONS

    local notificationHolder = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.fromOffset(270, 350),
        Position = UDim2.new(1, -280, 0, 55),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, gui)

    notificationHolder.ZIndex = 20

    local notificationLayout = ListLayout(
        notificationHolder, 8
    )

    notificationLayout.HorizontalAlignment =
        Enum.HorizontalAlignment.Right

    function Window:Notify(options)
        options = options or {}

        local duration = math.max(
            0.1,
            options.Duration or 3
        )

        local notification = Create("Frame", {
            Size = UDim2.fromOffset(260, 70),
            BackgroundColor3 = HEADER,
            BackgroundTransparency = 1,
            BorderSizePixel = 0
        }, notificationHolder)

        notification.ZIndex = 21
        Corner(notification, 9)
        Stroke(notification, RED, 1)

        local title = Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 23),
            Position = UDim2.fromOffset(10, 7),
            BackgroundTransparency = 1,
            Text = options.Title or "Notification",
            TextColor3 = LIGHTRED,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 1
        }, notification)

        title.ZIndex = 22

        local description = Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 28),
            Position = UDim2.fromOffset(10, 32),
            BackgroundTransparency = 1,
            Text = options.Description or "",
            TextColor3 = WHITE,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextTransparency = 1
        }, notification)

        description.ZIndex = 22

        -- Slide in from the right
        notification.Position = UDim2.fromOffset(280, 0)

        Tween(notification, 0.35, {
            BackgroundTransparency = 0,
            Position = UDim2.fromOffset(0, 0)
        })

        Tween(title, 0.35, {
            TextTransparency = 0
        })

        Tween(description, 0.35, {
            TextTransparency = 0
        })

        task.delay(duration, function()
            if not notification.Parent then
                return
            end

            Tween(notification, 0.25, {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(280, 0)
            })

            Tween(title, 0.2, {
                TextTransparency = 1
            })

            Tween(description, 0.2, {
                TextTransparency = 1
            })

            task.wait(0.3)

            if notification.Parent then
                notification:Destroy()
            end
        end)

        return notification
    end

    -- TABS

    function Window:CreateTab(name)
        local Tab = {}

        local tabButton = MakeButton(left, name, 34)
        tabButton.LayoutOrder = #tabs + 1

        local page = Create("ScrollingFrame", {
            Name = name .. "Page",
            Size = UDim2.new(1, -16, 1, -16),
            Position = UDim2.fromOffset(8, 8),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = LIGHTRED,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false
        }, right)

        Create("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 5)
        }, page)

        local pageLayout = ListLayout(page, 10)
        UpdateCanvas(page, pageLayout, 16)

        local tabData = {
            Button = tabButton,
            Page = page
        }

        table.insert(tabs, tabData)

        local function select()
            if destroyed then return end

            for _, item in ipairs(tabs) do
                item.Page.Visible = false
                item.Button.BackgroundColor3 = HEADER
            end

            page.Visible = true
            tabButton.BackgroundColor3 = RED
            selectedTab = Tab
        end

        Connect(tabButton.MouseButton1Click, select)

        if not selectedTab then
            select()
        end

        -- SECTIONS

        function Tab:CreateSection(sectionName)
            local Section = {}

            local sectionFrame = Create("Frame", {
                Name = sectionName,
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = PANEL,
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.Y
            }, page)

            Corner(sectionFrame, 9)

            Create("UIPadding", {
                PaddingTop = UDim.new(0, 10),
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10)
            }, sectionFrame)

            Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = sectionName,
                TextColor3 = LIGHTRED,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left
            }, sectionFrame)

            local elements = Create("Frame", {
                Name = "Elements",
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y
            }, sectionFrame)

            local elementLayout = ListLayout(elements, 7)

            -- BUTTON

            function Section:CreateButton(options)
                options = options or {}

                local button = MakeButton(
                    elements,
                    options.Name or "Button",
                    options.Height or 35
                )

                Connect(button.MouseButton1Click, function()
                    if options.Callback then
                        options.Callback()
                    end
                end)

                return button
            end

            -- TOGGLE

            function Section:CreateToggle(options)
                options = options or {}

                local value = options.Default == true

                local button = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 38),
                    BackgroundColor3 = HEADER,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false
                }, elements)

                Corner(button, 7)

                Create("TextLabel", {
                    Size = UDim2.new(1, -65, 1, 0),
                    Position = UDim2.fromOffset(10, 0),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Toggle",
                    TextColor3 = WHITE,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, button)

                local switch = Create("Frame", {
                    Size = UDim2.fromOffset(38, 20),
                    Position = UDim2.new(1, -48, 0.5, -10),
                    BackgroundColor3 = value and RED
                        or Color3.fromRGB(65, 45, 50),
                    BorderSizePixel = 0
                }, button)

                Corner(switch, 10)

                local knob = Create("Frame", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = value
                        and UDim2.new(1, -17, 0.5, -7)
                        or UDim2.fromOffset(3, 3),
                    BackgroundColor3 = WHITE,
                    BorderSizePixel = 0
                }, switch)

                Corner(knob, 10)

                local control = {}

                local function update(notify)
                    Tween(switch, 0.15, {
                        BackgroundColor3 = value and RED
                            or Color3.fromRGB(65, 45, 50)
                    })

                    Tween(knob, 0.15, {
                        Position = value
                            and UDim2.new(1, -17, 0.5, -7)
                            or UDim2.fromOffset(3, 3)
                    })

                    if notify and options.Callback then
                        options.Callback(value)
                    end
                end

                Connect(button.MouseButton1Click, function()
                    value = not value
                    update(true)
                end)

                function control:Set(newValue)
                    value = newValue == true
                    update(true)
                end

                function control:Get()
                    return value
                end

                update(false)

                return control
            end

            -- SLIDER

            function Section:CreateSlider(options)
                options = options or {}

                local minimum = options.Min or 0
                local maximum = options.Max or 100

                assert(maximum > minimum,
                    "Slider Max must be greater than Min")

                local value = math.clamp(
                    options.Default or minimum,
                    minimum,
                    maximum
                )

                local frame = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 55),
                    BackgroundColor3 = HEADER,
                    BorderSizePixel = 0
                }, elements)

                Corner(frame, 7)

                local label = Create("TextLabel", {
                    Size = UDim2.new(1, -16, 0, 22),
                    Position = UDim2.fromOffset(8, 3),
                    BackgroundTransparency = 1,
                    TextColor3 = WHITE,
                    Text = (options.Name or "Slider")
                        .. ": " .. value,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, frame)

                local bar = Create("TextButton", {
                    Size = UDim2.new(1, -16, 0, 7),
                    Position = UDim2.fromOffset(8, 37),
                    BackgroundColor3 = Color3.fromRGB(65, 40, 48),
                    Text = "",
                    AutoButtonColor = false
                }, frame)

                Corner(bar, 5)

                local fill = Create("Frame", {
                    Size = UDim2.new(
                        (value - minimum) / (maximum - minimum),
                        0, 1, 0
                    ),
                    BackgroundColor3 = LIGHTRED,
                    BorderSizePixel = 0
                }, bar)

                Corner(fill, 5)

                local dragging = false
                local control = {}

                local function setValueFromX(x, notify)
                    local ratio = math.clamp(
                        (x - bar.AbsolutePosition.X)
                        / bar.AbsoluteSize.X,
                        0, 1
                    )

                    value = math.floor(
                        minimum
                        + (maximum - minimum) * ratio
                        + 0.5
                    )

                    fill.Size = UDim2.new(ratio, 0, 1, 0)

                    label.Text = (options.Name or "Slider")
                        .. ": " .. value

                    if notify and options.Callback then
                        options.Callback(value)
                    end
                end

                Connect(bar.InputBegan, function(input)
                    if input.UserInputType ==
                        Enum.UserInputType.MouseButton1
                    or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        dragging = true
                        setValueFromX(input.Position.X, true)
                    end
                end)

                Connect(UIS.InputChanged, function(input)
                    if not dragging then return end

                    if input.UserInputType ==
                        Enum.UserInputType.MouseMovement
                    or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        setValueFromX(input.Position.X, true)
                    end
                end)

                Connect(UIS.InputEnded, function(input)
                    if input.UserInputType ==
                        Enum.UserInputType.MouseButton1
                    or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        dragging = false
                    end
                end)

                function control:Set(newValue)
                    value = math.clamp(
                        newValue,
                        minimum,
                        maximum
                    )

                    local ratio = (value - minimum)
                        / (maximum - minimum)

                    fill.Size = UDim2.new(ratio, 0, 1, 0)

                    label.Text = (options.Name or "Slider")
                        .. ": " .. value

                    if options.Callback then
                        options.Callback(value)
                    end
                end

                function control:Get()
                    return value
                end

                return control
            end

            -- TEXTBOX

            function Section:CreateTextbox(options)
                options = options or {}

                local box = Create("TextBox", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundColor3 = HEADER,
                    BorderSizePixel = 0,
                    Text = options.Default or "",
                    PlaceholderText = options.Placeholder
                        or "Enter text...",
                    PlaceholderColor3 = MUTED,
                    TextColor3 = WHITE,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    ClearTextOnFocus = options.ClearOnFocus or false
                }, elements)

                Corner(box, 7)

                Connect(box.FocusLost, function(enterPressed)
                    if options.Callback then
                        options.Callback(box.Text, enterPressed)
                    end
                end)

                return box
            end

            -- DROPDOWN

            function Section:CreateDropdown(options)
                options = options or {}

                local selected = options.Default
                local expanded = false
                local control = {}

                local container = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundColor3 = HEADER,
                    BorderSizePixel = 0,
                    ClipsDescendants = true
                }, elements)

                Corner(container, 7)

                local headerButton = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false
                }, container)

                local title = Create("TextLabel", {
                    Size = UDim2.new(1, -35, 1, 0),
                    Position = UDim2.fromOffset(10, 0),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Dropdown",
                    TextColor3 = WHITE,
                    Font = Enum.Font.GothamMedium,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, headerButton)

                local arrow = Create("TextLabel", {
                    Size = UDim2.fromOffset(25, 36),
                    Position = UDim2.new(1, -30, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "⌄",
                    TextColor3 = LIGHTRED,
                    Font = Enum.Font.GothamBold,
                    TextSize = 17
                }, headerButton)

                local optionsFrame = Create("Frame", {
                    Size = UDim2.new(1, -12, 0, 0),
                    Position = UDim2.fromOffset(6, 38),
                    BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Visible = false
                }, container)

                local optionLayout = ListLayout(optionsFrame, 4)

                local function updateTitle()
                    title.Text = (options.Name or "Dropdown")
                        .. (selected ~= nil
                            and ": " .. tostring(selected)
                            or "")
                end

                local function rebuild()
                    for _, child in ipairs(optionsFrame:GetChildren()) do
                        if child:IsA("TextButton") then
                            child:Destroy()
                        end
                    end

                    for index, option in ipairs(options.Options or {}) do
                        local optionButton = MakeButton(
                            optionsFrame,
                            tostring(option),
                            27
                        )

                        optionButton.LayoutOrder = index

                        Connect(optionButton.MouseButton1Click, function()
                            selected = option
                            updateTitle()

                            expanded = false
                            refresh()

                            if options.Callback then
                                options.Callback(option)
                            end
                        end)
                    end
                end

                function refresh()
                    local count = #(options.Options or {})
                    local height = expanded
                        and (42 + count * 31)
                        or 36

                    optionsFrame.Visible = expanded

                    Tween(container, 0.2, {
                        Size = UDim2.new(1, 0, 0, height)
                    })

                    arrow.Text = expanded and "⌃" or "⌄"
                end

                Connect(headerButton.MouseButton1Click, function()
                    expanded = not expanded
                    refresh()
                end)

                function control:Set(value)
                    selected = value
                    updateTitle()
                end

                function control:Get()
                    return selected
                end

                function control:Refresh(newOptions)
                    options.Options = newOptions or {}
                    selected = nil
                    updateTitle()
                    rebuild()
                    refresh()
                end

                updateTitle()
                rebuild()

                return control
            end

            -- LABEL

            function Section:CreateLabel(text)
                local label = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = tostring(text or ""),
                    TextColor3 = WHITE,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, elements)

                return label
            end

            -- DIVIDER

            function Section:CreateDivider()
                return Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = RED,
                    BorderSizePixel = 0
                }, elements)
            end

            return Section
        end

        return Tab
    end

    -- DRAGGING

    local dragging = false
    local dragStart
    local startPosition

    Connect(header.InputBegan, function(input)
        if input.UserInputType ==
            Enum.UserInputType.MouseButton1
        or input.UserInputType ==
            Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = main.Position
        end
    end)

    Connect(UIS.InputChanged, function(input)
        if not dragging then return end

        if input.UserInputType ==
            Enum.UserInputType.MouseMovement
        or input.UserInputType ==
            Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    Connect(UIS.InputEnded, function(input)
        if input.UserInputType ==
            Enum.UserInputType.MouseButton1
        or input.UserInputType ==
            Enum.UserInputType.Touch then

            dragging = false
        end
    end)

    -- MINIMIZE

    Connect(minimize.MouseButton1Click, function()
        minimized = not minimized

        content.Visible = not minimized
        minimize.Text = minimized and "+" or "-"

        local target = minimized and minimizedSize
            or (maximized and maxSize or normalSize)

        Tween(main, 0.3, {
            Size = target
        })
    end)

    -- MAXIMIZE

    Connect(maximize.MouseButton1Click, function()
        if minimized then
            minimized = false
            content.Visible = true
            minimize.Text = "-"
        end

        maximized = not maximized

        Tween(main, 0.35, {
            Size = maximized and maxSize or normalSize
        })

        maximize.Text = maximized and "❐" or "□"
    end)

    -- CLOSE

    Connect(close.MouseButton1Click, function()
        Window:Destroy()
    end)

    -- DESTROY / CLEANUP

    function Window:Destroy()
        if destroyed then return end

        destroyed = true

        for _, connection in ipairs(connections) do
            if connection.Connected then
                connection:Disconnect()
            end
        end

        table.clear(connections)

        if gui.Parent then
            Tween(main, 0.2, {
                Size = UDim2.fromOffset(0, 0),
                BackgroundTransparency = 1
            })

            task.wait(0.22)
            gui:Destroy()
        end
    end

    function Window:GetGui()
        return gui
    end

    print("CRIMSON UI LIBRARY v1.1 loaded!")

    return Window
end

return Crimson
