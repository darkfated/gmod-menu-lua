local Markup = {}

function Markup.EscapeAttribute( value )

	value = tostring( value or "" )

	value = value:gsub( "&", "&amp;" )
	value = value:gsub( '"', "&quot;" )
	value = value:gsub( "<", "&lt;" )
	value = value:gsub( ">", "&gt;" )

	return value

end

function Markup.BuildCoverDocument( url, radius )

	local safe = Markup.EscapeAttribute( url )
	local corner = math.floor( tonumber( radius ) or 0 )

	local template = [[
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
html, body {
  margin: 0;
  padding: 0;
  width: 100%;
  height: 100%;
  overflow: hidden;
  background: transparent;
}
#cover {
  width: 100%;
  height: 100%;
  border-radius: {RADIUS}px;
  background-color: transparent;
  background-repeat: no-repeat;
  background-position: center center;
  background-size: cover;
  background-image: url("{URL}");
}
</style>
</head>
<body>
<div id="cover"></div>
</body>
</html>
]]

	return ( template:gsub( "{RADIUS}", function()
		return corner
	end ):gsub( "{URL}", function()
		return safe
	end ) )

end

GModMenuNewsMarkup = Markup
