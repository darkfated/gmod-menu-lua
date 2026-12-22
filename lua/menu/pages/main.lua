
local PANEL = {}

function PANEL:Init()

	self.Menu = vgui.Create( "GModMenuSideMenu", self )
	self.News = vgui.Create( "GModMenuNewsPanel", self )
	self.Problems = vgui.Create( "GModMenuProblemsPanel", self )
	self.Actions = vgui.Create( "GModMenuActionsPanel", self )

	GModMenu.Events.Listen( "InGameChanged", self, self.RefreshFromStore )
	GModMenu.Events.Listen( "GamemodeChanged", self.Menu, self.Menu.LayoutMenu )
	GModMenu.Events.Listen( "NewsChanged", self.News, self.News.RefreshFromStore )
	GModMenu.Events.Listen( "ProblemsChanged", self.Problems, self.Problems.Refresh )
	GModMenu.Events.Listen( "LuaErrorRepeated", self.Problems, self.Problems.UpdateErrorCount )
	GModMenu.Events.Listen( "LanguageChanged", self.Problems, self.Problems.Refresh )

	self.Menu:AddMenuItem( "resume_game", function()

		gui.HideGameUI()

	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "new_game", function()

		GModMenu.Pages.Show( "newgame" )

	end )
	self.Menu:AddMenuItem( "find_mp_game", function()

		GModMenu.Pages.Show( "multiplayer" )

	end )
	self.Menu:AddSpacer()
	self.Menu:AddMenuItem( "addons", function()

		GModMenu.Pages.Show( "addons" )

	end )
	self.Menu:AddMenuItem( "dupes", function()

		GModMenu.Pages.Show( "dupes" )

	end )
	self.Menu:AddMenuItem( "saves", function()

		GModMenu.Pages.Show( "saves" )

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

end

function PANEL:RefreshFromStore()

	local ingame = GModMenu.Store.InGame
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

	local m = GModMenu.Layout.GetMetrics()

	self.Menu:ApplyFrame( m.railX, m.railY, m.railWidth, math.max( 120, m.screenHeight - m.bottomInset - m.railY - GModMenu.Theme.Spacing.M ) )
	self.News:ApplyFrame( m.newsX, m.newsY, m.newsWidth, m.newsHeight )
	self.Problems:ApplyFrame( m.problemsX, m.problemsY, m.problemsW, m.problemsH )
	self.Actions:ApplyFrame( m.actionsX, m.actionsY, m.actionsWidth, m.actionsHeight )

end

vgui.Register( "GModMenuMainPage", PANEL, "GModMenuBasePage" )
GModMenu.Pages.Register( "main", "GModMenuMainPage" )
