local MarketPlace = game:GetService("MarketplaceService")
local plrMonsters = game.Workspace.PlrMonsters
local FixCamera = game.ReplicatedStorage.MainRemotes.FixCamera

game.ReplicatedStorage.MainRemotes.BeMonster.OnServerEvent:Connect(function(plr,bool)
	if not MarketPlace:UserOwnsGamePassAsync(plr.UserId,105199685) then
		MarketPlace:PromptGamePassPurchase(plr,105199685)
	else
		if bool == true then
			if plrMonsters:FindFirstChild(plr.Name) then
				plrMonsters[plr.Name]:Destroy()
			end
			local NewMonster = game.ReplicatedStorage.BeMonster:Clone()
			NewMonster.Name = plr.Name
			NewMonster:SetPrimaryPartCFrame(game.Workspace.BeMonsterSpawn.CFrame)
			plr.Character = NewMonster
			NewMonster.Parent = plrMonsters
			--NewMonster:SetNetworkOwner(plr)
			
			--plr.Character = NewMonster
			FixCamera:FireClient(plr,NewMonster)

		else
			if plrMonsters:FindFirstChild(plr.Name) then
				plrMonsters[plr.Name]:Destroy()
			end
			plr:LoadCharacter()
			plr.Character:SetPrimaryPartCFrame(game.Workspace.Maps.NightOne.SpawnPart.CFrame)
			FixCamera:FireClient(plr)
		end
	end
end)