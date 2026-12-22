
local Events = {}

local PREFIX = "GModMenu."

function Events.Listen( event, identifier, callback )

	event = PREFIX .. event
	if ( !isstring( identifier ) ) then
		identifier.MenuEvents = identifier.MenuEvents or {}
		identifier.MenuEvents[ event ] = true
	end

	-- A return value would stop hook.Call before the other listeners run.
	hook.Add( event, identifier, function( ... )

		callback( ... )

	end )

end

function Events.RemovePanel( panel )

	if ( !IsValid( panel ) || !panel.MenuEvents ) then return end

	for event in pairs( panel.MenuEvents ) do
		hook.Remove( event, panel )
	end

	panel.MenuEvents = nil

end

function Events.Broadcast( event, ... )

	hook.Call( PREFIX .. event, nil, ... )

end

GModMenu.Events = Events
