--[[
NEXUS HUB
Blox Fruits companion UI shell
This file contains presentation/navigation only. It does not automate gameplay,
modify combat, teleport players, bypass Roblox protections, or exploit game systems.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then
    warn("[NEXUS HUB] LocalPlayer is unavailable.")
    return
end

local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("NEXUS_HUB")
if old then old:Destroy() end

local PURPLE = Color3.fromRGB(153, 85, 255)
local BG = Color3.fromRGB(13, 12, 19)
local PANEL = Color3.fromRGB(22, 19, 32)
local PANEL2 = Color3.fromRGB(30, 25, 43)
local TEXT = Color3.fromRGB(242, 237, 255)
local MUTED = Color3.fromRGB(159, 148, 180)
local STROKE = Color3.fromRGB(76, 52, 111)

local gui = Instance.new("ScreenGui")
gui.Name = "NEXUS_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function outline(parent, color, thickness, transparency)
    make("UIStroke", {
        Color = color or STROKE,
        Thickness = thickness or 1,
        Transparency = transparency or 0.15
    }, parent)
end

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(690, 440),
    Position = UDim2.new(0.5, -345, 0.5, -220),
    BackgroundColor3 = BG,
    BorderSizePixel = 0
}, gui)
corner(main, 14)
outline(main, STROKE, 1.2)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)
corner(top, 14)

make("Frame", {
    Position = UDim2.new(0, 0, 1, -14),
    Size = UDim2.new(1, 0, 0, 14),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, top)

local logo = make("TextLabel", {
    Position = UDim2.fromOffset(20, 8),
    Size = UDim2.fromOffset(190, 25),
    BackgroundTransparency = 1,
    Text = "NEXUS HUB",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBlack,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

make("TextLabel", {
    Position = UDim2.fromOffset(21, 33),
    Size = UDim2.fromOffset(240, 16),
    BackgroundTransparency = 1,
    Text = "BLOX FRUITS  •  COMMUNITY UI",
    TextColor3 = MUTED,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local close = make("TextButton", {
    Position = UDim2.new(1, -43, 0, 13),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = Color3.fromRGB(65, 35, 83),
    Text = "×",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = true
}, top)
corner(close, 8)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local minimize = make("TextButton", {
    Position = UDim2.new(1, -79, 0, 13),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = PANEL2,
    Text = "—",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBold,
    TextSize = 17
}, top)
corner(minimize, 8)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(14, 72),
    Size = UDim2.fromOffset(155, 352),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)
corner(sidebar, 11)

local content = make("Frame", {
    Position = UDim2.fromOffset(181, 72),
    Size = UDim2.new(1, -195, 1, -86),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)
corner(content, 11)

local pageTitle = make("TextLabel", {
    Position = UDim2.fromOffset(18, 14),
    Size = UDim2.new(1, -36, 0, 28),
    BackgroundTransparency = 1,
    Text = "WELCOME",
    TextColor3 = TEXT,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local pageSubtitle = make("TextLabel", {
    Position = UDim2.fromOffset(18, 43),
    Size = UDim2.new(1, -36, 0, 24),
    BackgroundTransparency = 1,
    Text = "A clean interface shell for your Blox Fruits setup.",
    TextColor3 = MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local body = make("Frame", {
    Position = UDim2.fromOffset(18, 80),
    Size = UDim2.new(1, -36, 1, -96),
    BackgroundTransparency = 1
}, content)

local pages = {
    Welcome = {
        "NEXUS HUB is ready.",
        "This release contains the visual interface and navigation.",
        "Gameplay automation and exploit functions are intentionally not included.",
        "Use the sidebar to explore the hub sections."
    },
    Farm = {"FARM", "Auto Farm / Auto Quest / Level Farm / Mastery Farm", "UI placeholder — no gameplay automation is attached."},
    Combat = {"COMBAT", "Auto Skills / Aim Assist / Fast Attack", "UI placeholder — no combat manipulation is attached."},
    ["Sea Events"] = {"SEA EVENTS", "Sea event information and quick-access layout.", "UI placeholder — no automated event farming is attached."},
    Teleport = {"TELEPORT", "Island / NPC / Boss destination layout.", "UI placeholder — no forced teleport is attached."},
    Stats = {"STATS", "Character stat overview layout.", "UI placeholder — no automatic stat allocation is attached."},
    Fruits = {"FRUITS", "Fruit information and inventory layout.", "UI placeholder — no fruit sniping or remote actions are attached."},
    Player = {"PLAYER", "WalkSpeed / JumpPower / movement settings layout.", "UI placeholder — no movement modifications are attached."},
    Misc = {"MISC", "Rejoin / Server Hop / FPS display layout.", "UI placeholder — no server manipulation is attached."}
}

local function clearBody()
    for _, child in ipairs(body:GetChildren()) do child:Destroy() end
end

local function showPage(name)
    local data = pages[name] or pages.Welcome
    pageTitle.Text = string.upper(name)
    pageSubtitle.Text = name == "Welcome" and "A clean interface shell for your Blox Fruits setup." or "NEXUS HUB  •  " .. string.upper(name)
    clearBody()

    for i, line in ipairs(data) do
        local card = make("Frame", {
            Position = UDim2.fromOffset(0, (i - 1) * 55),
            Size = UDim2.new(1, 0, 0, 44),
            BackgroundColor3 = PANEL2,
            BorderSizePixel = 0
        }, body)
        corner(card, 8)
        make("Frame", {
            Size = UDim2.fromOffset(3, 22),
            Position = UDim2.fromOffset(0, 11),
            BackgroundColor3 = PURPLE,
            BorderSizePixel = 0
        }, card)
        make("TextLabel", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -24, 1, 0),
            BackgroundTransparency = 1,
            Text = line,
            TextColor3 = i == 1 and TEXT or MUTED,
            Font = i == 1 and Enum.Font.GothamBold or Enum.Font.Gotham,
            TextSize = i == 1 and 12 or 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true
        }, card)
    end
end

local tabs = {"Welcome", "Farm", "Combat", "Sea Events", "Teleport", "Stats", "Fruits", "Player", "Misc"}
for i, name in ipairs(tabs) do
    local button = make("TextButton", {
        Position = UDim2.fromOffset(9, 10 + (i - 1) * 37),
        Size = UDim2.new(1, -18, 0, 30),
        BackgroundColor3 = name == "Welcome" and Color3.fromRGB(66, 39, 91) or PANEL,
        Text = "   " .. name,
        TextColor3 = name == "Welcome" and TEXT or MUTED,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, sidebar)
    corner(button, 7)
    button.MouseButton1Click:Connect(function()
        for _, item in ipairs(sidebar:GetChildren()) do
            if item:IsA("TextButton") then
                item.BackgroundColor3 = PANEL
                item.TextColor3 = MUTED
            end
        end
        button.BackgroundColor3 = Color3.fromRGB(66, 39, 91)
        button.TextColor3 = TEXT
        showPage(name)
    end)
end

local footer = make("TextLabel", {
    Position = UDim2.new(0, 10, 1, -28),
    Size = UDim2.new(1, -20, 0, 18),
    BackgroundTransparency = 1,
    Text = "NEXUS  •  UI BUILD 1.0",
    TextColor3 = MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Center
}, sidebar)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    sidebar.Visible = not minimized
    content.Visible = not minimized
    main:TweenSize(
        minimized and UDim2.fromOffset(690, 58) or UDim2.fromOffset(690, 440),
        Enum.EasingDirection.Out,
        Enum.EasingStyle.Quad,
        0.18,
        true
    )
    minimize.Text = minimized and "+" or "—"
end)

-- Drag window from the title bar.
local dragging = false
local dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

showPage("Welcome")
print("[NEXUS HUB] UI loaded. Presentation-only build.")
