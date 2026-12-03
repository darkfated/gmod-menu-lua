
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

	activeName = name

	local focused = vgui.GetKeyboardFocus()
	if ( IsValid( focused ) ) then focused:KillFocus() end

	GModMenuContext.PrepareForNewPage()

	if ( IsValid( activePanel ) ) then activePanel:Remove() end

	activePanel = vgui.Create( class, container )
	if ( !IsValid( activePanel ) ) then return end

	GModMenuContext.BindPanel( "Page", activePanel )

	Pages.LayoutActive()
	GModMenuEvents.Broadcast( "PageChanged", name, activePanel )

	return activePanel

end

GModMenuPages = Pages
