local PANEL = {}

function PANEL:Init()

	local t = GModMenuTheme
	local bar = self:GetVBar()

	bar:SetWide( t.Spacing.M )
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

vgui.Register( "GModMenuScrollPanel", PANEL, "DScrollPanel" )
