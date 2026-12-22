
local PANEL = {}

function PANEL:Init()

	self.Menu = vgui.Create( "GModMenuSideMenu", self )
	self.News = vgui.Create( "GModMenuNewsPanel", self )
	self.Problems = vgui.Create( "GModMenuProblemsPanel", self )
	self.Actions = vgui.Create( "GModMenuActionsPanel", self )

	GModMenuContext.BindPanel( "SideMenu", self.Menu )
	GModMenuContext.BindPanel( "News", self.News )
	GModMenuContext.BindPanel( "Problems", self.Problems )
	GModMenuContext.BindPanel( "Actions", self.Actions )

	GModMenuEvents.Listen( "InGameChanged", self, self.RefreshFromStore )
	GModMenuEvents.Listen( "GamemodeChanged", self.Menu, self.Menu.LayoutMenu )
	GModMenuEvents.Listen( "NewsChanged", self.News, self.News.RefreshFromStore )
	GModMenuEvents.Listen( "ProblemsChanged", self.Problems, self.Problems.Refresh )
	GModMenuEvents.Listen( "LuaErrorRepeated", self.Problems, self.Problems.UpdateErrorCount )
	GModMenuEvents.Listen( "LanguageChanged", self.Problems, self.Problems.Refresh )

	GModMenuContext.ForEachPopup( function( popup, name )

		local anchor = self.Actions:GetPopupAnchor( name )
		popup:BindAnchorButton( anchor or self.Actions, self.Actions )

	end )

	self.Menu:AddMenuItem( "resume_game", function()

		gui.HideGameUI()

	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "new_game", function()

		GModMenuPages.Show( "newgame" )

	end )
	self.Menu:AddMenuItem( "find_mp_game", function()

		GModMenuPages.Show( "multiplayer" )

	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "addons", function()

		GModMenuPages.Show( "addons" )

	end )
	self.Menu:AddMenuItem( "dupes", function()

		GModMenuPages.Show( "dupes" )

	end )
	self.Menu:AddMenuItem( "saves", function()

		GModMenuPages.Show( "saves" )

	end )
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
	local activeKey = ingame and "resume_game"

	for id, item in ipairs( self.Menu.Items ) do
		if ( item.Key == "resume_game" || item.Key == "disconnect" ) then item:SetVisible( ingame ) end
		item.Active = item.Key == activeKey
	end

	self.Menu:LayoutMenu()
	self.Actions:RefreshFromStore()
	self:LayoutPage()

end

function PANEL:LayoutPage()

	local m = GModMenuLayout.GetMetrics()

	self.Menu:ApplyFrame( m.railX, m.railY, m.railWidth, math.max( 120, m.screenHeight - m.bottomInset - m.railY - GModMenuTheme.Spacing.M ) )
	self.News:ApplyFrame( m.newsX, m.newsY, m.newsWidth, m.newsHeight )
	self.Problems:ApplyFrame( m.problemsX, m.problemsY, m.problemsW, m.problemsH )
	self.Actions:ApplyFrame( m.actionsX, m.actionsY, m.actionsWidth, m.actionsHeight )

end

function PANEL:PerformLayout()

	self:LayoutPage()

end

vgui.Register( "GModMenuMainPage", PANEL, "GModMenuBasePage" )
GModMenuPages.Register( "main", "GModMenuMainPage" )
