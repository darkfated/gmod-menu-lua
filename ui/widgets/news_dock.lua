local ICON = {}

function ICON:Init()

	self:SetMouseInputEnabled( true )
	self.Icon = nil
	self.IconWidth = 0
	self.IconHeight = 0
	self.Tint = GModMenuTheme.Colors.PopupIcon
	self.ValueText = ""
	self.ValueColor = nil
	self.Font = GModMenuTheme.Fonts.Body
	self.Action = nil

end

function ICON:SetIcon( material, w, h, tint )

	self.Icon = material
	self.IconWidth = w
	self.IconHeight = h
	self.Tint = tint or GModMenuTheme.Colors.PopupIcon

end

function ICON:SetValueText( text )
	self.ValueText = text or ""
end

function ICON:SetValueColor( color )
	self.ValueColor = color
end

function ICON:GetContentWidth()

	local t = GModMenuTheme
	local gap = self.ValueText == "" and 0 or t.Spacing.S
	local valueW = self.ValueText == "" and 0 or GModMenuLayout.MeasureTextWidth( self.ValueText, self.Font )

	return self.IconWidth + gap + valueW

end

function ICON:Paint( w, h )

	local t = GModMenuTheme
	local contentW = self:GetContentWidth()
	local x = math.floor( ( w - contentW ) / 2 )
	local y = math.floor( ( h - self.IconHeight ) / 2 )

	if ( GModMenuAssets.IsMaterialReady( self.Icon ) ) then
		surface.SetDrawColor( self.Tint )
		surface.SetMaterial( self.Icon )
		surface.DrawTexturedRect( x, y, self.IconWidth, self.IconHeight )
	end

	if ( self.ValueText != "" ) then
		local gap = t.Spacing.S
		local color = self.ValueColor or t.NewGame.InputBorder
		draw.SimpleText( self.ValueText, self.Font, x + self.IconWidth + gap, h / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
	end

end

function ICON:OnCursorEntered()
	self:SetCursor( "hand" )
	surface.PlaySound( "garrysmod/ui_hover.wav" )
end

function ICON:OnCursorExited()
	self:SetCursor( "arrow" )
end

function ICON:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	surface.PlaySound( "garrysmod/ui_click.wav" )
	if ( self.Action ) then self:Action() end
	return true

end

vgui.Register( "GModMenuNewsDockIcon", ICON, "EditablePanel" )

local DOCK = {}

function DOCK:Init()

	self:SetMouseInputEnabled( true )
	self.Icons = {}
	self.PopupAnchors = {}

	self.Gamemode = self:AddIcon()
	self.Gamemode.Action = function() self:TogglePopup( "gamemodes" ) end
	self.Language = self:AddIcon()
	self.Language.Action = function() self:TogglePopup( "languages" ) end
	self.Problems = self:AddIcon()
	self.Problems.Action = function() OpenProblemsPanel() end

	self.PopupAnchors.gamemodes = self.Gamemode
	self.PopupAnchors.languages = self.Language

	self:RefreshFromStore()

end

function DOCK:AddIcon()

	local icon = vgui.Create( "GModMenuNewsDockIcon", self )
	table.insert( self.Icons, icon )
	return icon

end

function DOCK:GetPopupAnchor( name )
	return self.PopupAnchors[ name ]
end

function DOCK:TogglePopup( name )

	local popup = GModMenuContext.GetPopup( name )
	if ( !IsValid( popup ) ) then return end

	popup:BindAnchorButton( self:GetPopupAnchor( name ), self )
	popup:Toggle()

end

function DOCK:RefreshFromStore()

	local t = GModMenuTheme

	self.Gamemode:SetIcon( GModMenuAssets.GetGamemodeIcon( GModMenuStore.Gamemode ), t.Icons.Gamemode, t.Icons.Gamemode, t.Colors.White )
	self.Language:SetIcon( GModMenuAssets.GetFlag( GModMenuStore.Language ), t.Icons.FlagWidth, t.Icons.FlagHeight, t.Colors.White )
	self.Problems:SetIcon( GModMenuAssets.GetIcon( "error" ), t.Icons.Small, t.Icons.Small, t.Colors.White )

	local count = GModMenuStore.ProblemCount or 0
	self.Problems:SetValueText( count > 0 and tostring( count ) or "" )
	self.Problems:SetValueColor( GModMenuStore.ProblemSeverity == 2 and t.Colors.Severity2 or GModMenuStore.ProblemSeverity == 1 and t.Colors.Severity1 or t.NewGame.InputBorder )

	self:LayoutIcons()

end

function DOCK:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:LayoutIcons()

end

function DOCK:LayoutIcons()

	local t = GModMenuTheme
	local cell = t.Nav.ButtonHeight
	local gap = t.Spacing.M
	local problemW = cell

	if ( self.Problems.ValueText != "" ) then
		problemW = cell + t.Spacing.S + GModMenuLayout.MeasureTextWidth( self.Problems.ValueText, self.Problems.Font )
	end

	local total = cell + gap + cell + gap + problemW
	local x = math.max( 0, math.floor( ( self:GetWide() - total ) / 2 ) )
	local contentH = math.max( 0, self:GetTall() - t.Spacing.S )
	local y = t.Spacing.S + math.floor( ( contentH - cell ) / 2 )

	self.Gamemode:SetPos( x, y )
	self.Gamemode:SetSize( cell, cell )
	x = x + cell + gap

	self.Language:SetPos( x, y )
	self.Language:SetSize( cell, cell )
	x = x + cell + gap

	self.Problems:SetPos( x, y )
	self.Problems:SetSize( problemW, cell )

end

function DOCK:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	draw.RoundedBox( 6, 0, 0, w, h, ng.MapRowFill )

end

vgui.Register( "GModMenuNewsDock", DOCK, "EditablePanel" )
