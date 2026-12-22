
local Localization = {}

local boundTargets = {}

function Localization.BindTarget( target, key )

	if ( !IsValid( target ) ) then return end
	if ( !table.HasValue( boundTargets, target ) ) then table.insert( boundTargets, target ) end

	target.TextKey = key
	Localization.RefreshTarget( target )

end

function Localization.RefreshTarget( target )

	if ( target.TextKey == "" ) then return end
	target:ApplyLocalizedText()

end

function Localization.RefreshAllTargets()

	for i = #boundTargets, 1, -1 do
		local target = boundTargets[ i ]

		if ( !IsValid( target ) ) then
			table.remove( boundTargets, i )
		else
			Localization.RefreshTarget( target )
		end
	end

end

GModMenu.Events.Listen( "LanguageChanged", "LocalizationApplyLanguage", Localization.RefreshAllTargets )

GModMenu.Localization = Localization
