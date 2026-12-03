
local PANEL = {}

function PANEL:Init()

	self.FrameX, self.FrameY, self.FrameW, self.FrameH = 0, 0, ScrW(), ScrH()

end

function PANEL:ApplyFrame( x, y, w, h )

	self.FrameX, self.FrameY, self.FrameW, self.FrameH = x, y, w, h
	self:SetPos( x, y )
	self:SetSize( w, h )

end

function PANEL:LayoutPage()

end

function PANEL:RefreshFromStore()

end

function PANEL:RefreshSelection()

end

function PANEL:RefreshServerSettings()

end

function PANEL:RefreshLocalization()

end

function PANEL:PerformLayout()

	self:LayoutPage()

end

vgui.Register( "GModMenuBasePage", PANEL, "EditablePanel" )
