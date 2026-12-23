const gui = require("./gui")
const door = {}

const SOUNDS = {

}

const CONTROLS = {
  [Enum.UserInputType.MouseButton1]
}

local current_instance
local battery_drain_task

function door.hover(instance, enabled)
  gui.show_controls(enabled)
end

function door.equip(instance, enabled)
  if enabled then
    current_instance = instance
    current_instance.Light.Enabled = true
    battery_drain_task = task.spawn(battery_drain)
    SOUNDS.ON:Play()
  else
    instance.Light.Enabled = false
    current_instance = nil
    task.cancel(battery_drain_task)
    battery_drain_task = nil
    SOUNDS.OFF:Play()
  end
end
  
