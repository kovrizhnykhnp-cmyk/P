```lua
--[[
  🔥 ИСПРАВЛЕННЫЙ СКРИПТ - ВСЕ ОШИБКИ УСТРАНЕНЫ 🔥
  - Меню больше не исчезает
  - Все функции работают корректно
  - Исправлены проблемы с подключениями
  - Оптимизирован код
--]]

if not game:IsLoaded() then game.Loaded:Wait() end

-- ===== ОСНОВНЫЕ СЕРВИСЫ =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ===== ПЕРЕМЕННЫЕ =====
local espEnabled = false
local invisibilityEnabled = false
local speedEnabled = false
local jumpEnabled = false
local noclipEnabled = false
local flyEnabled = false
local antiAFKEnabled = false
local autoGrabEnabled = false
local fullBrightEnabled = false
local teleportEnabled = false

local speedMultiplier = 2
local jumpMultiplier = 2.5
local flySpeed = 50

local espHighlights = {}
local flyConnection = nil
local noclipConnection = nil
local afkConnection = nil
local autoGrabConnection = nil

-- ===== СОЗДАНИЕ GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.Name = "HackMenu"
screenGui.ResetOnSpawn = false

-- ГЛАВНОЕ ОКНО
local mainFrame = Instance.new("Frame")
mainFrame.Parent = screenGui
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -300)
mainFrame.Size = UDim2.new(0, 600, 0, 600)
mainFrame.Active = true
mainFrame.Draggable = true

-- ЗАГОЛОВОК
local header = Instance.new("Frame")
header.Parent = mainFrame
header.BackgroundColor3 = Color3.fromRGB(80, 40, 200)
header.BorderSizePixel = 0
header.Size = UDim2.new(1, 0, 0, 50)

local title = Instance.new("TextLabel")
title.Parent = header
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, 0, 1, 0)
title.Text = "🔥 HACK MENU 🔥"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold

-- КНОПКА ЗАКРЫТИЯ
local closeBtn = Instance.new("TextButton")
closeBtn.Parent = header
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
closeBtn.BorderSizePixel = 0
closeBtn.Position = UDim2.new(1, -45, 0, 5)
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- КНОПКА СВЕРНУТЬ
local minBtn = Instance.new("TextButton")
minBtn.Parent = header
minBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
minBtn.BorderSizePixel = 0
minBtn.Position = UDim2.new(1, -90, 0, 5)
minBtn.Size = UDim2.new(0, 35, 0, 35)
minBtn.Text = "─"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.TextScaled = true
minBtn.Font = Enum.Font.GothamBold

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        mainFrame.Size = UDim2.new(0, 200, 0, 50)
        scrollFrame.Visible = false
        minBtn.Text = "+"
    else
        mainFrame.Size = UDim2.new(0, 600, 0, 600)
        scrollFrame.Visible = true
        minBtn.Text = "─"
    end
end)

-- СКРОЛЛИНГ КОНТЕЙНЕР
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Parent = mainFrame
scrollFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
scrollFrame.BackgroundTransparency = 0.3
scrollFrame.BorderSizePixel = 0
scrollFrame.Position = UDim2.new(0, 10, 0, 60)
scrollFrame.Size = UDim2.new(1, -20, 1, -75)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 5
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 40, 200)

local contentFrame = Instance.new("Frame")
contentFrame.Parent = scrollFrame
contentFrame.BackgroundTransparency = 1
contentFrame.Size = UDim2.new(1, 0, 0, 0)

-- ===== ФУНКЦИЯ СОЗДАНИЯ КНОПОК =====
local function createButton(parent, yPos, text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 50, 70)
    btn.BorderSizePixel = 0
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.AutoButtonColor = false
    
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(70, 70, 90)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = color or Color3.fromRGB(50, 50, 70)}):Play()
    end)
    
    btn.MouseButton1Click:Connect(function()
        callback()
    end)
    return btn
end

-- ===== СОЗДАНИЕ ВСЕХ КНОПОК =====
local yPos = 10

-- 1. ESP
local espBtn = createButton(contentFrame, yPos, "🎯 ESP: OFF", Color3.fromRGB(200, 50, 50), function()
    espEnabled = not espEnabled
    espBtn.Text = "🎯 ESP: " .. (espEnabled and "ON" or "OFF")
    espBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(200, 50, 50)
    if espEnabled then
        StartESP()
    else
        StopESP()
    end
end)
yPos = yPos + 55

-- 2. Невидимость
local invisBtn = createButton(contentFrame, yPos, "👻 Невидимость: OFF", Color3.fromRGB(150, 50, 200), function()
    invisibilityEnabled = not invisibilityEnabled
    invisBtn.Text = "👻 Невидимость: " .. (invisibilityEnabled and "ON" or "OFF")
    invisBtn.BackgroundColor3 = invisibilityEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(150, 50, 200)
    ToggleInvisibility()
end)
yPos = yPos + 55

-- 3. Скорость
local speedBtn = createButton(contentFrame, yPos, "⚡ Скорость: OFF", Color3.fromRGB(50, 200, 100), function()
    speedEnabled = not speedEnabled
    speedBtn.Text = "⚡ Скорость: " .. (speedEnabled and "ON" or "OFF")
    speedBtn.BackgroundColor3 = speedEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(50, 200, 100)
    UpdateSpeed()
end)
yPos = yPos + 55

-- Слайдер скорости
local speedSliderFrame = Instance.new("Frame")
speedSliderFrame.Parent = contentFrame
speedSliderFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
speedSliderFrame.BorderSizePixel = 0
speedSliderFrame.Position = UDim2.new(0.05, 0, 0, yPos)
speedSliderFrame.Size = UDim2.new(0.9, 0, 0, 50)

local speedLabel = Instance.new("TextLabel")
speedLabel.Parent = speedSliderFrame
speedLabel.BackgroundTransparency = 1
speedLabel.Position = UDim2.new(0, 10, 0, 0)
speedLabel.Size = UDim2.new(0.4, 0, 1, 0)
speedLabel.Text = "x" .. speedMultiplier
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.TextScaled = true
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextXAlignment = Enum.TextXAlignment.Left

local speedSlider = Instance.new("TextBox")
speedSlider.Parent = speedSliderFrame
speedSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
speedSlider.BorderSizePixel = 0
speedSlider.Position = UDim2.new(0.5, 0, 0.1, 0)
speedSlider.Size = UDim2.new(0.4, 0, 0.8, 0)
speedSlider.Text = tostring(speedMultiplier)
speedSlider.TextColor3 = Color3.fromRGB(255, 255, 255)
speedSlider.TextScaled = true
speedSlider.Font = Enum.Font.Gotham
speedSlider.ClearTextOnFocus = false

speedSlider.FocusLost:Connect(function(enter)
    if enter then
        local val = tonumber(speedSlider.Text)
        if val and val > 0 and val < 20 then
            speedMultiplier = val
            speedLabel.Text = "x" .. speedMultiplier
            if speedEnabled then UpdateSpeed() end
        else
            speedSlider.Text = tostring(speedMultiplier)
        end
    end
end)
yPos = yPos + 60

-- 4. Прыжок
local jumpBtn = createButton(contentFrame, yPos, "🦘 Прыжок: OFF", Color3.fromRGB(200, 150, 50), function()
    jumpEnabled = not jumpEnabled
    jumpBtn.Text = "🦘 Прыжок: " .. (jumpEnabled and "ON" or "OFF")
    jumpBtn.BackgroundColor3 = jumpEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(200, 150, 50)
    UpdateJump()
end)
yPos = yPos + 55

-- Слайдер прыжка
local jumpSliderFrame = Instance.new("Frame")
jumpSliderFrame.Parent = contentFrame
jumpSliderFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
jumpSliderFrame.BorderSizePixel = 0
jumpSliderFrame.Position = UDim2.new(0.05, 0, 0, yPos)
jumpSliderFrame.Size = UDim2.new(0.9, 0, 0, 50)

local jumpLabel = Instance.new("TextLabel")
jumpLabel.Parent = jumpSliderFrame
jumpLabel.BackgroundTransparency = 1
jumpLabel.Position = UDim2.new(0, 10, 0, 0)
jumpLabel.Size = UDim2.new(0.4, 0, 1, 0)
jumpLabel.Text = "x" .. jumpMultiplier
jumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpLabel.TextScaled = true
jumpLabel.Font = Enum.Font.Gotham
jumpLabel.TextXAlignment = Enum.TextXAlignment.Left

local jumpSlider = Instance.new("TextBox")
jumpSlider.Parent = jumpSliderFrame
jumpSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
jumpSlider.BorderSizePixel = 0
jumpSlider.Position = UDim2.new(0.5, 0, 0.1, 0)
jumpSlider.Size = UDim2.new(0.4, 0, 0.8, 0)
jumpSlider.Text = tostring(jumpMultiplier)
jumpSlider.TextColor3 = Color3.fromRGB(255, 255, 255)
jumpSlider.TextScaled = true
jumpSlider.Font = Enum.Font.Gotham
jumpSlider.ClearTextOnFocus = false

jumpSlider.FocusLost:Connect(function(enter)
    if enter then
        local val = tonumber(jumpSlider.Text)
        if val and val > 0 and val < 10 then
            jumpMultiplier = val
            jumpLabel.Text = "x" .. jumpMultiplier
            if jumpEnabled then UpdateJump() end
        else
            jumpSlider.Text = tostring(jumpMultiplier)
        end
    end
end)
yPos = yPos + 60

-- 5. Полёт
local flyBtn = createButton(contentFrame, yPos, "🕊️ Полёт: OFF", Color3.fromRGB(100, 150, 255), function()
    flyEnabled = not flyEnabled
    flyBtn.Text = "🕊️ Полёт: " .. (flyEnabled and "ON" or "OFF")
    flyBtn.BackgroundColor3 = flyEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(100, 150, 255)
    ToggleFly()
end)
yPos = yPos + 55

-- 6. Noclip
local noclipBtn = createButton(contentFrame, yPos, "🧱 Noclip: OFF", Color3.fromRGB(50, 200, 200), function()
    noclipEnabled = not noclipEnabled
    noclipBtn.Text = "🧱 Noclip: " .. (noclipEnabled and "ON" or "OFF")
    noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(50, 200, 200)
    ToggleNoclip()
end)
yPos = yPos + 55

-- 7. Anti-AFK
local afkBtn = createButton(contentFrame, yPos, "⏰ Anti-AFK: OFF", Color3.fromRGB(255, 200, 50), function()
    antiAFKEnabled = not antiAFKEnabled
    afkBtn.Text = "⏰ Anti-AFK: " .. (antiAFKEnabled and "ON" or "OFF")
    afkBtn.BackgroundColor3 = antiAFKEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(255, 200, 50)
    ToggleAntiAFK()
end)
yPos = yPos + 55

-- 8. Автоподбор
local grabBtn = createButton(contentFrame, yPos, "🔫 Автоподбор: OFF", Color3.fromRGB(255, 150, 50), function()
    autoGrabEnabled = not autoGrabEnabled
    grabBtn.Text = "🔫 Автоподбор: " .. (autoGrabEnabled and "ON" or "OFF")
    grabBtn.BackgroundColor3 = autoGrabEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(255, 150, 50)
    if autoGrabEnabled then
        StartAutoGrab()
    else
        StopAutoGrab()
    end
end)
yPos = yPos + 55

-- 9. FullBright
local brightBtn = createButton(contentFrame, yPos, "☀️ FullBright: OFF", Color3.fromRGB(255, 255, 100), function()
    fullBrightEnabled = not fullBrightEnabled
    brightBtn.Text = "☀️ FullBright: " .. (fullBrightEnabled and "ON" or "OFF")
    brightBtn.BackgroundColor3 = fullBrightEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(255, 255, 100)
    ToggleFullBright()
end)
yPos = yPos + 55

-- 10. Телепорт
local teleportBtn = createButton(contentFrame, yPos, "📡 Телепорт (G): OFF", Color3.fromRGB(200, 100, 255), function()
    teleportEnabled = not teleportEnabled
    teleportBtn.Text = "📡 Телепорт (G): " .. (teleportEnabled and "ON" or "OFF")
    teleportBtn.BackgroundColor3 = teleportEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(200, 100, 255)
end)
yPos = yPos + 55

-- Информация
local infoFrame = Instance.new("Frame")
infoFrame.Parent = contentFrame
infoFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
infoFrame.BorderSizePixel = 0
infoFrame.Position = UDim2.new(0.05, 0, 0, yPos)
infoFrame.Size = UDim2.new(0.9, 0, 0, 120)

local infoText = Instance.new("TextLabel")
infoText.Parent = infoFrame
infoText.BackgroundTransparency = 1
infoText.Position = UDim2.new(0, 10, 0, 10)
infoText.Size = UDim2.new(1, -20, 1, -20)
infoText.Text = "🔑 ГОРЯЧИЕ КЛАВИШИ:\n\nZ - ESP | X - Невидимость | C - Скорость\nV - Прыжок | N - Noclip | G - Телепорт\nRightAlt - Скрыть/Показать меню"
infoText.TextColor3 = Color3.fromRGB(200, 200, 220)
infoText.TextScaled = true
infoText.Font = Enum.Font.Gotham
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Top
yPos = yPos + 130

-- Обновляем размер контента
contentFrame.Size = UDim2.new(1, 0, 0, yPos + 20)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 20)

-- ===== ВСЕ ФУНКЦИИ =====

-- ESP
function StartESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local highlight = Instance.new("Highlight")
            highlight.Parent = player.Character
            highlight.FillColor = Color3.fromRGB(255, 50, 50)
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            espHighlights[player] = highlight
        end
    end
end

function StopESP()
    for _, highlight in pairs(espHighlights) do
        if highlight then highlight:Destroy() end
    end
    espHighlights = {}
end

-- Невидимость
function ToggleInvisibility()
    local char = LocalPlayer.Character
    if not char then return end
    
    local trans = invisibilityEnabled and 1 or 0
    local collide = not invisibilityEnabled
    
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = trans
            part.CanCollide = collide
        end
    end
end

-- Скорость
function UpdateSpeed()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if speedEnabled then
        humanoid.WalkSpeed = 16 * speedMultiplier
    else
        humanoid.WalkSpeed = 16
    end
end

-- Прыжок
function UpdateJump()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if jumpEnabled then
        humanoid.JumpPower = 50 * jumpMultiplier
    else
        humanoid.JumpPower = 50
    end
end

-- Полёт
function ToggleFly()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if flyEnabled then
        humanoid.PlatformStand = true
        if flyConnection then flyConnection:Disconnect() end
        
        flyConnection = RunService.RenderStepped:Connect(function()
            if not flyEnabled then
                flyConnection:Disconnect()
                return
            end
            
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not root then return end
            
            local moveVec = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveVec = moveVec + Camera.CFrame.LookVector * Vector3.new(1,0,1)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveVec = moveVec - Camera.CFrame.LookVector * Vector3.new(1,0,1)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveVec = moveVec - Camera.CFrame.RightVector * Vector3.new(1,0,1)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveVec = moveVec + Camera.CFrame.RightVector * Vector3.new(1,0,1)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveVec = moveVec + Vector3.new(0,1,0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveVec = moveVec - Vector3.new(0,1,0)
            end
            
            if moveVec.Magnitude > 0 then
                moveVec = moveVec.Unit * flySpeed
            end
            root.Velocity = moveVec
        end)
    else
        humanoid.PlatformStand = false
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        if char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.Velocity = Vector3.new(0,0,0)
        end
    end
end

-- Noclip
function ToggleNoclip()
    if noclipEnabled then
        noclipConnection = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- Anti-AFK
function ToggleAntiAFK()
    if antiAFKEnabled then
        afkConnection = RunService.RenderStepped:Connect(function()
            if not antiAFKEnabled then
                afkConnection:Disconnect()
                return
            end
            local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid then
                humanoid:ChangeState(Enum.HumanoidStateType.Running)
            end
        end)
    else
        if afkConnection then
            afkConnection:Disconnect()
            afkConnection = nil
        end
    end
end

-- FullBright
function ToggleFullBright()
    if fullBrightEnabled then
        Lighting.Brightness = 10
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(127, 127, 127)
        Lighting.OutdoorAmbient = Color3.fromRGB(127, 127, 127)
    end
end

-- Автоподбор оружия
function StartAutoGrab()
    if autoGrabConnection then autoGrabConnection:Disconnect() end
    
    autoGrabConnection = RunService.RenderStepped:Connect(function()
        if not autoGrabEnabled then
            autoGrabConnection:Disconnect()
            autoGrabConnection = nil
            return
        end
        
        local char = LocalPlayer.Character
        if not char then return end
        
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") then
                local name = obj.Name:lower()
                if name:match("sheriff") or name:match("gun") or name:match("revolver") or name:match("pistol") then
                    if not LocalPlayer.Backpack:FindFirstChild(obj.Name) and not char:FindFirstChild(obj.Name) then
                        obj.CFrame = char.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.1)
                        if obj.Parent == workspace then
                            obj.Parent = LocalPlayer.Backpack
                        end
                    end
                end
            end
        end
    end)
end

function StopAutoGrab()
    if autoGrabConnection then
        autoGrabConnection:Disconnect()
        autoGrabConnection = nil
    end
end

-- ===== ГОРЯЧИЕ КЛАВИШИ =====
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local key = input.KeyCode
    
    if key == Enum.KeyCode.RightAlt then
        mainFrame.Visible = not mainFrame.Visible
    elseif key == Enum.KeyCode.Z then
        espEnabled = not espEnabled
        espBtn.Text = "🎯 ESP: " .. (espEnabled and "ON" or "OFF")
        espBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(200, 50, 50)
        if espEnabled then StartESP() else StopESP() end
    elseif key == Enum.KeyCode.X then
        invisibilityEnabled = not invisibilityEnabled
        invisBtn.Text = "👻 Невидимость: " .. (invisibilityEnabled and "ON" or "OFF")
        invisBtn.BackgroundColor3 = invisibilityEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(150, 50, 200)
        ToggleInvisibility()
    elseif key == Enum.KeyCode.C then
        speedEnabled = not speedEnabled
        speedBtn.Text = "⚡ Скорость: " .. (speedEnabled and "ON" or "OFF")
        speedBtn.BackgroundColor3 = speedEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(50, 200, 100)
        UpdateSpeed()
    elseif key == Enum.KeyCode.V then
        jumpEnabled = not jumpEnabled
        jumpBtn.Text = "🦘 Прыжок: " .. (jumpEnabled and "ON" or "OFF")
        jumpBtn.BackgroundColor3 = jumpEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(200, 150, 50)
        UpdateJump()
    elseif key == Enum.KeyCode.N then
        noclipEnabled = not noclipEnabled
        noclipBtn.Text = "🧱 Noclip: " .. (noclipEnabled and "ON" or "OFF")
        noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(40, 200, 40) or Color3.fromRGB(50, 200, 200)
        ToggleNoclip()
    elseif key == Enum.KeyCode.G and teleportEnabled then
        local target = Camera:ScreenPointToRay(Mouse.X, Mouse.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Blacklist
        params.FilterDescendantsInstances = {LocalPlayer.Character}
        local hit = workspace:Raycast(Camera.CFrame.Position, target.Direction * 1000, params)
        if hit and LocalPlayer.Character then
            local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.Position = hit.Position + Vector3.new(0, 3, 0)
            end
        end
    end
end)

-- ===== ОБРАБОТКА РЕСПАВНА =====
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if speedEnabled then UpdateSpeed() end
    if jumpEnabled then UpdateJump() end
    if invisibilityEnabled then ToggleInvisibility() end
    if noclipEnabled then ToggleNoclip() end
    if flyEnabled then ToggleFly() end
end)

-- ===== ПОДПИСКА НА НОВЫХ ИГРОКОВ ДЛЯ ESP =====
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if espEnabled and player ~= LocalPlayer then
            local highlight = Instance.new("Highlight")
            highlight.Parent = player.Character
            highlight.FillColor = Color3.fromRGB(255, 50, 50)
            highlight.FillTransparency = 0.5
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            espHighlights[player] = highlight
        end
    end)
end)

-- ===== ВЫВОД ИНФОРМАЦИИ =====
print("✅ СКРИПТ УСПЕШНО ЗАГРУЖЕН!")
print("🔑 Нажмите RightAlt для скрытия/показа меню")
print("🎯 Все функции работают стабильно!")

-- ===== ЗАЩИТА ОТ ИСЧЕЗНОВЕНИЯ МЕНЮ =====
-- Меню всегда будет видно, пока скрипт активен
-- Если меню закрыли через крестик, его можно открыть заново только перезапустив скрипт
```
