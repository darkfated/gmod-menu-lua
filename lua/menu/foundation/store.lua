
local Store = {
	Version = "0",
	Branch = "",
	ProblemCount = 0,
	ProblemSeverity = 0,
	Gamemode = "",
	Gamemodes = {},
	Languages = {},
	Language = "en",
	Games = {},
	InGame = false,
	NewsList = {},
	CurrentNews = nil,
	KinectAvailable = false,
	Kinect = {
		show_color = false,
		color = "bottomleft",
		color_size = "medium"
	}
}

function Store.SetVersion( value )

	Store.Version = value or "0"

end

function Store.SetBranch( value )

	Store.Branch = value or ""

end

function Store.SetProblems( count, severity )

	Store.ProblemCount = count or 0
	Store.ProblemSeverity = severity or 0
	GModMenuEvents.Broadcast( "ProblemsChanged", Store.ProblemCount, Store.ProblemSeverity )

end

function Store.SetGamemodes( list )

	Store.Gamemodes = list or {}
	GModMenuEvents.Broadcast( "GamemodesChanged", Store.Gamemodes )

end

function Store.SetGamemode( name )

	Store.Gamemode = name or ""
	GModMenuEvents.Broadcast( "GamemodeChanged", Store.Gamemode )

end

function Store.SetLanguages( list )

	Store.Languages = list or {}
	GModMenuEvents.Broadcast( "LanguagesChanged", Store.Languages )

end

function Store.SetLanguage( value )

	Store.Language = value or "en"
	GModMenuEvents.Broadcast( "LanguageChanged", Store.Language )

end

function Store.SetGames( list )

	Store.Games = list or {}
	GModMenuEvents.Broadcast( "GamesChanged", Store.Games )

end

function Store.SetGameMounted( game, mounted )

	if ( !game ) then return end

	game.mounted = mounted == true
	GModMenuEvents.Broadcast( "GamesChanged", Store.Games )

end

function Store.SetKinectAvailable( value )

	Store.KinectAvailable = value == true
	GModMenuEvents.Broadcast( "KinectChanged", Store.KinectAvailable )

end

function Store.SetKinectOption( key, value )

	if ( !key ) then return end
	Store.Kinect[ key ] = value

end

function Store.SetNews( list )

	Store.NewsList = list or {}
	Store.CurrentNews = Store.NewsList[ 1 ]
	GModMenuEvents.Broadcast( "NewsChanged", Store.NewsList, Store.CurrentNews )

end

function Store.SetInGame( value )

	Store.InGame = value == true
	GModMenuEvents.Broadcast( "InGameChanged", Store.InGame )

end

GModMenuStore = Store
