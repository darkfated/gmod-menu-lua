
local CONTROL = {}

function CONTROL:Init()

	self:SetTall( GModMenu.Theme.Popups.CompactRowHeight )
	self:SetMouseInputEnabled( true )
	self.TextValue = ""
	self.Checked = false
	self.Radio = false

end

function CONTROL:SetControlText( text )

	self.TextValue = text or ""

end

function CONTROL:Paint( w, h )

	local t = GModMenu.Theme
	local size = t.Icons.FlagWidth
	local x = t.Spacing.S
	local y = math.floor( ( h - size ) / 2 )

	local rowFill = self.Checked && t.Colors.PopupActive
	if ( self.Hovered && !self.Checked ) then rowFill = t.Colors.PopupHover end
	if ( rowFill ) then draw.RoundedBox( t.PopupRowRadius, 0, 0, w, h, rowFill ) end

	if ( self.Radio ) then
		draw.RoundedBox( size / 2, x, y, size, size, t.Colors.PopupBorder )
		draw.RoundedBox( size / 2 - t.Border, x + t.Border, y + t.Border, size - t.Border * 2, size - t.Border * 2, t.Colors.PopupFill )
		if ( self.Checked ) then draw.RoundedBox( size / 2 - t.Spacing.XS, x + t.Spacing.XS, y + t.Spacing.XS, size - t.Spacing.XS * 2, size - t.Spacing.XS * 2, t.Colors.Check ) end
	else
		draw.RoundedBox( t.Border, x, y, size, size, t.Colors.PopupBorder )
		draw.RoundedBox( t.Border, x + t.Border, y + t.Border, size - t.Border * 2, size - t.Border * 2, t.Colors.PopupFill )
		if ( self.Checked ) then draw.RoundedBox( t.Border, x + t.Spacing.XS, y + t.Spacing.XS, size - t.Spacing.XS * 2, size - t.Spacing.XS * 2, t.Colors.Check ) end
	end

	local color = self.Checked and t.Colors.Ink or t.Colors.PopupText
	draw.SimpleText( GModMenu.Layout.TruncateText( self.TextValue, t.Fonts.Control, w - t.Spacing.S * 4 - size ), t.Fonts.Control, t.Spacing.S * 2 + size, h / 2, color, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

function CONTROL:OnCursorEntered()

	self:SetCursor( "hand" )

end

function CONTROL:OnCursorExited()

	self:SetCursor( "arrow" )

end

function CONTROL:OnMousePressed( mouse )

	if ( mouse != MOUSE_LEFT ) then return end

	surface.PlaySound( "garrysmod/ui_click.wav" )
	self:Action()

	return true

end

vgui.Register( "GModMenuKinectControl", CONTROL, "EditablePanel" )

local PANEL = {}

local positions = { "topleft", "topright", "bottomleft", "bottomright" }
local sizes = { "small", "medium", "large" }

function PANEL:Init()

	self:SetWide( GModMenu.Theme.Popups.KinectWidth )
	self.OptionControls = {}

	GModMenu.Events.Listen( "KinectChanged", self, self.RefreshIfVisible )
	GModMenu.Events.Listen( "LanguageChanged", self, self.RefreshIfVisible )

end

function PANEL:AddOptionControl( text, checked, radio, x, y, w, action )

	local control = vgui.Create( "GModMenuKinectControl", self )
	control:SetControlText( text )
	control.Checked = checked
	control.Radio = radio
	control.Action = action
	control:SetPos( x, y )
	control:SetWide( w )
	table.insert( self.OptionControls, control )

end

function PANEL:AddSectionLabel( text, x, y, w )

	local label = vgui.Create( "EditablePanel", self )
	label:SetPos( x, y )
	label:SetSize( w, GModMenu.Theme.Popups.SectionHeight )
	label.Paint = function( _, lw, lh )

		draw.SimpleText( text, GModMenu.Theme.Fonts.Control, 0, lh / 2, GModMenu.Theme.Colors.PopupMuted, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

	end
	table.insert( self.OptionControls, label )

end

function PANEL:RefreshContent()

	for id, control in ipairs( self.OptionControls ) do
		if ( IsValid( control ) ) then control:Remove() end
	end

	self.OptionControls = {}

	local t = GModMenu.Theme
	local state = GModMenu.Store.Kinect
	local step = t.Popups.CompactRowHeight + t.Spacing.S
	local labelStep = t.Popups.SectionHeight + t.Spacing.S
	local contentHeight = t.Popups.CompactRowHeight

	if ( state.show_color ) then
		contentHeight = contentHeight + t.Spacing.S + labelStep + #positions * step + labelStep + ( #sizes - 1 ) * step + t.Popups.CompactRowHeight
	end

	self:ApplyContentHeight( contentHeight )

	local x, y, w = self:GetContentBounds()
	local cursor = y

	self:AddOptionControl( language.GetPhrase( "motionsensor.showcolor" ), state.show_color, false, x, cursor, w, function()

		GModMenu.Store.SetKinectOption( "show_color", !state.show_color )
		self:ApplyKinectSettings()

	end )
	cursor = cursor + step

	if ( !state.show_color ) then
		self:UpdatePosition()
		return
	end

	self:AddSectionLabel( language.GetPhrase( "motionsensor.colorpos" ), x, cursor, w )
	cursor = cursor + labelStep

	for id, pos in ipairs( positions ) do
		self:AddOptionControl( language.GetPhrase( "motionsensor.showcolor." .. pos ), state.color == pos, true, x, cursor + ( id - 1 ) * step, w, function()

			GModMenu.Store.SetKinectOption( "color", pos )
			self:ApplyKinectSettings()

		end )
	end
	cursor = cursor + #positions * step

	self:AddSectionLabel( language.GetPhrase( "motionsensor.colorsize" ), x, cursor, w )
	cursor = cursor + labelStep

	for id, size in ipairs( sizes ) do
		self:AddOptionControl( language.GetPhrase( "motionsensor.colorsize." .. size ), state.color_size == size, true, x, cursor + ( id - 1 ) * step, w, function()

			GModMenu.Store.SetKinectOption( "color_size", size )
			self:ApplyKinectSettings()

		end )
	end

	self:UpdatePosition()

end

function PANEL:ApplyKinectSettings()

	local state = GModMenu.Store.Kinect
	local x, y = 32, 32

	if ( state.color == "topright" ) then x, y = -32, 32 end
	if ( state.color == "bottomright" ) then x, y = -32, -32 end
	if ( state.color == "bottomleft" ) then x, y = 32, -32 end

	local scale = 0.7
	if ( state.color_size == "small" ) then scale = 0.4 end
	if ( state.color_size == "large" ) then scale = 1 end

	RunConsoleCommand( "sensor_color_x", tostring( x ) )
	RunConsoleCommand( "sensor_color_y", tostring( y ) )
	RunConsoleCommand( "sensor_color_scale", tostring( scale ) )
	RunConsoleCommand( "sensor_color_show", state.show_color and "1" or "0" )

	if ( state.show_color && motionsensor.IsAvailable() ) then
		motionsensor.Start()
	end

	self:RefreshContent()

end

vgui.Register( "GModMenuKinectPopup", PANEL, "PopupPanel" )

