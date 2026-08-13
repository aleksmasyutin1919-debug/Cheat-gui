local Players = game:Service("Players")
local UserInputService = game:Service("UserInputService")
local RunService = game:Service("RunService")
local ReplicatedStorage = game:Service("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Элементы интерфейса (настройте пути к вашим кнопкам)
local frame = script.Parent:WaitForChild("Frame")
local speedInput = frame:WaitForChild("SpeedInput") -- Поле ввода скорости
local jumpInput = frame:WaitForChild("JumpInput") -- Поле ввода прыжка
local flyBtn = frame:WaitForChild("FlyButton") -- Кнопка полета
local knifeBtn = frame:WaitForChild("KnifeButton") -- Кнопка ножа
local killAllBtn = frame:WaitForChild("KillAllButton") -- Кнопка убить всех

-- Удаленные события для связи с сервером (создайте их в ReplicatedStorage)
local GiveKnifeEvent = ReplicatedStorage:WaitForChild("GiveKnife")
local KillAllEvent = ReplicatedStorage:WaitForChild("KillAll")

local isFlying = false
local flySpeed = 50
local bv, bg

-- Изменение скорости и прыжка при вводе текста
speedInput.FocusLost:Connect(function(enterPressed)
	local val = tonumber(speedInput.Text)
	if val then
		humanoid.WalkSpeed = math.clamp(val, 1, 1000)
		flySpeed = math.clamp(val, 1, 1000) -- Скорость полета тоже меняется
	end
end)

jumpInput.FocusLost:Connect(function(enterPressed)
	local val = tonumber(jumpInput.Text)
	if val then
		humanoid.JumpPower = math.clamp(val, 1, 1000)
		humanoid.UseJumpPower = true -- Включаем кастомную силу прыжка
	end
end)

-- Логика полета
local function toggleFly()
	isFlying = not isFlying
	if isFlying then
		humanoid.PlatformStand = true
		bv = Instance.new("BodyVelocity", rootPart)
		bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bg = Instance.new("BodyGyro", rootPart)
		bg.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	else
		humanoid.PlatformStand = false
		if bv then bv:Destroy() end
		if bg then bg:Destroy() end
	end
end

flyBtn.MouseButton1Click:Connect(toggleFly)

RunService.RenderStepped:Connect(function()
	if not isFlying then return end
	local camera = workspace.CurrentCamera
	if humanoid.MoveDirection.Magnitude > 0 then
		bv.Velocity = camera.CFrame.LookVector * flySpeed
	else
		bv.Velocity = Vector3.new(0, 0, 0)
	end
	bg.CFrame = camera.CFrame
end)

-- Запросы к серверу на выдачу ножа и убийство
knifeBtn.MouseButton1Click:Connect(function()
	GiveKnifeEvent:FireServer()
end)

killAllBtn.MouseButton1Click:Connect(function()
	KillAllEvent:FireServer()
end)
