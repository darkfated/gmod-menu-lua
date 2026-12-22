
local Markup = {}

local documents = {}

function Markup.EscapeCssUrl( value )

	value = tostring( value or "" )
	value = string.gsub( value, "\\", "/" )
	value = string.gsub( value, '"', "%%22" )
	value = string.gsub( value, "\n", "" )
	value = string.gsub( value, "\r", "" )

	return value

end

function Markup.BuildCoverDocument( url, radius )

	local corner = math.max( 0, math.floor( tonumber( radius ) or 0 ) )
	local key = tostring( url or "" ) .. "|" .. corner
	local cached = documents[ key ]
	if ( cached ) then return cached end

	local template = [[<html><head><style>html,body{margin:0;padding:0;width:100%%;height:100%%;overflow:hidden;background:transparent}div{width:100%%;height:100%%;border-radius:%dpx;background:url("%s") center/cover no-repeat}</style></head><body><div></div></body></html>]]

	local document = string.format( template, corner, Markup.EscapeCssUrl( url ) )
	documents[ key ] = document
	return document

end

GModMenu.NewsMarkup = Markup
