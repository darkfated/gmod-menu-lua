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

function Pages.Active()
	return activePanel, activeName
end

function Pages.LayoutActive()

	if ( !IsValid( container ) || !IsValid( activePanel ) ) then return end
	activePanel:ApplyFrame( 0, 0, container:GetWide(), container:GetTall() )

end

function Pages.Show( name )

	local class = registry[ name ]
	if ( !class ) then error( "GModMenuPages: unknown page " .. tostring( name ) ) end

	if ( IsValid( activePanel ) ) then activePanel:Remove() end

	GModMenuStore.SetShowBack( name != "main" )
	GModMenuContext.PrepareForNewPage()

	activePanel = vgui.Create( class, container )
	activeName = name
	GModMenuContext.BindPanel( "Page", activePanel )

	Pages.LayoutActive()
	GModMenuEvents.Broadcast( "PageChanged", name, activePanel )

	return activePanel

end

GModMenuPages = Pages
