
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
	GModMenu.Events.Broadcast( "AddonsChanged", State.List )

end

function State.SetCategory( value )

	State.Category = value or "subscribed"
	GModMenu.Events.Broadcast( "AddonViewChanged" )

end

function State.SetSearch( value )

	State.Search = value or ""
	GModMenu.Events.Broadcast( "AddonViewChanged" )

end

function State.SetSort( value )

	State.Sort = value or "added"
	GModMenu.Events.Broadcast( "AddonViewChanged" )

end

function State.SetSelected( id )

	State.Selected = id
	GModMenu.Events.Broadcast( "AddonSelectionChanged", State.Selected )

end

GModMenu.Store.Addons = State
