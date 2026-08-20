-- // Breno Key Hub - Car Dealership Tycoon
-- // Auto Race + Seleção de Corrida + Max Laps

getgenv().BrenoKey = {
    AutoRace = false,
    MaxLaps = true,
    AntiAFK = true,
    SelectedRace = "Race" -- padrão
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    if getgenv().BrenoKey.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

-- ========================
-- FUNÇÕES DO FARM
-- ========================
local function getPlayerCar()
    local cars = workspace:FindFirstChild("Cars")
    if not cars then return nil end
    for _, v in pairs(cars:GetDescendants()) do
        if v.Name == "Owner" and v:IsA("StringValue") and v.Value == LocalPlayer.Name then
            return v.Parent.Parent
        end
    end
    return nil
end

local function tpCar(position)
    local car = getPlayerCar()
    if not car then return end
    for _, part in pairs(car:GetDescendants()) do
        if part:IsA("BasePart") then
            TweenService:Create(
                part,
                TweenInfo.new(0.32, Enum.EasingStyle.Linear),
                {CFrame = CFrame.new(position)}
            ):Play()
        end
    end
end

local function voteMaxLaps()
    pcall(function()
        local vote = workspace:FindFirstChild("Races")
            and workspace.Races:FindFirstChild("Race")
            and workspace.Races.Race:FindFirstChild("Script")
            and workspace.Races.Race.Script:FindFirstChild("Vote")
        if vote then
            vote:FireServer("10", "Vote")
            task.wait(0.08)
            vote:FireServer("5", "Vote")
            task.wait(0.08)
            vote:FireServer("6", "Vote")
        end
    end)
end

local function startRaceLobby()
    pcall(function()
        local handler = workspace:FindFirstChild("Races") and workspace.Races:FindFirstChild("RaceHandler")
        if handler and handler:FindFirstChild("StartLobby") then
            handler.StartLobby:FireServer(getgenv().BrenoKey.SelectedRace)
        end
    end)
end

local function doRace()
    pcall(function()
        local race = workspace:FindFirstChild("Races") and workspace.Races:FindFirstChild("Race")
        if not race then return end

        local checkpoints = race:FindFirstChild("Checkpoints")
        local goal = race:FindFirstChild("GoalCheckpoint")
        local scriptFolder = race:FindFirstChild("Script")
        if not checkpoints or not scriptFolder then return end

        if scriptFolder:FindFirstChild("RaceProgress") and scriptFolder.RaceProgress.Value == true then
            if goal and goal:FindFirstChild("IsActive") and goal.IsActive.Value == true then
                local goalPart = goal:FindFirstChild("GoalCheckpoint") or goal:FindFirstChildWhichIsA("BasePart")
                if goalPart then
                    tpCar(goalPart.Position + Vector3.new(0, 3, 0))
                end
                return
            end

            for _, cp in pairs(checkpoints:GetDescendants()) do
                if cp.Name == "IsActive" and cp.Value == true then
                    local checkpointPart = cp.Parent:FindFirstChild("Checkpoint") or cp.Parent:FindFirstChildWhichIsA("BasePart")
                    if checkpointPart then
                        tpCar(checkpointPart.Position + Vector3.new(0, 3, 0))
                    end
                    break
                end
            end
        end
    end)
end

-- Loop do Auto Race
task.spawn(function()
    while true do
        if getgenv().BrenoKey.AutoRace then
            pcall(function()
                if getPlayerCar() then
                    startRaceLobby()
                    task.wait(0.9)
                    if getgenv().BrenoKey.MaxLaps then
                        voteMaxLaps()
                    end
                    doRace()
                end
            end)
        end
        task.wait(0.55)
    end
end)

-- ========================
-- GUI - BRENO KEY
-- ========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrenoKeyHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 300, 0, 340)
Main.Position = UDim2.new(0.5, -150, 0.5, -170)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(0, 170, 255)
Stroke.Thickness = 1.6

-- Título
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
Title.BorderSizePixel = 0
Title.Text = "Breno Key"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

-- Botão Fechar
local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 32, 0, 32)
Close.Position = UDim2.new(1, -38, 0, 4)
Close.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
Close.Text = "X"
Close.TextColor3 = Color3.fromRGB(255, 80, 80)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 16
Close.Parent = Main
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

Close.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Função criar toggle
local function createToggle(name, y, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -24, 0, 36)
    frame.Position = UDim2.new(0, 12, 0, y)
    frame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    frame.BorderSizePixel = 0
    frame.Parent = Main
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -70, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 54, 0, 26)
    btn.Position = UDim2.new(1, -62, 0.5, -13)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 100) or Color3.fromRGB(60, 60, 70)
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = frame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and Color3.fromRGB(0, 170, 100) or Color3.fromRGB(60, 60, 70)
        callback(state)
    end)
end

-- Toggle principal: Farmar Corrida
createToggle("Farmar Corrida", 52, false, function(v)
    getgenv().BrenoKey.AutoRace = v
end)

createToggle("Máximo de Voltas", 96, true, function(v)
    getgenv().BrenoKey.MaxLaps = v
end)

createToggle("Anti-AFK", 140, true, function(v)
    getgenv().BrenoKey.AntiAFK = v
end)

-- ========================
-- SELEÇÃO DE CORRIDA
-- ========================
local RaceLabel = Instance.new("TextLabel")
RaceLabel.Size = UDim2.new(1, -24, 0, 22)
RaceLabel.Position = UDim2.new(0, 12, 0, 188)
RaceLabel.BackgroundTransparency = 1
RaceLabel.Text = "Selecionar Corrida:"
RaceLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
RaceLabel.Font = Enum.Font.GothamBold
RaceLabel.TextSize = 14
RaceLabel.TextXAlignment = Enum.TextXAlignment.Left
RaceLabel.Parent = Main

local races = {
    {Name = "Circuit", Value = "Race"},
    {Name = "Oval", Value = "Oval"},
    {Name = "Rally", Value = "Rally"},
    {Name = "Highway", Value = "Highway"},
    {Name = "Mountain", Value = "Mountain"},
    {Name = "Street", Value = "Street"}
}

local selectedButton = nil

local function createRaceButton(text, value, x, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 86, 0, 30)
    btn.Position = UDim2.new(0, x, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = Main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        if selectedButton then
            selectedButton.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
            selectedButton.TextColor3 = Color3.fromRGB(220, 220, 220)
        end
        selectedButton = btn
        btn.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        getgenv().BrenoKey.SelectedRace = value
    end)

    -- Seleciona Circuit por padrão
    if value == "Race" then
        selectedButton = btn
        btn.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
end

-- Linha 1
createRaceButton("Circuit", "Race", 12, 218)
createRaceButton("Oval", "Oval", 106, 218)
createRaceButton("Rally", "Rally", 200, 218)

-- Linha 2
createRaceButton("Highway", "Highway", 12, 256)
createRaceButton("Mountain", "Mountain", 106, 256)
createRaceButton("Street", "Street", 200, 256)

-- Status
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -24, 0, 22)
Status.Position = UDim2.new(0, 12, 1, -28)
Status.BackgroundTransparency = 1
Status.Text = "Status: Pronto"
Status.TextColor3 = Color3.fromRGB(0, 200, 120)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Parent = Main

task.spawn(function()
    while ScreenGui.Parent do
        if getgenv().BrenoKey.AutoRace then
            Status.Text = "Status: Farmando → " .. getgenv().BrenoKey.SelectedRace
            Status.TextColor3 = Color3.fromRGB(0, 200, 255)
        else
            Status.Text = "Status: Pronto"
            Status.TextColor3 = Color3.fromRGB(0, 200, 120)
        end
        task.wait(0.4)
    end
end)

print("✅ Breno Key Hub carregado!")
print("→ Selecione a corrida e ative 'Farmar Corrida'")
