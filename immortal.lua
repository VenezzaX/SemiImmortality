local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local godModeActive = false
local connections = {}

-- [[ UI CONSTRUCTION ]] --
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VsploitGui"
screenGui.ResetOnSpawn = false

-- Attempt to hide UI in CoreGui (protects from client-side anti-cheats)
local success = pcall(function() screenGui.Parent = CoreGui end)
if not success then screenGui.Parent = Player:WaitForChild("PlayerGui") end

-- Modern UI Styling Variables
local bgColor = Color3.fromRGB(20, 20, 20)
local accentYellow = Color3.fromRGB(255, 255, 0)
local textColor = Color3.fromRGB(255, 255, 255)

-- Toggle UI Button
local uiToggleButton = Instance.new("TextButton")
uiToggleButton.Size = UDim2.new(0, 120, 0, 40)
uiToggleButton.Position = UDim2.new(0, 15, 0, 15)
uiToggleButton.BackgroundColor3 = bgColor
uiToggleButton.TextColor3 = accentYellow
uiToggleButton.Font = Enum.Font.GothamBold
uiToggleButton.TextSize = 16
uiToggleButton.Text = "Toggle Menu"
uiToggleButton.Parent = screenGui
Instance.new("UICorner", uiToggleButton).CornerRadius = UDim.new(0, 8)

-- Main UI Frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 200)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
mainFrame.BackgroundColor3 = bgColor
mainFrame.Visible = false
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = accentYellow
uiStroke.Thickness = 2

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0.3, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = accentYellow
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 24
titleLabel.Text = "HeavenlyReminiscence"
titleLabel.Parent = mainFrame

-- GodMode Button
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.8, 0, 0.3, 0)
toggleButton.Position = UDim2.new(0.1, 0, 0.4, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
toggleButton.TextColor3 = textColor
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 20
toggleButton.Text = "GodMode: OFF"
toggleButton.Parent = mainFrame
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 6)

-- Footer
local footerLabel = Instance.new("TextLabel")
footerLabel.Size = UDim2.new(1, 0, 0.2, 0)
footerLabel.Position = UDim2.new(0, 0, 0.8, 0)
footerLabel.BackgroundTransparency = 1
footerLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
footerLabel.Font = Enum.Font.Gotham
footerLabel.TextSize = 12
footerLabel.Text = "vSploit Optimized"
footerLabel.Parent = mainFrame

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://1837635154"
sound.Volume = 0.5
sound.Parent = toggleButton

-- [[ DRAGGING LOGIC ]] --
local dragging, dragInput, dragStart, startPos

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- [[ GOD MODE LOGIC ]] --
local function clearConnections()
    for _, conn in ipairs(connections) do
        if conn.Connected then conn:Disconnect() end
    end
    table.clear(connections)
end

local function applyGodModeToCharacter(character)
    if not character then return end
    
    local humanoid = character:WaitForChild("Humanoid", 3)
    if humanoid then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        
        -- Efficient Heartbeat loop (No 100x nested iteration)
        local hb = RunService.Heartbeat:Connect(function()
            if humanoid and humanoid.Parent and humanoid.Health > 0 then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
        table.insert(connections, hb)
    end

    -- Optional: Attempt to modify GC tables for custom health frameworks
    task.spawn(function()
        if getgc then
            for _, v in pairs(getgc(true)) do
                if type(v) == "table" and rawget(v, "Health") then
                    pcall(function()
                        rawset(v, "Health", math.huge)
                        rawset(v, "MaxHealth", math.huge)
                    end)
                end
            end
        end
    end)
end

local function toggleGodMode()
    if godModeActive then
        applyGodModeToCharacter(Player.Character)
    else
        clearConnections()
        if Player.Character then
            local humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            end
        end
    end
end

-- Persist across respawns
Player.CharacterAdded:Connect(function(character)
    if godModeActive then
        clearConnections() -- Prevent memory leaks from old characters
        task.wait(0.5) -- Give game time to build character
        applyGodModeToCharacter(character)
    end
end)

-- [[ UI BINDINGS ]] --
toggleButton.MouseButton1Click:Connect(function()
    godModeActive = not godModeActive
    sound:Play()
    
    if godModeActive then
        toggleButton.Text = "GodMode: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0) -- Green
    else
        toggleButton.Text = "GodMode: OFF"
        toggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Dark Grey
    end
    
    toggleGodMode()
end)

uiToggleButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)
