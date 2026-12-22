
local Context = {}

local panelsByRole = {
	Popups = {}
}

-- Shell-owned panels stay bound while pages are replaced
local persistentRoles = {
	Root = true,
	PageHost = true,
	VersionBadge = true
}

function Context.BindPanel( role, panel )

	panelsByRole[ role ] = panel

end

function Context.Panel( role )

	return panelsByRole[ role ]

end

function Context.BindPopup( name, popup )

	if ( popup == nil ) then
		panelsByRole.Popups[ name ] = nil
		return
	end

	panelsByRole.Popups[ name ] = popup

end

function Context.GetPopup( name )

	return panelsByRole.Popups[ name ]

end

function Context.ForEachPopup( callback )

	for name, popup in pairs( panelsByRole.Popups ) do
		callback( popup, name )
	end

end

function Context.PrepareForNewPage()

	for role in pairs( panelsByRole ) do
		if ( role == "Popups" || persistentRoles[ role ] ) then continue end
		GModMenuEvents.RemovePanel( panelsByRole[ role ] )
		panelsByRole[ role ] = nil
	end

end

GModMenuContext = Context
