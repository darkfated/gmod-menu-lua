
function GModMenu.FetchLocalFiles( folder, extension, offset, perpage )

	local files = file.Find( folder .. "/*." .. extension, "MOD", "datedesc" )
	local results = {}
	local description = language.GetPhrase( folder .. ".local_description" )

	offset = math.max( 0, math.floor( offset or 0 ) )
	local last = math.min( #files, offset + ( perpage or #files ) )

	for i = offset + 1, last do

		local name = files[ i ]:StripExtension()
		table.insert( results, {
			file = folder .. "/" .. files[ i ],
			name = name,
			preview = folder .. "/" .. name .. ".jpg",
			description = description
		} )

	end

	return { totalresults = #files, results = results }

end
