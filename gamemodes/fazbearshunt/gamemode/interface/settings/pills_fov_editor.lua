settings.pillsFovEditorData = settings.pillsFovEditorData or {}

local defaultVM = "v_freddy"
local curVM = defaultVM
local curCvar

local DEFAULT_PATH = "models/speps/vm/oldfreddy.mdl"

local dark = Material("vgui/black")

local function ApplyChanges(e, model, swep)
	e:SetModel(model)
	
	if swep.Skin then e:SetSkin(swep.Skin) else e:SetSkin(0) end
	if swep.Bodygroup then e:SetBodygroup(e:FindBodygroupByName(swep.Bodygroup), 1) else e:SetBodyGroups("00000000000000000000000000000000") end
		
	local seq = e:LookupSequence("idle")
	if seq == -1 then return end

	e:ResetSequence(seq)
	e:SetCycle(0)
	e:SetPlaybackRate(1)
end
local def_minview = Vector(15,5,-6)

hook.Remove("PreDrawEffects", "pillsFovEditor")

local ent = ClientsideModel(DEFAULT_PATH, RENDERGROUP_VIEWMODEL)
ent:SetNoDraw(true)

local function GetViewModelFOV(fov, scrw, scrh) -- это пиздец
	local aspect = scrw / scrh
	local scale = aspect / (4 / 3)

	return math.deg(math.atan(math.tan(math.rad(fov * .5)) * scale) * 2)
end

function settings.OpenPillsFovEditor()
	if IsValid(currentRender) then
		currentRender:Remove()
		currentRender = nil
	end
	
	local min_vms = GetConVar("cl_use_min_viewmodels")
	
	local myself = LocalPlayer()
	local mfov = myself:GetFOV()

	if not IsValid(ent) then return end
	
	local data = settings.pillsFovEditorData[curVM]
	local curCvar = data.cvar and GetConVar(data.cvar)
	local fov = curCvar:GetFloat()
	
	local seq = ent:LookupSequence("idle")
	if seq == -1 then return end

	ent:ResetSequence(seq)
	ent:SetCycle(0)
	ent:SetPlaybackRate(1)

	local duration = ent:SequenceDuration(seq)
	if duration <= 0 then duration = 1 end
	
	duration = duration + 5
	
	local frame = vgui.Create("DFrame")
	frame:SetPos(100, 100)
	frame:SetSize(600, 300)
	frame:SetTitle("#fazhunt.anims_vm_fov")
	frame:MakePopup()
	frame.OnRemove = function()
		frame:Remove()
		hook.Remove("PreDrawEffects", "pillsFovEditor")
	end
	
	local fovslider = vgui.Create( "DNumSlider", frame )
	fovslider:SetPos( 24, 24 )
	fovslider:SetSize( 500, 48 )
	fovslider:SetText( "FOV" )
	fovslider:SetMin( 45 )
	fovslider:SetMax( 160 )
	fovslider:SetDecimals( 0 )
	fovslider:SetConVar( curCvar:GetName() )

	fovslider.OnValueChanged = function( self, value )
		fov = value
		curCvar:SetFloat(math.Round(value))
	end
	
	local combos = {}
	local countC = 0
	local combo = vgui.Create( "DComboBox", frame )
	combo:SetPos( 24, 84 )
	combo:SetSize( 120, 32 )
	for k, v in pairs(settings.pillsFovEditorData) do
		local name = v.name or k
		v.swepname = k
		combo:AddChoice( name, v )
		
		combos[name] = v
		countC=countC+1
		
		if curVM == k then
			combo:ChooseOption( name, countC)
		end
	end
	
	combo.OnSelect = function( self, index, value, data )
		ApplyChanges(ent, data.swep.ViewModel or DEFAULT_PATH, data.swep)
		fovslider:SetConVar(data.cvar)
		curCvar = GetConVar(data.cvar)
		curVM = data.swepname
	end
	
	combo.OnMouseWheeled = function(self, delta)
		local curIndex = self:GetSelectedID()
		if (curIndex == nil || curIndex == null) then curIndex = 1 end
		local newIndex = curIndex - delta
		if newIndex < 1 then
			newIndex = countC
		elseif newIndex > countC then
			newIndex = 1
		end
		self:ChooseOptionID(newIndex)
	end
	
	local b_w = 150
	local exitb = vgui.Create( "DButton", frame )
	exitb:SetText( "#close" )
	exitb:SetSize( b_w, 30 )
	exitb:SetPos( frame:GetWide() * .5 - b_w * .5, frame:GetTall() - 45 )
	exitb.DoClick = function()
		frame:Remove()
		hook.Remove("PreDrawEffects", "pillsFovEditor")
	end
	
	local scrw = ScrW()
	local scrh = ScrH()
	
	local alpha = 0
	
	local veadd = Vector(0,0,-25)
	
	hook.Add("PreDrawEffects", "pillsFovEditor", function()
		if not IsValid(ent) then return end

		if alpha < 255 then alpha = math.min(alpha + FrameTime() * 255, 255) end
		if veadd.z < 0 then veadd.z = math.min(veadd.z + FrameTime() * 25, 0) end

		cam.Start2D()
			surface.SetMaterial(dark)
			surface.SetDrawColor(0, 0, 0, alpha * .4)
			surface.DrawRect(0, 0, scrw, scrh)
		cam.End2D()

		ent:FrameAdvance(FrameTime())

		local pos, ang = MainEyePos(), MainEyeAngles()
		local entpos = pos
		
		if min_vms:GetBool() then
			local data = settings.pillsFovEditorData[curVM]
			
			if data.swep then
				local forward = ang:Forward()
				local right = ang:Right()
				local up = ang:Up()
				
				local minOffset = (data.swep.CalcMinimalViewModelView or def_minview)
				
				entpos = entpos + (forward * minOffset.x) + (right * minOffset.y) + (up * minOffset.z)
			end
		end

		render.ClearDepth()
		
		--local viewsetup = render.GetViewSetup()
		
		--print(viewsetup.fovviewmodel, viewsetup.fovviewmodel_unscaled, viewsetup.fov, viewsetup.fov_unscaled)

		cam.Start3D(pos, ang, GetViewModelFOV(fov, scrw, scrh), 0, 0, scrw, scrh, 1, 800)
			ent:SetPos(entpos)
			ent:SetAngles(ang)
			ent:DrawModel()
		cam.End3D()

		return true
	end)
end