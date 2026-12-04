
local PANEL = {}

function PANEL:Init()

	local ng = GModMenuTheme.NewGame

	GModMenuDetails.Init( self, GModMenuSavesBrowser, "saves", "ugc.disabled" )

	self.Load = vgui.Create( "GModMenuButton", self )
	self.Load:UsePopupStyle( true )
	self.Load:UsePrimaryStyle( true )
	self.Load:SetFont( ng.ControlFont )
	self.Load:SetButtonText( "Load save" )
	self.Load.Action = function()

		if ( !self.Record ) then return end
		if ( GModMenuSavesBrowser.Load( self.Record.id ) && self.Record.localFile ) then self:Refresh() end

	end

	self.Secondary = vgui.Create( "GModMenuButton", self )
	self.Secondary:UsePopupStyle( true )
	self.Secondary:SetFont( ng.ControlFont )
	self.Secondary.Action = function()

		if ( !self.Record ) then return end
		if ( self.Record.localFile ) then
			self:ConfirmDelete()
		else
			GModMenuSavesBrowser.SetSubscribed( self.Record.id, !self.Record.subscribed )
			if ( self.OnChanged ) then self.OnChanged() end
		end

	end

	self.Tertiary = vgui.Create( "GModMenuButton", self )
	self.Tertiary:UsePopupStyle( true )
	self.Tertiary:SetFont( ng.ControlFont )
	self.Tertiary.Action = function()

		if ( !self.Record ) then return end
		if ( self.Record.localFile ) then
			GModMenuSavesBrowser.PublishLocal( self.Record.id )
		else
			GModMenuSavesBrowser.OpenWorkshop( self.Record.id )
		end

	end

end

function PANEL:SetSave( save )

	GModMenuDetails.SetRecord( self, save )

end

function PANEL:FormatSize( size )

	size = tonumber( size ) or 0
	if ( size <= 0 ) then return "" end
	if ( size < 1024 ) then return size .. " B" end
	if ( size < 1024 * 1024 ) then return math.floor( size / 1024 ) .. " KB" end
	return string.format( "%.1f MB", size / 1024 / 1024 )

end

function PANEL:DetailRows()

	local save = self.Record
	if ( !save ) then return {} end

	local sourceValue = language.GetPhrase( "steam_workshop" )
	if ( save.localFile ) then
		sourceValue = save.file
	elseif ( save.wsid != "" ) then
		sourceValue = save.wsid
	end

	local author = save.author
	if ( author == "" ) then
		author = language.GetPhrase( "steam_workshop" )
		if ( save.localFile ) then author = language.GetPhrase( "saves.local" ) end
	end

	local map = save.map
	if ( !map || map == "" ) then map = language.GetPhrase( "saves.noneonmap" ) end

	return {
		{ label = "Author", value = author },
		{ label = language.GetPhrase( "steam_workshop" ), value = sourceValue },
		{ label = "Map", value = map },
		{ label = "Size", value = self:FormatSize( save.size ) }
	}

end

function PANEL:DetailIcon()

	return GModMenuSavesBrowser.GetIcon( self.Record.id )

end

function PANEL:DetailStatus()

	local t = GModMenuTheme
	local cfg = t.Addons
	local save = self.Record
	local status = save.localFile && "LOCAL" || "WS"
	local green = save.localFile || save.subscribed
	return status, green && cfg.StatusOn || cfg.StatusNeutral, t.Colors.White

end

function PANEL:Refresh()

	local save = self.Record
	local blocked = GModMenuSavesBrowser.WorkshopDisabled()
	self.DetailsDisabled = blocked && save && !save.localFile || false

	GModMenuDetails.UpdateVotes( self )

	if ( save && !save.localFile ) then
		self.Secondary:SetButtonText( save.subscribed && "Unsubscribe" || "Subscribe" )
		self.Tertiary:SetButtonText( language.GetPhrase( "problems.open_on_workshop" ) )
	else
		self.Secondary:SetButtonText( "Delete save" )
		self.Tertiary:SetButtonText( "Publish save" )
	end

	self.Load:SetDisabled( !save || ( blocked && !save.localFile ) )
	self.Secondary:SetDisabled( !save || ( blocked && !save.localFile ) )
	self.Tertiary:SetDisabled( !save || ( blocked && !save.localFile ) )
	GModMenuDetails.LayoutInfo( self )

end

function PANEL:RefreshLocalization()

	self:Refresh()

end

function PANEL:ConfirmDelete()

	local save = self.Record
	if ( !save || !save.localFile ) then return end

	local popup = GModMenuContext.GetPopup( "saveConfirm" )
	if ( !IsValid( popup ) ) then return end

	popup:SetRequest(
		save.title,
		language.GetPhrase( "addons.cannotundo" ),
		"Delete save",
		function()

			if ( GModMenuSavesBrowser.DeleteLocal( save.id ) && self.OnChanged ) then self.OnChanged() end

		end
	)
	popup:Open()

end

function PANEL:ApplyFrame( x, y, w, h )

	GModMenuDetails.ApplyFrame( self, x, y, w, h, 3 )

	local pad, innerW, buttonH, gap, buttonY = GModMenuDetails.GetButtonFrame( self, 3 )
	self.Load:SetPos( pad, buttonY + buttonH + gap )
	self.Load:SetSize( innerW, buttonH )
	self.Secondary:SetPos( pad, buttonY + ( buttonH + gap ) * 2 )
	self.Secondary:SetSize( innerW, buttonH )
	self.Tertiary:SetPos( pad, buttonY + ( buttonH + gap ) * 3 )
	self.Tertiary:SetSize( innerW, buttonH )

end

function PANEL:Paint( w, h )

	GModMenuDetails.Paint( self, w, h )

end

vgui.Register( "GModMenuSavesDetails", PANEL, "EditablePanel" )
