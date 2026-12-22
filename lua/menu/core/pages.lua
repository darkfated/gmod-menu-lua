
local Pages = {}

local registry = {}
local container = nil
local activePanel = nil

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

	return IsValid( activePanel ) && activePanel.PageName or ""

end

function Pages.Show( name )

	local class = registry[ name ]
	if ( !class ) then error( "GModMenu.Pages: unknown page " .. tostring( name ) ) end
	if ( !IsValid( container ) ) then return end
	if ( Pages.GetActiveName() == name && activePanel:GetParent() == container ) then return activePanel end

	local focused = vgui.GetKeyboardFocus()
	if ( IsValid( focused ) ) then focused:KillFocus() end

	GModMenu.Context.SetActivePopup( nil )

	local previous = activePanel
	activePanel = nil
	if ( IsValid( previous ) ) then previous:ClosePage() end

	local page = vgui.Create( class, container )
	if ( !IsValid( page ) ) then return end

	activePanel = page
	page.PageName = name
	page:OpenPage()
	GModMenu.Events.Broadcast( "PageChanged", name, page )

	return page

end

GModMenu.Pages = Pages
