
local POPUP = {}

function POPUP:Init()

	self.BaseClass.Init( self )
	local t = GModMenuTheme
	local ng = t.NewGame

	self.ContentPadding = t.Spacing.M * 2
	self:SetWide( t.Addons.ConfirmWidth )
	self:SetTall( 172 )
	self:SetZPos( 1000 )
	self.OnConfirm = nil

	self.Title = vgui.Create( "DLabel", self )
	self.Title:SetFont( t.Fonts.Title )
	self.Title:SetTextColor( ng.Text )
	self.Title:SetContentAlignment( 5 )
	self.Title:SetTall( ng.CaptionHeight * 2 )

	self.Message = vgui.Create( "DLabel", self )
	self.Message:SetFont( t.Fonts.Control )
	self.Message:SetTextColor( ng.Label )
	self.Message:SetContentAlignment( 5 )
	self.Message:SetWrap( true )
	self.Message:SetTall( ng.CaptionHeight * 3 )

	self.Confirm = vgui.Create( "GModMenuButton", self )
	self.Confirm:UsePrimaryStyle( true )
	self.Confirm:SetFont( ng.ControlFont )
	self.Confirm:BindLocalizationKey( "addons.confirm" )
	self.Confirm.Action = function()

		local callback = self.OnConfirm
		self.OnConfirm = nil
		self:Close()
		if ( callback ) then callback() end

	end

	self.Cancel = vgui.Create( "GModMenuButton", self )
	self.Cancel:UsePopupStyle( true )
	self.Cancel:SetFont( ng.ControlFont )
	self.Cancel:BindLocalizationKey( "addons.cancel" )
	self.Cancel.Action = function()

		self.OnConfirm = nil
		self:Close()

	end

	self:RefreshContent()

end

function POPUP:SetRequest( title, message, confirmText, callback )

	self.Title:SetText( title or "" )
	self.Message:SetText( message or "" )
	self.Confirm:SetButtonText( confirmText or language.GetPhrase( "addons.confirm" ) )
	self.OnConfirm = callback
	self:RefreshContent()

end

function POPUP:RefreshContent()

	local t = GModMenuTheme
	local ng = t.NewGame
	local pad = self.ContentPadding
	local w = self:GetWide()
	local innerW = math.max( 0, w - pad * 2 )
	local buttonH = ng.ButtonHeight
	local gap = t.Spacing.S

	self.Title:SetPos( pad, pad )
	self.Title:SetSize( innerW, ng.CaptionHeight * 2 )
	self.Message:SetPos( pad, pad + ng.CaptionHeight * 2 )
	self.Message:SetSize( innerW, ng.CaptionHeight * 3 )

	local buttonY = pad + ng.CaptionHeight * 5 + gap
	local buttonW = math.floor( ( innerW - gap ) / 2 )
	self.Confirm:SetPos( pad, buttonY )
	self.Confirm:SetSize( buttonW, buttonH )
	self.Cancel:SetPos( pad + buttonW + gap, buttonY )
	self.Cancel:SetSize( buttonW, buttonH )

	self:SetTall( buttonY + buttonH + pad )

end

function POPUP:UpdatePosition()

	local w, h = self:GetSize()
	self:SetPos(
		math.floor( math.max( 0, ScrW() - w ) / 2 ),
		math.floor( math.max( 0, ScrH() - h ) / 2 )
	)

end

function POPUP:OnKeyCodePressed( key )

	if ( key == KEY_ESCAPE ) then
		self.OnConfirm = nil
		self:Close()
	end

end

vgui.Register( "GModMenuAddonsConfirmPopup", POPUP, "GModMenuPopupPanel" )
