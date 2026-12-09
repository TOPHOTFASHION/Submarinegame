local Remote = game.ReplicatedStorage.MainRemotes.PurchaseRemote
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local BadgeModule = require(game.ServerStorage.ServerModules.BadgeModule)

local purchaseHistoryStore = DataStoreService:GetDataStore("PurchaseHistory")

local productFunctions = {}

local TimeIds = {
	[1.5] = 1338719988,
	[2.5] = 1284467481,
	[3] = 1284467594,
	[3.5] = 1284468083,
	[4] = 1284467883
}

local function ResetBackpack(plr)
	for i, v in pairs(game.ReplicatedStorage.Results.PlrOwned:GetChildren()) do
		if not plr.Backpack:FindFirstChild(v.Name) then
			local New = game.ServerStorage.Tools[v.Name]:Clone()
			New.Parent = plr.Backpack
		end
	end
	game.ReplicatedStorage.Results.PlrOwned:ClearAllChildren()
end

local function ResetNight(plr,hour,minute)
	ResetBackpack(plr)
	
	game.ReplicatedStorage.MainValues.KeepTicking.Value = true

	plr.Character:SetPrimaryPartCFrame(game.Workspace.Maps.NightOne.SpawnPart.CFrame)
	
	if game.Workspace:FindFirstChild("Monster") then
		game.Workspace.Monster.Parent = game.ReplicatedStorage
	end
	game.ReplicatedStorage.MainRemotes.ReviveFunction:Invoke(hour,minute)
end
--[[Revivals]]
--1:30
productFunctions[1338719988] = function(receipt, player)
	game.ReplicatedStorage.MainRemotes.ClientRemote:FireClient(player,"Revived")
	game.ReplicatedStorage.Results.Time.Value = 1.5
	ResetNight(player,1,30)

	return true
end
--2:30
productFunctions[1284467481] = function(receipt, player)
	game.ReplicatedStorage.MainRemotes.ClientRemote:FireClient(player,"Revived")
	game.ReplicatedStorage.Results.Time.Value = 2.45
	ResetNight(player,2,27)
	
	return true
end
--3:00
productFunctions[1284467594] = function(receipt, player)
	game.ReplicatedStorage.MainRemotes.ClientRemote:FireClient(player,"Revived")
	game.ReplicatedStorage.Results.Time.Value = 2.95
	ResetNight(player,2,57)

	return true
end
--3:30
productFunctions[1284468083] = function(receipt, player)
	game.ReplicatedStorage.MainRemotes.ClientRemote:FireClient(player,"Revived")
	game.ReplicatedStorage.Results.Time.Value = 3.45
	ResetNight(player,3,27)

	return true
end
--4:00
productFunctions[1284467883] = function(receipt, player)
	game.ReplicatedStorage.MainRemotes.ClientRemote:FireClient(player,"Revived")
	game.ReplicatedStorage.Results.Time.Value = 3.95
	ResetNight(player,3,57)

	return true
end

--[[Donations]]
--10 Robux
productFunctions[1283609009] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 10
	return true
end
--25 Robux
productFunctions[1283609125] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 25
	return true
end
--50 Robux
productFunctions[1283609268] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 50
	return true
end
--100 Robux
productFunctions[1283609369] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 100
	return true
end
--250 Robux
productFunctions[1283609482] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 100
	return true
end
--500 Robux
productFunctions[1283609574] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 500
	return true
end
--1000 Robux
productFunctions[1283609828] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 1000
	return true
end
--10000 Robux
productFunctions[1283609963] = function(receipt, player)
	BadgeModule.awardBadge(player,2127132051)

	game.ReplicatedStorage.PlrData:WaitForChild(player.Name).Donated.Value += 10000
	return true
end

--[[Core Function]]
local function processReceipt(receiptInfo)

	local playerProductKey = receiptInfo.PlayerId .. "_" .. receiptInfo.PurchaseId
	local purchased = false
	local success, errorMessage = pcall(function()
		purchased = purchaseHistoryStore:GetAsync(playerProductKey)
	end)
	
	if success and purchased then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	elseif not success then
		error("Data store error:" .. errorMessage)
	end

	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local handler = productFunctions[receiptInfo.ProductId]

	local success, result = pcall(handler, receiptInfo, player)
	if not success or not result then
		warn("Error occurred while processing a product purchase")
		print("\nProductId:", receiptInfo.ProductId)
		print("\nPlayer:", player)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local success, errorMessage = pcall(function()
		purchaseHistoryStore:SetAsync(playerProductKey, true)
	end)
	if not success then
		error("Cannot save purchase data: " .. errorMessage)
	end

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

MarketplaceService.ProcessReceipt = processReceipt

Remote.OnServerEvent:Connect(function(plr,action,id)
	if action == "Product" then
		MarketplaceService:PromptProductPurchase(plr, id)
	elseif action == "Revive" then
		local PlrFolder = game.ReplicatedStorage.PlrData:FindFirstChild(plr.Name)
		if PlrFolder then
			if TimeIds[PlrFolder.SurvivedUntil.Value] ~= nil then
				MarketplaceService:PromptProductPurchase(plr, TimeIds[PlrFolder.SurvivedUntil.Value])
			end
		end
	else
		MarketplaceService:PromptGamePassPurchase(plr,id)
	end
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, pass_id, was_purchased)
	if was_purchased == true then
		if pass_id == 81177604 then
			local Radio = game.ReplicatedStorage.Radio:Clone()
			Radio.Parent = player.Backpack
		elseif pass_id == 81177284 then
			BadgeModule.awardBadge(player,2128359650)
		end
	end
end)
--[[
game.ReplicatedStorage.MainRemotes.DeathFunction.OnInvoke = function(plr)
	local PlrFolder = game.ReplicatedStorage.PlrData:FindFirstChild(plr.Name)
	if PlrFolder then
		if TimeIds[PlrFolder.SurvivedUntil.Value] ~= nil then
			MarketplaceService:PromptProductPurchase(plr, TimeIds[PlrFolder.SurvivedUntil.Value])
		end
	end
end]]