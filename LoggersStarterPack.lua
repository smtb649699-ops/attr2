--[[
    PLATINUM LOGGER
    OPEN SOURCE // FREE
    MADE BY LOWKW1SE
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

--==================================================
-- GUI PARENT
--==================================================

local GUIParent

if typeof(gethui) == "function" then
    local success, result = pcall(gethui)
    if success then
        GUIParent = result
    end
end

GUIParent = GUIParent or LocalPlayer:WaitForChild("PlayerGui")

local oldGui = GUIParent:FindFirstChild("PlatinumLoggerSuite")
if oldGui then
    oldGui:Destroy()
end

--==================================================
-- LOGGER STATE
--==================================================

local loggerNames = {
    "Animation",
    "Particle",
    "Sound",
    "Attribute",
    "Effect State",
    "Remote"
}

local enabled = {}
local connections = {}
local seen = {}

for _, name in ipairs(loggerNames) do
    enabled[name] = false
    connections[name] = {}
    seen[name] = setmetatable({}, {__mode = "k"})
end

local counts = {
    Animation = 0,
    Particle = 0,
    Sound = 0,
    Attribute = 0,
    ["Effect State"] = 0,
    Remote = 0
}

local function addConnection(name, connection)
    if enabled[name] then
        table.insert(connections[name], connection)
    else
        connection:Disconnect()
    end
end

local function alreadySeen(name, obj)
    if seen[name][obj] then
        return true
    end

    seen[name][obj] = true
    return false
end

local function disconnectLogger(name)
    enabled[name] = false

    for _, connection in ipairs(connections[name]) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    table.clear(connections[name])
    print("[PLATINUM] " .. name .. " Logger OFF")
end

local function getRig(obj)
    local current = obj

    while current and current ~= Workspace do
        if current:IsA("Model") then
            if current:FindFirstChildOfClass("Humanoid")
                or current:FindFirstChildOfClass("AnimationController") then
                return current
            end
        end

        current = current.Parent
    end

    return nil
end

local function getPath(obj)
    local path = {}
    local current = obj

    while current and current ~= game do
        table.insert(path, 1, current.Name)
        current = current.Parent
    end

    return table.concat(path, ".")
end

local function header(name, event)
    print("--------------------------------")
    print("[" .. name .. " LOGGER]", event)
end

--==================================================
-- ANIMATION LOGGER
--==================================================

local function watchAnimator(animator)
    local name = "Animation"

    if not enabled[name] or not animator:IsA("Animator") then
        return
    end

    if alreadySeen(name, animator) then
        return
    end

    addConnection(name, animator.AnimationPlayed:Connect(function(track)
        if not enabled[name] then return end

        local animation = track.Animation
        if not animation then return end

        counts[name] += 1

        header(name, "ANIMATION DETECTED")
        print("Name:", animation.Name)
        print("AnimationId:", animation.AnimationId)
        print("Length:", track.Length)
        print("Priority:", track.Priority.Name)
        print("Count:", counts[name])
        print("--------------------------------")
    end))
end

local function startAnimation()
    local name = "Animation"

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Animator") then
            watchAnimator(obj)
        end
    end

    addConnection(name, Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("Animator") then
            task.defer(function()
                watchAnimator(obj)
            end)
        end
    end))

    print("[ANIMATION LOGGER] Monitoring animators")
end

--==================================================
-- PARTICLE LOGGER
--==================================================

local function watchParticle(obj, isNew)
    local name = "Particle"

    if not enabled[name] then return end
    if not (obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")) then
        return
    end

    if not getRig(obj) then return end
    if alreadySeen(name, obj) then return end

    counts[name] += 1

    header(name, isNew and "NEW EFFECT" or "BASELINE")
    print("Name:", obj.Name)
    print("Class:", obj.ClassName)
    print("Rig:", getRig(obj).Name)
    print("Location:", getPath(obj))

    if obj:IsA("ParticleEmitter") then
        print("Texture:", obj.Texture)
        print("Enabled:", obj.Enabled)
        print("Rate:", obj.Rate)

        addConnection(name, obj:GetPropertyChangedSignal("Enabled"):Connect(function()
            if enabled[name] then
                print("[PARTICLE CHANGE]", obj.Name, "Enabled:", obj.Enabled)
            end
        end))

        addConnection(name, obj:GetPropertyChangedSignal("Texture"):Connect(function()
            if enabled[name] then
                print("[PARTICLE CHANGE]", obj.Name, "Texture:", obj.Texture)
            end
        end))

    else
        print("Texture:", obj.Texture)
        print("Enabled:", obj.Enabled)

        addConnection(name, obj:GetPropertyChangedSignal("Enabled"):Connect(function()
            if enabled[name] then
                print("[PARTICLE CHANGE]", obj.Name, "Enabled:", obj.Enabled)
            end
        end))
    end

    print("--------------------------------")
end

local function startParticle()
    local name = "Particle"

    for _, obj in ipairs(Workspace:GetDescendants()) do
        watchParticle(obj, false)
    end

    addConnection(name, Workspace.DescendantAdded:Connect(function(obj)
        task.defer(function()
            watchParticle(obj, true)
        end)
    end))

    print("[PARTICLE LOGGER] Monitoring effects")
end

--==================================================
-- SOUND LOGGER
--==================================================

local function watchSound(obj, isNew)
    local name = "Sound"

    if not enabled[name] or not obj:IsA("Sound") then
        return
    end

    if alreadySeen(name, obj) then return end

    counts[name] += 1

    local function printSound(event)
        if not enabled[name] then return end

        header(name, event)
        print("Name:", obj.Name)
        print("SoundId:", obj.SoundId)
        print("Location:", getPath(obj))
        print("Rig:", getRig(obj) and getRig(obj).Name or "World")
        print("Volume:", obj.Volume)
        print("PlaybackSpeed:", obj.PlaybackSpeed)
        print("--------------------------------")
    end

    printSound(isNew and "NEW SOUND" or "BASELINE")

    addConnection(name, obj.Played:Connect(function()
        printSound("PLAYING")
    end))
end

local function startSound()
    local name = "Sound"

    for _, obj in ipairs(Workspace:GetDescendants()) do
        watchSound(obj, false)
    end

    addConnection(name, Workspace.DescendantAdded:Connect(function(obj)
        task.defer(function()
            watchSound(obj, true)
        end)
    end))

    print("[SOUND LOGGER] Monitoring sounds")
end

--==================================================
-- ATTRIBUTE LOGGER
--==================================================

local function watchAttributes(obj)
    local name = "Attribute"

    if not enabled[name] or not getRig(obj) then
        return
    end

    if alreadySeen(name, obj) then return end

    local attributes = obj:GetAttributes()

    for attributeName, value in pairs(attributes) do
        counts[name] += 1

        header(name, "BASELINE ATTRIBUTE")
        print("Object:", obj.Name)
        print("Attribute:", attributeName)
        print("Value:", value)
        print("Location:", getPath(obj))
        print("--------------------------------")
    end

    addConnection(name, obj.AttributeChanged:Connect(function(attributeName)
        if not enabled[name] then return end

        counts[name] += 1

        header(name, "ATTRIBUTE CHANGED")
        print("Object:", obj.Name)
        print("Attribute:", attributeName)
        print("New Value:", obj:GetAttribute(attributeName))
        print("Location:", getPath(obj))
        print("--------------------------------")
    end))
end

local function scanRigAttributes(root)
    if not enabled["Attribute"] then return end

    if root:IsA("Model") then
        for _, obj in ipairs(root:GetDescendants()) do
            watchAttributes(obj)
        end
    end

    watchAttributes(root)
end

local function startAttribute()
    local name = "Attribute"

    for _, obj in ipairs(Workspace:GetDescendants()) do
        watchAttributes(obj)
    end

    addConnection(name, Workspace.DescendantAdded:Connect(function(obj)
        task.defer(function()
            if not enabled[name] then return end

            if obj:IsA("Model") then
                scanRigAttributes(obj)
            else
                watchAttributes(obj)
            end
        end)
    end))

    print("[ATTRIBUTE LOGGER] Monitoring attributes")
end

--==================================================
-- EFFECT STATE LOGGER
--==================================================

local effectClasses = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Highlight = true,
    Fire = true,
    Smoke = true,
    Sparkles = true,
    PointLight = true,
    SpotLight = true,
    SurfaceLight = true
}

local watchedProperties = {
    Enabled = true,
    Texture = true,
    Rate = true,
    Transparency = true,
    Size = true,
    Color = true,
    Brightness = true,
    Range = true,
    FillTransparency = true,
    OutlineTransparency = true,
    FillColor = true,
    OutlineColor = true,
    Lifetime = true,
    Heat = true,
    Rotation = true
}

local function watchEffect(obj, isNew)
    local name = "Effect State"

    if not enabled[name] or not effectClasses[obj.ClassName] then
        return
    end

    if alreadySeen(name, obj) then return end

    counts[name] += 1

    header(name, isNew and "NEW EFFECT" or "BASELINE")
    print("Name:", obj.Name)
    print("Class:", obj.ClassName)
    print("Location:", getPath(obj))

    for property in pairs(watchedProperties) do
        local success, value = pcall(function()
            return obj[property]
        end)

        if success and value ~= nil then
            print(property .. ":", tostring(value))
        end
    end

    addConnection(name, obj.Changed:Connect(function(property)
        if not enabled[name] or not watchedProperties[property] then
            return
        end

        local success, value = pcall(function()
            return obj[property]
        end)

        header(name, "PROPERTY CHANGED")
        print("Object:", obj.Name)
        print("Property:", property)
        print("New Value:", success and tostring(value) or "Unavailable")
        print("Location:", getPath(obj))
        print("--------------------------------")
    end))
end

local function startEffect()
    local name = "Effect State"

    for _, obj in ipairs(Workspace:GetDescendants()) do
        watchEffect(obj, false)
    end

    addConnection(name, Workspace.DescendantAdded:Connect(function(obj)
        task.defer(function()
            watchEffect(obj, true)
        end)
    end))

    print("[EFFECT STATE LOGGER] Monitoring visual effects")
end

--==================================================
-- REMOTE LOGGER
--==================================================

local function watchRemote(obj)
    local name = "Remote"

    if not enabled[name] then return end

    if not (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) then
        return
    end

    if alreadySeen(name, obj) then return end

    counts[name] += 1

    header(name, "REMOTE FOUND")
    print("Name:", obj.Name)
    print("Class:", obj.ClassName)
    print("Path:", getPath(obj))
    print("Count:", counts[name])
    print("--------------------------------")
end

local function startRemote()
    local name = "Remote"

    for _, obj in ipairs(game:GetDescendants()) do
        watchRemote(obj)
    end

    addConnection(name, game.DescendantAdded:Connect(function(obj)
        task.defer(function()
            watchRemote(obj)
        end)
    end))

    print("[REMOTE LOGGER] Monitoring remote instances")
end

--==================================================
-- LOGGER CONTROL
--==================================================

local startFunctions = {
    Animation = startAnimation,
    Particle = startParticle,
    Sound = startSound,
    Attribute = startAttribute,
    ["Effect State"] = startEffect,
    Remote = startRemote
}

local function startLogger(name)
    if enabled[name] then return end

    enabled[name] = true
    connections[name] = {}
    seen[name] = setmetatable({}, {__mode = "k"})
    counts[name] = 0

    print("================================")
    print("[PLATINUM] " .. name .. " Logger ON")
    print("================================")

    local success, err = pcall(startFunctions[name])

    if not success then
        warn("[PLATINUM] " .. name .. " failed:", err)
        disconnectLogger(name)
    end
end

local function toggleLogger(name)
    if enabled[name] then
        disconnectLogger(name)
    else
        startLogger(name)
    end
end

--==================================================
-- GUI HELPERS
--==================================================

local function create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local COLORS = {
    Background = Color3.fromRGB(12, 15, 22),
    Panel = Color3.fromRGB(19, 24, 34),
    PanelLight = Color3.fromRGB(25, 32, 44),
    Border = Color3.fromRGB(42, 54, 72),
    Blue = Color3.fromRGB(55, 145, 255),
    BlueDark = Color3.fromRGB(29, 83, 145),
    White = Color3.fromRGB(235, 240, 248),
    Muted = Color3.fromRGB(135, 148, 168),
    Green = Color3.fromRGB(54, 190, 125),
    Red = Color3.fromRGB(205, 75, 85)
}

local gui = create("ScreenGui", {
    Name = "PlatinumLoggerSuite",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999
}, GUIParent)

--==================================================
-- MAIN WINDOW
--==================================================

local main = create("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(360, 450),
    Position = UDim2.new(0.5, -180, 0.5, -225),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, main)

create("UIStroke", {
    Color = COLORS.Border,
    Thickness = 1.2
}, main)

-- HEADER

local topbar = create("Frame", {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 57),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, topbar)

local title = create("TextLabel", {
    Position = UDim2.fromOffset(14, 8),
    Size = UDim2.new(1, -90, 0, 23),
    BackgroundTransparency = 1,
    Text = "PLATINUM LOGGER SUITE",
    TextColor3 = COLORS.White,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left
}, topbar)

local subtitle = create("TextLabel", {
    Position = UDim2.fromOffset(14, 31),
    Size = UDim2.new(1, -90, 0, 16),
    BackgroundTransparency = 1,
    Text = "Advanced diagnostic tools",
    TextColor3 = COLORS.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, topbar)

local minimizeButton = create("TextButton", {
    Name = "Minimize",
    Position = UDim2.new(1, -43, 0, 12),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = COLORS.PanelLight,
    Text = "—",
    TextColor3 = COLORS.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    AutoButtonColor = false
}, topbar)

create("UICorner", {
    CornerRadius = UDim.new(0, 7)
}, minimizeButton)

--==================================================
-- LOGGER LIST
--==================================================

local scroll = create("ScrollingFrame", {
    Name = "LoggerList",
    Position = UDim2.fromOffset(10, 67),
    Size = UDim2.new(1, -20, 0, 316),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.Blue,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, main)

create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, scroll)

local toggleButtons = {}

local descriptions = {
    Animation = "Animation IDs and playback",
    Particle = "ParticleEmitters, Trails and Beams",
    Sound = "Sound names, IDs and playback",
    Attribute = "Character attributes and changes",
    ["Effect State"] = "Visual effect property changes",
    Remote = "Remote instance names and paths"
}

local function updateToggle(name)
    local button = toggleButtons[name]
    if not button then return end

    local active = enabled[name]

    button.Text = active and "ON" or "OFF"

    local targetColor = active and COLORS.BlueDark or COLORS.PanelLight

    TweenService:Create(
        button,
        TweenInfo.new(0.15),
        {BackgroundColor3 = targetColor}
    ):Play()
end

for index, name in ipairs(loggerNames) do
    local row = create("Frame", {
        Name = name .. "Row",
        Size = UDim2.new(1, -5, 0, 48),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        LayoutOrder = index
    }, scroll)

    create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, row)

    create("UIStroke", {
        Color = COLORS.Border,
        Thickness = 0.8
    }, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(11, 5),
        Size = UDim2.new(1, -95, 0, 19),
        BackgroundTransparency = 1,
        Text = name .. " Logger",
        TextColor3 = COLORS.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    create("TextLabel", {
        Position = UDim2.fromOffset(11, 25),
        Size = UDim2.new(1, -95, 0, 15),
        BackgroundTransparency = 1,
        Text = descriptions[name],
        TextColor3 = COLORS.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local button = create("TextButton", {
        Name = "Toggle",
        Position = UDim2.new(1, -61, 0.5, -13),
        Size = UDim2.fromOffset(50, 26),
        BackgroundColor3 = COLORS.PanelLight,
        Text = "OFF",
        TextColor3 = COLORS.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false
    }, row)

    create("UICorner", {
        CornerRadius = UDim.new(0, 7)
    }, button)

    toggleButtons[name] = button

    button.MouseButton1Click:Connect(function()
        toggleLogger(name)
        updateToggle(name)
    end)
end

--==================================================
-- FOOTER / F9 BUTTON
--==================================================

local consoleButton = create("TextButton", {
    Name = "OpenConsole",
    Position = UDim2.new(0, 10, 1, -48),
    Size = UDim2.new(1, -20, 0, 36),
    BackgroundColor3 = COLORS.BlueDark,
    Text = "OPEN DEVELOPER CONSOLE  [ F9 ]",
    TextColor3 = COLORS.White,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    AutoButtonColor = false
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, consoleButton)

consoleButton.MouseButton1Click:Connect(function()
    print("[PLATINUM] F9 requested")

    pcall(function()
        VirtualInputManager:SendKeyEvent(
            true,
            Enum.KeyCode.F9,
            false,
            game
        )

        task.wait(0.05)

        VirtualInputManager:SendKeyEvent(
            false,
            Enum.KeyCode.F9,
            false,
            game
        )
    end)
end)

--==================================================
-- FLOATING PL ICON
--==================================================

local floatingIcon = create("TextButton", {
    Name = "FloatingPL",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(1, -72, 1, -100),
    BackgroundColor3 = COLORS.Panel,
    Text = "PL",
    TextColor3 = COLORS.Blue,
    Font = Enum.Font.GothamBlack,
    TextSize = 17,
    Visible = false,
    AutoButtonColor = false
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, floatingIcon)

create("UIStroke", {
    Color = COLORS.Blue,
    Thickness = 1.5
}, floatingIcon)

--==================================================
-- DRAG SYSTEM
--==================================================

local function makeDraggable(handle, target, clickCallback)
    local dragging = false
    local dragStart
    local startPosition
    local moved = false

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            if delta.Magnitude > 4 then
                moved = true
            end

            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false

            if clickCallback and not moved then
                clickCallback()
            end
        end
    end)
end

-- Main window can be dragged by its header.
makeDraggable(topbar, main)

-- Floating icon can be dragged and clicked to restore.
makeDraggable(floatingIcon, floatingIcon, function()
    main.Visible = true
    floatingIcon.Visible = false
end)

--==================================================
-- MINIMIZE / RESTORE
--==================================================

minimizeButton.MouseButton1Click:Connect(function()
    main.Visible = false
    floatingIcon.Visible = true
end)

--==================================================
-- STARTUP
--==================================================

print("================================")
print("[PLATINUM LOGGER SUITE]")
print("GUI loaded successfully")
print("All loggers start OFF")
print("Drag the top header to move the window")
print("Minimize to the floating PL icon")
print("================================")
