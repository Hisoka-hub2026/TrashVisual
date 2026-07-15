local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local effectEnabled = false
local effectObjects = {}
local soundConnection = nil

local function notify(text)
    StarterGui:SetCore("SendNotification", {Title = "Flame Breathing", Text = text, Duration = 2})
end

local function findHands(char)
    local hands = {}
    if not char then return hands end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local name = part.Name:lower()
            if name:find("hand") or name:find("arm") or name:find("fist") or name:find("wrist") then
                table.insert(hands, part)
            end
        end
    end
    return hands
end

local function createFlameEffect()
    local char = LocalPlayer.Character
    if not char then return false end

    for _, obj in ipairs(effectObjects) do
        pcall(function() obj:Destroy() end)
    end
    effectObjects = {}

    local hands = findHands(char)
    if #hands == 0 then
        notify("Руки не найдены")
        return false
    end

    local count = 0

    for _, hand in ipairs(hands) do
        pcall(function()
            local att = Instance.new("Attachment")
            att.Parent = hand
            att.Position = Vector3.new(0, 0, 0)
            table.insert(effectObjects, att)

            local em = Instance.new("ParticleEmitter")
            em.Parent = att
            em.Texture = "rbxassetid://2360242557"
            em.Rate = 80
            em.Lifetime = NumberRange.new(0.3, 0.8)
            em.SpreadAngle = Vector2.new(120, 120)
            em.VelocityInheritance = 0.3
            em.Acceleration = Vector3.new(0, 1.5, 0)
            em.Drag = 0.5
            em.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.3),
                NumberSequenceKeypoint.new(1, 2.5)
            })
            em.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 0.9)
            })
            em.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 0)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 50, 0))
            })
            em.LightEmission = 1
            em.Enabled = true
            table.insert(effectObjects, em)
            count = count + 1
        end)

        pcall(function()
            local att2 = Instance.new("Attachment")
            att2.Parent = hand
            att2.Position = Vector3.new(0, 0.2, 0)
            table.insert(effectObjects, att2)

            local spark = Instance.new("ParticleEmitter")
            spark.Parent = att2
            spark.Texture = "rbxassetid://296874871"
            spark.Rate = 30
            spark.Lifetime = NumberRange.new(0.2, 0.6)
            spark.SpreadAngle = Vector2.new(360, 360)
            spark.VelocityInheritance = 0.3
            spark.Acceleration = Vector3.new(0, 1, 0)
            spark.Drag = 0.5
            spark.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 0.8)
            })
            spark.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 0.8)
            })
            spark.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 100)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 0))
            })
            spark.LightEmission = 1
            spark.Enabled = true
            table.insert(effectObjects, spark)
            count = count + 1
        end)

        pcall(function()
            local light = Instance.new("PointLight")
            light.Parent = hand
            light.Color = Color3.fromRGB(255, 150, 0)
            light.Brightness = 3
            light.Range = 10
            table.insert(effectObjects, light)
            count = count + 1
        end)
    end

    pcall(function()
        local sound = Instance.new("Sound")
        sound.Parent = char
        sound.SoundId = "rbxassetid://9120391234"
        sound.Volume = 0.4
        sound.Looped = true
        sound.PlayOnRemove = false
        sound:Play()
        table.insert(effectObjects, sound)
        count = count + 1
    end)

    print("[Flame] Эффект создан, элементов: " .. count)
    return count > 0
end

local function toggleEffect()
    effectEnabled = not effectEnabled
    if effectEnabled then
        if createFlameEffect() then
            notify("Flame Breathing ON")
        else
            notify("Ошибка: руки не найдены")
            effectEnabled = false
        end
    else
        for _, obj in ipairs(effectObjects) do
            pcall(function() obj:Destroy() end)
        end
        effectObjects = {}
        notify("Flame Breathing OFF")
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.V then
        toggleEffect()
    end
end)

local function createButton()
    if CoreGui:FindFirstChild("FlameBreathBtn") then
        CoreGui:FindFirstChild("FlameBreathBtn"):Destroy()
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "FlameBreathBtn"
    gui.Parent = CoreGui

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 180, 0, 50)
    btn.Position = UDim2.new(0.5, -90, 0.8, 0)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.Text = "Flame (V)"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 18
    btn.BorderSizePixel = 0
    btn.Parent = gui

    btn.MouseButton1Click:Connect(function()
        toggleEffect()
        btn.BackgroundColor3 = effectEnabled and Color3.fromRGB(200, 100, 0) or Color3.fromRGB(40, 40, 50)
    end)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 25, 0, 25)
    closeBtn.Position = UDim2.new(1, -28, 0, 0)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.TextSize = 16
    closeBtn.Parent = gui
    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
        notify("GUI закрыт")
    end)
end

createButton()
notify("Нажми V для Flame Breathing (руки + звук)")
print("[Flame] Скрипт загружен")
