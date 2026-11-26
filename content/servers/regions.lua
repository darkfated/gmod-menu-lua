local function GetOriginalCountryCodes()

	local codes = {}
	local seen = {}

	for id, server in ipairs( GModMenuStore.Servers or {} ) do
		local flag = string.lower( server.flag or "" )
		if ( flag != "" && !seen[ flag ] ) then
			seen[ flag ] = true
			table.insert( codes, flag )
		end
	end

	table.sort( codes )
	return codes

end

local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme

	self:SetWide( t.Popups.Width )
	self.ContentPadding = t.Spacing.S * 2
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end
	self:RefreshContent()

end

function PANEL:RefreshContent()

	local t = GModMenuTheme
	local countries = GetOriginalCountryCodes()
	local innerW = math.max( 0, self:GetWide() - self.ContentPadding * 2 )
	local cols = math.max( 1, math.floor( ( innerW + t.Spacing.S ) / ( t.Popups.FlagCellWidth + t.Spacing.S ) ) )
	local rows = math.max( 1, math.ceil( math.max( 1, #countries ) / cols ) )
	local gridH = #countries > 0 && ( rows * t.Popups.FlagCellHeight + ( rows - 1 ) * t.Spacing.S ) || t.Popups.CompactRowHeight
	local contentH = gridH

	self:ApplyContentHeight( math.min( contentH, ScrH() * t.Popups.MaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )
	self.Scroll:Clear()

	if ( #countries > 0 ) then
		local grid = vgui.Create( "EditablePanel", self.Scroll )
		grid:Dock( TOP )
		grid:SetTall( gridH )
		grid:DockMargin( 0, 0, 0, 0 )
		grid.PerformLayout = function( pnl, sw )
			local c = math.max( 1, math.floor( ( sw + t.Spacing.S ) / ( t.Popups.FlagCellWidth + t.Spacing.S ) ) )
			local usedW = c * t.Popups.FlagCellWidth + ( c - 1 ) * t.Spacing.S
			local offsetX = math.max( 0, math.floor( ( sw - usedW ) / 2 ) )
			for id, child in ipairs( pnl:GetChildren() ) do
				child:SetPos( offsetX + ( ( id - 1 ) % c ) * ( t.Popups.FlagCellWidth + t.Spacing.S ), math.floor( ( id - 1 ) / c ) * ( t.Popups.FlagCellHeight + t.Spacing.S ) )
			end
		end
		self.Scroll:AddItem( grid )

		for id, code in ipairs( countries ) do
			local cell = vgui.Create( "GModMenuServerCountryFlag", grid )
			cell.Code = code
		end
	else
		local empty = vgui.Create( "EditablePanel", self.Scroll )
		empty:SetTall( t.Popups.CompactRowHeight )
		empty:Dock( TOP )
		empty:DockMargin( 0, 0, 0, 0 )
		empty.Paint = function( _, sw, sh )
			draw.SimpleText( "-", t.Fonts.Control, 0, sh / 2, t.Colors.PopupMuted, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )
		end
		self.Scroll:AddItem( empty )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuServerRegionsPopup", PANEL, "PopupPanel" )
