local Theme = {}

Theme.Font = "Inter"
Theme.Fonts = {
	Tab = "GModMenuFontTab",
	Title = "GModMenuFontTitle",
	Control = "GModMenuFontControl",
	Body = "GModMenuFontBody",
	Menu = "GModMenuFontMenu"
}

Theme.Spacing = {
	XS = 4,
	S = 6,
	M = 8
}

Theme.Nav = {
	SafeBottom = 16,
	Edge = 12,
	ButtonHeight = 40,
	ButtonPadX = 12,
	TextGap = 6
}

Theme.Icons = {
	Medium = 20,
	Small = 18,
	Gamemode = 22,
	Back = 24,
	FlagWidth = 16,
	FlagHeight = 11
}

Theme.Rail = {
	WidthMin = 300,
	WidthMax = 420,
	XMin = 56,
	XMax = 88,
	YMin = 60,
	YMax = 100,
	LogoMaxHeight = 140,
	ItemHeight = 40,
	ItemGap = 2
}

Theme.Popups = {
	Width = 272,
	GamesWidth = 320,
	KinectWidth = 272,
	AnchorGap = 12,
	RowHeight = 40,
	CompactRowHeight = 28,
	SectionHeight = 16,
	FlagCellWidth = 40,
	FlagCellHeight = 32,
	MaxHeightRatio = 0.72,
	GamesMaxHeightRatio = 0.46
}

Theme.Radius = 8
Theme.Border = 2
Theme.PopupRowRadius = Theme.Radius - Theme.Border
Theme.ScrollGap = Theme.Spacing.S
Theme.ProblemsLimit = 99

Theme.Colors = {
	White = Color( 255, 255, 255, 255 ),
	Ink = Color( 14, 16, 18, 255 ),
	Paper = Color( 240, 242, 244, 255 ),
	Muted = Color( 150, 156, 164, 255 ),
	Accent = Color( 35, 135, 237, 255 ),
	Card = Color( 16, 18, 22, 248 ),
	Caption = Color( 0, 0, 0, 168 ),
	Severity1 = Color( 255, 200, 0, 255 ),
	Severity2 = Color( 255, 64, 0, 255 ),
	BadgeText = Color( 255, 255, 255, 255 ),
	NewsDot = Color( 112, 118, 126, 255 ),
	NewsDotNew = Color( 252, 96, 96, 255 ),
	NewsDotSelected = Color( 240, 242, 244, 255 ),
	NewsDotSelectedNew = Color( 252, 202, 202, 255 ),
	PopupFill = Color( 255, 255, 255, 255 ),
	PopupBorder = Color( 221, 224, 228, 255 ),
	PopupHover = Color( 238, 242, 246, 255 ),
	PopupActive = Color( 153, 204, 255, 255 ),
	PopupText = Color( 68, 68, 68, 255 ),
	PopupMuted = Color( 102, 102, 102, 255 ),
	PopupIcon = Color( 48, 48, 48, 255 ),
	PopupDisabled = Color( 168, 168, 168, 255 ),
	FlagBorder = Color( 221, 224, 228, 255 ),
	RowDisabled = Color( 116, 122, 130, 255 ),
	Shadow = Color( 0, 0, 0, 88 ),
	Check = Color( 35, 135, 237, 255 ),
	VersionBackground = Color( 10, 12, 14, 238 ),
	ScrollTrack = Color( 255, 255, 255, 10 ),
	ScrollGrip = Color( 35, 135, 237, 140 )
}

Theme.List = {
	RowHeight = Theme.Nav.ButtonHeight + Theme.Spacing.M * 2,
	TitleFont = Theme.Fonts.Title,
	SubFont = Theme.Fonts.Body
}

Theme.GamemodePopup = {
	Width = 360,
	RowHeight = Theme.List.RowHeight,
	IconSize = Theme.Icons.Gamemode + Theme.Spacing.M,
	TitleFont = Theme.List.TitleFont,
	SubFont = Theme.List.SubFont
}

Theme.NewGame = {
	Panel = Color( 255, 255, 255, 255 ),
	Shadow = Color( 0, 0, 0, 44 ),
	MapRowFill = Color( 255, 255, 255, 100 ),
	Text = Color( 68, 68, 68, 255 ),
	Label = Color( 102, 102, 102, 255 ),
	Category = Color( 221, 221, 221, 255 ),
	CategoryHover = Color( 204, 204, 204, 255 ),
	CategoryActive = Color( 153, 204, 255, 255 ),
	InputBorder = Color( 171, 173, 179, 255 ),
	InputText = Color( 48, 48, 48, 255 ),
	Placeholder = Color( 160, 160, 160, 255 ),
	FocusBorder = Color( 0, 136, 204, 255 ),
	Disabled = Color( 168, 168, 168, 255 ),
	DropdownFill = Color( 255, 255, 255, 255 ),
	DropdownHoverFill = Color( 238, 242, 246, 255 ),
	DropdownBorder = Color( 171, 173, 179, 255 ),
	ButtonFill = Color( 35, 135, 237, 255 ),
	ButtonHoverFill = Color( 35, 155, 245, 255 ),
	ButtonText = Color( 255, 255, 255, 255 ),

	Edge = Theme.Nav.Edge * 2,
	Gap = Theme.Spacing.M * 2,
	Pad = Theme.Spacing.M * 2,
	Row = Theme.Nav.ButtonHeight,
	PanelRadius = Theme.Radius,
	SmallRadius = Theme.Spacing.XS,
	InputRadius = Theme.Radius,
	ButtonRadius = Theme.Radius,
	HeaderInset = Theme.Spacing.M * 2,
	CategoryWidth = 240,
	CategoryMinWidth = 200,
	CategoryGap = Theme.Spacing.M,
	SearchHeight = Theme.Nav.ButtonHeight,
	SettingsWidth = Theme.Popups.GamesWidth,
	SettingsMinWidth = 240,
	ContentGap = Theme.Spacing.M * 2,
	MapRowHeight = Theme.Nav.ButtonHeight + Theme.Spacing.M * 2,
	MapRowGap = Theme.Spacing.XS,
	MapRowMinWidth = 160,
	MapThumbSize = Theme.Icons.FlagWidth + Theme.Spacing.M,
	MapThumbRadius = Theme.Spacing.XS,
	FavSize = Theme.Icons.Small,
	FavoriteIconSize = Theme.Icons.FlagWidth + Theme.Spacing.M,
	DropdownHeight = Theme.Nav.ButtonHeight,
	DropdownGap = Theme.Spacing.XS,
	DropdownRowPadX = Theme.Spacing.M * 2,
	DropdownMaxRows = 8,
	ControlRowHeight = Theme.Popups.CompactRowHeight + Theme.Nav.ButtonHeight,
	CaptionHeight = Theme.Popups.CompactRowHeight,
	ControlGap = Theme.Spacing.M,
	ControlSubGap = Theme.Spacing.XS,
	ControlSubIndent = Theme.Nav.Edge * 2,
	CheckGap = Theme.Spacing.M,
	TextHeight = Theme.Nav.ButtonHeight - Theme.Spacing.XS,
	NumericWidth = Theme.Popups.FlagCellWidth * 2 + Theme.Spacing.XS,
	ButtonHeight = Theme.Nav.ButtonHeight,
	ButtonFont = Theme.Fonts.Tab,
	ControlFont = Theme.Fonts.Control,
	MapLabelFont = Theme.Fonts.Control
}

Theme.Servers = {
	Gap = Theme.Spacing.M * 2,
	RowHeight = Theme.List.RowHeight,
	ThumbSize = 24,
	MapColumnRatio = 0.36,
	MapColumnMax = 180,
	FilterEntryWidth = Theme.Popups.FlagCellWidth * 2 + Theme.Spacing.XS,
	PollInterval = 10,
	RankEmpty = 72,
	RankPassword = 300,
	RankAnonymous = 1000,
	JoinDelay = 400
}

Theme.Addons = {
	TileMinWidth = 200,
	TileMaxWidth = 300,
	TileMinHeight = 200,
	TileAspect = 1,
	TilePad = Theme.Spacing.XS,
	TileTextPad = Theme.Spacing.M,
	TileGap = Theme.Spacing.M,
	ChipHeight = 20,
	StatusOn = Color( 46, 176, 92, 210 ),
	StatusOff = Color( 208, 64, 64, 210 ),
	DetailsPreview = 120,
	DetailsPad = Theme.Spacing.M * 2,
	ConfirmWidth = 360
}

function Theme.GetTileGeometry( w, h )

	local cfg = Theme.Addons
	local pad = cfg.TilePad
	local captionH = math.max( cfg.ChipHeight, Theme.NewGame.CaptionHeight - pad * 2 )
	local previewSize = math.max( 0, math.min( w - pad * 2, h - captionH - pad * 3 ) )

	return {
		pad = pad,
		textPad = cfg.TileTextPad,
		chipHeight = cfg.ChipHeight,
		previewSize = previewSize,
		previewX = math.floor( ( w - previewSize ) / 2 ),
		textY = ( previewSize + h ) / 2
	}

end

Theme.News = {
	WidthMin = 360,
	WidthMax = 600,
	TopMin = 64,
	TopMax = 96,
	RightMin = 28,
	RightMax = 64,
	DotSize = 16,
	DotGap = 8,
	CaptionPad = 14,
	CaptionFont = Theme.Fonts.Tab,
	ActionsWidth = Theme.Nav.ButtonHeight + Theme.Spacing.M * 3,
	ActionsGap = Theme.Spacing.M
}

local LOADING_ICON = math.floor( ( Theme.Icons.Gamemode * 4 + Theme.Spacing.M * 4 ) * 1.25 )

Theme.Loading = {
	Fill = Theme.NewGame.MapRowFill,
	Text = Theme.NewGame.Text,
	Label = Theme.NewGame.Label,
	Placeholder = Theme.NewGame.Placeholder,
	Edge = Theme.Nav.Edge * 2,
	Pad = Theme.Nav.Edge * 2,
	Gap = Theme.Nav.Edge * 2,
	Icon = LOADING_ICON,
	Width = Theme.News.WidthMax,
	Height = LOADING_ICON + Theme.Nav.Edge * 4
}

Theme.Version = {
	Height = 28,
	PadX = 12,
	Top = 12,
	Right = 24
}

local function DefineFonts()

	local fonts = Theme.Fonts
	local config = {
		{ name = fonts.Body, size = 16, weight = 700 },
		{ name = fonts.Control, size = 18, weight = 700 },
		{ name = fonts.Title, size = 20, weight = 700 },
		{ name = fonts.Tab, size = 28, weight = 700 },
		{ name = fonts.Menu, size = 28, weight = 700 }
	}

	for i = 1, #config do
		local font = config[ i ]
		surface.CreateFont( font.name, {
			font = Theme.Font,
			size = font.size,
			weight = font.weight,
			extended = true
		} )
	end

end

function Theme.DrawPanelFrame( panel, fill, border )

	local w, h = panel:GetSize()
	local radius = Theme.Radius
	local borderWidth = Theme.Border

	draw.RoundedBox( radius, 0, Theme.Spacing.XS, w, h - Theme.Spacing.XS, Theme.Colors.Shadow )
	draw.RoundedBox( radius, 0, 0, w, h, border )
	draw.RoundedBox( Theme.PopupRowRadius, borderWidth, borderWidth, w - borderWidth * 2, h - borderWidth * 2, fill )

end

function Theme.DrawMenuRowHighlight( w, h, highlight )

	if ( !highlight ) then return end

	draw.RoundedBox( 6, 0, 0, w, h, Color( 0, 0, 0, 110 ) )
	surface.SetDrawColor( Theme.Colors.Accent )
	surface.DrawRect( 0, 0, 4, h )

end

function Theme.DrawGradientBox( x, y, w, h, top, bottom, radius )

	radius = math.Clamp( radius or 0, 0, math.floor( math.min( w, h ) / 2 ) )
	draw.RoundedBox( radius, x, y, w, h, bottom )

	local innerH = math.max( 0, h - radius * 2 )
	for i = 0, innerH - 1 do
		local f = innerH > 1 && ( i / ( innerH - 1 ) ) || 0
		surface.SetDrawColor(
			math.floor( top.r + ( bottom.r - top.r ) * f ),
			math.floor( top.g + ( bottom.g - top.g ) * f ),
			math.floor( top.b + ( bottom.b - top.b ) * f ),
			top.a
		)
		surface.DrawRect( x, y + radius + i, w, 1 )
	end

end

DefineFonts()

GModMenuTheme = Theme
