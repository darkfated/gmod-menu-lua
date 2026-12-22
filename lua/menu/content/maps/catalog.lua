
local Catalog = {}

local MapPatterns = {}
local MapNames = {}
local StaticMapPatterns
local StaticMapNames

local AddonMaps = {}

local function BuildStaticMapData()

	if ( StaticMapNames ) then return end

	local names = {}
	local patterns = {}

	names[ "aoc_" ] = "Age of Chivalry"
	names[ "infra_" ] = "INFRA"

	patterns[ "^asi-" ] = "Alien Swarm"
	names[ "lobby" ] = "Alien Swarm"

	names[ "cp_docks" ] = "Blade Symphony"
	names[ "cp_parkour" ] = "Blade Symphony"
	names[ "cp_sequence" ] = "Blade Symphony"
	names[ "cp_terrace" ] = "Blade Symphony"
	names[ "cp_test" ] = "Blade Symphony"
	names[ "duel_" ] = "Blade Symphony"
	names[ "ffa_community" ] = "Blade Symphony"
	names[ "free_" ] = "Blade Symphony"
	names[ "practice_box" ] = "Blade Symphony"
	names[ "tut_training" ] = "Blade Symphony"
	names[ "lightstyle_test" ] = "Blade Symphony"

	names[ "ar_" ] = "Counter-Strike"
	names[ "cs_" ] = "Counter-Strike"
	names[ "de_" ] = "Counter-Strike"
	names[ "es_" ] = "Counter-Strike"
	names[ "fy_" ] = "Counter-Strike"
	names[ "gd_" ] = "Counter-Strike"
	names[ "dz_" ] = "Counter-Strike"
	names[ "training1" ] = "Counter-Strike"
	names[ "lobby_mapveto" ] = "Counter-Strike"


	names[ "35hp_" ] = "Counter-Strike (Custom)"
	names[ "aim_" ] = "Counter-Strike (Custom)"
	names[ "awp_" ] = "Counter-Strike (Custom)"
	names[ "am_" ] = "Counter-Strike (Custom)"
	names[ "fy_" ] = "Counter-Strike (Custom)"
	names[ "1v1_" ] = "Counter-Strike (Custom)"

	names[ "dod_" ] = "Day Of Defeat"

	names[ "ddd_" ] = "Dino D-Day"

	names[ "de_dam" ] = "DIPRIP"
	names[ "dm_city" ] = "DIPRIP"
	names[ "dm_refinery" ] = "DIPRIP"
	names[ "dm_supermarket" ] = "DIPRIP"
	names[ "dm_village" ] = "DIPRIP"
	names[ "ur_city" ] = "DIPRIP"
	names[ "ur_refinery" ] = "DIPRIP"
	names[ "ur_supermarket" ] = "DIPRIP"
	names[ "ur_village" ] = "DIPRIP"

	names[ "dys_" ] = "Dystopia"
	names[ "pb_dojo" ] = "Dystopia"
	names[ "pb_rooftop" ] = "Dystopia"
	names[ "pb_round" ] = "Dystopia"
	names[ "pb_urbandome" ] = "Dystopia"
	names[ "sav_dojo6" ] = "Dystopia"
	names[ "varena" ] = "Dystopia"


	local HL2Maps = {
		"d1_trainstation_01", "d1_trainstation_02", "d1_trainstation_03", "d1_trainstation_04", "d1_trainstation_05", "d1_trainstation_06",
		"d1_canals_01", "d1_canals_01a", "d1_canals_02",  "d1_canals_03", "d1_canals_05", "d1_canals_06", "d1_canals_07", "d1_canals_08", "d1_canals_09",
		"d1_canals_10", "d1_canals_11","d1_canals_12", "d1_canals_13", "d1_eli_01", "d1_eli_02",
		"d1_town_01", "d1_town_01a", "d1_town_02", "d1_town_02a", "d1_town_03", "d1_town_04","d1_town_05",
		"d2_coast_01", "d2_coast_03", "d2_coast_04", "d2_coast_05","d2_coast_07", "d2_coast_08", "d2_coast_09", "d2_coast_10", "d2_coast_11", "d2_coast_12",
		"d2_prison_01", "d2_prison_02", "d2_prison_03", "d2_prison_04", "d2_prison_05", "d2_prison_06", "d2_prison_07", "d2_prison_08",
		"d3_c17_01", "d3_c17_02", "d3_c17_03", "d3_c17_04", "d3_c17_05", "d3_c17_06a", "d3_c17_06b", "d3_c17_07", "d3_c17_08",
		"d3_c17_09", "d3_c17_10a", "d3_c17_10b", "d3_c17_11", "d3_c17_12", "d3_c17_12b", "d3_c17_13",
		"d3_citadel_01", "d3_citadel_02", "d3_citadel_03", "d3_citadel_04", "d3_citadel_05", "d3_breen_01"
	}
	for _, map in ipairs( HL2Maps ) do names[ map ] = "Half-Life 2" end

	local EP1Maps = {
		"ep1_citadel_00", "ep1_citadel_01", "ep1_citadel_02", "ep1_citadel_02b", "ep1_citadel_03", "ep1_citadel_04", "ep1_c17_00",
		"ep1_c17_00a", "ep1_c17_01", "ep1_c17_01a", "ep1_c17_02", "ep1_c17_02b", "ep1_c17_02a", "ep1_c17_05", "ep1_c17_06"
	}
	for _, map in ipairs( EP1Maps ) do names[ map ] = "Half-Life 2: Episode 1" end

	local EP2Maps = {
		"ep2_outland_01", "ep2_outland_01a", "ep2_outland_02", "ep2_outland_03", "ep2_outland_04", "ep2_outland_05", "ep2_outland_06", "ep2_outland_06a", "ep2_outland_07",
		"ep2_outland_08", "ep2_outland_09", "ep2_outland_10", "ep2_outland_10a", "ep2_outland_11", "ep2_outland_11a", "ep2_outland_11b", "ep2_outland_12", "ep2_outland_12a"
	}
	for _, map in ipairs( EP2Maps ) do names[ map ] = "Half-Life 2: Episode 2" end

	local GStringMaps = {
		"dragon_girl", "dragon_girl1", "dragon_girl2", "dragon_girl3", "free_mars1", "free_mars2",
		"free_mars3", "hazardous_ai", "hazardous_ai_more",  "hazardous_ai0", "hazardous_ai01", "hazardous_ai2", "hazardous_ai3", "hazardous_ai3b", "hazardous_ai4",
		"hazardous_ai5", "hazardous_ai6","hazardous_ai7", "human_waste_x1", "human_waste1", "human_waste2",
		"human_waste3", "human_waste4", "human_waste5", "human_waste6", "human_waste7", "human_waste8","human_waste9",
		"lab_rat", "lab_rat1", "money_is_dead", "money_is_dead_1","money_is_dead0", "money_is_dead2", "money_is_dead2_1", "money_is_dead2_2", "money_is_dead3", "money_is_dead3_2",
		"money_is_dead4", "money_is_dead4_2", "money_is_dead4_3", "murdock_air_x1", "murdock_air_x2", "murdock_air_x3", "murdock_air_x4", "murdock_air_x5",
		"murdock_air_x6", "murdock_air1", "murdock_air2", "murdock_air3", "murdock_air4", "murdock_air5", "murdock_air6", "murdock_air7", "murdock_air8",
		"murdock_air9", "perp_org1", "perp_org2", "perp_org3", "perp_org4", "sabotage", "sabotage1",
		"smog_storm", "smog_storm1", "smog_storm2", "smog_storm3", "space_race", "space_race1",
		"space_race2", "space_race3", "space_race4", "space_race5", "terror_management_x1", "terror_management_x2",
		"terror_management_x3", "the_call1"
	}
	for _, map in ipairs( GStringMaps ) do names[ map ] = "G String" end

	local InsurgencyMaps = {
		"buhriz", "buhriz_coop", "buhriz_night", "contact", "contact_coop", "contact_night", "district", "district_coop", "district_night",
		"drycanal", "drycanal_coop", "drycanal_night", "embassy", "embassy_coop", "embassy_night", "heights", "heights_coop", "heights_night",
		"kandagal", "kandagal_night", "market", "market_coop", "market_night", "ministry", "ministry_coop", "ministry_night", "panj", "panj_night",
		"peak", "peak_night", "revolt", "revolt_coop", "revolt_night", "siege", "siege_coop", "sinjar", "sinjar_coop", "sinjar_night", "station",
		"station_night", "tell", "tell_coop", "tell_night", "training", "uprising", "uprising_night", "verticality", "verticality_coop", "verticality_night"
	}
	for _, map in ipairs( InsurgencyMaps ) do names[ map ] = "Insurgency" end

	names[ "dm_" ] = "Half-Life 2: Deathmatch"
	names[ "halls3" ] = "Half-Life 2: Deathmatch"

	names[ "d2_lostcoast" ] = "Half-Life 2: Lost Coast"

	patterns[ "^c[%d]a" ] = "Half-Life"
	patterns[ "^t0a" ] = "Half-Life"

	names[ "boot_camp" ] = "Half-Life Deathmatch"
	names[ "bounce" ] = "Half-Life Deathmatch"
	names[ "crossfire" ] = "Half-Life Deathmatch"
	names[ "datacore" ] = "Half-Life Deathmatch"
	names[ "frenzy" ] = "Half-Life Deathmatch"
	names[ "lambda_bunker" ] = "Half-Life Deathmatch"
	names[ "rapidcore" ] = "Half-Life Deathmatch"
	names[ "snarkpit" ] = "Half-Life Deathmatch"
	names[ "stalkyard" ] = "Half-Life Deathmatch"
	names[ "subtransit" ] = "Half-Life Deathmatch"
	names[ "undertow" ] = "Half-Life Deathmatch"

	names[ "ins_" ] = "Insurgency"

	names[ "t_" ] = "Klaus Veen's Treason"

	names[ "l4d_" ] = "Left 4 Dead"

	patterns[ "^c[%d]m" ] = "Left 4 Dead 2"
	patterns[ "^c1[%d]m" ] = "Left 4 Dead 2"
	names[ "curling_stadium" ] = "Left 4 Dead 2"
	names[ "tutorial_standards" ] = "Left 4 Dead 2"
	names[ "tutorial_standards_vs" ] = "Left 4 Dead 2"

	names[ "clocktower" ] = "Nuclear Dawn"
	names[ "coast" ] = "Nuclear Dawn"
	names[ "downtown" ] = "Nuclear Dawn"
	names[ "gate" ] = "Nuclear Dawn"
	names[ "hydro" ] = "Nuclear Dawn"
	names[ "metro" ] = "Nuclear Dawn"
	names[ "metro_training" ] = "Nuclear Dawn"
	names[ "oasis" ] = "Nuclear Dawn"
	names[ "oilfield" ] = "Nuclear Dawn"
	names[ "silo" ] = "Nuclear Dawn"
	names[ "sk_metro" ] = "Nuclear Dawn"
	names[ "training" ] = "Nuclear Dawn"

	names[ "bt_" ] = "Pirates, Vikings, & Knights II"
	names[ "lts_" ] = "Pirates, Vikings, & Knights II"
	names[ "te_" ] = "Pirates, Vikings, & Knights II"
	names[ "tw_" ] = "Pirates, Vikings, & Knights II"

	names[ "escape_" ] = "Portal"
	names[ "testchmb_" ] = "Portal"

	names[ "e1912" ] = "Portal 2"
	patterns[ "^mp_coop_" ] = "Portal 2"
	patterns[ "^sp_a" ] = "Portal 2"

	names[ "achievement_" ] = "Team Fortress 2"
	names[ "arena_" ] = "Team Fortress 2"
	names[ "cp_" ] = "Team Fortress 2"
	names[ "ctf_" ] = "Team Fortress 2"
	names[ "itemtest" ] = "Team Fortress 2"
	names[ "koth_" ] = "Team Fortress 2"
	names[ "mvm_" ] = "Team Fortress 2"
	names[ "pl_" ] = "Team Fortress 2"
	names[ "plr_" ] = "Team Fortress 2"
	names[ "rd_" ] = "Team Fortress 2"
	names[ "pd_" ] = "Team Fortress 2"
	names[ "sd_" ] = "Team Fortress 2"
	names[ "tc_" ] = "Team Fortress 2"
	names[ "tr_" ] = "Team Fortress 2"
	names[ "trade_" ] = "Team Fortress 2"
	names[ "pass_" ] = "Team Fortress 2"
	names[ "vsh_" ] = "Team Fortress 2"
	names[ "zi_" ] = "Team Fortress 2"
	names[ "tow_" ] = "Team Fortress 2"
	names[ "2koth_" ] = "Team Fortress 2"
	names[ "cppl_" ] = "Team Fortress 2"
	names[ "htf_" ] = "Team Fortress 2"

	names[ "zpa_" ] = "Zombie Panic! Source"
	names[ "zpl_" ] = "Zombie Panic! Source"
	names[ "zpo_" ] = "Zombie Panic! Source"
	names[ "zps_" ] = "Zombie Panic! Source"
	names[ "zph_" ] = "Zombie Panic! Source"

	names[ "fof_" ] = "Fistful of Frags"
	names[ "fofhr_" ] = "Fistful of Frags"
	names[ "cm_" ] = "Fistful of Frags"
	names[ "gt_" ] = "Fistful of Frags"
	names[ "tp_" ] = "Fistful of Frags"
	names[ "vs_" ] = "Fistful of Frags"

	names[ "ff_" ] = "Fortress Forever"
	names[ "mcv_" ] = "Military Conflict: Vietnam"

	local BlackMesaDMMaps = {
		"dm_boom", "dm_bounce", "dm_chopper", "dm_crossfire", "dm_gasworks", "dm_lambdabunker", "dm_power", "dm_rail", "dm_stack",
		"dm_stalkyard", "dm_subtransit", "dm_undertow"
	}
	for _, map in ipairs( BlackMesaDMMaps ) do names[ map ] = "Black Mesa" end
	names[ "bm_" ] = "Black Mesa"

	names[ "bhop_" ] = "Bunny Hop"
	names[ "cinema_" ] = "Cinema"
	names[ "theater_" ] = "Cinema"
	names[ "xc_" ] = "Climb"
	names[ "deathrun_" ] = "Deathrun"
	names[ "dr_" ] = "Deathrun"
	names[ "fm_" ] = "Flood"
	names[ "gmt_" ] = "GMod Tower"
	names[ "gg_" ] = "Gun Game"
	names[ "scoutzknivez" ] = "Gun Game"
	names[ "ba_" ] = "Jailbreak"
	names[ "jail_" ] = "Jailbreak"
	names[ "jb_" ] = "Jailbreak"
	names[ "mg_" ] = "Minigames"
	names[ "pw_" ] = "Pirate Ship Wars"
	names[ "ph_" ] = "Prop Hunt"
	names[ "rp_" ] = "Roleplay"
	names[ "slb_" ] = "Sled Build"
	names[ "sb_" ] = "Spacebuild"
	names[ "slender_" ] = "Stop it Slender"
	names[ "gms_" ] = "Stranded"
	names[ "surf_" ] = "Surf"
	names[ "ts_" ] = "The Stalker"
	names[ "zm_" ] = "Zombie Survival"
	names[ "zombiesurvival_" ] = "Zombie Survival"
	names[ "zs_" ] = "Zombie Survival"
	names[ "ze_" ] = "Zombie Escape"
	names[ "coop_" ] = "Cooperative"

	StaticMapNames = names
	StaticMapPatterns = patterns

end

function Catalog.UpdateMaps()

	BuildStaticMapData()
	MapNames = StaticMapNames
	MapPatterns = {}
	for pattern, category in pairs( StaticMapPatterns ) do
		MapPatterns[ pattern ] = category
	end

	local GamemodeList = engine.GetGamemodes()

	for k, gm in ipairs( GamemodeList ) do

		local Name = gm.title or "Unnammed Gamemode"
		local Maps = string.Split( gm.maps, "|" )

		if ( Maps and gm.maps != "" ) then

			for _, pattern in ipairs( Maps ) do

				MapPatterns[ string.lower( pattern ) ] = Name
			end

		end

	end

	AddonMaps = {}
	for k, addon in ipairs( engine.GetAddons() ) do

		local name = addon.title or "Unnammed Addon"

		local files = file.Find( "maps/*.bsp", name )
		if ( #files > 0 ) then AddonMaps[ name ] = files end

	end

end

local favmaps

local function LoadFavourites()

	local cookiestr = cookie.GetString( "favmaps" )
	favmaps = favmaps or ( cookiestr and string.Split( cookiestr, ";" ) or {} )

end

local IgnorePatterns = {
	"^background",
	"^devtest",
	"^ep1_background",
	"^ep2_background",
	"^styleguide",
}

local IgnoreMaps = {

	[ "sdk_" ] = true,
	[ "test_" ] = true,
	[ "vst_" ] = true,


	[ "c4a1y" ] = true,
	[ "credits" ] = true,
	[ "d2_coast_02" ] = true,
	[ "d3_c17_02_camera" ] = true,
	[ "ep1_citadel_00_demo" ] = true,
	[ "c5m1_waterfront_sndscape" ] = true,
	[ "intro" ] = true,
	[ "test" ] = true
}

local MapList = {}

function Catalog.Refresh( skip )

	if ( !skip ) then Catalog.UpdateMaps() end

	MapList = {}

	local maps = file.Find( "maps/*.bsp", "GAME" )
	LoadFavourites()

	local fav_lookup = {}
	for _, mapname in ipairs( favmaps ) do
		fav_lookup[ mapname ] = true
	end

	for k, v in ipairs( maps ) do
		local name = string.lower( string.gsub( v, "%.bsp$", "" ) )
		local prefix = string.match( name, "^(.-_)" )

		local Ignore = IgnoreMaps[ name ] or IgnoreMaps[ prefix ]


		if ( Ignore ) then continue end

		for _, ignore in ipairs( IgnorePatterns ) do
			if ( string.find( name, ignore ) ) then
				Ignore = true
				break
			end
		end


		if ( Ignore ) then continue end


		local Category = MapNames[ name ] or MapNames[ prefix ]


		if ( !Category ) then
			for pattern, category in pairs( MapPatterns ) do
				if ( string.find( name, pattern ) ) then
					Category = category
				end
			end
		end


		Category = Category or "Other"

		local csgo = false

		if ( Category == "Counter-Strike" and file.Exists( "maps/" .. name .. ".bsp", "csgo" ) ) then
			if ( file.Exists( "maps/" .. name .. ".bsp", "cstrike" ) ) then
				csgo = true
			else
				Category = "Counter-Strike: GO"
			end
		end

		if ( !MapList[ Category ] ) then
			MapList[ Category ] = {}
		end

		table.insert( MapList[ Category ], name )

		if ( fav_lookup[ name ] ) then
			if ( !MapList[ "Favourites" ] ) then
				MapList[ "Favourites" ] = {}
			end

			table.insert( MapList[ "Favourites" ], name )
		end

		if ( csgo ) then
			if ( !MapList[ "Counter-Strike: GO" ] ) then
				MapList[ "Counter-Strike: GO" ] = {}
			end

			table.insert( MapList[ "Counter-Strike: GO" ], name .. " " )
		end

	end


	GModMenu.Store.NewGame.SetMaps( MapList )

end

function Catalog.MatchesSearch( map, search )

	search = string.lower( search or "" )
	if ( search == "" ) then return true end
	if ( string.find( string.lower( map ), search, 1, true ) ) then return true end

	for name, files in pairs( AddonMaps ) do
		if ( string.find( string.lower( name ), search, 1, true ) ) then
			for id, file in ipairs( files ) do
				if ( file == map .. ".bsp" ) then return true end
			end
		end
	end

	return false

end

function Catalog.ToggleFavorite( map )

	LoadFavourites()

	if ( table.HasValue( favmaps, map ) ) then
		table.remove( favmaps, table.KeysFromValue( favmaps, map )[1] )
	else
		table.insert( favmaps, map )
	end

	cookie.Set( "favmaps", table.concat( favmaps, ";" ) )

	Catalog.Refresh( true )

end

function Catalog.HasLastMap()

	local map = string.Split( cookie.GetString( "lastmap", "" ), "\n" )[ 1 ]
	if ( !map || map == "" ) then return false end
	return file.Exists( "maps/" .. map .. ".bsp", "GAME" )

end

function Catalog.SaveLastMap( map, cat )

	local t = string.Split( cookie.GetString( "lastmap", "" ), "\n" )
	if ( !map ) then map = t[ 1 ] or "gm_flatgrass" end
	if ( !cat ) then cat = t[ 2 ] or "Sandbox" end

	cookie.Set( "lastmap", map .. "\n" .. cat )

end

function Catalog.LoadLastMap()

	local t = string.Split( cookie.GetString( "lastmap", "" ), "\n" )

	local map = t[ 1 ] or "gm_flatgrass"
	local cat = t[ 2 ] or "Sandbox"

	if ( !file.Exists( "maps/" .. map .. ".bsp", "GAME" ) ) then return "gm_flatgrass", "Sandbox" end

	return map, cat

end

function Catalog.Load()

	Catalog.Refresh()

end

GModMenu.MapCatalog = Catalog
