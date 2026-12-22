
local Context = {}

function Context.GetPopup( name )

	if ( !IsValid( Context.Root ) || !Context.Root.Popups ) then return end
	return Context.Root.Popups[ name ]

end

function Context.Confirm( title, message, confirmText, callback )

	local popup = Context.GetPopup( "confirm" )
	if ( IsValid( popup ) ) then popup:Open( title, message, confirmText, callback ) end

end

function Context.SetActivePopup( popup )

	local previous = Context.ActivePopup
	if ( previous == popup ) then return end

	Context.ActivePopup = popup
	if ( IsValid( previous ) ) then previous:Close() end

end

function Context.ReleasePopup( popup )

	if ( Context.ActivePopup == popup ) then Context.ActivePopup = nil end

end

GModMenu.Context = Context
