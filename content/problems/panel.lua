local PANEL = {}

local function Localize( key )
	local text = language.GetPhrase( key )
	if ( text == key ) then return key end
	return text
end

local function LocalizeAny( ... )
	for _, key in ipairs( { ... } ) do
		local text = language.GetPhrase( key )
		if ( text != key ) then return text end
	end
	local fallback = select( 1, ... ) or ""
	return fallback
end

local function TextHeight( text, font, width )
	surface.SetFont( font or GModMenuTheme.Fonts.Body )
	local _, lineH = surface.GetTextSize( "Wg" )
	local lines = 0
	width = math.max( 40, width or 100 )

	for _, rawLine in ipairs( string.Explode( "\n", tostring( text or "" ) ) ) do
		local line = ""
		for word in string.gmatch( rawLine, "%S+" ) do
			local candidate = line == "" and word or line .. " " .. word
			local w = surface.GetTextSize( candidate )
			if ( w <= width || line == "" ) then
				line = candidate
			else
				lines = lines + 1
				line = word
			end
		end
		if ( line != "" ) then lines = lines + 1 end
		if ( rawLine == "" ) then lines = lines + 1 end
	end

	if ( lines < 1 ) then lines = 1 end
	return lines * lineH, lineH
end

local function AddActionButton( parent, text, primary, action )
	local t = GModMenuTheme
	local btn = vgui.Create( "GModMenuButton", parent )
	btn:Dock( RIGHT )
	btn:DockMargin( t.Spacing.S, 0, 0, 0 )
	btn:SetTall( t.NewGame.Row - t.Spacing.S )
	btn:UsePopupStyle( !primary )
	btn:UsePrimaryStyle( primary == true )
	btn:SetFont( t.Fonts.Body )
	btn:SetTruncate( false )
	btn:SetButtonText( text )
	btn:SizeToContentsX( t.Spacing.M * 2 )
	btn.Action = action
	return btn
end

function PANEL:Init()

	local t = GModMenuTheme
	self:SetMouseInputEnabled( true )
	self:SetVisible( false )
	self.Mode = "lua"
	self.ExpandedErrors = {}

	self.Header = vgui.Create( "EditablePanel", self )
	self.Header:SetMouseInputEnabled( false )

	self.Title = vgui.Create( "DLabel", self.Header )
	self.Title:SetFont( t.Fonts.Title )
	self.Title:SetTextColor( t.Colors.PopupText )
	self.Title:SetText( Localize( "problems.problems" ) )

	self.Tabs = vgui.Create( "EditablePanel", self )

	self.ErrorsTab = vgui.Create( "GModMenuButton", self.Tabs )
	self.ErrorsTab:UsePopupStyle( true )
	self.ErrorsTab:SetFont( t.Fonts.Control )
	self.ErrorsTab.Action = function()
		self.Mode = "lua"
		self:Refresh()
	end

	self.ProblemsTab = vgui.Create( "GModMenuButton", self.Tabs )
	self.ProblemsTab:UsePopupStyle( true )
	self.ProblemsTab:SetFont( t.Fonts.Control )
	self.ProblemsTab.Action = function()
		self.Mode = "problems"
		self:Refresh()
	end

	self.PermissionsTab = vgui.Create( "GModMenuButton", self.Tabs )
	self.PermissionsTab:UsePopupStyle( true )
	self.PermissionsTab:SetFont( t.Fonts.Control )
	self.PermissionsTab.Action = function()
		self.Mode = "permissions"
		self:Refresh()
	end

	self.Strict = vgui.Create( "GModMenuCheckBox", self )
	self.Strict:SetFont( t.Fonts.Body )
	self.Strict:SetLabelText( Localize( "lua_strict" ) )
	self.Strict.OnChange = function( _, checked )
		RunConsoleCommand( "lua_strict", checked && "1" || "0" )
	end

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )

	self.Empty = vgui.Create( "DLabel", self )
	self.Empty:SetFont( t.Fonts.Control )
	self.Empty:SetTextColor( t.Colors.PopupMuted )
	self.Empty:SetContentAlignment( 5 )
	self.Empty:SetVisible( false )

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:InvalidateLayout( true )
	self:Refresh()

end

function PANEL:PerformLayout( w, h )

	local t = GModMenuTheme
	local pad = t.Spacing.M * 2
	local headerH = 28
	local tabsH = t.NewGame.Row
	local strictH = self.Mode == "lua" && t.NewGame.Row || 0

	self.Header:SetPos( pad, pad )
	self.Header:SetSize( w - pad * 2, headerH )

	self.Title:SetPos( 0, 0 )
	self.Title:SetSize( self.Header:GetWide(), headerH )

	self.Tabs:SetPos( pad, pad + headerH + t.Spacing.M )
	self.Tabs:SetSize( w - pad * 2, tabsH )

	local gap = t.Spacing.S
	local tabW = math.floor( ( self.Tabs:GetWide() - gap * 2 ) / 3 )
	self.ErrorsTab:SetPos( 0, 0 )
	self.ErrorsTab:SetSize( tabW, tabsH )
	self.ProblemsTab:SetPos( tabW + gap, 0 )
	self.ProblemsTab:SetSize( tabW, tabsH )
	self.PermissionsTab:SetPos( ( tabW + gap ) * 2, 0 )
	self.PermissionsTab:SetSize( self.Tabs:GetWide() - ( tabW + gap ) * 2, tabsH )

	local contentY = pad + headerH + t.Spacing.M + tabsH + t.Spacing.M
	self.Strict:SetVisible( self.Mode == "lua" )
	if ( self.Mode == "lua" ) then
		self.Strict:SetPos( pad, h - pad - strictH )
		self.Strict:SetSize( w - pad * 2, strictH )
	end

	local contentH = math.max( 0, h - contentY - pad - ( strictH > 0 && strictH + t.Spacing.S || 0 ) )
	self.Scroll:SetPos( pad, contentY )
	self.Scroll:SetSize( w - pad * 2, contentH )
	self.Empty:SetPos( pad, contentY )
	self.Empty:SetSize( w - pad * 2, contentH )

end

function PANEL:Paint( w, h )

	local t = GModMenuTheme
	GModMenuTheme.DrawPanelFrame( self, t.Colors.PopupFill, t.Colors.PopupBorder )

end

function PANEL:BuildCard()
	local t = GModMenuTheme
	local card = vgui.Create( "EditablePanel" )
	card:Dock( TOP )
	card:DockMargin( 0, 0, 0, t.Spacing.M )
	card.Paint = function( _, w, h )
		local r = t.Radius
		draw.RoundedBox( r, 0, 0, w, h, t.Colors.PopupBorder )
		draw.RoundedBox( math.max( 0, r - 1 ), 1, 1, w - 2, h - 2, Color( 246, 248, 250, 255 ) )
	end
	self.Scroll:AddItem( card )
	return card
end

function PANEL:PaintRow( pnl, w, h, hover )
	local t = GModMenuTheme
	local r = math.max( 0, t.Radius - 2 )
	local fill = hover and Color( 250, 251, 252, 255 ) or Color( 255, 255, 255, 255 )
	draw.RoundedBox( r, 0, 0, w, h, t.Colors.PopupBorder )
	draw.RoundedBox( math.max( 0, r - 1 ), 1, 1, w - 2, h - 2, fill )
end

function PANEL:BuildErrorGroup( groupID, source )

	local t = GModMenuTheme
	local group = self:BuildCard()
	local contentW = math.max( 220, self.Scroll:GetWide() - t.Spacing.M * 2 )

	local header = vgui.Create( "EditablePanel", group )
	header:Dock( TOP )
	header:SetTall( 44 )
	header:DockMargin( t.Spacing.M, t.Spacing.M, t.Spacing.M, t.Spacing.S )

	local title = vgui.Create( "DLabel", header )
	title:Dock( FILL )
	title:DockMargin( t.Spacing.S, 0, t.Spacing.S, 0 )
	title:SetFont( t.Fonts.Control )
	title:SetTextColor( t.Colors.PopupText )
	title:SetContentAlignment( 4 )
	title:SetText( source.title or "Other" )

	local clear = AddActionButton( header, "X", false, function()
		ClearLuaErrorGroup( groupID )
		self:Refresh()
	end )
	clear:SizeToContentsX( t.Spacing.M * 2 )
	clear:SetWide( math.max( 44, clear:GetWide() ) )

	if ( source.addonid && tostring( source.addonid ) != "" ) then
		local addonID = tostring( source.addonid )
		local wsID = tonumber( addonID ) or addonID
		local uninstall = AddActionButton( header, Localize( "problems.uninstall" ), false, function() steamworks.Unsubscribe( wsID ) end )
		local disable = AddActionButton( header, Localize( "problems.disable" ), false, function() steamworks.SetShouldMountAddon( wsID, false ) steamworks.ApplyAddons() end )
		local openWS = AddActionButton( header, Localize( "problems.open_on_workshop" ), false, function() steamworks.ViewFile( wsID ) end )
		group.Think = function()
			if ( IsValid( disable ) ) then disable:SetDisabled( !steamworks.IsSubscribed( wsID ) || !steamworks.ShouldMountAddon( wsID ) ) end
			if ( IsValid( uninstall ) ) then uninstall:SetDisabled( !steamworks.IsSubscribed( wsID ) ) end
		end
	end

	local body = vgui.Create( "EditablePanel", group )
	body:Dock( TOP )
	body:DockPadding( t.Spacing.M, 0, t.Spacing.M, t.Spacing.M )
	body.Paint = function() end

	local bodyH = t.Spacing.S
	local rowW = math.max( 120, contentW - t.Spacing.M * 2 )
	for uid, err in SortedPairs( ErrorLog or {} ) do
		if ( ( err.type or "Other" ) == groupID ) then
			local msg = tostring( err.text or "" )
			local actionsW = 112
			local textW = math.max( 80, rowW - actionsW - t.Spacing.M * 4 )
			local th, lineH = TextHeight( msg, t.Fonts.Body, textW )
			local collapsedH = math.max( 112, lineH * 2 + t.Spacing.M * 2 )
			local expandedH = math.max( collapsedH, th + t.Spacing.M * 2 )
			local expanded = self.ExpandedErrors[ uid ] == true
			local rowH = expanded and expandedH or collapsedH

			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, t.Spacing.S )
			row:SetTall( rowH )
			row:SetCursor( "hand" )
			row.Paint = function( pnl, w, h )
				self:PaintRow( pnl, w, h, pnl:IsHovered() )
			end
			row.OnMousePressed = function( _, mouse )
				if ( mouse != MOUSE_LEFT ) then return end
				self.ExpandedErrors[ uid ] = !self.ExpandedErrors[ uid ]
				self:Refresh()
			end

			local actions = vgui.Create( "EditablePanel", row )
			actions:Dock( RIGHT )
			actions:SetWide( actionsW )
			actions:DockMargin( 0, t.Spacing.M, t.Spacing.M, t.Spacing.M )

			local count = vgui.Create( "DLabel", actions )
			count:Dock( TOP )
			count:SetTall( 28 )
			count:SetFont( t.Fonts.Control )
			count:SetContentAlignment( 9 )
			local severityColor = err.realm == "menu" and t.Colors.Severity1 or t.Colors.Severity2
			count:SetTextColor( severityColor )
			count:SetText( "x" .. tostring( err.count or 1 ) )

			local copy = AddActionButton( actions, Localize( "spawnmenu.menu.copy" ), false, function()
				local prepend = ""
				if ( err.title && err.title != "" && err.title != "Other" ) then prepend = "[" .. err.title .. "] " end
				SetClipboardText( prepend .. msg )
			end )
			copy:Dock( BOTTOM )
			copy:DockMargin( 0, t.Spacing.S, 0, 0 )
			copy:SetTall( t.NewGame.Row )
			copy:SetWide( actionsW )

			local text = vgui.Create( "DLabel", row )
			text:Dock( FILL )
			text:DockMargin( t.Spacing.M * 2, t.Spacing.M, t.Spacing.M, t.Spacing.M )
			text:SetFont( t.Fonts.Body )
			text:SetWrap( true )
			text:SetAutoStretchVertical( false )
			text:SetTextColor( t.Colors.PopupText )
			text:SetContentAlignment( 7 )
			text:SetText( msg )

			bodyH = bodyH + rowH + t.Spacing.S
		end
	end

	body:SetTall( math.max( t.Spacing.M, bodyH ) )
	group:SetTall( t.Spacing.M + 44 + t.Spacing.S + body:GetTall() + t.Spacing.M )

end

function PANEL:BuildProblemGroup( groupID )

	local t = GModMenuTheme
	local group = self:BuildCard()
	local contentW = math.max( 220, self.Scroll:GetWide() - t.Spacing.M * 2 )

	local header = vgui.Create( "DLabel", group )
	header:Dock( TOP )
	header:DockMargin( t.Spacing.M * 2, t.Spacing.M, t.Spacing.M * 2, t.Spacing.S )
	header:SetTall( 24 )
	header:SetFont( t.Fonts.Control )
	header:SetTextColor( t.Colors.PopupText )
	header:SetText( Localize( "problem_grp." .. groupID ) )

	local body = vgui.Create( "EditablePanel", group )
	body:Dock( TOP )
	body:DockPadding( t.Spacing.M, 0, t.Spacing.M, t.Spacing.M )
	body.Paint = function() end

	local bodyH = t.Spacing.S
	for uid, prob in SortedPairs( Problems or {} ) do
		if ( ( prob.type or "other" ) == groupID ) then
			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, t.Spacing.S )
			row.Paint = function( pnl, w, h )
				self:PaintRow( pnl, w, h )
			end

			local actionW = 0
			if ( prob.fix ) then
				local fix = vgui.Create( "GModMenuButton", row )
				fix:Dock( RIGHT )
				fix:DockMargin( 0, t.Spacing.M, t.Spacing.M, t.Spacing.M )
				fix:UsePrimaryStyle( true )
				fix:SetFont( t.Fonts.Body )
				fix:SetTruncate( false )
				fix:SetButtonText( Localize( "problems.quick_fix" ) )
				fix:SizeToContentsX( t.Spacing.M * 2 )
				fix:SetWide( math.max( 96, fix:GetWide() ) )
				fix:SetTall( t.NewGame.Row - t.Spacing.S )
				fix.Action = function()
					prob.fix()
					self:Refresh()
				end
				actionW = fix:GetWide() + t.Spacing.M
			end

			local msg = Localize( prob.text or "" )
			local textW = math.max( 80, contentW - t.Spacing.M * 4 - actionW )
			local th = TextHeight( msg, t.Fonts.Body, textW )
			local rowH = math.max( 52, th + t.Spacing.M * 2 )
			row:SetTall( rowH )

			local text = vgui.Create( "DLabel", row )
			text:Dock( FILL )
			text:DockMargin( t.Spacing.M * 2, t.Spacing.M, actionW > 0 && t.Spacing.S || t.Spacing.M * 2, t.Spacing.M )
			text:SetFont( t.Fonts.Body )
			text:SetWrap( true )
			text:SetAutoStretchVertical( false )
			text:SetTextColor( t.Colors.PopupText )
			text:SetContentAlignment( 7 )
			text:SetText( msg )

			bodyH = bodyH + rowH + t.Spacing.S
		end
	end

	body:SetTall( math.max( t.Spacing.M, bodyH ) )
	group:SetTall( t.Spacing.M + 24 + t.Spacing.S + body:GetTall() + t.Spacing.M )

end

function PANEL:BuildPermissions()

	local t = GModMenuTheme
	local perms = permissions && permissions.GetAll && permissions.GetAll() or { temporary = {}, permanent = {} }
	local groups = {}

	for address, perm in pairs( perms.temporary or {} ) do
		groups[ address ] = groups[ address ] or {}
		for _, p in ipairs( string.Explode( ",", perm ) ) do if ( p != "" ) then groups[ address ][ p ] = true end end
	end
	for address, perm in pairs( perms.permanent or {} ) do
		groups[ address ] = groups[ address ] or {}
		for _, p in ipairs( string.Explode( ",", perm ) ) do if ( p != "" ) then groups[ address ][ p ] = groups[ address ][ p ] == true || false end end
	end

	local hasItems = false
	local contentW = math.max( 220, self.Scroll:GetWide() - t.Spacing.M * 2 )
	for address, plist in SortedPairs( groups ) do
		hasItems = true
		local group = self:BuildCard()
		local header = vgui.Create( "DLabel", group )
		header:Dock( TOP )
		header:DockMargin( t.Spacing.M * 2, t.Spacing.M, t.Spacing.M * 2, t.Spacing.S )
		header:SetTall( 24 )
		header:SetFont( t.Fonts.Control )
		header:SetTextColor( t.Colors.PopupText )
		header:SetText( address )

		local body = vgui.Create( "EditablePanel", group )
		body:Dock( TOP )
		body:DockPadding( t.Spacing.M, 0, t.Spacing.M, t.Spacing.M )
		body.Paint = function() end

		local bodyH = t.Spacing.S
		for perm, temp in SortedPairs( plist ) do
			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, t.Spacing.S )
			row.Paint = function( pnl, w, h )
				self:PaintRow( pnl, w, h )
			end

			local revoke = AddActionButton( row, Localize( "spawnmenu.menu.delete" ), false, function()
				if ( permissions && permissions.Revoke ) then permissions.Revoke( perm, address ) end
				self:Refresh()
			end )
			revoke:Dock( RIGHT )
			revoke:DockMargin( 0, t.Spacing.M, t.Spacing.M, t.Spacing.M )
			revoke:SizeToContentsX( t.Spacing.M * 2 )
			revoke:SetWide( math.max( 88, revoke:GetWide() ) )
			revoke:SetTall( t.NewGame.Row - t.Spacing.S )

			local actionW = revoke:GetWide() + t.Spacing.M
			local descMsg = Localize( "permission." .. perm .. ".help" )
			local textW = math.max( 80, contentW - t.Spacing.M * 4 - actionW )
			local dh = TextHeight( descMsg, t.Fonts.Body, textW )
			local rowH = math.max( 60, 28 + dh + t.Spacing.M * 2 )
			row:SetTall( rowH )

			local name = vgui.Create( "DLabel", row )
			name:Dock( TOP )
			name:DockMargin( t.Spacing.M * 2, t.Spacing.M, actionW + t.Spacing.S, 0 )
			name:SetTall( 20 )
			name:SetFont( t.Fonts.Control )
			name:SetTextColor( t.Colors.PopupText )
			name:SetText( Localize( "permission." .. perm ) .. ( temp && " (TEMP)" || "" ) )

			local desc = vgui.Create( "DLabel", row )
			desc:Dock( TOP )
			desc:DockMargin( t.Spacing.M * 2, 0, actionW + t.Spacing.S, t.Spacing.M )
			desc:SetTall( dh )
			desc:SetFont( t.Fonts.Body )
			desc:SetWrap( true )
			desc:SetAutoStretchVertical( false )
			desc:SetTextColor( t.Colors.PopupMuted )
			desc:SetText( descMsg )

			bodyH = bodyH + rowH + t.Spacing.S
		end

		body:SetTall( math.max( t.Spacing.M, bodyH ) )
		group:SetTall( t.Spacing.M + 24 + t.Spacing.S + body:GetTall() + t.Spacing.M )
	end

	return hasItems
end

function PANEL:Refresh()

	local errCount = 0
	for _, _ in pairs( ErrorLog or {} ) do errCount = errCount + 1 end
	local probCount = 0
	for _, _ in pairs( Problems or {} ) do probCount = probCount + 1 end

	self.Title:SetText( Localize( "problems.problems" ) )

	self.ErrorsTab:SetButtonText( Localize( "problems.lua_errors" ) .. " (" .. tostring( errCount ) .. ")" )
	self.ProblemsTab:SetButtonText( Localize( "problems.problems" ) .. " (" .. tostring( probCount ) .. ")" )
	self.PermissionsTab:SetButtonText( Localize( "permissions.title" ) )
	self.ErrorsTab.Active = self.Mode == "lua"
	self.ProblemsTab.Active = self.Mode == "problems"
	self.PermissionsTab.Active = self.Mode == "permissions"

	if ( self.Mode == "lua" ) then
		self.Strict:SetChecked( GetConVarNumber( "lua_strict" ) == 1 )
	end

	self.Scroll:Clear()

	local hasItems = false
	if ( self.Mode == "lua" ) then
		local groups = {}
		for uid, err in pairs( ErrorLog or {} ) do
			local id = err.type or "Other"
			groups[ id ] = err
		end
		for groupID, err in SortedPairs( groups ) do
			hasItems = true
			self:BuildErrorGroup( groupID, err )
		end
		self.Empty:SetText( Localize( "problems.no_lua_errors" ) )
	elseif ( self.Mode == "problems" ) then
		local groups = {}
		for uid, prob in pairs( Problems or {} ) do
			groups[ prob.type or "other" ] = true
		end
		for groupID, _ in SortedPairs( groups ) do
			hasItems = true
			self:BuildProblemGroup( groupID )
		end
		self.Empty:SetText( Localize( "problems.no_problems" ) )
	else
		hasItems = self:BuildPermissions()
		self.Empty:SetText( Localize( "permissions.none" ) )
	end

	self.Empty:SetVisible( !hasItems )
	self.Scroll:SetVisible( hasItems )
	self.Scroll:InvalidateLayout( true )
	self:InvalidateLayout( true )

end

vgui.Register( "GModMenuProblemsPanel", PANEL, "EditablePanel" )
