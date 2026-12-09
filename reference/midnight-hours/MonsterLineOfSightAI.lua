local p = game:GetService("PathfindingService")
local path = p:CreatePath()
local root = script.Parent:WaitForChild("HumanoidRootPart")

local tween = game:GetService("TweenService")

local runService = game:GetService("RunService")
local heartbeat = runService.Heartbeat

function findNearestTorso(pos)
	local list = game.Workspace:GetChildren()
	local torso = nil
	local dist = 1000
	local temp = nil
	local human = nil
	local temp2 = nil
	for x = 1, #list do
		temp2 = list[x]
		if temp2 and temp2.Parent and (temp2.className == "Model") and (temp2 ~= script.Parent) then
			temp = temp2:findFirstChild("HumanoidRootPart")
			human = temp2:findFirstChild("Humanoid")
			if (temp ~= nil) and (human ~= nil) and (human.Health > 0) and (temp.Position.Y < 15) and (temp.Position.Y > 0) then
				if (temp.Position - pos).magnitude < dist then
					torso = temp
					dist = (temp.Position - pos).magnitude
				end
			end
		end
	end
	return torso
end

local lerp = CFrame.new().lerp
local cfVal = Instance.new("CFrameValue",script)
cfVal.Value = root.CFrame

local function tweenToPosition(pos,delta)
	pos = Vector3.new(pos.X,5,pos.Z)
	local currpos = root.Position
	local pos = Vector3.new(pos.X,currpos.Y,pos.Z)
	local dir = (pos-currpos).Unit
	
	local cf = CFrame.new(pos,pos + dir)
	cfVal.Value = cf
	return
end

local killAnim = script.Parent:WaitForChild("Humanoid"):LoadAnimation(script:WaitForChild("kill"))
local idleAnim = script.Parent:WaitForChild("Humanoid"):LoadAnimation(script:WaitForChild("anim"))
local debounce = false

local function kill(char)
	debounce = true
	char.Humanoid.WalkSpeed = 0
	
	cfVal.Value = CFrame.new(root.Position + root.CFrame.LookVector * 4,root.Position)
	killAnim:Play()
	
	
	
	wait(2)
	debounce = false
	char.Humanoid.Health = 0
end

wait(2)

idleAnim:Play()
idleAnim:AdjustSpeed(2)

heartbeat:Connect(function(dt)
	if debounce then
		return
	end
	local target = findNearestTorso(root.Position)
	
	if target ~= nil then
		local dir = (target.Position - root.Position).Unit
		local ray = Ray.new(root.Position,dir * 100)
		local part,pos = workspace:FindPartOnRayWithIgnoreList(ray,{script.Parent},false,true)
		
		if part and pos and part.Parent == target.Parent then
			local currpos = root.Position
			local pos = Vector3.new(target.Position.X,currpos.Y,target.Position.Z)
			local dir = (pos-currpos).Unit
			
			tweenToPosition(currpos + (dir * 3),dt)
			
			--script.Parent.Humanoid:MoveTo(target.Position)
			script.Parent.Humanoid.WalkSpeed = 30
			if (target.Position - root.Position).Magnitude <= 5 then
				print("Killing Target")
				kill(target.Parent)
			end
		elseif part then
			script.Parent.Humanoid.WalkSpeed = 30 + ((#game.Players:GetChildren()-1)*5)
			path:ComputeAsync(root.Position,target.Position)
			
			if target and target.Parent and path.Status == Enum.PathStatus.Success then
				local points = path:GetWaypoints()
				local pos = (points[2] or points[1]).Position
				tweenToPosition(pos,dt)
			end
		end
	end
end)

cfVal.Changed:Connect(function()
	local v = cfVal.Value
	if (root.Position - v.Position).Magnitude > 5 or v.Position.Y < 1 then
		warn("Too far to tween lol")
		return
	else
		local speed = math.clamp(16/script.Parent.Humanoid.WalkSpeed,0.01,1)
		local ti = TweenInfo.new(speed)
		tween:Create(root,ti,{CFrame = v}):Play()
	end
end)