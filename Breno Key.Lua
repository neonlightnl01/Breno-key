-- // Breno Key Hub - VERSÃO CORRIGIDA (Auto Farm estável)

getgenv().BrenoKey = {
    AutoRace = false,
    MaxLaps = true,
    SelectedRace = "Race",

    AutoFarm = false,
    FarmHeight = 700,
    BoostSpeed = 220,

    AntiAFK = true
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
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
-- FUNÇÕES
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

local function getMainPart(car)
    if not car then return nil end
    if car.PrimaryPart then return car.PrimaryPart end
    for _, v in pairs(car:GetDescendants()) do
        if v:IsA("VehicleSeat") then
            return v.Parent
        end
    end
    return car:FindFirstChildWhichIsA("BasePart")
end

local function tpCar(pos)
    local car = getPlayerCar()
    if not car then return end
    local main = getMainPart(car)
    if main then
        main.CFrame = CFrame.new(pos)
    end
end

-- ========================
-- RACE FARM (mantido)
-- ========================
local function voteMaxLaps()
    pcall(function()
        local vote = workspace:FindFirstChild("Races")
            and workspace.Races:FindFirstChild("Race")
            and workspace.Races.Race:FindFirstChild("Script")
            and workspace.Races.Race.Script:FindFirstChild("Vote")
        if vote then
            vote:FireServer("10", "Vote")
            task.wait(0.07)
            vote:FireServer("5", "Vote")
            task.wait(0.07)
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
                if goalPart then tpCar(goalPart.Position + Vector3.new(0, 3, 0)) end
                return
            end
            for _, cp in pairs(checkpoints:GetDescendants()) do
                if cp.Name == "IsActive" and cp.Value == true then
                    local checkpointPart = cp.Parent:FindFirstChild("Checkpoint") or cp.Parent:FindFirstChildWhichIsA("BasePart")
                    if checkpointPart then tpCar(checkpointPart.Position + Vector3.new(0, 3, 0)) end
                    break
                end
            end
        end
    end)
end

task.spawn(function()
    while true do
        if getgenv().BrenoKey.AutoRace then
            pcall(function()
                if getPlayerCar() then
                    startRaceLobby()
                    task.wait(0.85)
                    if getgenv().BrenoKey.MaxLaps then voteMaxLaps() end
                    doRace()
                end
            end)
        end
        task.wait(0.5)
    end
end)

-- ========================
-- AUTO FARM CORRIGIDO
-- ========================
local farmConn = nil
local lastTp = 0

local function startAutoFarm()
    if farmConn then return end

    farmConn = RunService.Heartbeat:Connect(function()
        if not getgenv().BrenoKey.AutoFarm then return end

        local car = getPlayerCar()
        if not car then return end

        local main = getMainPart(car)
        if not main then return end

        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        -- Sobe só de vez em quando (evita bug)
        if tick() - lastTp > 1.2 then
            lastTp = tick()
            local pos = main.Position
            main.CFrame = CFrame.new(pos.X, getgenv().BrenoKey.FarmHeight, pos.Z)
        end

        -- Acelera de forma mais limpa
        for _, part in pairs(car:GetDescendants()) do
            if part:IsA("VehicleSeat") then
                part.Throttle = 1
                part.Steer = 0
            end
        end

        -- Aplica velocidade só no main part
        main.AssemblyLinearVelocity = Vector3.new(
            main.AssemblyLinearVelocity.X * 0.1,
            0,
            -getgenv().BrenoKey.BoostSpeed
        )
    end)
end

local function stopAutoFarm()
    if farmConn then
        farmConn:Disconnect()
        farmConn = nil
    end
end

task.spawn(function()
    while true do
        if getgenv().BrenoKey.AutoFarm then
            startAutoFarm()
        else
            stopAutoFarm()
        end
        task.wait(0.4)
    end
end)

-- ========================
-- GUI
-- ========================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrenoKeyHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 310, 0, 380)
Main.Position = UDim2.new(0.5, -155, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(0, 170, 255)
Stroke.Thickness = 1.6

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
Title.Text = "Breno Key"
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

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
    stopAutoFarm()
    ScreenGui:Destroy()
end)

-- Abas
local TabRace = Instance.new("TextButton")
TabRace.Size = UDim2.new(0.5, -6, 0, 32)
TabRace.Position = UDim2.new(0, 8, 0, 48)
TabRace.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
TabRace.Text = "Race Farm"
TabRace.TextColor3 = Color3.fromRGB(255, 255, 255)
TabRace.Font = Enum.Font.GothamBold
TabRace.TextSize = 14
TabRace.Parent = Main
Instance.new("UICorner", TabRace).CornerRadius = UDim.new(0, 8)

local TabFarm = Instance.new("TextButton")
TabFarm.Size = UDim2.new(0.5, -6, 0, 32)
TabFarm.Position = UDim2.new(0.5, 2, 0, 48)
TabFarm.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
TabFarm.Text = "Auto Farm"
TabFarm.TextColor3 = Color3.fromRGB(200, 200, 200)
TabFarm.Font = Enum.Font.GothamBold
TabFarm.TextSize = 14
TabFarm.Parent = Main
Instance.new("UICorner", TabFarm).CornerRadius = UDim.new(0, 8)

local PageRace = Instance.new("Frame")
PageRace.Size = UDim2.new(1, -16, 1, -95)
PageRace.Position = UDim2.new(0, 8, 0, 88)
PageRace.BackgroundTransparency = 1
PageRace.Parent = Main

local PageFarm = Instance.new("Frame")
PageFarm.Size = UDim2.new(1, -16, 1, -95)
PageFarm.Position = UDim2.new(0, 8, 0, 88)
PageFarm.BackgroundTransparency = 1
PageFarm.Visible = false
PageFarm.Parent = Main

local function createToggle(parent, name, y, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 36)
    frame.Position = UDim2.new(0, 0, 0, y)
    frame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    frame.Parent = parent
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

-- Página Race
createToggle(PageRace, "Farmar Corrida", 0, false, function(v) getgenv().BrenoKey.AutoRace = v end)
createToggle(PageRace, "Máximo de Voltas", 44, true, function(v) getgenv().BrenoKey.MaxLaps = v end)
createToggle(PageRace, "Anti-AFK", 88, true, function(v) getgenv().BrenoKey.AntiAFK = v end)

local RaceLabel = Instance.new("TextLabel")
RaceLabel.Size = UDim2.new(1, 0, 0, 22)
RaceLabel.Position = UDim2.new(0, 0, 0, 136)
RaceLabel.BackgroundTransparency = 1
RaceLabel.Text = "Selecionar Corrida:"
RaceLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
RaceLabel.Font = Enum.Font.GothamBold
RaceLabel.TextSize = 14
RaceLabel.TextXAlignment = Enum.TextXAlignment.Left
RaceLabel.Parent = PageRace

local selectedButton = nil
local function createRaceButton(text, value, x, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 30)
    btn.Position = UDim2.new(0, x, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = PageRace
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

    if value == "Race" then
        selectedButton = btn
        btn.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
end

createRaceButton("Circuit", "Race", 0, 164)
createRaceButton("Oval", "Oval", 98, 164)
createRaceButton("Rally", "Rally", 196, 164)
createRaceButton("Highway", "Highway", 0, 202)
createRaceButton("Mountain", "Mountain", 98, 202)
createRaceButton("Street", "Street", 196, 202)

-- Página Auto Farm
createToggle(PageFarm, "Ativar Auto Farm", 0, false, function(v)
    getgenv().BrenoKey.AutoFarm = v
end)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, 0, 0, 70)
Info.Position = UDim2.new(0, 0, 0, 50)
Info.BackgroundTransparency = 1
Info.Text = "Como usar:\n1. Entre em um carro\n2. Ative o Auto Farm\n3. O carro sobe e acelera sozinho\n(Versão corrigida)"
Info.TextColor3 = Color3.fromRGB(180, 180, 180)
Info.Font = Enum.Font.Gotham
Info.TextSize = 13
Info.TextXAlignment = Enum.TextXAlignment.Left
Info.TextYAlignment = Enum.TextYAlignment.Top
Info.Parent = PageFarm

createToggle(PageFarm, "Anti-AFK", 140, true, function(v)
    getgenv().BrenoKey.AntiAFK = v
end)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -16, 0, 22)
Status.Position = UDim2.new(0, 8, 1, -28)
Status.BackgroundTransparency = 1
Status.Text = "Status: Pronto"
Status.TextColor3 = Color3.fromRGB(0, 200, 120)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Parent = Main

TabRace.MouseButton1Click:Connect(function()
    PageRace.Visible = true
    PageFarm.Visible = false
    TabRace.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
    TabRace.TextColor3 = Color3.fromRGB(255, 255, 255)
    TabFarm.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    TabFarm.TextColor3 = Color3.fromRGB(200, 200, 200)
end)

TabFarm.MouseButton1Click:Connect(function()
    PageRace.Visible = false
    PageFarm.Visible = true
    TabFarm.BackgroundColor3 = Color3.fromRGB(0, 140, 220)
    TabFarm.TextColor3 = Color3.fromRGB(255, 255, 255)
    TabRace.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    TabRace.TextColor3 = Color3.fromRGB(200, 200, 200)
end)

task.spawn(function()
    while ScreenGui.Parent do
        if getgenv().BrenoKey.AutoRace then
            Status.Text = "Status: Race Farm → " .. getgenv().BrenoKey.SelectedRace
            Status.TextColor3 = Color3.fromRGB(0, 200, 255)
        elseif getgenv().BrenoKey.AutoFarm then
            Status.Text = "Status: Auto Farm ativo"
            Status.TextColor3 = Color3.fromRGB(0, 255, 150)
        else
            Status.Text = "Status: Pronto"
            Status.TextColor3 = Color3.fromRGB(0, 200, 120)
        end
        task.wait(0.4)
    end
end)

print("✅ Breno Key Hub - Auto Farm corrigido!")
