
function main()
{
	AutoCVar( "smarterai_grenades", "0", "", "" )
	AutoCVar( "smarterai_spectre_rodeo", "1", "", "" )

	if ( IsLobby() )
		return

	AddSpawnCallback( "npc_soldier", SmarterAI_NPCSpawned )
	AddSpawnCallback( "npc_spectre", SmarterAI_NPCSpawned )
}

function SmarterAI_NPCSpawned( npc )
{
	thread SmarterAI_RandomizeWeapon( npc )

	if ( GameRules.GetGameMode() == COOPERATIVE )
		return

	local grenadeRooftopCombat = true
	if ( RandomInt( 100 ) < 20 )
		grenadeRooftopCombat = false

	if ( GetConVarBool( "autocvar_smarterai_grenades" ) )
		SimulateGrenadeThrowing( npc, grenadeRooftopCombat, true )

	// Same as FD
	if ( npc.IsSpectre() && RandomInt( 100 ) < 20 && GetConVarBool( "autocvar_smarterai_spectre_rodeo" ) )
		SimulateSpectreRodeo( npc )
}

function SmarterAI_RandomizeWeapon( npc )
{
	wait 0.1

	if ( GetGameState() < eGameState.Prematch )
		return

	if ( IsValid( npc ) && IsSuicideSpectre( npc ) )
		return

	local weapons = [
		"mp_weapon_rspn101",
		"mp_weapon_hemlok",
		"mp_weapon_lmg",
		"mp_weapon_dmr",
		"mp_weapon_shotgun",
		"mp_weapon_car",
		"mp_weapon_r97",
		"mp_weapon_g2",
		"mp_weapon_sniper",
		"mp_weapon_wingman",
		WEAPON_VALKYRIE_NAME,
		//WEAPON_TWINB_NAME,
	]

	local FOWeapons = [
		"mp_weapon_bow",
		"mp_weapon_flatline",
		"mp_weapon_pdw",
		"mp_weapon_r1_smg",
		"mp_weapon_volt",
		"mp_weapon_wingman_elite"
	]
	foreach( FOWeapon in FOWeapons )
	{
		if ( ScriptExists( "weapons/" + FOWeapon ) )
			weapons.append( FOWeapon )
	}

	local FD2Weapons = [
		"mp_weapon_alternator_smg",
		"mp_weapon_bow",
		"mp_weapon_doubletake",
		"mp_weapon_dragon_lmg",
		"mp_weapon_hemlok_smg",
		"mp_weapon_mastiff",
		"mp_weapon_pdw",
		"mp_weapon_vinson",
		"mp_weapon_wingman_n"
	]
	foreach( FD2Weapon in FD2Weapons )
	{
		if ( ScriptExists( "weapons/" + FD2Weapon ) && !( FD2Weapon in weapons ) )
			weapons.append( FD2Weapon )
	}

	local weapon = Random( weapons )

	npc.kv.additionalequipment = weapon
	npc.TakeActiveWeapon()

	local weaponMods = GetWeaponMods_Global( weapon )
	local modsArray = []

	SmarterAI_TryAppendAttachment( weaponMods, modsArray, "iron_sights", 2 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["hcog", "holosight", "aog"], 5, ["iron_sights"] )

	SmarterAI_TryAppendAttachment( weaponMods, modsArray, "scope_6x", 2, ["iron_sights", "aog"] )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, "scope_4x", 5, ["iron_sights", "aog", "scope_6x"] )

	local miscMods = [
		"extended_ammo",
		"silencer",
		"integrated_gyro",
		"match_trigger",
		"recoil_compensator",
		"slammer",
		"stabilizer",
		"starburst",
		"scatterfire",

		// FO mods
		"skull_piercer",
		"kick_switch",
		"cyclic_receiver",
		"auto_converter",
		"pump_action",
		"titan_piercer",
		"laser_sight",
		"gunslinger",

		// FD2 mods
		"selectfire"
	]

	foreach( misc in miscMods )
	{
		SmarterAI_TryAppendAttachment( weaponMods, modsArray, misc, 10 )
	}

	npc.GiveWeapon( weapon, modsArray )

	// FUCK
	return

	local npcWeapon = npc.GetActiveWeapon()

	local bodyGroup
	local bodyGroupState

	if ( modsArray.len() > 0 )
	{
		for ( local bodyGroupIndex = 1; bodyGroupIndex < 11; bodyGroupIndex++ )
		{
			bodyGroup = GetWeaponInfoFileKeyField_Global( weapon, "bodygroup" + bodyGroupIndex + "_name" )

			if ( bodyGroup )
			{
				bodyGroupState = GetWeaponInfoFileKeyField_WithMods_Global( weapon, modsArray, "bodygroup" + bodyGroupIndex + "_set" )
				npcWeapon.SetBodygroup( npcWeapon.FindBodyGroup( bodyGroup ), bodyGroupState )
			}
		}
	}
}

function SmarterAI_TryAppendAttachment( weaponMods, modsArray, newMods, maxChance, modsToRemove = [] )
{
	if ( type( newMods ) != "array" )
	{
		if ( ArrayContains( weaponMods, newMods ) && RandomInt( 1, maxChance ) == 1 )
		{
			foreach( mod in modsToRemove )
			{
				ArrayRemove( modsArray, mod )
			}

			modsArray.append( newMods )
		}
		return
	}

	foreach( newMod in newMods )
	{
		if ( ArrayContains( weaponMods, newMod ) && RandomInt( 1, maxChance ) == 1 )
		{
			foreach( mod in modsToRemove )
			{
				ArrayRemove( modsArray, mod )
			}

			modsArray.append( newMod )
			break
		}
	}
}

/*
function testwaow123()
{
	local weapon
	foreach( npc in GetAllMinions() )
	{
		weapon = npc.GetActiveWeapon()
		if ( IsValid( weapon ) && weapon.HasModDefined( "silencer" ) && weapon.HasMod( "silencer" ) )
		{
			local silencers = [ "suppressor_cyl_sm", "suppressor_sq_sm", "suppressor_cyl_med", "suppressor_sq_med", "suppressor_cyl_lg", "suppressor_sq_lg" ]
			foreach( silencer in silencers )
			{
				if ( weapon.FindBodyGroup( silencer ) > 0 )
				{
					weapon.SetBodygroup( weapon.FindBodyGroup( silencer), 1 )
					printt( "testwaow123" )
				}
			}
		}
	}
}

function testwaow2()
{
	printt( GetWeaponInfoFileKeyField_WithMods_Global( "mp_weapon_dmr", [], "bodygroup10_set" ) )
}
*/

main()
