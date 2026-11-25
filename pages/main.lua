local PANEL = {}

function PANEL:Init()

	self.Menu = vgui.Create( "GModMenuSideMenu", self )
	self.News = vgui.Create( "GModMenuNewsPanel", self )

	GModMenuContext.BindPanel( "SideMenu", self.Menu )
	GModMenuContext.BindPanel( "News", self.News )
	GModMenuContext.BindPanel( "NewsDock", self.News.IconRow )

	GModMenuContext.ForEachPopup( function( popup, name )
		local anchor = self.News.IconRow:GetPopupAnchor( name )
		popup:BindAnchorButton( IsValid( anchor ) and anchor or self.News.IconRow, self.News.IconRow )
	end )

	self.Menu:AddMenuItem( "resume_game", function()
		gui.HideGameUI()
	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "new_game", function()
		GModMenuPages.Show( "newgame" )
	end )
	self.Menu:AddMenuItem( "find_mp_game", function() end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "addons", function() end )
	self.Menu:AddMenuItem( "dupes", function() end )
	self.Menu:AddMenuItem( "saves", function() end )
	self.Menu:AddMenuItem( "demos", function() end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "options", function()
		RunGameUICommand( "OpenOptionsDialog" )
	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "disconnect", function()
		RunGameUICommand( "Disconnect" )
	end )
	self.Menu:AddMenuItem( "quit", function()
		RunGameUICommand( "QuitNoConfirm" )
	end )

	self:RefreshFromStore()

end

function PANEL:RefreshFromStore()

	local ingame = GModMenuStore.InGame
	local activeKey = ingame and "resume_game" or "new_game"

	for id, item in ipairs( self.Menu.Items ) do
		if ( item.Key == "resume_game" || item.Key == "disconnect" ) then item:SetVisible( ingame ) end
		item.Active = ( item.Key == activeKey )
	end

	self.Menu:LayoutMenu()
	self:LayoutPage()

end

function PANEL:LayoutPage()

	local m = GModMenuLayout.GetMetrics()

	self.Menu:ApplyFrame( m.railX, m.railY, m.railWidth, math.max( 120, m.screenHeight - m.bottomInset - m.railY - GModMenuTheme.Spacing.M ) )
	self.News:ApplyFrame( m.newsX, m.newsY, m.newsWidth, m.newsBannerHeight, m.newsDockHeight )

end

function PANEL:PerformLayout()
	self:LayoutPage()
end

vgui.Register( "GModMenuMainPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "main", "GModMenuMainPage" )
