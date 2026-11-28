AddCSLuaFile()

fh.RegisterRoundType("springtrap", 1, function()
	local players = player.GetAll()
		
	players = fh.GetEarnedKillers(players)
	
	if players then
		local chosenPlayer = players[1]
		
		GiveKiller(chosenPlayer, "pill_springtrap", true)
		
		chosenPlayer.lobbyFreeze = true
		chosenPlayer:ReturnToSpawn()
	end
	
	RandomTaser()
	
	freezeAnimatronics()
end, 20, 6, 18)

fh.AddRoundMusic(1, "music/freeze_timer_springtrap.wav")

if CLIENT then return end

hook.Add("fh_postendgame", "springtrap_win_dance", function(victory, anims)
	if victory then
		local win_location, win_camera = FindSuitableVictoryPos()
		local springtrap_ply = fh.GetActiveUsedKiller("pill_springtrap")
		
		if not IsValid(win_location) or not IsValid(win_camera) then return end
		
		if fh.GetRoundType() == 1 and springtrap_ply then
			
			timer.Simple(0.5, function()
				for _, p in player.Iterator() do
					p:ScreenFade( SCREENFADE.OUT, Color( 0, 0, 0, 255 ), 0.5, 0 )
				end
			end)
			
			timer.Simple(1, function()
				local ent = pills.getMappedEnt(springtrap_ply)
				
				local angs = win_location:GetAngles()
				
				springtrap_ply:SetPos(win_location:GetPos())
				springtrap_ply:SetEyeAngles(angs)
				springtrap_ply:SetRenderAngles(angs)
				ent:SetUseForceAngles(true)
				ent:SetForceAngles(angs)
				
				for _, p in player.Iterator() do
					p:SetViewEntity(win_camera)
					p:SetFOV(65, 2)
					
					p:ScreenFade( SCREENFADE.IN, Color( 0, 0, 0, 255 ), 1, 0 )
				end
				
				hook.Add( "SetupPlayerVisibility", "fh_wincamera", function( ply, viewEntity )
					if not IsValid(win_camera) then hook.Remove("SetupPlayerVisibility", "fh_wincamera") return end
					if viewEntity:IsValid() and !viewEntity:TestPVS( win_camera ) then
						AddOriginToPVS( win_camera:GetPos() )
					end
				end )
				
				net.Start("fh_play_sound")
				net.WriteString("#music/rampage.mp3")
				net.Broadcast()
				
				timer.Simple(0, function()
					ent:PillAnim("egypt", true)
					springtrap_ply:Lock()
					ent.animLoop = true
					
					-- ну ещё раз на всякий
					springtrap_ply:SetEyeAngles(angs)
					springtrap_ply:SetRenderAngles(angs)
					ent:SetAngles(angs)
				end)
			end)
			
			return 13
		end
	end
end)