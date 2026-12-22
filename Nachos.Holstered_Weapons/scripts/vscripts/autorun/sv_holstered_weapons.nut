function main()
{
	AutoCVar( "hw_drop_weapons_on_death", "0", "", "" )

	if ( IsLobby() )
		return

	AddCallback_OnClientConnected( HW_PlayerConnected )
	AddCallback_OnClientDisconnected( HW_PlayerDisconnected )

	AddClientCommandCallback( "UpdateHolsteredWeapons", HW_UpdateWeapons )

	AddCallback_OnPlayerRespawned( HW_PlayerRespawned )
	AddCallback_PlayerOrNPCKilled( HW_PlayerOrNPCKilled )
	AddCallback_OnChangeLoadout( HW_LoadoutChanged )
	AddCallback_OnPlayerClassChanged( HW_PlayerClassChanged )

	level.HW_CustomModels <- {}
	HW_AddCustomHolsterModel( "mp_weapon_car", "models/weapons/car101/w_car101_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_r97", "models/weapons/r97/w_r97_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_shotgun", "models/weapons/w1128/w_w1128_stow.mdl" )

	HW_AddCustomHolsterModel( "mp_ability_deployable_cover", "models/weapons/clacker_detonator/w_arc_mine_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_frag_grenade", "models/weapons/grenades/w_frag_grenade_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_grenade_emp", "models/weapons/grenades/w_arc_grenade_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_proximity_mine", "models/weapons/clacker_detonator/w_arc_mine_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_satchel", "models/weapons/clacker_detonator/w_satchel_stow.mdl" )
	HW_AddCustomHolsterModel( "mp_weapon_smoke_grenade", "models/weapons/grenades/w_smoke_grenade_stow.mdl" )
}

function HW_PlayerConnected( player )
{
	local attachments = [
		"RIFLE_HOLSTER",
		"RIFLE_HOLSTER_02",
		"SIDEARM_HOLSTER",
		"SIDEARM_HOLSTER_02",
		"ANTI_TITAN_HOLSTER",
		"ANTI_TITAN_HOLSTER_02",
		"GRENADE_HOLSTER",
		"GRENADE_HOLSTER_02"
	]

	player.s.HW_HolsteredWeapons <-{}
	foreach( attachment in attachments )
	{
		player.s.HW_HolsteredWeapons[ attachment ] <- null
	}
}

function HW_PlayerDisconnected( player )
{
	HW_ClearProps( player )
}

function HW_UpdateWeapons( player, ... )
{
	if ( !IsValid( player ) )
		return

	HW_ToggleWeaponVisibility( player )
}

function HW_PlayerRespawned( player )
{
	HW_UpdateWeapons( player, null )
}

function HW_PlayerOrNPCKilled( victim, attacker, damageInfo )
{
	if ( victim.IsPlayer() )
	{
		if ( GetConVarBool( "autocvar_hw_drop_weapons_on_death" ) )
		{
			local playerWeapons = victim.GetMainWeapons()
			local className
			local neededAttachment
			local propWeapon
			local cloneWeapon

			for ( local i = 0; i < playerWeapons.len(); i++ )
			{
				if ( !IsValid( playerWeapons[i] ) )
					continue

				if ( playerWeapons[i] == victim.GetActiveWeapon() )
					continue

				className = playerWeapons[i].GetClassname()
				neededAttachment = HW_GetAttachmentForWeapon( playerWeapons[i], className, victim )

				if ( victim.LookupAttachment( neededAttachment ) <= 0 )
					continue

				propWeapon = victim.s.HW_HolsteredWeapons[ neededAttachment ]
				if ( !IsValid( propWeapon ) )
					continue

				cloneWeapon = playerWeapons[i].ThrowWeapon( propWeapon.GetOrigin(), propWeapon.GetAngles(), victim.GetVelocity(), victim.GetAngularVelocity() )
				cloneWeapon.SetMods( playerWeapons[i].GetMods() )
				if ( "FixBodygroupsForNPCWeapon" in getroottable() )
					FixBodygroupsForNPCWeapon( cloneWeapon, className, playerWeapons[i].GetMods() )

				thread HW_CleanupCloneWeapon( cloneWeapon )

				victim.TakeWeapon( className )
			}
		}

		HW_UpdateWeapons( victim, null )
	}
}

function HW_LoadoutChanged( player, loadoutTable, isTitan )
{
	HW_UpdateWeapons( player, null )
}

function HW_PlayerClassChanged( player )
{
	HW_UpdateWeapons( player, null )
}

/////////////////////////////////////////////////////////////////////////////////

function HW_ToggleWeaponVisibility( player )
{
	HW_ClearProps( player )
	if ( !IsAlive( player ) )
		return

	local playerWeapons = player.GetMainWeapons()
	playerWeapons.extend( player.GetOffhandWeapons() )

	local newWeapon = player.GetSelectedWeapon()
	if ( !newWeapon )
		newWeapon = player.GetActiveWeapon()

	local className
	local neededAttachment
	local propWeapon
	local model

	for ( local i = 0; i < playerWeapons.len(); i++ )
	{
		if ( !IsValid( playerWeapons[i] ) )
			continue

		className = playerWeapons[i].GetClassname()
		neededAttachment = HW_GetAttachmentForWeapon( playerWeapons[i], className, player )

		if ( player.LookupAttachment( neededAttachment ) <= 0 )
			continue

		if ( newWeapon == playerWeapons[i] || playerWeapons[i].GetWeaponClass() == "titan" || ( StringContains( className, "ability" ) && GetWeaponInfoFileKeyField_Global( className, "anim_prefix" ) != "Grenade" ) )
			continue

		if ( className in level.HW_CustomModels )
			model = level.HW_CustomModels[ className ]
		else
		{
			if ( GetWeaponInfoFileKeyField_Global( className, "anim_prefix" ) == "Grenade" )
				model = GetWeaponInfoFileKeyField_Global( className, "projectilemodel" )
			else
				model = GetWeaponInfoFileKeyField_Global( className, "playermodel" )
		}

		if ( model == null || model == "" )
			continue

		propWeapon = CreatePropDynamic( model, Vector( 0, 0, 0 ), Vector( 0, 0, 0 ) )
		propWeapon.MakeInvisible()

		if ( "FixBodygroupsForNPCWeapon" in getroottable() )
			FixBodygroupsForNPCWeapon( propWeapon, className, playerWeapons[i].GetMods() )

		propWeapon.SetParent( player, neededAttachment )

		//printt( className, neededAttachment, model )

		propWeapon.MakeVisible()
		propWeapon.s.HW_ParentWeapon <- playerWeapons[i]
		player.s.HW_HolsteredWeapons[ neededAttachment ] <- propWeapon

	}
}

function HW_GetAttachmentForWeapon( weapon, className, player )
{
	local attachment = "RIFLE_HOLSTER"
	if ( GetWeaponInfoFileKeyField_Global( className, "is_sidearm" ) == 1 || className == "mp_weapon_smart_pistol" )
		attachment = "SIDEARM_HOLSTER"
	else if ( GetWeaponInfoFileKeyField_Global( className, "ordnance" ) == 1 )
		attachment = "ANTI_TITAN_HOLSTER"
	else if ( GetWeaponInfoFileKeyField_Global( className, "anim_prefix" ) == "Grenade" )
		attachment = "GRENADE_HOLSTER"

	if ( player.s.HW_HolsteredWeapons[attachment] != null && player.s.HW_HolsteredWeapons[attachment].s.HW_ParentWeapon != weapon )
		attachment += "_02"

	return attachment
}

function HW_AddCustomHolsterModel( weapon, model )
{
	PrecacheModel( model )
	level.HW_CustomModels[ weapon ] <- model
}

function HW_ClearProps( player )
{
	foreach( attachment, propWeapon in player.s.HW_HolsteredWeapons )
	{
		if ( IsValid( propWeapon ) )
		{
			propWeapon.Kill()
		}
		player.s.HW_HolsteredWeapons[attachment] = null
	}
}

function HW_CleanupCloneWeapon( cloneWeapon )
{
	wait 31.25

	if ( !IsValid( cloneWeapon ) )
		return

	if ( IsValid( cloneWeapon.GetWeaponOwner() ) )
		return

	cloneWeapon.Kill()
}

main()
