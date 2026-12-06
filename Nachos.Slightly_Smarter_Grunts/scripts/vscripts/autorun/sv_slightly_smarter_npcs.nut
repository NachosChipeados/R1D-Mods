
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
		WEAPON_VALKYRIE_NAME,
		WEAPON_TWINB_NAME,
	]

	local weapon = Random( weapons )
	/*
	if ( npc.IsSpectre() )
		weapon = Random( spectreWeapons )
	else
		weapon = Random( gruntWeapons )

	GiveMinionWeapon( npc, weapon )
	*/

	npc.kv.additionalequipment = weapon
	npc.TakeActiveWeapon()

	local weaponMods = GetWeaponMods_Global( weapon )
	local modsArray = []

	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["iron_sights"], 1 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["hcog", "holosight", "aog"], 5, ["iron_sights"] )

	SmarterAI_TryAppendAttachment( weaponMods, modsArray,[ "scope_6x"], 1, ["iron_sights", "aog"] )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["scope_4x"], 5, ["iron_sights", "aog", "scope_6x"] )

	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["extended_ammo"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["silencer"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["integrated_gyro"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["match_trigger"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["recoil_compensator"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["slammer"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["stabilizer"], 10 )
	SmarterAI_TryAppendAttachment( weaponMods, modsArray, ["starburst"], 10 )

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

function SmarterAI_TryAppendAttachment( weaponMods, modsArray, newMods, maxChance, modsToRemove = null )
{
	foreach( newMod in newMods )
	{
		if ( ArrayContains( weaponMods, newMod ) && RandomInt( 1, maxChance ) == 1 )
		{
			if ( modsToRemove )
			{
				foreach( mod in modsToRemove )
				{
					ArrayRemove( modsArray, mod )
				}
			}

			modsArray.append( newMod )
			break
		}
	}
}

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

main()
