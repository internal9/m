const RunService = game:GetService("RunService")
const CollectionService = game:GetService("CollectionService")
const UserInputService = game:GetService("UserInputService")
const Players = game:GetService("Players")

const player = Players.LocalPlayer
const camera = workspace.CurrentCamera
const MAX_DISTANCE = 20
const TAG_INTERACTABLE = "Interactable"

const rayparams = RaycastParams.new()
rayparams.FilterType = Enum.RaycastFilterType.Include
rayparams.FilterDescendantsInstances = CollectionService:GetTagged(TAG_INTERACTABLE)

local currentTarget = nil

local function mousetarget()
	const mousepos = UserInputService:GetMouseLocation()
	const unitray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)
  const result = workspace:Raycast(unitRay.Origin, unitRay.Direction * MAX_DISTANCE, rayParams)
	return result and result.Instance or nil
end

-- Check what the mouse is hovering over every frame
RunService.RenderStepped:Connect(function()
	const hitPart = getMouseTarget()

	if hitPart == currentTarget then return end
		currentTarget = hitPart
		if currentTarget and currentTarget:HasTag("Interactable") then
			print("Hovering over:", currentTarget.Name)
			-- Add Highlight or UI prompt logic here
	  end
end)

-- Detect click to interact
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if currentTarget and currentTarget:HasTag(TAG_INTERACTABLE) then
			print("Interacted with:", currentTarget.Name)
			-- Fire a RemoteEvent to the server here to validate and run the action
		end
	end
end)

local function init()
  CollectionService:GetInstanceAddedSignal(TAG_INTERACTABLE):Connect(function()

  end)
end
init()
