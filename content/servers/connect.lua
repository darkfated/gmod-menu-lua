local PANEL = {}

local SORT_OPTIONS = {
	{ value = "players", label = "Players" },
	{ value = "servers", label = "Servers" }
}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )

	self.Title = vgui.Create( "DLabel", self )
	self.Title:SetFont( t.Fonts.Title )
	self.Title:SetTextColor( t.NewGame.Text )
	self.Title:SetText( "Direct Connect" )

	self.SortLabel = vgui.Create( "DLabel", self )
	self.SortLabel:SetFont( t.NewGame.ControlFont )
	self.SortLabel:SetTextColor( t.NewGame.Label )
	self.SortLabel:SetText( "Sort by" )

	self.Sort = vgui.Create( "GModMenuDropdown", self )
	self.Sort:SetOptions( SORT_OPTIONS )
	self.Sort:SetSelected( GModMenuStore.ServerGamemodeSort or "players" )
	self.Sort.OnSelect = function( value )
		GModMenuStore.SetServerGamemodeSort( value )
	end

	self.IPEntry = vgui.Create( "GModMenuTextEntry", self )
	self.IPEntry:SetFont( t.Fonts.Control )
	self.IPEntry:SetPlaceholderText( "IP:Port" )
	self.IPEntry:SetTall( t.Nav.ButtonHeight )
	self.IPEntry.OnEnter = function()
		local ip = string.Trim( self.IPEntry:GetValue() or "" )
		if ( ip != "" ) then JoinServer( ip ) end
	end

	self.JoinButton = vgui.Create( "GModMenuButton", self )
	self.JoinButton:UsePrimaryStyle( true )
	self.JoinButton:SetFont( t.Fonts.Control )
	self.JoinButton:SetTruncate( false )
	self.JoinButton:SetButtonText( "Join Server" )
	self.JoinButton:SetTall( t.NewGame.ButtonHeight )
	self.JoinButton.Action = function()
		local ip = string.Trim( self.IPEntry:GetValue() or "" )
		if ( ip != "" ) then JoinServer( ip ) end
	end

	self.LegacyButton = vgui.Create( "GModMenuButton", self )
	self.LegacyButton:UsePopupStyle( true )
	self.LegacyButton:SetFont( t.Fonts.Control )
	self.LegacyButton:SetTruncate( false )
	self.LegacyButton:SetButtonText( "Legacy Browser" )
	self.LegacyButton:SetTall( t.NewGame.ButtonHeight )
	self.LegacyButton.Action = function()
		RunGameUICommand( "OpenServerBrowser" )
	end

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:InvalidateLayout( true )

end

function PANEL:PerformLayout( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame
	local pad = t.Servers.Pad
	local innerW = math.max( 0, w - pad * 2 )
	local btnH = ng.ButtonHeight
	local gap = t.Spacing.S
	local legacyY = h - pad - btnH
	local joinY = legacyY - gap - btnH
	local ipY = joinY - gap - t.Nav.ButtonHeight
	local sortLabelY = pad + 24 + gap
	local sortY = sortLabelY + ng.CaptionHeight

	self.Title:SetPos( pad, pad )
	self.Title:SetSize( innerW, 24 )

	self.SortLabel:SetPos( pad, sortLabelY )
	self.SortLabel:SetSize( innerW, ng.CaptionHeight )

	self.Sort:SetPos( pad, sortY )
	self.Sort:SetSize( innerW, ng.DropdownHeight )

	self.IPEntry:SetPos( pad, ipY )
	self.IPEntry:SetSize( innerW, t.Nav.ButtonHeight )

	self.JoinButton:SetPos( pad, joinY )
	self.JoinButton:SetSize( innerW, btnH )

	self.LegacyButton:SetPos( pad, legacyY )
	self.LegacyButton:SetSize( innerW, btnH )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	local ng = t.NewGame

	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

end

vgui.Register( "GModMenuServerConnectPanel", PANEL, "EditablePanel" )
