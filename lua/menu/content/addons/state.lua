
local State = {
	EventPrefix = "Addon",
	List = {},
	Category = "subscribed",
	Search = "",
	Sort = "added",
	Selected = nil
}

function State.SetList( list )

	State.List = list or {}
	GModMenuEvents.Broadcast( "AddonsChanged", State.List )

end

function State.SetCategory( value )

	State.Category = value or "subscribed"
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function State.SetSearch( value )

	State.Search = value or ""
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function State.SetSort( value )

	State.Sort = value or "added"
	GModMenuEvents.Broadcast( "AddonViewChanged" )

end

function State.SetSelected( id )

	State.Selected = id
	GModMenuEvents.Broadcast( "AddonSelectionChanged", State.Selected )

end

GModMenuStore.Addons = State
