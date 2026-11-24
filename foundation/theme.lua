local Theme = {}

Theme.Font = "Inter"
Theme.Fonts = {
	Tab = "GModMenuFontTab",
	Title = "GModMenuFontTitle",
	Body = "GModMenuFontBody"
}

Theme.Colors = {
	White = Color( 255, 255, 255, 255 ),
	Ink = Color( 14, 16, 18, 255 ),
	Paper = Color( 240, 242, 244, 255 ),
	Muted = Color( 150, 156, 164, 255 ),
	Accent = Color( 35, 135, 237, 255 ),
	Active = Color( 35, 135, 237, 28 ),
	Divider = Color( 255, 255, 255, 16 ),
	NavBar = Color( 10, 12, 14, 180 ),
	Card = Color( 16, 18, 22, 248 ),
	Caption = Color( 0, 0, 0, 168 ),
	Badge = Color( 217, 217, 217, 255 ),
	Severity1 = Color( 255, 200, 0, 255 ),
	Severity2 = Color( 255, 64, 0, 255 ),
	BadgeText = Color( 255, 255, 255, 255 ),
	BadgeInk = Color( 51, 51, 51, 255 ),
	NewsDot = Color( 112, 118, 126, 255 ),
	NewsDotNew = Color( 252, 96, 96, 255 ),
	NewsDotSelected = Color( 240, 242, 244, 255 ),
	NewsDotSelectedNew = Color( 252, 202, 202, 255 ),
	PopupFill = Color( 72, 76, 82, 255 ),
	PopupBorder = Color( 255, 255, 255, 24 ),
	PopupHover = Color( 94, 100, 108, 255 ),
	TabHover = Color( 82, 88, 96, 255 ),
	PopupActive = Color( 35, 135, 237, 60 ),
	FlagBorder = Color( 104, 110, 118, 255 ),
	RowDisabled = Color( 116, 122, 130, 255 ),
	Shadow = Color( 0, 0, 0, 88 ),
	Check = Color( 35, 135, 237, 255 ),
	VersionBackground = Color( 10, 12, 14, 238 ),
	ScrollTrack = Color( 255, 255, 255, 10 ),
	ScrollGrip = Color( 35, 135, 237, 140 )
}

Theme.Spacing = {
	XS = 4,
	S = 6,
	M = 8
}

Theme.Nav = {
	Height = 56,
	Edge = 12,
	Gap = 4,
	ButtonHeight = 40,
	ButtonPadX = 12,
	TextGap = 6
}

Theme.Icons = {
	Large = 26,
	Medium = 20,
	Small = 18,
	Gamemode = 22,
	FlagWidth = 16,
	FlagHeight = 11
}

Theme.Rail = {
	WidthMin = 240,
	WidthMax = 330,
	XMin = 28,
	XMax = 56,
	YMin = 44,
	YMax = 82,
	LogoMaxHeight = 140,
	ItemHeight = 40,
	ItemInset = 8,
	ItemGap = 4
}

Theme.News = {
	WidthMin = 340,
	WidthMax = 560,
	TopMin = 56,
	TopMax = 88,
	RightMin = 20,
	RightMax = 56,
	DotSize = 12,
	DotGap = 6,
	DotTop = 6,
	CaptionPad = 12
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

Theme.Version = {
	Height = 24,
	PadX = 6,
	Top = 8,
	Right = 8
}

Theme.Radius = 8
Theme.Border = 2

local function DefineFonts()

	local fonts = Theme.Fonts
	local config = {
		{ name = fonts.Body, size = 16 },
		{ name = fonts.Title, size = 20 },
		{ name = fonts.Tab, size = 26 }
	}

	for i = 1, #config do
		local font = config[ i ]
		surface.CreateFont( font.name, {
			font = Theme.Font,
			size = font.size,
			weight = 700,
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
	draw.RoundedBox( radius - borderWidth, borderWidth, borderWidth, w - borderWidth * 2, h - borderWidth * 2, fill )

end

function Theme.DrawPopupFrame( panel )

	Theme.DrawPanelFrame( panel, Theme.Colors.PopupFill, Theme.Colors.PopupBorder )

end

DefineFonts()

GModMenuTheme = Theme
