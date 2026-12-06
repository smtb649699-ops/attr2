--// PLATINUM ATTR LOGGER
--// Standalone Roblox Luau GUI
--// OPEN SOURCE // BEST LOGGER 

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// CONFIG
local GUI_NAME = "PlatinumAttrLogger"
local SCAN_INTERVAL = 5

local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local Colors = {
    Background = Color3.fromRGB(19, 23, 31),
    Panel = Color3.fromRGB(29, 35, 47),
    Row = Color3.fromRGB(35, 43, 57),
    Accent = Color3.fromRGB(72, 153, 235),
    Text = Color3.fromRGB(240, 244, 250),
    Muted = Color3.fromRGB(155, 169, 188),
    Green = Color3.fromRGB(100, 210, 145),
    Red = Color3.fromRGB(220, 90, 90)
}

local function Copy(text)
    if typeof(setclipboard) == "function" then
        setclipboard(tostring(text))
    elseif typeof(toclipboard) == "function" then
        toclipboard(tostring(text))
    else
        warn("Clipboard unavailable")
    end
end

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function Corner(object, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 7)
    }, object)
end

local function Animate(object, properties, duration)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )

    tween:Play()
    return tween
end

--// GUI
local GUI = Create("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--// MAIN WINDOW
local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(430, 390),
    Position = UDim2.new(0.5, -215, 0.5, -195),
    BackgroundColor3 = Colors.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, GUI)

Corner(Main, 10)

Create("UIStroke", {
    Color = Colors.Accent,
    Transparency = 0.65,
    Thickness = 1
}, Main)

--// HEADER
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = Colors.Panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 10)

local Title = Create("TextLabel", {
    Position = UDim2.fromOffset(12, 0),
    Size = UDim2.new(1, -100, 1, 0),
    BackgroundTransparency = 1,
    Text = "PLATINUM ATTR LOGGER",
    TextColor3 = Colors.Text,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = Create("TextButton", {
    Position = UDim2.new(1, -72, 0, 7),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Colors.Row,
    Text = "−",
    TextColor3 = Colors.Text,
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, Header)
Corner(Minimize, 6)

local Close = Create("TextButton", {
    Position = UDim2.new(1, -38, 0, 7),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Colors.Red,
    Text = "×",
    TextColor3 = Colors.Text,
    TextSize = 19,
    Font = Enum.Font.GothamBold
}, Header)
Corner(Close, 6)

--// STATUS
local Status = Create("TextLabel", {
    Position = UDim2.fromOffset(12, 47),
    Size = UDim2.new(1, -24, 0, 20),
    BackgroundTransparency = 1,
    Text = "Ready to scan",
    TextColor3 = Colors.Muted,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
}, Main)

--// BUTTON FACTORY
local function Button(text, position, size, parent, color)
    local b = Create("TextButton", {
        Position = position,
        Size = size,
        BackgroundColor3 = color or Colors.Accent,
        Text = text,
        TextColor3 = Colors.Text,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0
    }, parent)

    Corner(b, 6)
    return b
end

--// CONTROLS
local Rescan = Button(
    "RESCAN",
    UDim2.fromOffset(10, 73),
    UDim2.fromOffset(75, 30),
    Main
)

local CopyAll = Button(
    "COPY ALL",
    UDim2.fromOffset(92, 73),
    UDim2.fromOffset(75, 30),
    Main,
    Color3.fromRGB(55, 125, 90)
)

local Auto = Button(
    "AUTO: OFF",
    UDim2.fromOffset(174, 73),
    UDim2.fromOffset(80, 30),
    Main,
    Colors.Panel
)

local Search = Create("TextBox", {
    Position = UDim2.fromOffset(261, 73),
    Size = UDim2.new(1, -271, 0, 30),
    BackgroundColor3 = Colors.Panel,
    PlaceholderText = "Search entries...",
    PlaceholderColor3 = Colors.Muted,
    Text = "",
    TextColor3 = Colors.Text,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, Main)

Corner(Search, 6)

--// FILTER
local Filter = Create("TextButton", {
    Position = UDim2.fromOffset(10, 111),
    Size = UDim2.fromOffset(140, 27),
    BackgroundColor3 = Colors.Panel,
    Text = "ALL ENTRIES  ▼",
    TextColor3 = Colors.Text,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0
}, Main)

Corner(Filter, 6)

local FilterMenu = Create("Frame", {
    Position = UDim2.fromOffset(10, 141),
    Size = UDim2.fromOffset(140, 0),
    BackgroundColor3 = Colors.Panel,
    BorderSizePixel = 0,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 10
}, Main)

Corner(FilterMenu, 6)

local Categories = {
    "ALL ENTRIES",
    "ATTRIBUTES",
    "VALUEOBJECTS",
    "STRINGS",
    "NUMBERS",
    "BOOLEANS"
}

local selectedCategory = "ALL ENTRIES"

for i, category in ipairs(Categories) do
    local option = Button(
        category,
        UDim2.fromOffset(4, (i - 1) * 29 + 3),
        UDim2.new(1, -8, 0, 26),
        FilterMenu,
        Colors.Row
    )

    option.ZIndex = 11

    option.MouseButton1Click:Connect(function()
        selectedCategory = category
        Filter.Text = category .. "  ▼"
        FilterMenu.Visible = false
        FilterMenu.Size = UDim2.fromOffset(140, 0)
    end)
end

Filter.MouseButton1Click:Connect(function()
    FilterMenu.Visible = not FilterMenu.Visible

    Animate(FilterMenu, {
        Size = UDim2.fromOffset(
            140,
            FilterMenu.Visible and (#Categories * 29 + 5) or 0
        )
    }, 0.18)
end)

--// RESULTS
local Results = Create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 146),
    Size = UDim2.new(1, -20, 1, -156),
    BackgroundColor3 = Color3.fromRGB(14, 17, 23),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Colors.Accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
}, Main)

Corner(Results, 7)

local Layout = Create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Results)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 6),
    PaddingLeft = UDim.new(0, 6),
    PaddingRight = UDim.new(0, 6),
    PaddingBottom = UDim.new(0, 6)
}, Results)

--// SCANNER
local scanResults = {}
local collapsed = {}
local autoEnabled = false
local scanning = false

local function GetPath(obj)
    local ok, result = pcall(function()
        return obj:GetFullName()
    end)

    return ok and result or obj.Name
end

local function GetValue(value)
    local ok, result = pcall(function()
        if typeof(value) == "Instance" then
            return value:GetFullName()
        end

        return tostring(value)
    end)

    return ok and result or "<unavailable>"
end

local function ScanPlayer(player)
    local results = {}
    local visited = {}

    local function ScanObject(obj)
        if visited[obj] then return end
        visited[obj] = true

        local path = GetPath(obj)

        local success, attributes = pcall(function()
            return obj:GetAttributes()
        end)

        if success then
            for name, value in pairs(attributes) do
                table.insert(results, {
                    Player = player.Name,
                    UserId = player.UserId,
                    Name = name,
                    Value = GetValue(value),
                    Type = typeof(value),
                    Source = "Attribute",
                    Path = path
                })
            end
        end

        if obj:IsA("ValueBase") then
            local ok, value = pcall(function()
                return obj.Value
            end)

            table.insert(results, {
                Player = player.Name,
                UserId = player.UserId,
                Name = obj.Name,
                Value = ok and GetValue(value) or "<read failed>",
                Type = obj.ClassName,
                Source = "ValueObject",
                Path = path
            })
        end
    end

    local function ScanTree(root)
        if not root then return end

        ScanObject(root)

        local ok, descendants = pcall(function()
            return root:GetDescendants()
        end)

        if ok then
            for _, obj in ipairs(descendants) do
                ScanObject(obj)
            end
        end
    end

    ScanTree(player)
    ScanTree(player.Character)

    return results
end

local function Matches(entry)
    local query = Search.Text:lower()

    local text = table.concat({
        entry.Player,
        entry.Name,
        entry.Value,
        entry.Type,
        entry.Path,
        entry.Source
    }, " "):lower()

    if query ~= "" and not text:find(query, 1, true) then
        return false
    end

    if selectedCategory == "ATTRIBUTES" then
        return entry.Source == "Attribute"
    elseif selectedCategory == "VALUEOBJECTS" then
        return entry.Source == "ValueObject"
    elseif selectedCategory == "STRINGS" then
        return entry.Type == "string" or entry.Type == "StringValue"
    elseif selectedCategory == "NUMBERS" then
        return entry.Type == "number"
            or entry.Type == "IntValue"
            or entry.Type == "NumberValue"
    elseif selectedCategory == "BOOLEANS" then
        return entry.Type == "boolean" or entry.Type == "BoolValue"
    end

    return true
end

local function EntryText(entry)
    return string.format(
        "[%s] %s | %s | %s | %s\nPath: %s",
        entry.Player,
        entry.Source,
        entry.Name,
        entry.Type,
        entry.Value,
        entry.Path
    )
end

local function Render()
    for _, child in ipairs(Results:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local visibleCount = 0

    for _, player in ipairs(Players:GetPlayers()) do
        local entries = {}

        for _, entry in ipairs(scanResults) do
            if entry.UserId == player.UserId and Matches(entry) then
                table.insert(entries, entry)
            end
        end

        if #entries > 0 then
            local section = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 30),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1
            }, Results)

            local header = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundColor3 = Colors.Panel,
                BorderSizePixel = 0
            }, section)

            Corner(header, 5)

            local toggle = Button(
                collapsed[player.UserId] and "+" or "−",
                UDim2.fromOffset(3, 3),
                UDim2.fromOffset(24, 24),
                header
            )

            local playerName = Create("TextLabel", {
                Position = UDim2.fromOffset(33, 0),
                Size = UDim2.new(1, -105, 1, 0),
                BackgroundTransparency = 1,
                Text = player.Name .. "  •  " .. #entries,
                TextColor3 = Colors.Text,
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left
            }, header)

            local copyPlayer = Button(
                "COPY",
                UDim2.new(1, -60, 0, 3),
                UDim2.fromOffset(56, 24),
                header,
                Color3.fromRGB(55, 125, 90)
            )

            local holder = Create("Frame", {
                Position = UDim2.fromOffset(0, 34),
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = not collapsed[player.UserId]
            }, section)

            Create("UIListLayout", {
                Padding = UDim.new(0, 4)
            }, holder)

            copyPlayer.MouseButton1Click:Connect(function()
                local lines = {}

                for _, entry in ipairs(entries) do
                    table.insert(lines, EntryText(entry))
                end

                Copy(table.concat(lines, "\n\n"))
            end)

            toggle.MouseButton1Click:Connect(function()
                collapsed[player.UserId] = not collapsed[player.UserId]
                Render()
            end)

            if not collapsed[player.UserId] then
                for _, entry in ipairs(entries) do
                    visibleCount += 1

                    local row = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 56),
                        BackgroundColor3 = Colors.Row,
                        BorderSizePixel = 0
                    }, holder)

                    Corner(row, 5)

                    Create("TextLabel", {
                        Position = UDim2.fromOffset(7, 3),
                        Size = UDim2.new(1, -75, 0, 16),
                        BackgroundTransparency = 1,
                        Text = entry.Name .. " [" .. entry.Type .. "]",
                        TextColor3 = Colors.Text,
                        TextSize = 10,
                        Font = Enum.Font.GothamBold,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    }, row)

                    Create("TextLabel", {
                        Position = UDim2.fromOffset(7, 19),
                        Size = UDim2.new(1, -75, 0, 15),
                        BackgroundTransparency = 1,
                        Text = entry.Value,
                        TextColor3 = Colors.Green,
                        TextSize = 9,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    }, row)

                    Create("TextLabel", {
                        Position = UDim2.fromOffset(7, 35),
                        Size = UDim2.new(1, -75, 0, 15),
                        BackgroundTransparency = 1,
                        Text = entry.Source .. " • " .. entry.Path,
                        TextColor3 = Colors.Muted,
                        TextSize = 8,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    }, row)

                    local copy = Button(
                        "COPY",
                        UDim2.new(1, -65, 0.5, -11),
                        UDim2.fromOffset(58, 23),
                        row
                    )

                    copy.MouseButton1Click:Connect(function()
                        Copy(EntryText(entry))
                    end)
                end
            end
        end
    end

    Status.Text = string.format(
        "Players: %d  •  Entries: %d  •  Visible: %d",
        #Players:GetPlayers(),
        #scanResults,
        visibleCount
    )
end

local function PerformScan()
    if scanning then return end
    scanning = true

    Status.Text = "Scanning all players..."

    task.spawn(function()
        local newResults = {}

        for _, player in ipairs(Players:GetPlayers()) do
            local ok, entries = pcall(ScanPlayer, player)

            if ok then
                for _, entry in ipairs(entries) do
                    table.insert(newResults, entry)
                end
            end
        end

        scanResults = newResults
        scanning = false

        Render()
    end)
end

Rescan.MouseButton1Click:Connect(PerformScan)

CopyAll.MouseButton1Click:Connect(function()
    local lines = {}

    for _, entry in ipairs(scanResults) do
        table.insert(lines, EntryText(entry))
    end

    Copy(table.concat(lines, "\n\n"))
end)

Auto.MouseButton1Click:Connect(function()
    autoEnabled = not autoEnabled

    Auto.Text = autoEnabled and "AUTO: ON" or "AUTO: OFF"
    Auto.BackgroundColor3 = autoEnabled
        and Color3.fromRGB(55, 125, 90)
        or Colors.Panel
end)

Search:GetPropertyChangedSignal("Text"):Connect(Render)

--// FLOATING ATTR ICON
local Floating = Button(
    "ATTR",
    UDim2.new(0, 18, 0.5, -23),
    UDim2.fromOffset(55, 46),
    GUI,
    Colors.Accent
)

Floating.Name = "ATTR"
Floating.TextSize = 13
Floating.Visible = false
Floating.ZIndex = 20
Corner(Floating, 12)

local minimized = false
local busyAnimation = false
local fullSize = Main.Size
local fullPosition = Main.Position

local function MinimizeWindow()
    if busyAnimation or minimized then return end

    busyAnimation = true
    minimized = true

    fullPosition = Main.Position

    Animate(Main, {
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.new(
            fullPosition.X.Scale,
            fullPosition.X.Offset + 215,
            fullPosition.Y.Scale,
            fullPosition.Y.Offset + 195
        )
    }, 0.22).Completed:Wait()

    Main.Visible = false
    Floating.Visible = true
    Floating.Size = UDim2.fromOffset(0, 0)

    Animate(Floating, {
        Size = UDim2.fromOffset(55, 46)
    }, 0.22)

    busyAnimation = false
end

local function RestoreWindow()
    if busyAnimation or not minimized then return end

    busyAnimation = true
    minimized = false

    Floating.Visible = false
    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)

    Main.Position = UDim2.new(
        fullPosition.X.Scale,
        fullPosition.X.Offset + 215,
        fullPosition.Y.Scale,
        fullPosition.Y.Offset + 195
    )

    Animate(Main, {
        Size = fullSize,
        Position = fullPosition
    }, 0.25).Completed:Wait()

    busyAnimation = false
end

Minimize.MouseButton1Click:Connect(MinimizeWindow)
Floating.MouseButton1Click:Connect(RestoreWindow)

Close.MouseButton1Click:Connect(function()
    if busyAnimation then return end

    busyAnimation = true

    Animate(Main, {
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1
    }, 0.2).Completed:Wait()

    GUI:Destroy()
end)

--// DRAG SYSTEM: MAIN WINDOW
local function MakeDraggable(handle, object)
    local dragging = false
    local dragStart
    local startPosition
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == activeInput then
            local delta = input.Position - dragStart

            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

MakeDraggable(Header, Main)
MakeDraggable(Floating, Floating)

--// PLAYER EVENTS
Players.PlayerAdded:Connect(function()
    task.delay(0.5, PerformScan)
end)

Players.PlayerRemoving:Connect(function()
    task.defer(PerformScan)
end)

--// AUTO SCAN LOOP
task.spawn(function()
    while GUI.Parent do
        task.wait(SCAN_INTERVAL)

        if autoEnabled then
            PerformScan()
        end
    end
end)

--// STARTUP ANIMATION
Main.Size = UDim2.fromOffset(0, 0)

Animate(Main, {
    Size = fullSize
}, 0.3)

PerformScan()