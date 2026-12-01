function main()
{
	AddCallback_OnClientScriptInit( VMTweaks_ClientScriptInit )
	AddCallback_OnWeaponClientEvent( VMTweaks_ClientEvent )
}

function VMTweaks_ClientScriptInit( player )
{
	PrecacheParticleSystem( "weapon_muzzle_smoke" )

	PrecacheParticleSystem( "wpn_shelleject_smoke_sm" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_sm_FP" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_med" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_med_FP" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_lrg" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_lrg_FP" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_kraber" )
	PrecacheParticleSystem( "wpn_shelleject_smoke_kraber_FP" )

	foreach( className in VMTweaks_GetAllWeaponClassnames( false ) )
	{
		// Remove mp_weapon_ from the classname
		local weaponName = VMTweaks_GetWeaponName( className )

		PrecacheParticleSystem( "wpn_mageject_" + weaponName )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_FP" )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_fallback" )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_resting" )

		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_02" )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_02_FP" )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_02_fallback" )
		PrecacheParticleSystem( "wpn_mageject_" + weaponName + "_02_resting" )
	}

	RegisterSignal( "SetPoseParameter_OverTime" )

	thread VMTweaks_ListenForEmpEffect( player )
	thread VMTweaks_WeaponChanged( player )
	thread VMTWeaks_Crouch( player )

	player.ClientCommand( "exec viewmodel_tweaks.cfg" )
}

function VMTweaks_GetAllWeaponClassnames( grenades )
{
	local weapons = []
	local numWeapons = PersistenceGetEnumCount( "loadoutItems" )

	local className
	for ( local i = 0 ; i < numWeapons ; i++ )
	{
		className = PersistenceGetEnumItemNameForIndex( "loadoutItems", i )
		if ( className == "NULL" )
			continue 

		if ( GetWeaponInfoFileKeyField_Global( className, "anim_prefix" ) == "Grenade" && !grenades )
			continue

		if ( StringContains( className, "ability" ) )
			continue

		className = RemapWeaponClassname( className )

		weapons.append( className )
	}

	return weapons
}

function RemapWeaponClassname( className )
{
	// Frontier overhaul and frontier defense 2 use different names for them
	switch( className )
	{
		case "mp_weapon_alternator_smg":
			className = "mp_weapon_alternator"
			break

		case "mp_weapon_energy_ar":
			className = "mp_weapon_havoc"
			break

		case "mp_weapon_esaw":
			className = "mp_weapon_devotion"
			break

		case "mp_weapon_dragon_lmg":
			className = "mp_weapon_rampage"
			break

		case "mp_weapon_hemlok_smg":
			className = "mp_weapon_volt"
			break

		case "mp_weapon_meteor":
			className = "mp_weapon_thermite_launcher"
			break

		case "mp_weapon_pdw":
			className = "mp_weapon_prowler"
			break

		case "mp_weapon_pulse_lmg":
		case "mp_weapon_coldwar":
			className = "mp_weapon_cold_war"
			break

		case "mp_weapon_shotgun_pistol":
			className = "mp_weapon_mozambique"
			break

		case "mp_weapon_vinson":
			className = "mp_weapon_flatline"
			break

		case "mp_weapon_wingman_n":
			className = "mp_weapon_wingman_elite"
			break
	}

	return className
}

function VMTweaks_GetWeaponName( className )
{
	local titanWeapon = StringContains( className, "mp_titan" )

	local startIndex = titanWeapon ? 15 : 10
	local weaponName = className.slice( startIndex, className.len() )

	if ( titanWeapon )
	{
		// Hack
		if ( weaponName == "sniper" || weaponName == "shotgun" || weaponName == "rocket_launcher" )
			weaponName = "titan_" + weaponName
	}

	return weaponName
}

VMTweaks_EmpDuration <- 0
function VMTweaks_ListenForEmpEffect( player )
{
	while ( true )
	{
		local results = player.WaitSignal( "EMPScreenFX" )
		VMTweaks_EmpDuration = Time() + results.duration + results.fadeTime + RandomFloat( 0.5, 1.26 )
	}
}

function VMTweaks_WeaponChanged( player )
{
	local weapon
	local lastWeapon

	while( true )
	{
		WaitSignal( player, "UpdateWeapons", "ResetWeapons" )

		weapon = player.GetActiveWeapon()
		if ( !weapon )
			weapon = player.GetActiveWeapon()

		if ( IsValid( weapon ) && weapon != lastWeapon )
		{
			CheckWeaponIsEmpty( weapon, player )
			//printt( weapon.GetClassname() )
		}

		lastWeapon = weapon
	}
}

function VMTWeaks_Crouch( player )
{
	local viewmodel

	local isCrouched
	local wasCrouched

	while( true )
	{
		if ( IsAlive( player ) )
		{
			viewmodel = player.GetViewModelEntity()

			isCrouched = player.IsCrouched()
			if ( isCrouched && !wasCrouched )
				thread SetPoseParameter_OverTime( player, viewmodel, "crouch", 0.0, 1.0, 0.25, 0.1, 0.1 )
			else if ( !isCrouched && wasCrouched )
				thread SetPoseParameter_OverTime( player, viewmodel, "crouch", 1.0, 0.0, 0.25, 0.1, 0.1 )

			wasCrouched = isCrouched
		}

		wait 0
	}
}

/////////////////////////////////////////////////////////////////////////////////////////////////////////////

function VMTweaks_ClientEvent( weapon, eventName )
{
	switch( eventName )
	{
		case "ammo_update_reload":
			UpdateViewmodelAmmoForReload( weapon )
			break
		
		case "mag_eject":
			thread PlayMagazineEject( weapon, false )
			break

		case "mag_eject2":
			thread PlayMagazineEject( weapon, true )
			break
		
		case "muzzle_flash":
			MuzzleFlashEvent( weapon )
			break
		
		case "magazine_out":
			ToggleMagazineState( weapon, true )
			break

		case "fill_ammo":
			FillAmmoEvent( weapon )
			break

		case "shell_eject":
			ShellEjectEvent( weapon )
			break
		
		case "reload_start":
			ReloadStartEvent( weapon )
			break
		
		case "light_servo":
			PlayServoSounds( weapon, false )
			break

		case "heavy_servo":
			PlayServoSounds( weapon, true )
			break
	}
}

function MuzzleFlashEvent( weapon )
{
	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) )
		return

	if ( !IsLocalViewPlayer( owner ) )
		return

	if ( GetConVarBool( "autocvar_vmtweaks_smoketrail" ) )
	{
		PlayMuzzleSmoke( weapon, owner )
	}

	ToggleMagazineState( weapon, false )
	CheckWeaponIsEmpty( weapon, owner )
}

function FillAmmoEvent( weapon )
{
	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) )
		return

	if ( !IsLocalViewPlayer( owner ) )
		return

	ToggleMagazineState( weapon, false )
	ToggleViewmodelEmptyState( false )
}

function ShellEjectEvent( weapon )
{
	if ( GetConVarBool( "autocvar_vmtweaks_shelleject_smoke" ) )
		PlayShellEjectFX( weapon )
}

function ReloadStartEvent( weapon )
{
	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) )
		return

	if ( !IsLocalViewPlayer( owner ) )
		return

	local clipAmmo = weapon.GetWeaponPrimaryClipCount()
	ToggleViewmodelEmptyState( false, clipAmmo == 0 ? false : true )
	//ToggleViewmodelEmptyState( false, false )
}

/////////////////////////////////////////////////////////////////////////////////////////////////////////////

function UpdateViewmodelAmmoForReload( weapon )
{
	if ( !IsValid( weapon ) )
		return

	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) || !IsLocalViewPlayer( owner ) )
		return

	local rounds = weapon.GetWeaponPrimaryClipCount()
	local maxAmmo = owner.GetWeaponAmmoMaxLoaded( weapon )
	local ammoStockpile = owner.GetWeaponAmmoStockpile( weapon )

	local scope = weapon.GetScriptScope()

	if ( ammoStockpile > scope.AMMO_BODYGROUP_COUNT )
		ammoStockpile = scope.AMMO_BODYGROUP_COUNT

	if ( ammoStockpile < rounds )
		ammoStockpile = rounds

	//printt( "Updating for rounds: " + ammoStockpile );
	weapon.SetViewmodelAmmoModelIndex( ammoStockpile )
}

function PlayMuzzleSmoke( weapon, owner )
{
	local viewmodel = owner.GetViewModelEntity()
	if ( !IsValid( viewmodel ) )
		return

	local effectIndex = GetParticleSystemIndex( "weapon_muzzle_smoke" )
	if ( effectIndex == -1 )
		return

	local attachment = "muzzle_flash"
	if ( IsBodyGroupSet( weapon, "suppressor_cyl_sm" ) || IsBodyGroupSet( weapon, "suppressor_cyl_med" ) || IsBodyGroupSet( weapon, "suppressor_cyl_lg" ) )
		attachment = "suppressor_cyl"
	else if ( IsBodyGroupSet( weapon, "suppressor_sq_sm" ) || IsBodyGroupSet( weapon, "suppressor_sq_med" ) || IsBodyGroupSet( weapon, "suppressor_sq_lg" ) )
		attachment = "suppressor_sq"

	local attachmentIndex = viewmodel.LookupAttachment( attachment )
	if ( attachmentIndex <= 0 )
		return

	if ( !( "gunHeat" in weapon.s ) )
	{
		weapon.s.gunHeat <- 0
		weapon.s.lastSmokeTime <- 0
		weapon.s.pendingSmokes <- 0
	}

	local cooldownTime = 2.0
	local minTimeBetweenSmokes = 4.0

	local currentShotTime = Time()
	local timeSinceLastShot = currentShotTime - weapon.GetPreviousAttackTime()

	weapon.s.gunHeat -= timeSinceLastShot * ( 1.0 / cooldownTime )
	if ( weapon.s.gunHeat <= 0.0 )
	{
		weapon.s.gunHeat = 0.0;
	}

	local addHeat = 0.3

	weapon.s.gunHeat += addHeat;
	if ( weapon.s.gunHeat > 1.0 )
	{
		weapon.s.gunHeat = 0.0;
		weapon.s.pendingSmokes++
	}

	if ( weapon.s.pendingSmokes > 0 && currentShotTime - weapon.s.lastSmokeTime > minTimeBetweenSmokes )
	{
		for ( local i = 0; i < 16 && weapon.s.pendingSmokes > 0; i++ )
		{
			StartParticleEffectOnEntity( viewmodel, effectIndex, FX_PATTACH_POINT_FOLLOW, attachmentIndex )
			weapon.s.lastSmokeTime = currentShotTime
			weapon.s.pendingSmokes--
		}

		weapon.s.pendingSmokes = 0
	}
}

function PlayMagazineEject( weapon, secondMag )
{
	if ( !GetConVarBool( "autocvar_vmtweaks_drop_magazine" ) )
		return

	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) || owner != GetLocalViewPlayer() )
		return

	local viewmodel = owner.GetViewModelEntity()
	if ( !IsValid( viewmodel ) )
		return

	local className = RemapWeaponClassname( weapon.GetClassname() )

	local test = false
	if ( test )
	{
		local allClassnames = VMTweaks_GetAllWeaponClassnames( false )
		className = allClassnames[RandomInt( 0, allClassnames.len() ) ]
	}

	local weaponName = VMTweaks_GetWeaponName( className )
	//printt( "className", className )

	local effectIndex
	if ( secondMag )
		effectIndex = GetParticleSystemIndex( "wpn_mageject_" + weaponName + "_02_FP" )
	else
		effectIndex = GetParticleSystemIndex( "wpn_mageject_" + weaponName + "_FP" )

	if ( effectIndex == -1 )
		return

	local attachmentIndex = secondMag ? viewmodel.LookupAttachment( "mag_eject02" ) : viewmodel.LookupAttachment( "mag_eject" )
	if ( attachmentIndex <= 0 )
		attachmentIndex = viewmodel.LookupAttachment( "L_HAND" )
	if ( attachmentIndex <= 0 )
		attachmentIndex = viewmodel.LookupAttachment( "muzzle_flash" )

	if ( attachmentIndex <= 0 )
		return

	StartParticleEffectOnEntity( viewmodel, effectIndex, FX_PATTACH_POINT_FOLLOW, attachmentIndex )
	local soundOrigin = owner.GetOrigin()

	wait 0.25
	EmitSoundAtPosition( soundOrigin, "weapon.impacthard" )
}

function PlayShellEjectFX( weapon )
{
	local className = weapon.GetClassname()
	local shellEffect = GetWeaponInfoFileKeyField_Global( className, "fx_shell_eject_view" )
	if ( shellEffect == "" && className != "mp_titanweapon_40mm" )
		return

	local particleName 
	switch( shellEffect )
	{
		case "wpn_shelleject_pistol_FP":
			particleName = "wpn_shelleject_smoke_sm"
			break

		case "wpn_shelleject_rifle_assault_FP":
		case "wpn_shelleject_shotshell_FP":
			particleName = "wpn_shelleject_smoke_med"
			break

		default:
			switch( className )
			{
				case "mp_weapon_sniper":
				case "mp_weapon_sr_valkyrie":
					particleName = "wpn_shelleject_smoke_kraber"
					break

				default:
					particleName = "wpn_shelleject_smoke_lrg" //"wpn_mflash_snp_hmn_smoke_side"
					break
			}
			break
	}

	// Might be too expensive
	if ( GetConVarBool( "autocvar_vmtweaks_shelleject_smoke_npc" ) )
		weapon.PlayWeaponEffect( "", particleName, "shell" )

	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) || owner != GetLocalViewPlayer() )
		return

	//printt( particleName )

	local viewmodel = owner.GetViewModelEntity()
	if ( !IsValid( viewmodel ) )
		return

	local effectIndex = GetParticleSystemIndex( particleName + "_FP" )
	if ( effectIndex == -1 )
		return

	local attachmentIndex = viewmodel.LookupAttachment( "shell_eject_smoke" )
	if ( attachmentIndex <= 0 )
		attachmentIndex = viewmodel.LookupAttachment( "shell" )
	if ( attachmentIndex <= 0 )
		return

	StartParticleEffectOnEntity( viewmodel, effectIndex, FX_PATTACH_POINT_FOLLOW, attachmentIndex )
}

function CheckWeaponIsEmpty( weapon, owner )
{
	local clipAmmo = weapon.GetWeaponPrimaryClipCount()
	ToggleViewmodelEmptyState( clipAmmo == 0 ? true : false )
}

function PlayServoSounds( weapon, heavy )
{
	local owner = weapon.GetWeaponOwner()
	if ( !IsValid( owner ) || owner != GetLocalViewPlayer() )
		return

	local sound = ""
	if ( owner.GetPlayerSettingsField( "footstep_type" ) == "robot" )
	{
		sound = heavy ? "spectre.servo.heavy.short" : "spectre.servo.light.short"
	}

	if ( sound == "" )
		return

	EmitSoundOnEntity( owner, sound )
}

/////////////////////////////////////////////////////////////////////////////////////////////////////////////

if ( !( "IsBodyGroupSet" in getroottable() ) )
{
	function IsBodyGroupSet( ent, bodygroup )
	{
		local index = ent.FindBodyGroup( bodygroup )
		if ( index == -1 )
			return false

		return ent.GetBodyGroupState( index ) == 1
	}
}

function ToggleMagazineState( weapon, magazineOut )
{
	if ( magazineOut )
	{
		weapon.s.vmtweaks_magazine_out <- true
	}
	else
	{
		if ( IsMagazineOut( weapon ) )
			delete weapon.s.vmtweaks_magazine_out
	}
}

function IsMagazineOut( weapon )
{
	return ( "vmtweaks_magazine_out" in weapon.s )
}

function ToggleViewmodelEmptyState( setEmpty, instant = true )
{
	local player = GetLocalViewPlayer()
	if ( !IsValid( player ) )
		return

	local viewmodel = player.GetViewModelEntity()
	if ( !IsValid( viewmodel ) )
		return

	local poseParameterAmount = VMTweaks_GetPoseParameter( viewmodel, "empty_blend" )

	if ( setEmpty )
	{
		if ( instant )
			VMTweaks_SetPoseParameter( viewmodel, "empty_blend", 1 )
		else
			thread SetPoseParameter_OverTime( player, viewmodel, "empty_blend", poseParameterAmount, 1.0, 0.1 )
	}
	else
	{
		if ( instant )
			VMTweaks_SetPoseParameter( viewmodel, "empty_blend", 0 )
		else
			thread SetPoseParameter_OverTime( player, viewmodel, "empty_blend", poseParameterAmount, 0.0, 0.1 )
	}
}

function VMTweaks_SetPoseParameter( viewmodel, poseParameter, value )
{
	if ( !( "vmtweaks_PoseParameters" in viewmodel.s ) )
		viewmodel.s.vmtweaks_PoseParameters <- {}

	if ( !( poseParameter in viewmodel.s.vmtweaks_PoseParameters ) )
		viewmodel.s.vmtweaks_PoseParameters[ poseParameter ] <- 0

	viewmodel.SetPoseParameter( poseParameter, value )
	viewmodel.s.vmtweaks_PoseParameters[ poseParameter] = value
}

function VMTweaks_GetPoseParameter( viewmodel, poseParameter )
{
	if ( !( "vmtweaks_PoseParameters" in viewmodel.s ) )
		viewmodel.s.vmtweaks_PoseParameters <- {}

	if ( !( poseParameter in viewmodel.s.vmtweaks_PoseParameters ) )
		viewmodel.s.vmtweaks_PoseParameters[ poseParameter ] <- 0

	return viewmodel.s.vmtweaks_PoseParameters[ poseParameter]
}

function SetPoseParameter_OverTime( player, viewmodel, poseParameter, startValue, endValue, zoomTime, easeIn = 0, easeOut = 0 )
{
	player.Signal( "SetPoseParameter_OverTime" )
	player.EndSignal( "SetPoseParameter_OverTime" )
	player.EndSignal( "OnDestroy" )

	local startTime = Time()

	for ( ;; )
	{
		local dif = Interpolate( startTime, zoomTime, easeIn, easeOut )
		local fov = GraphCapped( dif, 0.0, 1.0, startValue, endValue )
		
		VMTweaks_SetPoseParameter( viewmodel, poseParameter, fov )

		if ( dif >= 1.0 )
			break
		wait 0
	}
}


/////////////////////////////////////////////////////////////////////////////////////////////////////////////

function VMTCallback_VMTweaks_ClipAmmo( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
 		return 0

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
 		return 0

	if ( IsMagazineOut( weapon ) && GetConVarBool( "autocvar_vmtweaks_ammo_magazine_out" ) )
		return 0

	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return RandomInt( 0, 129 )

	local currentAmmo = weapon.GetWeaponPrimaryClipCount()
	return currentAmmo
}

function VMTCallback_VMTweaks_MaxClipAmmo( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
 		return 0

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
 		return 0
	
	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return 128

	local maxClipAmmo = player.GetWeaponAmmoMaxLoaded( weapon )
	return maxClipAmmo
}

function VMTCallback_VMTweaks_RemainingAmmo( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
		return 0

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
		return 0

	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return RandomInt( 0, 129 )

 	local remainingAmmo = player.GetWeaponAmmoStockpile( weapon )
	return remainingAmmo
}

function VMTCallback_VMTweaks_MaxCarryAmmo( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
		return 0

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
		return 0

	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return 128

 	local maxCarryAmmo = GetWeaponInfoFileKeyField_WithMods_Global( weapon.GetClassname(), weapon.GetMods(), "ammo_stockpile_max" )
	return maxCarryAmmo
}

function VMTCallback_VMTweaks_ClipAmmoColor( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
		return Vector( 1, 1, 1 )

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
		return Vector( 1, 1, 1 )

	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return Vector( 1, 1, 1 )

	local clipAmmo = weapon.GetWeaponPrimaryClipCount()
	local maxClipAmmo = player.GetWeaponAmmoMaxLoaded( weapon )

	local fracLow = GetConVarFloat( "autocvar_vmtweaks_ammo_clip_frac_low" )
	local fracMid = GetConVarFloat( "autocvar_vmtweaks_ammo_clip_frac_mid" )

	if ( clipAmmo <= maxClipAmmo * fracLow || ( IsMagazineOut( weapon ) && GetConVarBool( "autocvar_vmtweaks_ammo_magazine_out" ) ) )
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_clip_color_low" ), "," ) * (1.0 / 255.0)
	}
	else if ( clipAmmo < maxClipAmmo * fracMid )
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_clip_color_mid" ), "," ) * (1.0 / 255.0)
	}
	else
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_clip_color_high" ), "," ) * (1.0 / 255.0)
	}
}

function VMTCallback_VMTweaks_BackgroundAmmoColor( entity )
{
	if ( GetConVarBool( "autocvar_vmtweaks_ammo_hide" ) )
		return Vector( 0.5, 0.5, 0.5 )

	if ( GetConVarBool( "autocvar_vmtweaks_ammo_alt_screen_colors" ) )
		return VMTCallback_VMTweaks_ClipAmmoColor( entity )

	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
		return Vector( 1, 1, 1 )

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
		return Vector( 1, 1, 1 )
	
	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return Vector( 1, 1, 1 )

	local clipAmmo = weapon.GetWeaponPrimaryClipCount()
	local maxClipAmmo = player.GetWeaponAmmoMaxLoaded( weapon )

	local fracLow = GetConVarFloat( "autocvar_vmtweaks_ammo_clip_frac_low" )

	if ( clipAmmo <= maxClipAmmo * fracLow || ( IsMagazineOut( weapon ) && GetConVarBool( "autocvar_vmtweaks_ammo_magazine_out" ) ) )
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_clip_color_screen_low" ), "," ) * (1.0 / 255.0)
	}
	else
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_clip_color_screen_high" ), "," ) * (1.0 / 255.0)
	}
}

function VMTCallback_VMTweaks_RemainingAmmoColor( entity )
{
	local player = GetLocalViewPlayer()
 	if ( !IsValid( player ) )
		return Vector( 1, 1, 1 )

	local weapon = player.GetActiveWeapon()
 	if ( !IsValid( weapon ) )
		return Vector( 1, 1, 1 )

	if ( VMTweaks_EmpDuration > Time() && GetConVarBool( "autocvar_vmtweaks_ammo_emp" ) )
		return Vector( 1, 1, 1 )

 	local remainingAmmo = player.GetWeaponAmmoStockpile( weapon )
	local maxCarryAmmo = GetWeaponInfoFileKeyField_WithMods_Global( weapon.GetClassname(), weapon.GetMods(), "ammo_stockpile_max" )

	local fracLow = GetConVarFloat( "autocvar_vmtweaks_ammo_stockpile_frac_low" )
	local fracMid = GetConVarFloat( "autocvar_vmtweaks_ammo_stockpile_frac_mid" )

 	if ( remainingAmmo <= maxCarryAmmo * fracLow )
 	{
 		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_stockpile_color_low" ), "," ) * (1.0 / 255.0)
 	}
 	else if ( remainingAmmo <= maxCarryAmmo * fracMid )
 	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_stockpile_color_mid" ), "," ) * (1.0 / 255.0)
	}
	else
	{
		return StringToVector( GetConVarString( "autocvar_vmtweaks_ammo_stockpile_color_high" ), "," ) * (1.0 / 255.0)
	}
}

function VMTCallback_VMTweaks_AmmoCounterAlpha( entity )
{
	return !GetConVarBool( "autocvar_vmtweaks_ammo_hide" )
}

function VMTCallback_VMTweaks_AmmoCounterMagsAlpha( entity )
{
	if ( GetConVarBool( "autocvar_vmtweaks_ammo_hide" ) )
		return 0.0

	return GetLocalViewPlayer().GetAdsFraction()
}

main()
