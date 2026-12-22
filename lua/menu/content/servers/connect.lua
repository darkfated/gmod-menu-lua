
local Servers = GModMenu.Store.Servers

local PANEL = {}

local SORT_OPTIONS = {
	{ value = "players", label = "Players" },
	{ value = "servers", label = "Servers" }
}

function PANEL:Init()

	local t = GModMenu.Theme
	local ng = t.NewGame

	self:SetMouseInputEnabled( true )

	self.Title = vgui.Create( "DLabel", self )
	self.Title:SetFont( t.Fonts.Title )
	self.Title:SetTextColor( ng.Text )
	self.Title:SetText( "Common" )

	self.SortLabel = vgui.Create( "DLabel", self )
	self.SortLabel:SetFont( ng.ControlFont )
	self.SortLabel:SetTextColor( ng.Label )
	self.SortLabel:SetText( "Sort by" )

	self.Sort = vgui.Create( "GModMenuDropdown", self )
	self.Sort:SetOptions( SORT_OPTIONS )
	self.Sort:SetSelected( Servers.GamemodeSort or "players" )
	self.Sort.OnSelect = function( value )

		Servers.SetGamemodeSort( value )

	end

	self.Regions = vgui.Create( "GModMenuButton", self )
	self.Regions:UsePopupStyle( true )
	self.Regions:SetFont( ng.ControlFont )
	self.Regions:SetButtonText( "Regions" )
	self.Regions:SetTall( ng.ButtonHeight )
	self.Regions.Action = function()

		local popup = GModMenu.Context.GetPopup( "regions" )
		if ( IsValid( popup ) ) then
			popup:BindAnchorButton( self.Regions, self.Regions )
			popup:SetAnchorDirection( "below", "start" )
			popup:SetAnchorWidth( self.Regions:GetWide() )
			popup:Toggle()
		end

	end

	self.IPEntry = vgui.Create( "GModMenuTextEntry", self )
	self.IPEntry:SetFont( ng.ControlFont )
	self.IPEntry:SetPlaceholderText( "IP:Port" )
	self.IPEntry:SetTall( ng.TextHeight )
	self.IPEntry.OnEnter = function()

		self:ConnectFromEntry()

	end

	self.JoinButton = vgui.Create( "GModMenuButton", self )
	self.JoinButton:UsePrimaryStyle( true )
	self.JoinButton:SetFont( ng.ControlFont )
	self.JoinButton:SetTruncate( false )
	self.JoinButton:SetButtonText( "Join Server" )
	self.JoinButton:SetTall( ng.ButtonHeight )
	self.JoinButton.Action = function()

		self:ConnectFromEntry()

	end

	self.LegacyButton = vgui.Create( "GModMenuButton", self )
	self.LegacyButton:UsePopupStyle( true )
	self.LegacyButton:SetFont( ng.ControlFont )
	self.LegacyButton:SetTruncate( false )
	self.LegacyButton:SetButtonText( "Legacy Browser" )
	self.LegacyButton:SetTall( ng.ButtonHeight )
	self.LegacyButton.Action = function()

		RunGameUICommand( "OpenServerBrowser" )

	end

end

function PANEL:ConnectFromEntry()

	local ip = string.Trim( self.IPEntry:GetValue() )
	if ( ip == "" ) then return end
	GModMenu.ServerBrowser.Stop()
	JoinServer( ip )

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:InvalidateLayout( true )

end

function PANEL:HasRegions()

	return #GModMenu.ServerBrowser.GetRegionCodes() > 0

end

function PANEL:Refresh()

	if ( self.Regions:IsVisible() == self:HasRegions() ) then return end
	self:InvalidateLayout( true )

end

function PANEL:PerformLayout( w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local pad = ng.Pad
	local innerW = math.max( 0, w - pad * 2 )
	local btnH = ng.ButtonHeight
	local gap = ng.ControlGap
	local titleH = t.Spacing.M * 3
	local y = pad

	self.Title:SetPos( pad, y )
	self.Title:SetSize( innerW, titleH )
	y = y + titleH + gap

	self.SortLabel:SetPos( pad, y )
	self.SortLabel:SetSize( innerW, ng.CaptionHeight )
	y = y + ng.CaptionHeight

	self.Sort:SetPos( pad, y )
	self.Sort:SetSize( innerW, ng.DropdownHeight )
	y = y + ng.DropdownHeight + gap

	local showRegions = self:HasRegions()
	self.Regions:SetVisible( showRegions )
	if ( showRegions ) then
		self.Regions:SetPos( pad, y )
		self.Regions:SetSize( innerW, btnH )
	else
		local popup = GModMenu.Context.GetPopup( "regions" )
		if ( IsValid( popup ) ) then popup:Close() end
	end

	local legacyY = h - pad - btnH
	local joinY = legacyY - gap - btnH
	local ipY = joinY - gap - ng.TextHeight

	self.IPEntry:SetPos( pad, ipY )
	self.IPEntry:SetSize( innerW, ng.TextHeight )

	self.JoinButton:SetPos( pad, joinY )
	self.JoinButton:SetSize( innerW, btnH )

	self.LegacyButton:SetPos( pad, legacyY )
	self.LegacyButton:SetSize( innerW, btnH )

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame

	draw.RoundedBox( ng.PanelRadius, 0, ng.SmallRadius, w, h - ng.SmallRadius, ng.Shadow )
	draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, ng.Panel )

end

vgui.Register( "GModMenuServerConnectPanel", PANEL, "EditablePanel" )
