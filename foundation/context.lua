local Context = {}

local panelsByRole = {
	Popups = {}
}

local pageRoles = {
	Page = true,
	SideMenu = true,
	News = true,
	Actions = true,
	Problems = true,
	MapCategories = true,
	MapGrid = true,
	NewGameControls = true,
	ServerRail = true,
	ServerCatalog = true,
	ServerList = true,
	ServerDetails = true,
	ServerConnect = true,
	AddonRail = true,
	AddonCatalog = true,
	AddonDetails = true,
	DupeRail = true,
	DupeCatalog = true,
	DupeDetails = true,
	SaveRail = true,
	SaveCatalog = true,
	SaveDetails = true
}

function Context.BindPanel( role, panel )
	panelsByRole[ role ] = panel
end

function Context.Panel( role )
	return panelsByRole[ role ]
end

function Context.BindPopup( name, popup )
	panelsByRole.Popups[ name ] = popup
end

function Context.GetPopup( name )
	return panelsByRole.Popups[ name ]
end

function Context.ForEachPopup( callback )

	for name, popup in pairs( panelsByRole.Popups ) do
		if ( IsValid( popup ) ) then callback( popup, name ) end
	end

end

function Context.PrepareForNewPage()

	for role in pairs( pageRoles ) do panelsByRole[ role ] = nil end

end

GModMenuContext = Context
