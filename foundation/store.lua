local Store = {
	Version = "0",
	Branch = "",
	ProblemCount = 0,
	ProblemSeverity = 0,
	Gamemode = "",
	GamemodeTitle = "",
	Gamemodes = {},
	Languages = {},
	Language = "en",
	Games = {},
	InGame = false,
	ShowFavButton = false,
	IsCurrentServerFav = false,
	ShowBack = false,
	NewsList = {},
	CurrentNews = nil,
	KinectAvailable = false,
	Kinect = {
		show_color = false,
		color = "bottomleft",
		color_size = "medium"
	}
}

local function Broadcast( event, ... )
	GModMenuEvents.Broadcast( event, ... )
end

function Store.SetVersion( value )
	Store.Version = value or "0"
end

function Store.SetBranch( value )
	Store.Branch = value or ""
end

function Store.SetProblems( count, severity )

	Store.ProblemCount = count or 0
	Store.ProblemSeverity = severity or 0
	Broadcast( "ProblemsChanged", Store.ProblemCount, Store.ProblemSeverity )

end

function Store.SetGamemodes( list )

	Store.Gamemodes = list or {}
	Broadcast( "GamemodesChanged", Store.Gamemodes )

end

function Store.SetGamemode( name, title )

	Store.Gamemode = name or ""
	Store.GamemodeTitle = title or Store.Gamemode
	Broadcast( "GamemodeChanged", Store.Gamemode, Store.GamemodeTitle )

end

function Store.SetLanguages( list )

	Store.Languages = list or {}
	Broadcast( "LanguagesChanged", Store.Languages )

end

function Store.SetLanguage( value )

	Store.Language = value or "en"
	Broadcast( "LanguageChanged", Store.Language )

end

function Store.SetGames( list )

	Store.Games = list or {}
	Broadcast( "GamesChanged", Store.Games )

end

function Store.SetGameMounted( game, mounted )

	if ( !game ) then return end

	game.mounted = mounted and true or false
	Broadcast( "GamesChanged", Store.Games )

end

function Store.SetKinectAvailable( value )

	Store.KinectAvailable = value and true or false
	Broadcast( "KinectChanged", Store.KinectAvailable )

end

function Store.SetKinectOption( key, value )

	if ( !key ) then return end
	Store.Kinect[ key ] = value

end

function Store.SetNews( list )

	Store.NewsList = list or {}
	Store.CurrentNews = Store.NewsList[ 1 ]
	Broadcast( "NewsChanged", Store.NewsList, Store.CurrentNews )

end

function Store.SetInGame( value )

	Store.InGame = value and true or false
	Broadcast( "InGameChanged", Store.InGame )

end

function Store.SetServerFavorite( canAdd, isFav )

	Store.ShowFavButton = canAdd and true or false
	Store.IsCurrentServerFav = isFav and true or false
	Broadcast( "ServerFavoriteChanged", Store.ShowFavButton, Store.IsCurrentServerFav )

end

GModMenuStore = Store
