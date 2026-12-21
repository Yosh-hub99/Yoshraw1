# Yoshraw1

-- YOSH HUB V3
-- Studio-only fishing simulator controller

-- GAME DETECTION
local targetPlaceId = 95488679337461

if game.PlaceId ~= targetPlaceId then
    warn("Game tidak didukung!")
    return
end

print("Game cocok!")

-- SERVICES
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- WOODEN ROD DETECTION
local function checkRod()
    local character = player.Character
    if not character then return end

    local rod = character:FindFirstChild("Wooden Rod")

    if rod and rod:IsA("Tool") then
        print("Wooden Rod detected!")
        return true
    end

    print("Waiting for Wooden Rod...")
    return false
end

player.CharacterAdded:Connect(function()
    task.wait(1)
    checkRod()
end)

if player.Character then
    checkRod()
end

-- SETTINGS
local Settings = {
    Cast = true,
    Red = true,
    Swipe = true,
    Tap = true,
    Repeat = true
}

local State = "WAITING"
local FishProgress = 0
local RequiredProgress = 10

-- EVENTS
local events = Instance.new("Folder")
events.Name = "YOSH_HUB_Events"
events.Parent = playerGui

local function createEvent(name)
    local event = Instance.new("BindableEvent")
    event.Name = name
    event.Parent = events
    return event
end

local CastEvent = createEvent("CastMarker")
local RedEvent = createEvent("RedMarker")
local SwipeEvent = createEvent("SwipePrompt")
local TapEvent = createEvent("TapPrompt")
local StageEvent = createEvent("StageChanged")

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "YOSH_HUB"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(920, 356)
main.Position = UDim2.new(0.5, -460, 0.5, -178)
main.BackgroundColor3 = Color3.fromRGB(17, 20, 26)
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 18)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(55, 55, 65)
outline.Parent = main

-- SIDEBAR
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 312, 1, -30)
sidebar.BackgroundColor3 = Color3.fromRGB(11, 15, 17)
sidebar.BorderSizePixel = 0
sidebar.Parent = main
corner(sidebar, 18)

local function label(parent, text, x, y, w, h, size, color, bold)
    local obj = Instance.new("TextLabel")
    obj.Position = UDim2.fromOffset(x, y)
    obj.Size = UDim2.fromOffset(w, h)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = color or Color3.fromRGB(235, 237, 242)
    obj.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    obj.TextSize = size
    obj.TextXAlignment = Enum.TextXAlignment.Left
    obj.Parent = parent
    return obj
end

label(sidebar, "YOSH HUB", 15, 10, 270, 45, 21, nil, true)

local divider = Instance.new("Frame")
divider.Position = UDim2.fromOffset(15, 72)
divider.Size = UDim2.fromOffset(282, 1)
divider.BackgroundColor3 = Color3.fromRGB(55, 58, 65)
divider.BorderSizePixel = 0
divider.Parent = sidebar

-- MENU
local menuNames = {
    "⌂ Main",
    "⦿ Auto Fishing",
    "⚙ Settings",
    "ⓘ About"
}

for i, name in ipairs(menuNames) do
    local selected = i == 2

    local item = Instance.new("TextButton")
    item.Position = UDim2.fromOffset(15, 98 + (i - 1) * 53)
    item.Size = UDim2.fromOffset(282, 38)
    item.BackgroundColor3 = selected
        and Color3.fromRGB(55, 48, 75)
        or Color3.fromRGB(11, 15, 17)
    item.Text = name
    item.TextColor3 = selected
        and Color3.fromRGB(255, 255, 255)
        or Color3.fromRGB(160, 165, 175)
    item.TextSize = 13
    item.Font = selected and Enum.Font.GothamBold or Enum.Font.Gotham
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = sidebar
    corner(item, 9)
end

-- CONTENT
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(312, 0)
content.Size = UDim2.new(1, -312, 1, -30)
content.BackgroundColor3 = Color3.fromRGB(17, 20, 26)
content.BorderSizePixel = 0
content.Parent = main

label(content, "Auto Fishing", 15, 10, 500, 45, 21, nil, true)

local line = Instance.new("Frame")
line.Position = UDim2.fromOffset(15, 72)
line.Size = UDim2.new(1, -30, 0, 1)
line.BackgroundColor3 = Color3.fromRGB(55, 58, 65)
line.BorderSizePixel = 0
line.Parent = content

label(content, "Fishing Controls", 15, 92, 400, 30, 17, nil, true)

-- STATUS
local status = label(
    content,
    "Status: WAITING",
    15, 305, 450, 20, 11,
    Color3.fromRGB(150, 155, 165)
)

local function setStatus(text)
    status.Text = "Status: " .. text
    print("[YOSH HUB] " .. text)
end

-- TOGGLES
local function createToggle(name, y, setting)
    label(content, name, 15, y, 400, 30, 13)

    local button = Instance.new("TextButton")
    button.Position = UDim2.new(1, -53, 0, y + 2)
    button.Size = UDim2.fromOffset(38, 24)
    button.BackgroundColor3 = Color3.fromRGB(15, 55, 35)
    button.Text = "ON"
    button.TextColor3 = Color3.fromRGB(0, 210, 100)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Parent = content
    corner(button, 20)

    button.MouseButton1Click:Connect(function()
        Settings[setting] = not Settings[setting]

        button.Text = Settings[setting] and "ON" or "OFF"
        button.BackgroundColor3 = Settings[setting]
            and Color3.fromRGB(15, 55, 35)
            or Color3.fromRGB(65, 25, 25)

        button.TextColor3 = Settings[setting]
            and Color3.fromRGB(0, 210, 100)
            or Color3.fromRGB(255, 100, 100)
    end)
end

createToggle("Auto Cast", 143, "Cast")
createToggle("Auto Detect Swipe", 188, "Swipe")
createToggle("Auto Detect Tap", 233, "Tap")
createToggle("Auto Repeat Fishing", 278, "Repeat")

-- STAGE CONTROL
StageEvent.Event:Connect(function(stage)
    State = stage
    setStatus(stage)
end)

-- GREEN CAST DETECTION
CastEvent.Event:Connect(function(marker, greenStart, greenEnd)
    if not Settings.Cast or State ~= "CAST" then
        return
    end

    local center = (greenStart + greenEnd) / 2

    if math.abs(marker - center) <= 0.01 then
        setStatus("Green center detected")
    end
end)

-- RED ZONE DETECTION
RedEvent.Event:Connect(function(marker, redStart, redEnd)
    if not Settings.Red or State ~= "RED" then
        return
    end

    local center = (redStart + redEnd) / 2

    if math.abs(marker - center) <= 0.01 then
        setStatus("Red center detected")
    end
end)

-- SWIPE DETECTION
SwipeEvent.Event:Connect(function(direction)
    if not Settings.Swipe or State ~= "SWIPE" then
        return
    end

    if direction == "LEFT" or direction == "RIGHT" then
        setStatus("Swipe detected: " .. direction)
    end
end)

-- TAP DETECTION
TapEvent.Event:Connect(function()
    if not Settings.Tap or State ~= "TAP" then
        return
    end

    FishProgress += 1

    setStatus("Tap: " .. FishProgress .. "/" .. RequiredProgress)

    if FishProgress >= RequiredProgress then
        State = "DONE"
        setStatus("Fish completed!")

        if Settings.Repeat then
            FishProgress = 0
            State = "WAITING"
            setStatus("Ready for next fishing cycle")
        end
    end
end)

label(main, "YOSH HUB", 0, 327, 920, 20, 10,
    Color3.fromRGB(135, 138, 145), false).TextXAlignment =
    Enum.TextXAlignment.Center

print("YOSH HUB V3 loaded!")
