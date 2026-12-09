--// Type Definitions.

type Array<Type> = {[number] : Type};
type Dictionary<Type> = {[string] : Type};

--// Class Initalization.

local Bot = {};
Bot.__index = Bot;

local PathfindingService = game:GetService("PathfindingService")
local PlayersService = game:GetService("Players")

--// Variables.


--// Functions


--// Constructor.

function Bot.New(Character)
	--// Initalize an empty table.
	local self : {[any] : any?} = {}
	
	--// Setup the new table.
	self.ClassType = "Bot"
	
	self.Character = Character
	self.Humanoid = nil
	self.HumanoidRootPart = nil
	self.Animator = nil
	self.Animations = {}
	self.Name = "Bot"
	
	self.Path = PathfindingService:CreatePath({
		AgentRadius = 1,
		AgentHeight = 2,
		AgentCanJump = false,
		WaypointSpacing = 4,
	})
	
	self.Waypoints = nil
	self.NextWaypointIndex = nil
	self.ReachedConnection = nil
	self.BlockedConnection = nil
	
	self.Target = nil -- Character
	self.TargetPart = nil -- Part
	
	self.Attacking = false
	
	self.LastCalculation = os.clock()
	
	--// Update the table's metatable.
	return (setmetatable(self, Bot))
end

--// Methods.

function Bot:CancelLastPath()
	if self.ReachedConnection then
		self.ReachedConnection:Disconnect()
		self.ReachedConnection = nil
	end
	
	if self.BlockedConnection then
		self.BlockedConnection:Disconnect()
		self.BlockedConnection = nil
	end
end

function Bot:FollowPath(Destination)
	local success, errorMessage = pcall(function()
		self.Path:ComputeAsync(self.Character.PrimaryPart.Position, Destination)
	end)

	if success and self.Path.Status == Enum.PathStatus.Success then
		-- Get the Path Waypoints
		self.Waypoints = self.Path:GetWaypoints()

		-- Detect if Path becomes blocked
		self.BlockedConnection = self.Path.Blocked:Connect(function(blockedWaypointIndex)
			-- Check if the obstacle is further down the Path
			if blockedWaypointIndex >= self.NextWaypointIndex then
				-- Stop detecting Path blockage until Path is re-computed
				self.BlockedConnection:Disconnect()
				-- Call function to re-compute new Path
				self:FollowPath(Destination)
			end
		end)

		-- Detect when movement to next waypoint is complete
		if not self.ReachedConnection then
			self.ReachedConnection = self.Humanoid.MoveToFinished:Connect(function(reached)
				if reached and self.NextWaypointIndex < #self.Waypoints then
					-- Increase waypoint index and move to next waypoint
					self.NextWaypointIndex += 1
					self.Humanoid:MoveTo(self.Waypoints[self.NextWaypointIndex].Position)
				else
					self.ReachedConnection:Disconnect()
					self.BlockedConnection:Disconnect()
				end
			end)
		end

		-- Initially move to second waypoint (first waypoint is Path start; skip it)
		self.NextWaypointIndex = 3
		
		if self.Waypoints[self.NextWaypointIndex] then
			self.Humanoid:MoveTo(self.Waypoints[self.NextWaypointIndex].Position)
		else
			self.Humanoid:MoveTo(self.TargetPart.Position)
		end
		
	else
		warn("Path not computed!", errorMessage)
	end
end

function Bot:CalculateTarget()
	local ClosestDistance = 100000
	local ClosestTarget = nil
	local ClosestTargetPart = nil
	
	for _, Child in ipairs(workspace:GetChildren()) do
		if Child == self.Character then
			continue
		end
		
		local Humanoid = Child:FindFirstChild("Humanoid")
		
		if Humanoid and Humanoid.Health > 0 and not Child:GetAttribute("Immune") then
			local HumanoidRootPart = Child:FindFirstChild("HumanoidRootPart")
			local Distance = HumanoidRootPart and (self.HumanoidRootPart.Position - HumanoidRootPart.Position).Magnitude
			
			if HumanoidRootPart and Distance < ClosestDistance then
				ClosestDistance = Distance
				ClosestTarget = Child
				ClosestTargetPart = HumanoidRootPart
			end
		end
	end
	
	self.Target = ClosestTarget
	self.TargetPart = ClosestTargetPart
end

function Bot:ContinueChase()
	if self.Humanoid and self.Humanoid.Health > 0 then
		if not self.Target or not self.Target.Parent or not self.Target:FindFirstChild("Humanoid") or self.Target.Humanoid.Health <= 0 then
			self:CalculateTarget()
		end

		if self.Target then
			self:CancelLastPath()
			self:FollowPath(self.TargetPart.Position)
		end
	end
end

function Bot:AttemptAttack()
	if not self.Target or not self.TargetPart or not self.TargetPart.Parent or not self.Target.Parent then
		return
	end
	
	local Origin = self.HumanoidRootPart.Position
	local Position = self.TargetPart.Position
	local Direction = (Position - Origin).Unit * 5
	
	local RaycastParameters = RaycastParams.new()
	RaycastParameters.FilterDescendantsInstances = {self.Character}
	
	local RaycastResult = workspace:Raycast(Origin, Direction)
	
	if RaycastResult then
		local Hit = RaycastResult.Instance
		
		local Character = Hit.Parent
		local Humanoid = Character and Character:FindFirstChild("Humanoid")
		
		if Humanoid and Humanoid ~= self.Humanoid then
			self.Attacking = true
			Humanoid.WalkSpeed = 0
			
			self.HumanoidRootPart.Anchored = true
			self.HumanoidRootPart.CFrame = CFrame.new(Position - Direction, Position)
			self.Animations.Kill:Play()
			self.HumanoidRootPart.Step:Stop()
			
			task.delay(2, function()
				print("Some other way.")
				Humanoid.Health = 0
				self.Attacking = false
				self.HumanoidRootPart.Anchored = false
				self.HumanoidRootPart.Step:Play()
			end)
		end
	end
end

function Bot:Step()
	if not self.Humanoid or self.Humanoid.Health <= 0 or self.Attacking then
		return
	end
	
	local Time = os.clock()

	if Time - self.LastCalculation >= 1/5 then
		self.LastCalculation = Time
		self:ContinueChase()

		self:AttemptAttack()
	end
end

function Bot:Spawn()
	self.Humanoid = self.Character:WaitForChild("Humanoid")
	self.HumanoidRootPart = self.Character:WaitForChild("HumanoidRootPart")
	self.Animator = self.Humanoid:WaitForChild("Animator")
	
	for _, Anim in ipairs(script.Animations:GetChildren()) do
		self.Animations[Anim.Name] = self.Animator:LoadAnimation(Anim)
	end
	
	self.Animations.Move:Play()
	self.HumanoidRootPart.Step:Play()
end

--// Finalize Class.

return (Bot);