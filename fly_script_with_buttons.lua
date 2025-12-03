-- =================================================================
-- Script de Vuelo para Desarrolladores v2 (con botones en pantalla)
-- =================================================================

-- // SERVICIOS Y VARIABLES //
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- GUI
local mainButton = script.Parent
local screenGui = mainButton.Parent
local controlsFrame = screenGui:WaitForChild("ControlesVuelo") -- El Frame que contiene los botones

-- Botones de movimiento
local btnAdelante = controlsFrame:WaitForChild("Adelante")
local btnAtras = controlsFrame:WaitForChild("Atras")
local btnIzquierda = controlsFrame:WaitForChild("Izquierda")
local btnDerecha = controlsFrame:WaitForChild("Derecha")
local btnArriba = controlsFrame:WaitForChild("Arriba")
local btnAbajo = controlsFrame:WaitForChild("Abajo")

-- Estado de vuelo
local isFlying = false
local flySpeed = 50
local bodyGyro = nil
local bodyVelocity = nil

-- Estado de los botones de movimiento (para el ratón)
local moveStates = {
	adelante = false,
	atras = false,
	izquierda = false,
	derecha = false,
	arriba = false,
	abajo = false
}

-- // FUNCIONES //

local function startFlying()
	if not humanoid or humanoid:GetState() == Enum.HumanoidStateType.Dead then return end

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Parent = rootPart
	bodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
	bodyGyro.CFrame = rootPart.CFrame

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Parent = rootPart
	bodyVelocity.MaxForce = Vector3.new(400000, 400000, 400000)
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)

	isFlying = true
	mainButton.Text = "Volando (ON)"
	controlsFrame.Visible = true -- Muestra los botones de control
end

local function stopFlying()
	if bodyGyro then bodyGyro:Destroy() end
	if bodyVelocity then bodyVelocity:Destroy() end
	bodyGyro, bodyVelocity = nil, nil
	
	if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	isFlying = false
	mainButton.Text = "Volar (OFF)"
	controlsFrame.Visible = false -- Oculta los botones de control
end

local function toggleFly()
	if isFlying then
		stopFlying()
	else
		startFlying()
	end
end

-- Conectar los eventos de los botones en pantalla
local function setupMouseControls(button, stateKey)
	button.MouseButton1Down:Connect(function()
		moveStates[stateKey] = true
	end)
	button.MouseButton1Up:Connect(function()
		moveStates[stateKey] = false
	end)
	button.MouseLeave:Connect(function()
		moveStates[stateKey] = false
	end)
end

setupMouseControls(btnAdelante, "adelante")
setupMouseControls(btnAtras, "atras")
setupMouseControls(btnIzquierda, "izquierda")
setupMouseControls(btnDerecha, "derecha")
setupMouseControls(btnArriba, "arriba")
setupMouseControls(btnAbajo, "abajo")


-- Bucle principal para actualizar el movimiento (se ejecuta cada fotograma)
RunService.RenderStepped:Connect(function()
	if not isFlying or not bodyVelocity then return end

	local moveVector = Vector3.new(0, 0, 0)
	
	-- Comprobar teclado Y botones en pantalla
	if UserInputService:IsKeyDown(Enum.KeyCode.W) or moveStates.adelante then
		moveVector += Vector3.new(0, 0, -1)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) or moveStates.atras then
		moveVector += Vector3.new(0, 0, 1)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or moveStates.izquierda then
		moveVector += Vector3.new(-1, 0, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or moveStates.derecha then
		moveVector += Vector3.new(1, 0, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.E) or moveStates.arriba then
		moveVector += Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Q) or moveStates.abajo then
		moveVector += Vector3.new(0, -1, 0)
	end

	-- Aplicar velocidad relativa a la cámara
	if moveVector.Magnitude > 0 then
		local cameraCFrame = workspace.CurrentCamera.CFrame
		bodyVelocity.Velocity = (cameraCFrame:VectorToWorldSpace(moveVector.Unit) * flySpeed)
	else
		bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	end
end)


-- // CONEXIONES DE EVENTOS INICIALES //

mainButton.MouseButton1Click:Connect(toggleFly)

humanoid.Died:Connect(function()
	if isFlying then stopFlying() end
end)

-- Estado inicial
stopFlying()
