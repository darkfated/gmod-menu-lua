
local NUMBER = {}

function NUMBER:Init()

	local t = GModMenuTheme

	self:SetTall( t.Popups.RowHeight )
	self:SetMouseInputEnabled( true )
	self.LabelKey = ""
	self.LabelText = ""
	self.Updating = false
	self.Value = 0
	self.Applied = 0
	self.OnValue = nil

	self.Entry = vgui.Create( "GModMenuTextEntry", self )
	self.Entry:SetFont( t.Fonts.Control )
	self.Entry:SetInputStyle( "text" )
	self.Entry.AllowInput = function( _, str )

		for i = 1, #str do
			local char = string.sub( str, i, i )
			if ( char < "0" || char > "9" ) then return true end
		end

	end
	self.Entry.OnChange = function()

		if ( self.Updating ) then return end
		local raw = self.Entry:GetValue()
		local value = string.gsub( raw, "%D", "" )
		if ( value != raw ) then
			self.Updating = true
			self.Entry:SetText( value )
			self.Entry:SetCaretPos( #value )
			self.Updating = false
		end
		self.Value = math.Clamp( tonumber( value ) or 0, 0, 99999 )
		self.Applied = self.Value
		self.OnValue( value == "" && "0" || value )

	end
	self.Entry.OnEnter = function()

		self:Commit()
		self.Entry:KillFocus()

	end
	local baseLose = self.Entry.OnLoseFocus
	self.Entry.OnLoseFocus = function( entry )

		if ( baseLose ) then baseLose( entry ) end
		self:Commit()

	end
	local baseGet = self.Entry.OnGetFocus
	self.Entry.OnGetFocus = function( entry )

		if ( baseGet ) then baseGet( entry ) end
		entry:SelectAll()

	end
	local basePress = self.Entry.OnMousePressed
	self.Entry.OnMousePressed = function( entry, mouse )

		if ( basePress ) then basePress( entry, mouse ) end
		entry:RequestFocus()
		entry:SelectAll()
		return true

	end

	self.OnMousePressed = function( _, mouse )

		if ( mouse != MOUSE_LEFT ) then return end
		self.Entry:RequestFocus()
		self.Entry:SelectAll()
		return true

	end

end

function NUMBER:SetLabelKey( key )

	self.LabelKey = key or ""
	self.LabelText = language.GetPhrase( self.LabelKey )

end

function NUMBER:SetLabelText( text )

	self.LabelText = text or ""
	self.LabelKey = ""

end

function NUMBER:ApplyLocalizedText()

	if ( self.LabelKey != "" ) then self.LabelText = language.GetPhrase( self.LabelKey ) end

end

function NUMBER:Commit()

	local value = string.gsub( self.Entry:GetValue(), "%D", "" )
	local number = math.Clamp( tonumber( value ) or 0, 0, 99999 )
	local changed = number != self.Applied
	value = tostring( math.floor( number ) )
	self.Value = number
	self.Applied = number
	self.Updating = true
	self.Entry:SetText( value )
	self.Updating = false
	if ( changed ) then self.OnValue( value ) end

end

function NUMBER:SetValue( value )

	self.Value = math.Clamp( math.floor( tonumber( value ) or 0 ), 0, 99999 )
	self.Applied = self.Value
	if ( self.Entry:HasFocus() ) then return end
	self.Updating = true
	self.Entry:SetText( tostring( self.Value ) )
	self.Updating = false

end

function NUMBER:PerformLayout()

	local t = GModMenuTheme
	local pad = t.Spacing.S
	local entryW = t.Servers.FilterEntryWidth
	self.Entry:SetPos( math.max( 0, self:GetWide() - pad - entryW ), math.floor( ( self:GetTall() - t.NewGame.TextHeight ) / 2 ) )
	self.Entry:SetSize( entryW, t.NewGame.TextHeight )

end

function NUMBER:Paint( w, h )

	local t = GModMenuTheme
	local pad = t.Spacing.S
	local entryW = t.Servers.FilterEntryWidth
	local labelW = math.max( 0, w - pad * 2 - entryW - pad )
	draw.SimpleText( GModMenuLayout.TruncateText( self.LabelText, t.Fonts.Control, labelW ), t.Fonts.Control, pad, h / 2, t.Colors.PopupText, draw.TEXT_ALIGN_LEFT, draw.TEXT_ALIGN_CENTER )

end

vgui.Register( "GModMenuServerFilterNumber", NUMBER, "EditablePanel" )

local PANEL = {}

local function UpdateFilter( key, value )

	local filters = table.Copy( GModMenuStore.ServerFilters )
	filters[ key ] = value

	if ( key == "PlayerMin" && filters.PlayerMax > 0 && filters.PlayerMin > filters.PlayerMax ) then
		filters.PlayerMax = filters.PlayerMin
	elseif ( key == "PlayerMax" && filters.PlayerMax > 0 && filters.PlayerMin > filters.PlayerMax ) then
		filters.PlayerMin = filters.PlayerMax
	end

	GModMenuStore.SetServerFilters( filters )
	return filters

end

local function UpdateFlag( flag, value )

	local filters = table.Copy( GModMenuStore.ServerFilters )
	filters.Flags = table.Copy( filters.Flags )
	filters.Flags[ flag ] = value
	GModMenuStore.SetServerFilters( filters )

end

function PANEL:Init()

	self:SetWide( GModMenuTheme.Popups.Width )
	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )
	self.Scroll.Paint = function() end

	GModMenuEvents.Listen( "LanguageChanged", self, self.RefreshIfVisible )

end

function PANEL:RefreshContent()

	local t = GModMenuTheme
	local filters = GModMenuStore.ServerFilters
	local numbers = {
		{ key = "PlayerMin", text = language.GetPhrase( "svfltr_ply_limit" ) .. " min" },
		{ key = "PlayerMax", text = language.GetPhrase( "svfltr_ply_limit" ) .. " max" },
		{ key = "MaxPing", text = language.GetPhrase( "svfltr_ping_limit" ) }
	}
	local toggles = {
		{ key = "HideFull", label = "svfltr_not_full" },
		{ key = "HideEmpty", label = "svfltr_has_players" },
		{ key = "HidePassword", label = "svfltr_no_password" },
		{ key = "HideOutdated", label = "svfltr_outdated" }
	}
	local flags = {
		{ key = "rp", label = "gmfltr_hide_rp" },
		{ key = "pvp", label = "gmfltr_hide_pvp" },
		{ key = "pve", label = "gmfltr_hide_pve" },
		{ key = "other", label = "gmfltr_hide_other" },
		{ key = "none", label = "gmfltr_hide_none" }
	}
	local gap = t.Spacing.S
	local contentH = #numbers * t.Popups.RowHeight + math.max( 0, #numbers - 1 ) * gap
	contentH = contentH + t.Servers.Gap + #toggles * t.Popups.CompactRowHeight + math.max( 0, #toggles - 1 ) * gap
	contentH = contentH + t.Servers.Gap + #flags * t.Popups.CompactRowHeight + math.max( 0, #flags - 1 ) * gap

	self:ApplyContentHeight( math.min( contentH + 4, ScrH() * t.Popups.MaxHeightRatio ) )

	local x, y, w, h = self:GetContentBounds()
	self.Scroll:SetPos( x, y )
	self.Scroll:SetSize( w, h )
	self.Scroll:Clear()

	local rows = {}
	for id, data in ipairs( numbers ) do
		local row = vgui.Create( "GModMenuServerFilterNumber", self.Scroll )
		row:SetLabelText( data.text )
		row:SetValue( filters[ data.key ] )
		row.OnValue = function( value )

			local previous = GModMenuStore.ServerFilters
			local updated = UpdateFilter( data.key, tonumber( value ) or 0 )
			if ( data.key == "PlayerMin" && updated.PlayerMax != previous.PlayerMax ) then
				rows.PlayerMax:SetValue( updated.PlayerMax )
			elseif ( data.key == "PlayerMax" && updated.PlayerMin != previous.PlayerMin ) then
				rows.PlayerMin:SetValue( updated.PlayerMin )
			end

		end
		row:Dock( TOP )
		row:DockMargin( 0, 0, 0, id < #numbers && gap or 0 )
		self.Scroll:AddItem( row )
		rows[ data.key ] = row
	end

	local separator = vgui.Create( "EditablePanel", self.Scroll )
	separator:SetTall( t.Border )
	separator:Dock( TOP )
	separator:DockMargin( 0, t.Spacing.M, 0, t.Spacing.M )
	separator.Paint = function( _, sw, sh )

		surface.SetDrawColor( t.Colors.PopupBorder )
		surface.DrawRect( 0, 0, sw, sh )

	end
	self.Scroll:AddItem( separator )

	for id, data in ipairs( toggles ) do
		local check = vgui.Create( "GModMenuCheckBox", self.Scroll )
		check:SetFont( t.Fonts.Control )
		check:SetLabelText( data.label )
		check:SetTall( t.Popups.CompactRowHeight )
		check:SetChecked( filters[ data.key ] )
		check:Dock( TOP )
		check:DockMargin( t.Spacing.S, 0, 0, id < #toggles && gap or 0 )
		check.OnChange = function( value )

			UpdateFilter( data.key, value )

		end
		self.Scroll:AddItem( check )
	end

	local separatorTwo = vgui.Create( "EditablePanel", self.Scroll )
	separatorTwo:SetTall( t.Border )
	separatorTwo:Dock( TOP )
	separatorTwo:DockMargin( 0, t.Spacing.M, 0, t.Spacing.M )
	separatorTwo.Paint = function( _, sw, sh )

		surface.SetDrawColor( t.Colors.PopupBorder )
		surface.DrawRect( 0, 0, sw, sh )

	end
	self.Scroll:AddItem( separatorTwo )

	for id, data in ipairs( flags ) do
		local check = vgui.Create( "GModMenuCheckBox", self.Scroll )
		check:SetFont( t.Fonts.Control )
		check:SetLabelText( data.label )
		check:SetTall( t.Popups.CompactRowHeight )
		check:SetChecked( filters.Flags[ data.key ] )
		check:Dock( TOP )
		check:DockMargin( t.Spacing.S, 0, 0, id < #flags && gap or 0 )
		check.OnChange = function( value )

			UpdateFlag( data.key, value )

		end
		self.Scroll:AddItem( check )
	end

	self:UpdatePosition()

end

vgui.Register( "GModMenuServerFiltersPopup", PANEL, "PopupPanel" )
