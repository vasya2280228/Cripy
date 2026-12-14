-- StarterPlayer/StarterPlayerScripts/RooflineClient.client.lua
-- PC: G = auto-collect, F = flight, WASD = move, Space/Ctrl = up/down.
-- Mobile: use Roblox thumbstick + the on-screen buttons.
-- The panel can be dragged, minimized, and reopened with the small RF tab.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local toggleEvent = ReplicatedStorage:WaitForChild("RooflineToggleAutoCollect")

local autoCollect = false
local flying = false
local flightSpeed = 65
local vertical = 0

local attachment
local velocity
local flightConnection

local gui = Instance.new("ScreenGui")
gui.Name = "RooflineMiniGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(190, 202)
panel.Position = UDim2.new(0, 18, 0.45, -100)
panel.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(85, 145, 255)
stroke.Thickness = 1.5
stroke.Parent = panel

local top = Instance.new("Frame")
top.Name = "TopBar"
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(38, 44, 58)
top.BorderSizePixel = 0
top.Active = true
top.Parent = panel
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "ROOFLINE"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local function makeButton(parent, text, position, size)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(53, 65, 88)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    return button
end

local minimize = makeButton(top, "—", UDim2.new(1, -58, 0, 4), UDim2.fromOffset(25, 25))
local hide = makeButton(top, "×", UDim2.new(1, -29, 0, 4), UDim2.fromOffset(25, 25))

local autoButton = makeButton(panel, "AUTO: OFF", UDim2.fromOffset(10, 44), UDim2.new(1, -20, 0, 32))
local flyButton = makeButton(panel, "FLIGHT: OFF", UDim2.fromOffset(10, 82), UDim2.new(1, -20, 0, 32))
local upButton = makeButton(panel, "▲ UP", UDim2.fromOffset(10, 120), UDim2.new(0.5, -15, 0, 30))
local downButton = makeButton(panel, "▼ DOWN", UDim2.new(0.5, 5, 0, 120), UDim2.new(0.5, -15, 0, 30))

local reopen = makeButton(gui, "RF", UDim2.new(0, 18, 0.45, -20), UDim2.fromOffset(44, 40))
reopen.Visible = false
reopen.BackgroundColor3 = Color3.fromRGB(35, 100, 210)
reopen.TextSize = 14

local function setAuto(state)
    autoCollect = state
    autoButton.Text = autoCollect and "AUTO: ON" or "AUTO: OFF"
    autoButton.BackgroundColor3 = autoCollect and Color3.fromRGB(35, 135, 85) or Color3.fromRGB(53, 65, 88)
    toggleEvent:FireServer(autoCollect)
end

local function stopFlight()
    flying = false
    vertical = 0
    if flightConnection then flightConnection:Disconnect(); flightConnection = nil end
    if velocity then velocity:Destroy(); velocity = nil end
    if attachment then attachment:Destroy(); attachment = nil end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
    flyButton.Text = "FLIGHT: OFF"
    flyButton.BackgroundColor3 = Color3.fromRGB(53, 65, 88)
end

local function startFlight()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    flying = true
    flyButton.Text = "FLIGHT: ON"
    flyButton.BackgroundColor3 = Color3.fromRGB(35, 135, 85)

    attachment = Instance.new("Attachment")
    attachment.Name = "RooflineFlightAttachment"
    attachment.Parent = root

    velocity = Instance.new("LinearVelocity")
    velocity.Name = "RooflineFlightVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.MaxForce = math.huge
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = root

    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    flightConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent then stopFlight(); return end

        local move = humanoid.MoveDirection
        if not UserInputService.TouchEnabled then
            local camera = workspace.CurrentCamera
            local direction = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
            move = Vector3.new(direction.X, 0, direction.Z)
            if move.Magnitude > 1 then move = move.Unit end
            local y = 0
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then y += 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then y -= 1 end
            vertical = y
        end

        velocity.VectorVelocity = Vector3.new(move.X, vertical, move.Z) * flightSpeed
    end)
end

local function toggleFlight()
    if flying then stopFlight() else startFlight() end
end

autoButton.Activated:Connect(function() setAuto(not autoCollect) end)
flyButton.Activated:Connect(toggleFlight)

local function bindVertical(button, value)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            vertical = value
        end
    end)
    local function release(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            if vertical == value then vertical = 0 end
        end
    end
    button.InputEnded:Connect(release)
    UserInputService.InputEnded:Connect(release)
end
bindVertical(upButton, 1)
bindVertical(downButton, -1)

minimize.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)
hide.Activated:Connect(function()
    panel.Visible = false
    reopen.Visible = true
end)
reopen.Activated:Connect(function()
    panel.Visible = true
    reopen.Visible = false
end)

-- Drag the panel by its top bar; works with mouse and touch.
local dragging = false
local dragStart
local startPosition
local activeInput

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        activeInput = input
    end
end)

top.InputEnded:Connect(function(input)
    if input == activeInput then dragging = false; activeInput = nil end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.G then setAuto(not autoCollect) end
    if input.KeyCode == Enum.KeyCode.F then toggleFlight() end
end)

player.CharacterAdded:Connect(function()
    if flying then stopFlight() end
end)
