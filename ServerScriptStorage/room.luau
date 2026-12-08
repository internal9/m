const ReplStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")

const room_templates = ServerStorage.Rooms:GetChildren()
const rooms = workspace.Rooms

local function new_room(start_cf)
  const room = room_templates[math.random(1, #room_templates)]:Clone()
  room.Doors.Start.Label.Text = 
  room:PivotTo(start_cf)
end

local function init()
  for _, room_template in room_templates do
    room_template.PrimaryPart = room_template.start
  end
  new_room(workspace.start_room.exits[1].CFrame)
end
init()
