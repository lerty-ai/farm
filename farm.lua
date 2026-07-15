-- Delta Farmer v1.0 (Только авто-фарм + быстрая телепортация)
-- Работает в Murder Mystery 2

local player = game:GetService("Players").LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Настройки (можешь менять)
local teleportDelay = 0.05   -- задержка между телепортами (чем меньше, тем быстрее)
local farmEnabled = true     -- включить авто-фарм

-- Функция поиска монет
local function getCoins()
    local coins = {}
    local containers = {
        workspace:FindFirstChild("Coins"),
        workspace:FindFirstChild("Drops"),
        workspace:FindFirstChild("Money")
    }
    
    for _, container in pairs(containers) do
        if container then
            for _, child in pairs(container:GetChildren()) do
                if child:IsA("BasePart") and child.Transparency < 0.5 then
                    table.insert(coins, child)
                end
            end
        end
    end
    
    -- Если не нашли, ищем по всей карте
    if #coins == 0 then
        for _, child in pairs(workspace:GetDescendants()) do
            if child:IsA("BasePart") and child.Name:match("Coin") and child.Transparency < 0.5 then
                table.insert(coins, child)
            end
        end
    end
    
    return coins
end

-- Основной цикл
while farmEnabled do
    wait(0.1)
    
    -- Проверяем, жив ли персонаж
    if not character or not character.Parent then
        character = player.Character
        if not character then
            wait(1)
            continue
        end
        rootPart = character:FindFirstChild("HumanoidRootPart")
        if not rootPart then
            wait(1)
            continue
        end
    end
    
    -- Ищем монеты
    local coins = getCoins()
    if #coins == 0 then
        wait(0.5)
        continue
    end
    
    -- Находим ближайшую монету
    local nearest = nil
    local minDist = math.huge
    local rootPos = rootPart.Position
    
    for _, coin in pairs(coins) do
        if coin and coin.Parent then
            local dist = (coin.Position - rootPos).Magnitude
            if dist < minDist and dist < 500 then
                minDist = dist
                nearest = coin
            end
        end
    end
    
    -- Телепорт к монете
    if nearest then
        rootPart.CFrame = nearest.CFrame + Vector3.new(0, 2, 0)
        wait(0.05)
        rootPart.CFrame = nearest.CFrame
        wait(teleportDelay)
    else
        -- Случайное движение (если монет нет поблизости)
        local randomDir = Vector3.new(
            math.random(-30, 30),
            0,
            math.random(-30, 30)
        )
        rootPart.CFrame = rootPart.CFrame + randomDir
        wait(0.3)
    end
end
