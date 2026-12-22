
function GetMapList()

	return GModMenu.Store.NewGame.Maps

end

function UpdateMapList()

	GModMenu.MapCatalog.Refresh()

end

function UpdateAddonMapList()

	GModMenu.MapCatalog.Refresh()

end

function ToggleFavourite( map )

	GModMenu.MapCatalog.ToggleFavorite( map )

end

function SaveLastMap( map, cat )

	GModMenu.MapCatalog.SaveLastMap( map, cat )

end

function LoadLastMap()

	return GModMenu.MapCatalog.LoadLastMap()

end

function HasLastMap()

	return GModMenu.MapCatalog.HasLastMap()

end
