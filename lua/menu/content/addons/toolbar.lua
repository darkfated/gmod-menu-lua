local SORT_OPTIONS = {
	{ value = "added", text = "addons.sub_date" },
	{ value = "name", text = "addons.name" },
	{ value = "size", text = "addons.size" },
	{ value = "updated", text = "addons.update_date" }
}

local PANEL = {}

function PANEL:Init()
	local t = GModMenuTheme

	self:SetMouseInputEnabled( true )

	self.Search = vgui.Create( "GModMenuTextEntry", self )
	self.Search:SetFont( t.Fonts.Control )
	self.Search:SetPlaceholderText( language.GetPhrase( "addons.search" ) )
	self.Search:SetInputStyle( "search" )
	self.Search.OnChange = function()
		GModMenuAddonsBrowser.SetSearch( self.Search:GetValue() or "" )
	end

	self.Sort = vgui.Create( "GModMenuDropdown", self )
	self.Sort:SetOptions( SORT_OPTIONS )
	self.Sort.OnSelect = function( value )
		GModMenuAddonsBrowser.SetSort( value )
	end

	self.RefreshButton = vgui.Create( "GModMenuButton", self )
	self.RefreshButton:UsePopupStyle( true )
	self.RefreshButton:SetFont( t.Fonts.Control )
	self.RefreshButton:BindLocalizationKey( "servers_refresh" )
	self.RefreshButton.Action = function()
		GModMenuAddonsBrowser.Refresh()
	end

	self:Refresh()
end

function PANEL:IsCompact( width )
	local ng = GModMenuTheme.NewGame
	return ( width or self:GetWide() ) < ng.CategoryWidth * 2 + ng.CategoryGap * 4
end

function PANEL:PreferredHeight( width )
	local ng = GModMenuTheme.NewGame
	return self:IsCompact( width ) && ng.Row * 2 + ng.CategoryGap || ng.Row
end

function PANEL:ApplyFrame( x, y, w, h )
	local t = GModMenuTheme
	local ng = t.NewGame
	local gap = ng.CategoryGap
	local usable = math.max( 0, w - gap * 2 )
	local compact = self:IsCompact( w )
	local refreshW = math.Clamp( language.GetPhrase( "servers_refresh" ):len() * 7 + ng.HeaderInset * 2, 112, 176 )

	self:SetPos( x, y )
	self:SetSize( w, h )

	if ( compact ) then
		local rowH = math.min( ng.Row, math.floor( math.max( 0, h - gap ) / 2 ) )
		local searchW = math.max( 80, usable - refreshW - gap )

		self.Search:SetPos( gap, 0 )
		self.Search:SetSize( searchW, rowH )
		self.RefreshButton:SetPos( w - gap - refreshW, 0 )
		self.RefreshButton:SetSize( refreshW, rowH )
		self.Sort:SetPos( gap, rowH + gap )
		self.Sort:SetSize( math.max( 72, usable ), rowH )
		return
	end

	local controlW = math.Clamp( math.floor( usable * 0.25 ), 112, 200 )
	local searchW = math.max( 80, usable - controlW - refreshW - gap * 2 )
	local rowH = math.min( ng.Row, h )
	local yCenter = math.floor( math.max( 0, h - rowH ) / 2 )
	local xPos = gap

	self.Search:SetPos( xPos, yCenter )
	self.Search:SetSize( searchW, rowH )
	xPos = xPos + searchW + gap

	self.Sort:SetPos( xPos, yCenter )
	self.Sort:SetSize( controlW, rowH )

	self.RefreshButton:SetPos( w - gap - refreshW, yCenter )
	self.RefreshButton:SetSize( refreshW, rowH )
end

function PANEL:Refresh()
	self.Sort:SetSelected( GModMenuStore.AddonSort )
end

function PANEL:RefreshLocalization()
	self.Search:SetPlaceholderText( language.GetPhrase( "addons.search" ) )
	self.Sort:SetOptions( SORT_OPTIONS )
	self:Refresh()
end

function PANEL:CloseMenus()
	if ( IsValid( self.Sort ) ) then self.Sort:CloseList() end
end

vgui.Register( "GModMenuAddonsToolbar", PANEL, "EditablePanel" )
