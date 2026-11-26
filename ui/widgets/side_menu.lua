local PANEL = {}

function PANEL:Init()

	self.FrameX, self.FrameY, self.FrameW, self.FrameH = 0, 0, 300, 400
	self.Items = {}

end

function PANEL:ApplyFrame( x, y, w, h )

	self.FrameX, self.FrameY, self.FrameW, self.FrameH = x, y, w, h
	self:SetPos( x, y )
	self:SetSize( w, h )
	self:LayoutMenu()

end

function PANEL:AddSpacer()

	local spacer = vgui.Create( "EditablePanel", self )
	spacer:SetMouseInputEnabled( false )
	spacer.Spacer = true
	spacer.Follows = self.Items[ #self.Items ]
	table.insert( self.Items, spacer )
	return spacer

end

function PANEL:AddMenuItem( key, action )

	local item = vgui.Create( "GModMenuCategory", self )
	item:BindLocalizationKey( key )
	item:SetAction( action )
	table.insert( self.Items, item )
	return item

end

function PANEL:LayoutMenu()

	local m = GModMenuLayout.GetMetrics()
	local t = GModMenuTheme
	local y = m.brandHeight
	if ( y > 0 ) then y = y + m.groupGap + t.Spacing.S end

	for id, item in ipairs( self.Items ) do
		if ( item.Spacer ) then item:SetVisible( !item.Follows || item.Follows:IsVisible() ) end
		if ( item:IsVisible() ) then
			if ( item.Spacer ) then
				item:SetPos( 0, y )
				item:SetSize( self.FrameW, m.groupGap )
				y = y + m.groupGap
			else
				item:SetRowHeight( m.itemHeight )
				item:SetFont( m.optionFont )
				local h = item:GetContentHeight()
				item:SetPos( 0, y )
				item:SetSize( self.FrameW, h )
				y = y + h + t.Rail.ItemGap
			end
		end
	end

end

function PANEL:PerformLayout()
	self:LayoutMenu()
end

function PANEL:Paint( w, h )

	local m = GModMenuLayout.GetMetrics()
	if ( m.brandHeight <= 0 ) then return end

	local logo = GModMenuAssets.GetGamemodeLogo( GModMenuStore.Gamemode )
	if ( !GModMenuAssets.IsMaterialReady( logo ) ) then return end

	local mw, mh = GModMenuAssets.GetSize( logo )
	if ( !mw || !mh || mw <= 0 || mh <= 0 ) then return end

	local scale = math.min( w / mw, m.brandHeight / mh )
	local lw, lh = mw * scale, mh * scale
	local x = math.floor( ( w - lw ) / 2 )

	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( logo )
	surface.DrawTexturedRect( x, math.floor( ( m.brandHeight - lh ) / 2 ), lw, lh )

end

vgui.Register( "GModMenuSideMenu", PANEL, "EditablePanel" )
