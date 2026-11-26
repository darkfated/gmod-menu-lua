local function PlainText( value )

	if ( !isstring( value ) ) then return "" end

	local text = value
	text = text:gsub( "<br%s*/?>", "\n" )
	text = text:gsub( "</p%s*>", "\n" )
	text = text:gsub( "<[^>]+>", "" )
	text = text:gsub( "&quot;", "\"" )
	text = text:gsub( "&apos;", "'" )
	text = text:gsub( "&nbsp;", " " )
	text = text:gsub( "&amp;", "&" )
	text = text:gsub( "\n%s*\n", "\n" )

	return text:gsub( "^%s+", "" ):gsub( "%s+$", "" )

end

local function WrapText( text, font, maxWidth )

	local lines = {}
	local line = ""

	for word in string.gmatch( text or "", "%S+" ) do
		local candidate = line == "" and word or line .. " " .. word

		if ( GModMenuLayout.MeasureTextWidth( candidate, font ) <= maxWidth || line == "" ) then
			line = candidate
		else
			table.insert( lines, line )
			line = word
		end
	end

	if ( line != "" ) then table.insert( lines, line ) end
	return lines

end

local function DotsHeight( count )

	local t = GModMenuTheme
	if ( count <= 0 ) then return 0 end

	local ds = t.News.DotSize
	local dg = t.News.DotGap

	return count * ds + ( count - 1 ) * dg

end

local BANNER = {}

local function PaintBanner( panel, w, h )

	local t = GModMenuTheme

	if ( panel.ImageBackground:GetURL() != nil ) then return end

	local image = GModMenuAssets.IsMaterialReady( panel.Image ) and panel.Image or GModMenuAssets.GetIcon( "whatsnew" )
	if ( !GModMenuAssets.IsMaterialReady( image ) ) then return end

	local size = t.News.DotSize * 4
	surface.SetDrawColor( 255, 255, 255, 255 )
	surface.SetMaterial( image )
	surface.DrawTexturedRect( math.floor( ( w - size ) / 2 ), math.floor( ( h - size ) / 2 ), size, size )

end

local function PaintOverlay( overlay, w, h )

	local self = overlay:GetParent()
	if ( !IsValid( self ) ) then return end

	local t = GModMenuTheme
	local item = self.Items[ self.Current + 1 ]
	local pad = t.News.CaptionPad

	local captionH = 0

	local captionH = 0

	if ( item ) then
		local textX = pad
		local textW = math.max( 0, w - pad * 2 )
		local title = GModMenuLayout.TruncateText( PlainText( item.Title ), t.News.CaptionFont, textW )
		local summary = WrapText( PlainText( item.SummaryHtml or item.Summary ), t.Fonts.Control, textW )

		surface.SetFont( t.News.CaptionFont )
		local _, titleH = surface.GetTextSize( title )
		surface.SetFont( t.Fonts.Control )
		local _, summaryH = surface.GetTextSize( "Wg" )

		local lineCount = math.min( #summary, 2 )
		local lineStep = summaryH + t.Spacing.XS
		local captionLimit = GModMenuLayout.SnapEven( h * 0.6 )

		while ( lineCount > 0 && pad * 2 + titleH + t.Spacing.S + lineCount * lineStep > captionLimit ) do
			lineCount = lineCount - 1
		end

		captionH = pad * 2 + titleH
		if ( lineCount > 0 ) then captionH = captionH + t.Spacing.S + lineCount * lineStep end
		captionH = math.min( captionH, captionLimit )

		draw.RoundedBoxEx( t.Radius, 0, h - captionH, w, captionH, t.Colors.Caption, false, false, true, true )

		local y = h - captionH + pad
		draw.SimpleText( title, t.News.CaptionFont, textX, y, t.Colors.White, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )
		y = y + titleH + t.Spacing.S

		for i = 1, lineCount do
			draw.SimpleText( summary[ i ], t.Fonts.Control, textX, y, t.Colors.Paper, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )
			y = y + lineStep
		end
	end

	if ( item && GModMenuNewsFeed.IsNew( item ) ) then
		draw.SimpleText( "NEW", t.Fonts.Body, pad, pad, t.Colors.NewsDotNew, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_TOP )
	end

	local ds = t.News.DotSize
	local dg = t.News.DotGap
	local dotsH = DotsHeight( #self.Items )
	local dotBottom = captionH > 0 and ( h - captionH - t.Spacing.S ) or ( h - pad )
	local availH = math.max( 0, dotBottom - pad )

	if ( dotsH > availH && #self.Items > 0 ) then
		dg = math.max( 2, math.floor( dg * 0.5 ) )
		ds = math.max( 6, math.floor( ( availH - dg * ( #self.Items - 1 ) ) / #self.Items ) )
		dotsH = #self.Items * ds + ( #self.Items - 1 ) * dg
	end

	self.DotLayout = { x = w - pad - ds, y = pad, ds = ds, dg = dg }

	for i = 1, #self.Items do
		local color = t.Colors.NewsDot

		if ( GModMenuNewsFeed.IsNew( self.Items[ i ] ) ) then color = t.Colors.NewsDotNew end
		if ( i - 1 == self.Current ) then
			color = GModMenuNewsFeed.IsNew( self.Items[ i ] ) and t.Colors.NewsDotSelectedNew or t.Colors.NewsDotSelected
		end

		draw.RoundedBox( 3, self.DotLayout.x, self.DotLayout.y + ( i - 1 ) * ( ds + dg ), ds, ds, color )
	end

end

function BANNER:Init()

	self:SetMouseInputEnabled( true )
	self.Current = 0
	self.Items = {}
	self.Image = nil

	self.ImageBackground = vgui.Create( "GModMenuBackground", self )
	self.ImageBackground:SetZPos( 1 )
	self.ImageBackground:SetFill( GModMenuTheme.Colors.Card, GModMenuTheme.Radius )

	self.Overlay = vgui.Create( "EditablePanel", self )
	self.Overlay:SetMouseInputEnabled( false )
	self.Overlay:SetZPos( 2 )
	self.Overlay.Paint = PaintOverlay

	self:RefreshFromStore()

end

function BANNER:RefreshFromStore()

	self.Items = GModMenuNewsFeed.GetList()
	if ( self.Current >= #self.Items ) then self.Current = 0 end
	self:UpdateBannerImage()
	self:InvalidateLayout()

end

function BANNER:UpdateBannerImage()

	self.Image = nil

	local item = self.Items[ self.Current + 1 ]
	if ( !item ) then
		self.ImageBackground:Clear()
		return
	end

	local normalized = GModMenuNewsFeed.NormalizeURL( item.HeaderImage or item.headerimage or item.image )
	if ( !normalized ) then
		self.ImageBackground:Clear()
		self.Image = GModMenuAssets.GetIcon( "whatsnew" )
		return
	end

	self.ImageBackground:SetSource( normalized, GModMenuTheme.Radius )

end

function BANNER:SelectNewsDot( index )

	if ( index < 1 || index > #self.Items ) then return end

	self.Current = index - 1
	self:UpdateBannerImage()

end

function BANNER:PerformLayout()

	local w, h = self:GetSize()
	self.ImageBackground:SetPos( 0, 0 )
	self.ImageBackground:SetSize( w, h )
	self.Overlay:SetPos( 0, 0 )
	self.Overlay:SetSize( w, h )

end

function BANNER:Paint( w, h )
	PaintBanner( self, w, h )
end

function BANNER:OnCursorEntered()
	self:SetCursor( "hand" )
end

function BANNER:OnCursorExited()
	self:SetCursor( "arrow" )
end

function BANNER:OnMousePressed( mouse )

	if ( mouse == MOUSE_RIGHT ) then
		self:SelectNewsDot( ( ( self.Current + 1 ) % math.max( 1, #self.Items ) ) + 1 )
		return
	end

	if ( mouse == MOUSE_MIDDLE ) then
		self:SelectNewsDot( ( self.Current - 1 + #self.Items ) % math.max( 1, #self.Items ) + 1 )
		return
	end

	if ( mouse != MOUSE_LEFT ) then return end

	local mx, my = gui.MousePos()
	mx, my = self:ScreenToLocal( mx, my )

	local t = GModMenuTheme
	local layout = self.DotLayout
	if ( layout && layout.ds ) then
		local ds, dg = layout.ds, layout.dg
		local dotX, dotY = layout.x, layout.y
		local dotsH = #self.Items * ds + ( #self.Items - 1 ) * dg

		if ( mx >= dotX - t.Spacing.XS && mx <= dotX + ds + t.Spacing.XS && my >= dotY - t.Spacing.XS && my <= dotY + dotsH + t.Spacing.XS ) then
			for i = 1, #self.Items do
				local y = dotY + ( i - 1 ) * ( ds + dg )
				if ( my >= y && my <= y + ds ) then
					self:SelectNewsDot( i )
					return
				end
			end
			return
		end
	end

	GModMenuNewsFeed.OpenItem( self.Items[ self.Current + 1 ] )

end

vgui.Register( "GModMenuNewsBanner", BANNER, "EditablePanel" )

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.BannerHeight = 1

	self.Banner = vgui.Create( "GModMenuNewsBanner", self )
	self.Banner:SetZPos( 1 )

end

function PANEL:ApplyFrame( x, y, w, bannerH )

	self.BannerHeight = math.max( 1, bannerH )

	self:SetPos( x, y )
	self:SetSize( w, self.BannerHeight )

	self.Banner:SetPos( 0, 0 )
	self.Banner:SetSize( w, self.BannerHeight )

end

function PANEL:RefreshFromStore()

	self.Banner:RefreshFromStore()

end

vgui.Register( "GModMenuNewsPanel", PANEL, "EditablePanel" )
