
local PANEL = {}

function PANEL:Init()

	local t = GModMenu.Theme
	local bar = self:GetVBar()

	bar:SetWide( t.Spacing.M )
	bar:DockMargin( t.ScrollGap, 0, 0, 0 )
	bar.Paint = function( _, w, h )

		draw.RoundedBox( t.Spacing.XS, 0, 0, w, h, t.Colors.ScrollTrack )

	end
	bar.btnUp:SetTall( t.Spacing.S )
	bar.btnDown:SetTall( t.Spacing.S )
	bar.btnUp.Paint = function() end
	bar.btnDown.Paint = function() end
	bar.btnGrip.Paint = function( _, w, h )

		draw.RoundedBox( t.Spacing.XS, 0, 0, w, h, t.Colors.ScrollGrip )

	end

end

function PANEL:GetListWidth( contentHeight, inset )

	inset = inset or 0
	local right = inset
	if ( contentHeight > self:GetTall() ) then right = self:GetVBar():GetWide() + GModMenu.Theme.ScrollGap end
	return math.max( 0, self:GetWide() - inset - right )

end

function PANEL:PerformLayoutInternal()

	self.BaseClass.PerformLayoutInternal( self )

	local bar = self:GetVBar()
	if ( !bar.Enabled ) then return end

	local canvas = self:GetCanvas()
	canvas:SetWide( math.max( 0, self:GetWide() - bar:GetWide() - GModMenu.Theme.ScrollGap ) )

end

vgui.Register( "GModMenuScrollPanel", PANEL, "DScrollPanel" )
