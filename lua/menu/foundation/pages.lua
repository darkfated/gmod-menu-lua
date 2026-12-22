
local Pages = {}

local registry = {}
local container = nil
local activePanel = nil
local activeName = ""

function Pages.Register( name, class )

	registry[ name ] = class

end

function Pages.BindContainer( panel )

	container = panel

end

function Pages.GetActive()

	return activePanel

end

function Pages.GetActiveName()

	return activeName

end

function Pages.LayoutActive()

	if ( !IsValid( container ) || !IsValid( activePanel ) ) then return end
	activePanel:ApplyFrame( 0, 0, container:GetWide(), container:GetTall() )

end

function Pages.Show( name )

	local class = registry[ name ]
	if ( !class ) then error( "GModMenuPages: unknown page " .. tostring( name ) ) end

	local focused = vgui.GetKeyboardFocus()
	if ( IsValid( focused ) ) then focused:KillFocus() end

	GModMenuContext.SetActivePopup( nil )

	if ( IsValid( activePanel ) ) then
		GModMenuEvents.RemovePanel( activePanel )
		for _, child in ipairs( activePanel:GetChildren() ) do
			GModMenuEvents.RemovePanel( child )
		end

		if ( activePanel.OnPageClosed ) then activePanel:OnPageClosed() end
		activePanel:Remove()
	end

	activeName = name
	activePanel = vgui.Create( class, container )
	if ( !IsValid( activePanel ) ) then return end

	GModMenuEvents.Listen( "LanguageChanged", activePanel, activePanel.RefreshLocalization )
	GModMenuEvents.Listen( "ScreenResized", activePanel, activePanel.LayoutPage )

	Pages.LayoutActive()
	GModMenuEvents.Broadcast( "PageChanged", name, activePanel )

	return activePanel

end

GModMenuPages = Pages
