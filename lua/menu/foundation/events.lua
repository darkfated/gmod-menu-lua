
local Events = {}

local PREFIX = "GModMenu."
local listeners = {}

function Events.Listen( event, identifier, callback )

	event = PREFIX .. event
	listeners[ event ] = listeners[ event ] or {}
	listeners[ event ][ identifier ] = callback

end

function Events.Broadcast( event, ... )

	local group = listeners[ PREFIX .. event ]
	if ( !group ) then return end

	for _, callback in pairs( group ) do callback( ... ) end

end

GModMenuEvents = Events
