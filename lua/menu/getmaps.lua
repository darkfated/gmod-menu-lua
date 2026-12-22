
function GetMapList()

	return GModMenuStore.NewGame.Maps

end

function UpdateMapList()

	GModMenuMapCatalog.Refresh()

end

function UpdateAddonMapList()

	GModMenuMapCatalog.Refresh()

end

function ToggleFavourite( map )

	GModMenuMapCatalog.ToggleFavorite( map )

end

function SaveLastMap( map, cat )

	GModMenuMapCatalog.SaveLastMap( map, cat )

end

function LoadLastMap()

	return GModMenuMapCatalog.LoadLastMap()

end

function HasLastMap()

	return GModMenuMapCatalog.HasLastMap()

end
