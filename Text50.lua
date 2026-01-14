if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local playerESPEnabled = false
local ESPs = {}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SBS_HUB"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0,500,0,350)
mainFrame.Position = UDim2.new(0.5,-250,0.5,-175)
mainFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local stroke = Instance.new("UIStroke", mainFrame)
stroke.Color = Color3.fromRGB(255,255,255)
stroke.Thickness = 2

do
    local dragging, dragStart, startPos, dragInput
    local function update(input)
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end

    mainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)

    mainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then update(input) end
    end)
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,50)
title.Position = UDim2.new(0,0,0,0)
title.BackgroundColor3 = Color3.fromRGB(0,0,0)
title.Text = "SBS HUB | MURDER MISTERY 2"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.TextWrapped = true
title.TextXAlignment = Enum.TextXAlignment.Center
title.TextYAlignment = Enum.TextYAlignment.Center
title.Parent = mainFrame

local line = Instance.new("Frame", mainFrame)
line.Size = UDim2.new(1,0,0,2)
line.Position = UDim2.new(0,0,0,50)
line.BackgroundColor3 = Color3.fromRGB(255,255,255)

local leftFrame = Instance.new("Frame", mainFrame)
leftFrame.Size = UDim2.new(0,150,1,-52)
leftFrame.Position = UDim2.new(0,0,0,52)
leftFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)

local rightFrame = Instance.new("Frame", mainFrame)
rightFrame.Size = UDim2.new(1,-150,1,-52)
rightFrame.Position = UDim2.new(0,150,0,52)
rightFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)

local midLine = Instance.new("Frame", mainFrame)
midLine.Size = UDim2.new(0,2,1,-52)
midLine.Position = UDim2.new(0,150,0,52)
midLine.BackgroundColor3 = Color3.fromRGB(255,255,255)

local function createButton(parent,text,y,callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-20,0,30)
    b.Position = UDim2.new(0,10,0,y)
    b.BackgroundColor3 = Color3.fromRGB(20,20,20)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.BorderSizePixel = 0
    b.Parent = parent
    b.MouseEnter:Connect(function() b.BackgroundColor3 = Color3.fromRGB(40,40,40) end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = Color3.fromRGB(20,20,20) end)
    b.MouseButton1Click:Connect(callback)
end

local menuOrder = {"AUTO OBBY","GAMEPASS","LOCALPLAYER","YOUTUBE"}
local menuData = {
    ["AUTO OBBY"] = {"Auto Obby + Godmode"},
    ["GAMEPASS"] = {"SpeedCoil","GravityCoil","RegenCoil","FusionCoil","Godmode"},
    ["LOCALPLAYER"] = {"LOCALPLAYER"},
    ["YOUTUBE"] = {"YOUTUBE:SEBAS SCRIPT","SUSCRIBETE:)"}
}

local function clearFrame(frame)
    for _, v in pairs(frame:GetChildren()) do
        if v:IsA("TextButton") or v:IsA("TextLabel") then
            v:Destroy()
        end
    end
end

local autoObbyRunning = false
local lastCheckpoint = 1
local hum, humRoot
local ToggleButton

local function getCharacter()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    hum = char:FindFirstChildOfClass("Humanoid")
    humRoot = char:FindFirstChild("HumanoidRootPart")
    if hum then
        hum.HealthChanged:Connect(function()
            if autoObbyRunning then
                hum.Health = hum.MaxHealth
            end
        end)
    end
end

getCharacter()
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    getCharacter()
end)

local function getCheckpoint(num)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name == tostring(num) then
            return obj
        end
    end
    return nil
end

local function moveFast(destination)
    if not humRoot then return end
    local startPos = humRoot.Position
    local target = destination.Position + Vector3.new(0,2,0)
    local distance = (target - startPos).Magnitude
    local steps = math.clamp(math.floor(distance * 0.9), 60, 450)
    for i = 1, steps do
        if not autoObbyRunning then return end
        humRoot.CFrame = CFrame.new(startPos:Lerp(target, i/steps))
        task.wait(0.015)
    end
end

local function detectCurrentCheckpoint()
    local closest, dist = nil, math.huge
    for _, cp in ipairs(workspace:GetDescendants()) do
        if cp:IsA("BasePart") and tonumber(cp.Name) then
            local d = (humRoot.Position - cp.Position).Magnitude
            if d < dist then
                dist = d
                closest = tonumber(cp.Name)
            end
        end
    end
    return closest or lastCheckpoint
end

local function startAutoObby()
    if autoObbyRunning then return end
    autoObbyRunning = true
    lastCheckpoint = detectCurrentCheckpoint()
    if ToggleButton then ToggleButton.Text = "Desactivar Auto Obby" end
    task.spawn(function()
        for stage = lastCheckpoint, 251 do
            if not autoObbyRunning then break end
            if stage == 100 then moveFast({Position = Vector3.new(-515,155,692)}); lastCheckpoint = 101 end
            if stage == 243 then moveFast({Position = Vector3.new(1762,775,45)}); lastCheckpoint = 244 end
            local cp = getCheckpoint(stage)
            if cp then
                moveFast(cp)
                lastCheckpoint = stage
            end
            task.wait(0.2)
        end
        autoObbyRunning = false
        if ToggleButton then ToggleButton.Text = "Activar Auto Obby" end
    end)
end

local function stopAutoObby()
    autoObbyRunning = false
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum.UseJumpPower = true
    end
    if ToggleButton then ToggleButton.Text = "Activar Auto Obby" end
end

local godmodeRunning = false
local godHum, godHRP
local godButton

local function getGodCharacter()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    godHum = char:FindFirstChildOfClass("Humanoid")
    godHRP = char:FindFirstChild("HumanoidRootPart")
end

getGodCharacter()
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    getGodCharacter()
end)

local function toggleGodmode()
    godmodeRunning = not godmodeRunning
    if godButton then
        godButton.Text = godmodeRunning and "Desactivar Godmode" or "Activar Godmode"
    end
    if godmodeRunning then
        task.spawn(function()
            while godmodeRunning do
                if godHum then
                    godHum.Health = godHum.MaxHealth
                end
                task.wait(0.1)
            end
        end)
    end
end

for _, menu in ipairs(menuOrder) do
    createButton(leftFrame, menu, 10 + (_-1)*35, function()
        clearFrame(rightFrame)
        local titleLabel = Instance.new("TextLabel", rightFrame)
        titleLabel.Size = UDim2.new(1,0,0,30)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = menu
        titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 18

        local oy = 40
        for _, opt in ipairs(menuData[menu]) do
            createButton(rightFrame,opt,oy,function()
                if menu == "AUTO OBBY" then
                    if not ToggleButton then
                        ToggleButton = rightFrame:FindFirstChild(opt) or nil
                    end
                    if autoObbyRunning then
                        stopAutoObby()
                    else
                        startAutoObby()
                    end
                elseif menu == "GAMEPASS" then
                    if opt == "SpeedCoil" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/davidsebas348-hub/Text46/refs/heads/main/Text46.lua", true))()
                    elseif opt == "GravityCoil" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/davidsebas348-hub/Text47/refs/heads/main/Text47.lua", true))()
                    elseif opt == "RegenCoil" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/davidsebas348-hub/Text48/refs/heads/main/Text48.lua", true))()
                    elseif opt == "FusionCoil" then
                        loadstring(game:HttpGet("https://raw.githubusercontent.com/davidsebas348-hub/Text49/refs/heads/main/Text49.lua", true))()
                    elseif opt == "Godmode" then
                        godButton = rightFrame:FindFirstChild(opt) or nil
                        toggleGodmode()
                    end
                elseif menu == "LOCALPLAYER" then
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/davidsebas348-hub/Text8/refs/heads/main/Text8.lua",true))()
                elseif menu == "YOUTUBE" then
                    print("Botón YouTube ejecutado")
                end
            end)
            oy = oy + 40
        end
    end)
end

local toggle = Instance.new("TextButton", screenGui)
toggle.Size = UDim2.new(0,60,0,60)
toggle.Position = UDim2.new(1,-80,0,20)
toggle.BackgroundColor3 = Color3.fromRGB(20,20,20)
toggle.Text = "SBS"
toggle.TextColor3 = Color3.fromRGB(255,255,255)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 24
toggle.BorderSizePixel = 0

local corner = Instance.new("UICorner", toggle)
corner.CornerRadius = UDim.new(0.3,0)

local open = true
toggle.MouseButton1Click:Connect(function()
    open = not open
    mainFrame.Visible = open
end)
