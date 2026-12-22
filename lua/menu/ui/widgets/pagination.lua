
local PAGE_WINDOW = 6

local function MakeButton( parent, text, enabled, action )

	local button = vgui.Create( "GModMenuButton", parent )
	button:UsePopupStyle( true )
	button:SetFont( GModMenu.Theme.Fonts.Control )
	button:SetTruncate( false )
	button:SetButtonText( text )
	button:SetDisabled( !enabled )
	button.Action = action

	table.insert( parent.Buttons, button )
	return button

end

local PANEL = {}

function PANEL:Init()

	self:SetMouseInputEnabled( true )
	self.Buttons = {}
	self.LabelText = ""
	self.LabelX = 0

end

function PANEL:SetBrowser( browser )

	self.Browser = browser
	self:Refresh()

end

function PANEL:PreferredHeight()

	if ( #self.Buttons <= 0 ) then return 0 end
	return GModMenu.Theme.NewGame.Row

end

function PANEL:Refresh()

	for _, button in ipairs( self.Buttons ) do
		if ( IsValid( button ) ) then button:Remove() end
	end

	self.Buttons = {}
	self.LabelText = ""

	local browser = self.Browser
	if ( !browser ) then return end

	local page = browser.GetPage()
	local totalPages = browser.GetTotalPages()
	if ( totalPages <= 0 ) then return end

	self.LabelText = page .. "/" .. totalPages

	local previous = math.max( 1, page - 1 )
	local following = math.min( totalPages, page + 1 )
	MakeButton( self, "<", page > 1, function() browser.SetPage( previous ) end )

	local first = math.floor( ( page - 1 ) / PAGE_WINDOW ) * PAGE_WINDOW + 1
	local last = math.min( first + PAGE_WINDOW - 1, totalPages )

	for number = first, last do
		local target = number
		local button = MakeButton( self, tostring( target ), true, function()

			browser.SetPage( target )

		end )
		button.Active = target == page
	end

	MakeButton( self, ">", page < totalPages, function() browser.SetPage( following ) end )

end

function PANEL:ApplyFrame( x, y, w, h )

	local t = GModMenu.Theme
	local gap = t.Spacing.S
	local rowH = math.min( t.NewGame.Row, h )

	self:SetPos( x, y )
	self:SetSize( w, h )

	local count = #self.Buttons
	if ( count <= 0 ) then return end

	local widths = {}
	local buttonsW = 0

	for id, button in ipairs( self.Buttons ) do
		local width = math.ceil( button:GetContentWidth( t.Nav.ButtonPadX + t.Spacing.S ) )
		widths[ id ] = width
		buttonsW = buttonsW + width + ( id < count && gap || 0 )
	end

	local labelGap = t.Spacing.M
	local labelW = GModMenu.Layout.MeasureTextWidth( self.LabelText, t.Fonts.Control ) + labelGap
	local totalW = buttonsW + labelW
	local buttonX = math.max( 0, math.floor( ( w - totalW ) / 2 ) )

	for id, button in ipairs( self.Buttons ) do
		button:SetPos( buttonX, 0 )
		button:SetSize( widths[ id ], rowH )
		buttonX = buttonX + widths[ id ] + gap
	end

	self.LabelX = buttonX + labelGap - gap

end

function PANEL:Paint( w, h )

	if ( self.LabelText == "" ) then return end

	local t = GModMenu.Theme
	draw.SimpleText( self.LabelText, t.Fonts.Control, self.LabelX, h / 2, t.Colors.White, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuPagination", PANEL, "EditablePanel" )
