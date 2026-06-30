-- MM2 RUZ-STYLE HUB - АВТОБОМБА + ДАБЛ ДЖАМП + НАСТРАИВАЕМОЕ МЕНЮ

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local userInput = game:GetService("UserInputService")
local camera = workspace.CurrentCamera

-- ПЕРЕМЕННЫЕ
local autoBomb = false
local doubleJump = false
local autoShoot = false
local autoKnife = false
local espEnabled = false
local aimAssist = false
local bombCooldown = false
local jumpCount = 0
local isGrounded = true

-- GUI МЕНЮ (СТИЛЬ RUZ HUB)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RuzStyleHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 480)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -240)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.fromRGB(255, 100, 0)
mainFrame.Parent = screenGui

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
titleBar.BackgroundTransparency = 0.2
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Text = "🔪 RUZ STYLE HUB v2"
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.BackgroundTransparency = 1
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.TextScaled = true
titleText.Parent = titleBar

-- Кнопка сворачивания
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Text = "▼"
minimizeBtn.Size = UDim2.new(0, 35, 1, 0)
minimizeBtn.Position = UDim2.new(1, -40, 0, 0)
minimizeBtn.BackgroundTransparency = 1
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 18
minimizeBtn.Parent = titleBar

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -10, 1, -45)
contentFrame.Position = UDim2.new(0, 5, 0, 45)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

-- ФУНКЦИЯ СОЗДАНИЯ КНОПОК (RUZ STYLE)
local function createCategory(text, yPos)
    local cat = Instance.new("TextLabel")
    cat.Text = text
    cat.Size = UDim2.new(1, -10, 0, 25)
    cat.Position = UDim2.new(0, 5, 0, yPos)
    cat.TextColor3 = Color3.fromRGB(255, 200, 0)
    cat.BackgroundTransparency = 1
    cat.TextXAlignment = Enum.TextXAlignment.Left
    cat.TextSize = 14
    cat.Parent = contentFrame
    return cat
end

local function createRuzButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Size = UDim2.new(1, -10, 0, 32)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = contentFrame
    
    -- Эффект наведения
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    end)
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createRuzToggle(text, yPos, defaultState, callback)
    local btn = Instance.new("TextButton")
    local state = defaultState
    btn.Text = text .. " [" .. (state and "✓" or "✗") .. "]"
    btn.Size = UDim2.new(1, -10, 0, 32)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = state and Color3.fromRGB(30, 150, 30) or Color3.fromRGB(150, 30, 30)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = contentFrame
    
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = text .. " [" .. (state and "✓" or "✗") .. "]"
        btn.BackgroundColor3 = state and Color3.fromRGB(30, 150, 30) or Color3.fromRGB(150, 30, 30)
        callback(state)
    end)
    return btn, state
end

-- СОЗДАНИЕ МЕНЮ
local yOffset = 5

-- Категория: Бомба
createCategory("💣 БОМБА", yOffset)
yOffset = yOffset + 28

local bombToggle, bombState = createRuzToggle("Авто-бомба с джампом", yOffset, false, function(state)
    autoBomb = state
end)
yOffset = yOffset + 35

createRuzButton("💥 Активировать бомбу сейчас", yOffset, function()
    activateFakeBomb()
end)
yOffset = yOffset + 35

-- Категория: Бой
createCategory("⚔️ БОЙ", yOffset)
yOffset = yOffset + 28

local shootToggle, shootState = createRuzToggle("Автошут (убийца)", yOffset, false, function(state)
    autoShoot = state
    if state then task.spawn(autoShootLoop) end
end)
yOffset = yOffset + 35

local knifeToggle, knifeState = createRuzToggle("Автокилл ножом", yOffset, false, function(state)
    autoKnife = state
    if state then task.spawn(autoKnifeLoop) end
end)
yOffset = yOffset + 35

local aimToggle, aimState = createRuzToggle("Aim Assist", yOffset, false, function(state)
    aimAssist = state
    if state then task.spawn(aimAssistLoop) end
end)
yOffset = yOffset + 35

-- Категория: Визуал
createCategory("👁️ ВИЗУАЛ", yOffset)
yOffset = yOffset + 28

local espToggle, espState = createRuzToggle("ESP (подсветка)", yOffset, false, function(state)
    toggleESP(state)
end)
yOffset = yOffset + 35

-- Категория: Утилиты
createCategory("🔧 УТИЛИТЫ", yOffset)
yOffset = yOffset + 28

createRuzButton("🔄 Респавн", yOffset, function()
    player.Character = nil
    player:LoadCharacter()
end)
yOffset = yOffset + 35

createRuzButton("📋 Копировать ник убийцы", yOffset, function()
    local murderer = getMurderer()
    if murderer then
        setclipboard(murderer.Name)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "📋 Скопировано!",
            Text = murderer.Name,
            Duration = 2
        })
    end
end)

-- ОБНОВЛЕНИЕ РАЗМЕРА
yOffset = yOffset + 40
contentFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset + 20)

-- СВОРАЧИВАНИЕ
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    contentFrame.Visible = not minimized
    minimizeBtn.Text = minimized and "▶" or "▼"
    mainFrame.Size = minimized and UDim2.new(0, 320, 0, 40) or UDim2.new(0, 320, 0, 480)
end)

-- ФУНКЦИИ

-- 1. ПОИСК УБИЙЦЫ
function getMurderer()
    for _, plr in pairs(players:GetPlayers()) do
        if plr ~= player then
            local role = plr:FindFirstChild("Role") or plr:FindFirstChild("Team")
            if role then
                local roleName = role.Value or role.Name
                if roleName:lower():find("murderer") or roleName:lower():find("killer") or roleName:lower():find("убийц") then
                    return plr
                end
            end
            if plr.Character then
                for _, tool in pairs(plr.Character:GetChildren()) do
                    if tool:IsA("Tool") and (tool.Name:lower():find("knife") or tool.Name:lower():find("dagger") or tool.Name:lower():find("нож")) then
                        return plr
                    end
                end
            end
        end
    end
    return nil
end

-- 2. ФЕЙК БОМБА + ДАБЛ ДЖАМП
function activateFakeBomb()
    if bombCooldown then return end
    bombCooldown = true
    
    -- Дабл джамп
    if humanoid then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        humanoid.Jump = true
        task.wait(0.1)
        humanoid.Jump = true
    end
    
    -- Создаём эффект взрыва
    local explosion = Instance.new("Explosion")
    explosion.BlastRadius = 15
    explosion.BlastPressure = 50000
    explosion.Position = character.HumanoidRootPart.Position + Vector3.new(0, 2, 0)
    explosion.Parent = workspace
    
    -- Отправляем событие бомбы
    local bombEvent = replicatedStorage:FindFirstChild("BombEvent") or 
                      replicatedStorage:FindFirstChild("ExplosionEvent") or
                      replicatedStorage:FindFirstChild("RemoteEvent")
    if bombEvent and bombEvent:IsA("RemoteEvent") then
        bombEvent:FireServer("fake_bomb")
    end
    
    -- Визуальные эффекты
    local fire = Instance.new("Fire")
    fire.Size = 8
    fire.Parent = character.HumanoidRootPart
    task.wait(0.5)
    fire:Destroy()
    
    -- Уведомление
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "💥 БОМБА + ДАБЛ ДЖАМП!",
        Text = "Эффект активирован!",
        Duration = 2
    })
    
    task.wait(2)
    bombCooldown = false
end

-- 3. АВТОШУТ
function autoShootLoop()
    while autoShoot and runService:IsRunning() do
        task.wait(0.15)
        local murderer = getMurderer()
        if murderer and murderer.Character then
            local rootPart = murderer.Character:FindFirstChild("HumanoidRootPart")
            if rootPart then
                -- Наводимся
                local screenPos, onScreen = camera:WorldToScreenPoint(rootPart.Position)
                if onScreen then
                    local mouse = player:GetMouse()
                    if mouse then mouse.Move(screenPos) end
                end
                -- Стреляем
                local shootEvent = replicatedStorage:FindFirstChild("ShootEvent") or 
                                   replicatedStorage:FindFirstChild("Fire")
                if shootEvent and shootEvent:IsA("RemoteEvent") then
                    shootEvent:FireServer(murderer)
                end
            end
        end
    end
end

-- 4. АВТОКИЛЛ НОЖОМ
function autoKnifeLoop()
    while autoKnife and runService:IsRunning() do
        task.wait(0.05)
        local target = getClosestPlayer()
        if target and target.Character then
            local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot and (character.HumanoidRootPart.Position - targetRoot.Position).Magnitude < 15 then
                local knifeEvent = replicatedStorage:FindFirstChild("KnifeHit")
                if knifeEvent and knifeEvent:IsA("RemoteEvent") then
                    knifeEvent:FireServer(target)
                end
            end
        end
    end
end

-- 5. AIM ASSIST
function aimAssistLoop()
    while aimAssist and runService:IsRunning() do
        task.wait(0.016)
        local target = getClosestPlayer()
        if target and target.Character then
            local rootPart = target.Character:FindFirstChild("HumanoidRootPart")
            if rootPart then
                local mouse = player:GetMouse()
                local screenPos = camera:WorldToScreenPoint(rootPart.Position)
                if screenPos and mouse then
                    mouse.Move(screenPos)
                end
            end
        end
    end
end

-- 6. ESP
function toggleESP(state)
    espEnabled = state
    for _, plr in pairs(players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESP"
            highlight.FillColor = Color3.fromRGB(255, 0, 0)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.Adornee = plr.Character
            highlight.Parent = plr.Character
            if not state then highlight:Destroy() end
        end
    end
end

-- 7. БЛИЖАЙШИЙ ИГРОК
function getClosestPlayer()
    local closest = nil
    local shortestDist = math.huge
    for _, plr in pairs(players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local dist = (character.HumanoidRootPart.Position - root.Position).Magnitude
            if dist < shortestDist then
                shortestDist = dist
                closest = plr
            end
        end
    end
    return closest
end

-- ДАБЛ ДЖАМП (автоматический при включенной бомбе)
character.Humanoid.StateChanged:Connect(function(oldState, newState)
    if newState == Enum.HumanoidStateType.Landed then
        isGrounded = true
        jumpCount = 0
    end
end)

userInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space and autoBomb then
        if isGrounded then
            jumpCount = 0
        end
        if jumpCount < 2 then
            jumpCount = jumpCount + 1
            task.wait(0.05)
            humanoid.Jump = true
            if jumpCount == 2 then
                activateFakeBomb()
            end
        end
    end
end)

-- УВЕДОМЛЕНИЕ
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "🔪 RUZ STYLE HUB v2",
    Text = "Загружен! Дабл джамп + бомба активны!",
    Duration = 5
})

print("RUZ Style Hub v2 loaded!")
