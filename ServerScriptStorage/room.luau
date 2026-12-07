const ReplStorage = game:GetService("ReplicatedStorage")
const ServerStorage = game:GetService("ServerStorage")

const rooms = ServerStorage.Rooms:GetChildren()
local room_end_cf

local function newroom()
  const room = rooms[math.random(1, #rooms)]
end

local function init()

end
init()
