local PANEL = {}

function PANEL:Init()

	self.Rows = {}
	self.Items = {}
	self:GetCanvas().PerformLayout = function() end

end

function PANEL:SetItems( items, height )

	self.Items = items
	self.RowHeight = height
	self:PerformLayoutInternal()

end

function PANEL:PerformLayoutInternal()

	if ( !self.RowHeight ) then return end

	local ng = GModMenu.Theme.NewGame
	self.Step = self.RowHeight + ng.MapRowGap
	local height = math.max( 0, #self.Items * self.Step - ng.MapRowGap )
	self.RowWidth = self:GetListWidth( height, ng.Pad )

	-- Only the scrollbar needs the full list height. Keep VGUI coordinates local.
	self:GetCanvas():SetSize( self:GetWide(), self:GetTall() )
	self:GetVBar():SetUp( self:GetTall(), height )
	self:OnVScroll( self:GetVBar():GetOffset() )

end

function PANEL:OnVScroll( offset )

	if ( !self.Step ) then return end
	local pad = GModMenu.Theme.NewGame.Pad
	local first = math.floor( -offset / self.Step )
	local y = offset + first * self.Step
	local count = math.min( #self.Items - first, math.ceil( ( self:GetTall() - y ) / self.Step ) )

	for i = 1, count do
		local row = self.Rows[ i ]
		if ( !row ) then
			row = vgui.Create( self.RowClass, self:GetCanvas() )
			self.Rows[ i ] = row
		end
		row:SetVisible( true )
		row:SetPos( pad, y )
		row:SetSize( self.RowWidth, self.RowHeight )
		self:BindRow( row, self.Items[ first + i ] )
		y = y + self.Step
	end

	for i = count + 1, #self.Rows do
		self.Rows[ i ]:SetVisible( false )
	end

end

function PANEL:Paint( w, h )

	if ( #self.Items > 0 ) then return end
	local t = GModMenu.Theme
	draw.SimpleText( language.GetPhrase( self.EmptyPhrase ), t.Fonts.Control, w / 2, t.NewGame.MapRowHeight / 2, t.NewGame.Label, draw.TEXT_ALIGN_CENTER, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuServerRows", PANEL, "GModMenuScrollPanel" )
