local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Players = game:GetService("Play ers")

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui

local button = Instance.new("ImageButton")
button.Size = UDim2.new(0, 60, 0, 60)
button.Position = UDim2.new(0, 10, 0, 10)
button.Image = "rbxassetid://123456789"  -- замени на иконку "А"
button.BackgroundColor3 = Color3.new(0,0,0)
button.BackgroundTransparency = 0.5
button.Parent = screenGui

local highlight = nil
local tracking = false
local currentTarget = nil
local connection = nil

local function clearTarget()
    if highlight then 
        highlight:Destroy() 
        highlight = nil 
    end
    currentTarget = nil
end

local function findBestMurderer()
    local character = player.Character
    if not character then return nil end
    
    local best = nil
    local bestDist = math.huge
    
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= player and v.Character and v.Character:FindFirstChild("Humanoid") then
            local knife = v.Character:FindFirstChild("Knife")
            local tag = v:FindFirstChild("MurdererTag")
            if knife or tag then
                local head = v.Character:FindFirstChild("Head")
                if head then
                    local d = (head.Position - character.Head.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        best = v.Character
                    end
                end
            end
        end
    end
    return best
end

local function trackTarget()
    if not currentTarget then
        currentTarget = findBestMurderer()
        if not currentTarget then 
            clearTarget()
            return 
        end
    end
    
    -- Проверка что цель жива и всё ещё мардер
    local head = currentTarget:FindFirstChild("Head")
    if not head or not currentTarget.Parent then
        clearTarget()
        currentTarget = findBestMurderer()
        if not currentTarget then 
            clearTarget()
            return 
        end
        head = currentTarget:FindFirstChild("Head")
        if not head then 
            clearTarget() 
            return 
        end
    end
    
    -- Обновляем подсветку
    if highlight then highlight:Destroy() end
    highlight = Instance.new("Highlight")
    highlight.Parent = currentTarget
    highlight.FillColor = Color3.new(1, 0, 0)
    highlight.FillTransparency = 0.3
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.OutlineTransparency = 0
    
    -- Наведение с первого раза (мгновенно)
    camera.CFrame = CFrame.new(camera.CFrame.Position, head.Position)
end

local function startTracking()
    if connection then return end  -- уже запущено
    
    clearTarget()
    currentTarget = findBestMurderer()
    if not currentTarget then
        tracking = false
        return
    end
    
    tracking = true
    -- Первый вызов сразу
    trackTarget()
    
    -- Цикл слежения каждый кадр
    connection = RunService.Heartbeat:Connect(function()
        if tracking and currentTarget then
            trackTarget()
        end
    end)
end

local function stopTracking()
    tracking = false
    if connection then
        connection:Disconnect()
        connection = nil
    end
    clearTarget()
end

-- Переключение по нажатию
button.MouseButton1Click:Connect(function()
    if tracking then
        stopTracking()
    else
        startTracking()
    end
end)

-- При выходе из игры чистим
player:WaitForChild("PlayerGui").ChildRemoved:Connect(function()
    stopTracking()
end)
