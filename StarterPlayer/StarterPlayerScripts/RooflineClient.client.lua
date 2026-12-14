-- StarterPlayer/StarterPlayerScripts/RooflineClient.client.lua
-- G: toggle auto-collect. F: toggle flight. WASD: move. Space: up. LeftControl: down.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local toggleEvent = ReplicatedStorage:WaitForChild("RooflineToggleAutoCollect")

local autoCollect = false
local flying = false
local flightSpeed = 65

local attachment
local velocity
local flightConnection

local function stopFlight()
    flying = false
    if flightConnection then
        flightConnection:Disconnect()
        flightConnection = nil
    end
    if velocity then velocity:Destroy(); velocity = nil end
    if attachment then attachment:Destroy(); attachment = nil end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
end

local function startFlight()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    flying = true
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
        if not flying or not root.Parent then
            stopFlight()
            return
        end

        local camera = workspace.CurrentCamera
        local direction = Vector3.zero

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction -= Vector3.yAxis end

        if direction.Magnitude > 0 then
            direction = direction.Unit
        end
        velocity.VectorVelocity = direction * flightSpeed
    end)
end

local function toggleFlight()
    if flying then
        stopFlight()
    else
        startFlight()
    end
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.G then
        autoCollect = not autoCollect
        toggleEvent:FireServer(autoCollect)
        print("Roofline auto-collect:", autoCollect and "ON" or "OFF")
    elseif input.KeyCode == Enum.KeyCode.F then
        toggleFlight()
        print("Roofline flight:", flying and "ON" or "OFF")
    end
end)

player.CharacterAdded:Connect(function()
    if flying then stopFlight() end
end)
