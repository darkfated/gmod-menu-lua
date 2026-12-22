
local PANEL = {}

local function Localize( key )

	local text = language.GetPhrase( key )
	if ( text == key ) then return key end
	return text

end

local function TextHeight( text, font, width )

	surface.SetFont( font or GModMenu.Theme.Fonts.Body )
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

	local t = GModMenu.Theme
	local ng = t.NewGame
	local btn = vgui.Create( "GModMenuButton", parent )
	btn:Dock( RIGHT )
	btn:DockMargin( ng.ControlGap, 0, 0, 0 )
	btn:SetTall( ng.ButtonHeight )
	btn:UsePopupStyle( !primary )
	btn:UsePrimaryStyle( primary == true )
	btn:SetFont( t.Fonts.Control )
	btn:SetTruncate( false )
	btn:SetButtonText( text )
	btn:SizeToContentsX( ng.Pad )
	btn.Action = action
	return btn

end

function PANEL:Init()

	local t = GModMenu.Theme
	local ng = t.NewGame
	self:SetMouseInputEnabled( true )
	self:SetVisible( false )
	self.Mode = "lua"
	self.ExpandedErrors = {}
	self.ErrorCounts = {}

	self.Header = vgui.Create( "EditablePanel", self )
	self.Header:SetMouseInputEnabled( false )

	self.Title = vgui.Create( "DLabel", self.Header )
	self.Title:SetFont( t.Fonts.Title )
	self.Title:SetTextColor( ng.Text )
	self.Title:SetContentAlignment( 4 )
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
	self.Strict:SetFont( t.Fonts.Control )
	self.Strict:SetLabelText( Localize( "lua_strict" ) )
	self.Strict.OnChange = function( _, checked )

		RunConsoleCommand( "lua_strict", checked && "1" || "0" )

	end

	self.Scroll = vgui.Create( "GModMenuScrollPanel", self )

	self.Empty = vgui.Create( "DLabel", self )
	self.Empty:SetFont( t.Fonts.Control )
	self.Empty:SetTextColor( ng.Label )
	self.Empty:SetContentAlignment( 5 )
	self.Empty:SetVisible( false )

end

function PANEL:Open( selectDefault )

	if ( selectDefault ) then
		self.Mode = next( ErrorLog ) && "lua" || "problems"
	elseif ( self.Mode == "lua" && !next( ErrorLog ) ) then
		self.Mode = "problems"
	elseif ( self.Mode == "problems" && !next( Problems ) && next( ErrorLog ) ) then
		self.Mode = "lua"
	end

	self:SetVisible( true )
	self:Refresh()

end

function PANEL:UpdateErrorCount( uid, count )

	local label = self.ErrorCounts[ uid ]
	if ( self:IsVisible() && IsValid( label ) ) then label:SetText( "x" .. count ) end

end

function PANEL:ApplyFrame( x, y, w, h )

	self:SetPos( x, y )
	self:SetSize( w, h )
	self:InvalidateLayout( true )
	self:Refresh()

end

function PANEL:PerformLayout( w, h )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local pad = ng.Pad
	local headerH = ng.ButtonHeight
	local tabsH = ng.ButtonHeight
	local strictH = self.Mode == "lua" && ng.ButtonHeight || 0
	local gap = ng.ControlGap

	self.Header:SetPos( pad, pad )
	self.Header:SetSize( w - pad * 2, headerH )

	self.Title:SetPos( 0, 0 )
	self.Title:SetSize( self.Header:GetWide(), headerH )

	self.Tabs:SetPos( pad, pad + headerH + gap )
	self.Tabs:SetSize( w - pad * 2, tabsH )

	local tabW = math.floor( ( self.Tabs:GetWide() - gap * 2 ) / 3 )
	self.ErrorsTab:SetPos( 0, 0 )
	self.ErrorsTab:SetSize( tabW, tabsH )
	self.ProblemsTab:SetPos( tabW + gap, 0 )
	self.ProblemsTab:SetSize( tabW, tabsH )
	self.PermissionsTab:SetPos( ( tabW + gap ) * 2, 0 )
	self.PermissionsTab:SetSize( self.Tabs:GetWide() - ( tabW + gap ) * 2, tabsH )

	local contentY = pad + headerH + gap + tabsH + gap
	self.Strict:SetVisible( self.Mode == "lua" )
	if ( self.Mode == "lua" ) then
		self.Strict:SetPos( pad, h - pad - strictH )
		self.Strict:SetSize( w - pad * 2, strictH )
	end

	local contentH = math.max( 0, h - contentY - pad - ( strictH > 0 && strictH + gap || 0 ) )
	self.Scroll:SetPos( pad, contentY )
	self.Scroll:SetSize( w - pad * 2, contentH )
	self.Empty:SetPos( pad, contentY )
	self.Empty:SetSize( w - pad * 2, contentH )

end

function PANEL:Paint( w, h )

	local t = GModMenu.Theme
	GModMenu.Theme.DrawPanelFrame( self, t.Colors.PopupFill, t.Colors.PopupBorder )

end

function PANEL:BuildCard()

	local t = GModMenu.Theme
	local ng = t.NewGame
	local card = vgui.Create( "EditablePanel" )
	card:Dock( TOP )
	card:DockMargin( 0, 0, 0, ng.ControlGap )
	card.Paint = function( _, w, h )

		draw.RoundedBox( ng.PanelRadius, 0, 0, w, h, t.Colors.PopupBorder )
		draw.RoundedBox( math.max( 0, ng.PanelRadius - 1 ), 1, 1, w - 2, h - 2, t.Colors.White )

	end
	self.Scroll:AddItem( card )
	return card

end

function PANEL:PaintRow( pnl, w, h, hover )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local fill = hover and ng.DropdownHoverFill or t.Colors.White
	draw.RoundedBox( ng.InputRadius, 0, 0, w, h, t.Colors.PopupBorder )
	draw.RoundedBox( math.max( 0, ng.InputRadius - 1 ), 1, 1, w - 2, h - 2, fill )

end

function PANEL:BuildErrorGroup( groupID, source )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local group = self:BuildCard()
	local pad = ng.Pad
	local gap = ng.ControlGap
	local contentW = math.max( 220, self.Scroll:GetWide() - t.ScrollGap - t.Border * 2 )

	local header = vgui.Create( "EditablePanel", group )
	header:Dock( TOP )
	header:SetTall( ng.ButtonHeight )
	header:DockMargin( pad, pad, pad, gap )

	local title = vgui.Create( "DLabel", header )
	title:Dock( FILL )
	title:DockMargin( 0, 0, gap, 0 )
	title:SetFont( t.Fonts.Title )
	title:SetTextColor( ng.Text )
	title:SetContentAlignment( 4 )
	title:SetText( source.title or "Other" )

	local clear = AddActionButton( header, "X", false, function()

		ClearLuaErrorGroup( groupID )

	end )
	clear:SizeToContentsX( pad )
	clear:SetWide( math.max( ng.ButtonHeight, clear:GetWide() ) )

	if ( source.addonid && tostring( source.addonid ) != "" ) then
		local wsID = tostring( source.addonid )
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
	body:DockPadding( pad, 0, pad, pad )
	body.Paint = function() end

	local bodyH = 0
	local rowW = math.max( 120, contentW - pad * 2 )
	for uid, err in SortedPairs( ErrorLog or {} ) do
		if ( ( err.type or "Other" ) == groupID ) then
			local msg = tostring( err.text or "" )
			local actionsW = 120
			local textW = math.max( 80, rowW - actionsW - pad * 3 )
			local th, lineH = TextHeight( msg, t.Fonts.Control, textW )
			local collapsedH = math.max( ng.ButtonHeight * 2 + pad, lineH * 2 + pad * 2 )
			local expandedH = math.max( collapsedH, th + pad * 2 )
			local expanded = self.ExpandedErrors[ uid ] == true
			local rowH = expanded and expandedH or collapsedH

			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, gap )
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
			actions:DockMargin( 0, pad, pad, pad )

			local count = vgui.Create( "DLabel", actions )
			self.ErrorCounts[ uid ] = count
			count:Dock( TOP )
			count:SetTall( ng.CaptionHeight )
			count:SetFont( t.Fonts.Title )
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
			copy:DockMargin( 0, gap, 0, 0 )
			copy:SetTall( ng.ButtonHeight )
			copy:SetWide( actionsW )

			local text = vgui.Create( "DLabel", row )
			text:Dock( FILL )
			text:DockMargin( pad, pad, gap, pad )
			text:SetFont( t.Fonts.Control )
			text:SetWrap( true )
			text:SetAutoStretchVertical( false )
			text:SetTextColor( ng.Text )
			text:SetContentAlignment( 7 )
			text:SetText( msg )

			bodyH = bodyH + rowH + gap
		end
	end

	if ( bodyH > 0 ) then bodyH = bodyH - gap end
	body:SetTall( math.max( pad, bodyH + pad ) )
	group:SetTall( pad + ng.ButtonHeight + gap + body:GetTall() )

end

function PANEL:BuildProblemGroup( groupID )

	local t = GModMenu.Theme
	local ng = t.NewGame
	local group = self:BuildCard()
	local pad = ng.Pad
	local gap = ng.ControlGap
	local contentW = math.max( 220, self.Scroll:GetWide() - t.ScrollGap - t.Border * 2 )

	local header = vgui.Create( "DLabel", group )
	header:Dock( TOP )
	header:DockMargin( pad, pad, pad, gap )
	header:SetTall( ng.CaptionHeight )
	header:SetFont( t.Fonts.Title )
	header:SetTextColor( ng.Text )
	header:SetText( Localize( "problem_grp." .. groupID ) )

	local body = vgui.Create( "EditablePanel", group )
	body:Dock( TOP )
	body:DockPadding( pad, 0, pad, pad )
	body.Paint = function() end

	local bodyH = 0
	for uid, prob in SortedPairs( Problems or {} ) do
		if ( ( prob.type or "other" ) == groupID ) then
			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, gap )
			row.Paint = function( pnl, w, h )

				self:PaintRow( pnl, w, h )

			end

			local actionW = 0
			if ( prob.fix && ( !prob.menuOnly || !IsInGame() ) ) then
				local fix = vgui.Create( "GModMenuButton", row )
				fix:Dock( RIGHT )
				fix:DockMargin( 0, pad, pad, pad )
				fix:UsePrimaryStyle( true )
				fix:SetFont( t.Fonts.Control )
				fix:SetTruncate( false )
				fix:SetButtonText( Localize( "problems.quick_fix" ) )
				fix:SizeToContentsX( pad )
				fix:SetWide( math.max( 112, fix:GetWide() ) )
				fix:SetTall( ng.ButtonHeight )
				fix.Action = function()

					local current = Problems[ uid ]
					if ( current && current.fix ) then current.fix() end

				end
				actionW = fix:GetWide() + pad
			end

			local msg = Localize( prob.text or "" )
			local textW = math.max( 80, contentW - pad * 4 - actionW )
			local th = TextHeight( msg, t.Fonts.Control, textW )
			local rowH = math.max( ng.ButtonHeight + pad * 2, th + pad * 2 )
			row:SetTall( rowH )

			local text = vgui.Create( "DLabel", row )
			text:Dock( FILL )
			text:DockMargin( pad, pad, actionW > 0 && gap || pad, pad )
			text:SetFont( t.Fonts.Control )
			text:SetWrap( true )
			text:SetAutoStretchVertical( false )
			text:SetTextColor( ng.Text )
			text:SetContentAlignment( 7 )
			text:SetText( msg )

			bodyH = bodyH + rowH + gap
		end
	end

	if ( bodyH > 0 ) then bodyH = bodyH - gap end
	body:SetTall( math.max( pad, bodyH + pad ) )
	group:SetTall( pad + ng.CaptionHeight + gap + body:GetTall() )

end

function PANEL:BuildPermissions()

	local t = GModMenu.Theme
	local ng = t.NewGame
	local pad = ng.Pad
	local gap = ng.ControlGap
	local perms = permissions && permissions.GetAll && permissions.GetAll() or { temporary = {}, permanent = {} }
	local groups = {}

	for address, perm in pairs( perms.temporary or {} ) do
		groups[ address ] = groups[ address ] or {}
		for _, p in ipairs( string.Explode( ",", perm ) ) do if ( p != "" ) then groups[ address ][ p ] = true end end
	end
	for address, perm in pairs( perms.permanent or {} ) do
		groups[ address ] = groups[ address ] or {}
		for _, p in ipairs( string.Explode( ",", perm ) ) do if ( p != "" ) then groups[ address ][ p ] = groups[ address ][ p ] == true end end
	end

	local hasItems = false
	local contentW = math.max( 220, self.Scroll:GetWide() - t.ScrollGap - t.Border * 2 )
	for address, plist in SortedPairs( groups ) do
		hasItems = true
		local group = self:BuildCard()
		local header = vgui.Create( "DLabel", group )
		header:Dock( TOP )
		header:DockMargin( pad, pad, pad, gap )
		header:SetTall( ng.CaptionHeight )
		header:SetFont( t.Fonts.Title )
		header:SetTextColor( ng.Text )
		header:SetText( address )

		local body = vgui.Create( "EditablePanel", group )
		body:Dock( TOP )
		body:DockPadding( pad, 0, pad, pad )
		body.Paint = function() end

		local bodyH = 0
		for perm, temp in SortedPairs( plist ) do
			local row = vgui.Create( "EditablePanel", body )
			row:Dock( TOP )
			row:DockMargin( 0, 0, 0, gap )
			row.Paint = function( pnl, w, h )

				self:PaintRow( pnl, w, h )

			end

			local revoke = AddActionButton( row, Localize( "spawnmenu.menu.delete" ), false, function()

				if ( permissions && permissions.Revoke ) then permissions.Revoke( perm, address ) end
				self:Refresh()

			end )
			revoke:Dock( RIGHT )
			revoke:DockMargin( 0, pad, pad, pad )
			revoke:SizeToContentsX( pad )
			revoke:SetWide( math.max( 96, revoke:GetWide() ) )
			revoke:SetTall( ng.ButtonHeight )

			local actionW = revoke:GetWide() + pad
			local descMsg = Localize( "permission." .. perm .. ".help" )
			local textW = math.max( 80, contentW - pad * 4 - actionW )
			local dh = TextHeight( descMsg, t.Fonts.Control, textW )
			local rowH = math.max( ng.ButtonHeight + pad * 2, ng.CaptionHeight + dh + pad * 2 )
			row:SetTall( rowH )

			local name = vgui.Create( "DLabel", row )
			name:Dock( TOP )
			name:DockMargin( pad, pad, actionW + gap, 0 )
			name:SetTall( ng.CaptionHeight )
			name:SetFont( t.Fonts.Control )
			name:SetTextColor( ng.Text )
			name:SetText( Localize( "permission." .. perm ) .. ( temp && " (TEMP)" || "" ) )

			local desc = vgui.Create( "DLabel", row )
			desc:Dock( TOP )
			desc:DockMargin( pad, ng.ControlSubGap, actionW + gap, pad )
			desc:SetTall( dh )
			desc:SetFont( t.Fonts.Body )
			desc:SetWrap( true )
			desc:SetAutoStretchVertical( false )
			desc:SetTextColor( ng.Label )
			desc:SetText( descMsg )

			bodyH = bodyH + rowH + gap
		end

		if ( bodyH > 0 ) then bodyH = bodyH - gap end
		body:SetTall( math.max( pad, bodyH + pad ) )
		group:SetTall( pad + ng.CaptionHeight + gap + body:GetTall() )
	end

	return hasItems

end

function PANEL:Refresh()

	if ( !self:IsVisible() ) then return end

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

	local scroll = self.Scroll:GetVBar():GetScroll()
	self.ErrorCounts = {}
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
	self.Scroll:PerformLayoutInternal()
	local bar = self.Scroll:GetVBar()
	bar:SetScroll( math.Clamp( scroll, 0, math.max( 0, self.Scroll:GetCanvas():GetTall() - self.Scroll:GetTall() ) ) )
	self:InvalidateLayout( true )

end

vgui.Register( "GModMenuProblemsPanel", PANEL, "EditablePanel" )
