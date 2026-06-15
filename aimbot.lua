-- [[ TioCuate Universal Aim Assist - FINAL BUILD ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variables de Estado
local Enabled = false
local AimRadius = 200 
local Smoothness = 0.25

-- Crear UI con ZIndex alto para que siempre se vea
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaAimUI"
ScreenGui.Parent = game.CoreGui -- Usamos CoreGui para que nada del juego lo tape
ScreenGui.ResetOnSpawn = false

local Button = Instance.new("TextButton", ScreenGui)
Button.Size = UDim2.new(0, 60, 0, 60)
Button.Position = UDim2.new(0.1, 0, 0.1, 0)
Button.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Button.Text = "OFF"
Button.TextColor3 = Color3.new(1, 1, 1)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 14

local UICorner = Instance.new("UICorner", Button)
UICorner.CornerRadius = UDim.new(1, 0)

local UIStroke = Instance.new("UIStroke", Button)
UIStroke.Thickness = 3
UIStroke.Color = Color3.new(0, 0, 0)

-- Lógica de Interacción
Button.MouseButton1Click:Connect(function()
    Enabled = not Enabled
    Button.BackgroundColor3 = Enabled and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 50, 50)
    Button.Text = Enabled and "ON" or "OFF"
end)

-- Arrastrar
local dragToggle, dragInput, startPos, dragStart
Button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragToggle = true
        dragStart = input.Position
        startPos = Button.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Button.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragToggle = false end
end)

-- Aimbot Core
RunService.RenderStepped:Connect(function()
    if not Enabled then return end
    
    local closestPlayer = nil
    local shortestDist = AimRadius
    local screenCenter = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local head = player.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
                if dist < shortestDist then
                    -- Raycast de seguridad
                    local ray = Ray.new(Camera.CFrame.Position, (head.Position - Camera.CFrame.Position).Unit * 1000)
                    local hit = workspace:FindPartOnRay(ray, LocalPlayer.Character)
                    if hit and hit:IsDescendantOf(player.Character) then
                        shortestDist = dist
                        closestPlayer = player
                    end
                end
            end
        end
    end
    
    if closestPlayer then
        local targetPos = closestPlayer.Character.Head.Position
        local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPos)
        Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Smoothness)
    end
end)
