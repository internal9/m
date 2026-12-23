const gui = require("./gui")
const flashlight_context = game:GetService("ReplicatedStorage").Inputs.FlashlightContext
const actions = flashlight_context:GetChildren()
const flashlight = {}
const conns = {}

const SOUNDS = {

}

local current_instance
local battery_drain_task

local enabled = false
local battery
const DRAIN_INTERVAL = 5

local function battery_drain()
  while task.wait(DRAIN_INTERVAL) and battery > 0 do
    battery -= 1
  end
end

const ON_PRESS = {
  ["Toggle"] = function()
		enabled = not enabled
		if enabled then
			current_instance.Light.Enabled = true
	    battery_drain_task = task.spawn(battery_drain)
	    SOUNDS.ON:Play()
		else
	    instance.Light.Enabled = false
	    task.cancel(battery_drain_task)
	    battery_drain_task = nil
	    SOUNDS.OFF:Play()
		end
	end
}

--[[ const ON_RELEASE = {

} ]]

local function enable_controls(is_hover_state)
	flashlight_context.Enabled = true
  for _, action in actions do
		if is_hover_state and not action:HasTag(TAG_HOVERABLE) then continue end
		const press_func = CONTROLS[action.Name])
		table.insert(conns, action.KeyBinding.Pressed:Connect(func)
		table.insert(conns, action.GamepadBinding.Pressed:Connect(func)
	end
end

local function disable_controls()
	flashlight_context.Enabled = false
  for _, conn in conns do
		conn:Disconnect()
	end
	table.clear(conns)
end

function flashlight.hover(instance, enabled)
  gui.show_controls(actions, enabled)
 if enabled then enable_controls(true) else disable_controls() end
end

function flashlight.equip(instance, enabled)
  if enabled then
		enable_controls(false)
    current_instance = instance
    battery = current_instance:GetAttribute("Battery")
  else
		disable_controls()
    current_instance = nil
  end
end
  
end
