
local function CreateState( prefix )

	local State = {
		EventPrefix = prefix,
		List = {},
		Category = "local",
		Tag = "",
		Page = 1,
		PageSize = 24,
		Total = 0,
		Loading = false,
		Selected = nil
	}

	function State.SetList( list, total )

		State.List = list or {}
		State.Total = math.max( 0, math.floor( tonumber( total ) or #State.List ) )
		GModMenu.Events.Broadcast( prefix .. "sChanged", State.List )

	end

	function State.SetCategory( category, tag )

		State.Category = category or "local"
		State.Tag = tag or ""
		State.Page = 1
		State.Total = 0
		GModMenu.Events.Broadcast( prefix .. "ViewChanged" )

	end

	function State.SetPage( value )

		State.Page = math.max( 1, math.floor( tonumber( value ) or 1 ) )
		GModMenu.Events.Broadcast( prefix .. "ViewChanged" )

	end

	function State.SetPageSize( value )

		State.PageSize = math.max( 1, math.floor( tonumber( value ) or 1 ) )
		GModMenu.Events.Broadcast( prefix .. "ViewChanged" )

	end

	function State.SetLoading( value )

		State.Loading = value == true
		GModMenu.Events.Broadcast( prefix .. "ViewChanged" )

	end

	function State.SetSelected( id )

		State.Selected = id
		GModMenu.Events.Broadcast( prefix .. "SelectionChanged", id )

	end

	return State

end

GModMenu.Store.Dupes = CreateState( "Dupe" )
GModMenu.Store.Saves = CreateState( "Save" )
