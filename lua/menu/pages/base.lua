
local PANEL = {}

function PANEL:OpenPage()

	self:Dock( FILL )
	if ( self.RefreshLocalization ) then
		GModMenu.Events.Listen( "LanguageChanged", self, self.RefreshLocalization )
	end

	if ( self.OnPageOpened ) then self:OnPageOpened() end
	self:RefreshFromStore()

end

function PANEL:ClosePage()

	self:SetVisible( false )
	GModMenu.Events.RemovePanel( self )
	for _, child in ipairs( self:GetChildren() ) do
		GModMenu.Events.RemovePanel( child )
	end

	if ( self.OnPageClosed ) then self:OnPageClosed() end
	self:Remove()

end

function PANEL:PerformLayout()

	self:LayoutPage()

end

vgui.Register( "GModMenuBasePage", PANEL, "EditablePanel" )
