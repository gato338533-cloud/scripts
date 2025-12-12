--// ============================
--// SUPER ANTI-LAG + REMOVE FOG
--// ============================

print("🔧 Otimização ativada!")

game.Lighting.FogEnd = math.huge
game.Lighting.FogStart = math.huge
if game.Lighting:FindFirstChild("Atmosphere") then
    game.Lighting.Atmosphere:Destroy()
end

for _, v in ipairs(game:GetDescendants()) do
    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
        v.Enabled = false
    end
    if v:IsA("PostEffect") then
        v.Enabled = false
    end
end

for _, p in ipairs(workspace:GetDescendants()) do
    if p:IsA("BasePart") then
        p.Material = Enum.Material.SmoothPlastic
        p.Reflectance = 0
    end
end

settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
game.Lighting.GlobalShadows = false
game.Lighting.Brightness = 2

workspace.Terrain.WaterWaveSize = 0
workspace.Terrain.WaterWaveSpeed = 0
workspace.Terrain.WaterTransparency = 1
workspace.Terrain.WaterReflectance = 0

pcall(function()
    game:GetService("UserSettings").GameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
end)

print("✨ Otimização completa!")

--// ============================
--// TELEPORT PARA PLAYER MAIS PRÓXIMO
--// ============================

local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local function getClosestPlayer()
    local char = lp.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local hrp = char.HumanoidRootPart
    local closest, dist = nil, math.huge

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local d = (plr.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
            if d < dist then
                dist = d
                closest = plr
            end
        end
    end

    return closest
end

--// ============================
--// BOTÃO FLUTUANTE COM DRAG REAL + LIMITE DE 15 SEGUNDOS
--// ============================

local GUI = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
GUI.ResetOnSpawn = false

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 140, 0, 55)
btn.Position = UDim2.new(0.5, -70, 0.7, 0)
btn.Text = "Ir até player"
btn.BackgroundColor3 = Color3.fromRGB(90, 0, 200)
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 20
btn.Parent = GUI

local corner = Instance.new("UICorner", btn)
corner.CornerRadius = UDim.new(0, 12)

local UIS = game:GetService("UserInputService")

-- SISTEMA DE DRAG COM BLOQUEIO APÓS 15 SEGUNDOS
local dragging = false
local dragStart, startPos
local dragAllowed = true -- <====== permite mover só no começo

btn.InputBegan:Connect(function(input)
    if not dragAllowed then return end  -- 🔒 Se já passou 15s, bloqueia

    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = btn.Position
    end
end)

btn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragAllowed then return end -- 🔒 bloqueia mover após 15s

    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or
                     input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                 startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- DESATIVA O DRAG APÓS 15 SEGUNDOS
task.delay(15, function()
    dragAllowed = false
    print("🔒 Botão travado no lugar!")
end)

-- ============================
-- TELEPORT QUANDO CLICAR
-- ============================
btn.MouseButton1Click:Connect(function()
    local target = getClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2)
        end
    end
end)

print("🚀 Botão criado, arrastável por 15s e depois trava no lugar!")