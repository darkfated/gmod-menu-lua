
local Localization = {}

local boundTargets = setmetatable( {}, { __mode = "k" } )

function Localization.BindTarget( target, key )

	if ( !IsValid( target ) ) then return end
	boundTargets[ target ] = true

	target.TextKey = key
	Localization.RefreshTarget( target )

end

function Localization.RefreshTarget( target )

	if ( target.TextKey == "" ) then return end
	target:ApplyLocalizedText()

end

function Localization.RefreshAllTargets()

	for target in pairs( boundTargets ) do
		if ( !IsValid( target ) ) then
			boundTargets[ target ] = nil
		else
			Localization.RefreshTarget( target )
		end
	end

end

GModMenu.Events.Listen( "LanguageChanged", "LocalizationApplyLanguage", Localization.RefreshAllTargets )

GModMenu.Localization = Localization
