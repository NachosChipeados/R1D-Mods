function main()
{
	AddCallback_OnClientScriptInit( HW_ClInit )
}

function HW_ClInit( player )
{
	thread HW_WeaponChanged( player )
}

// This fucking sucks my god
function HW_WeaponChanged( player )
{
	local newWeapon
	local newWeaponsArray = []
	local lastWeapon
	local lastWeaponsArray = []

	local hadWeapon
	local shouldUpdate
	local instantUpdate

	while( true )
	{
		WaitSignal( player, "UpdateWeapons", "ResetWeapons" )

		if ( IsWatchingKillReplay() )
			continue

		newWeapon = player.GetSelectedWeapon()
		if ( !newWeapon )
			newWeapon = player.GetActiveWeapon()

		// Slower
		//newWeapon = player.GetActiveWeapon()
		//if ( !newWeapon )
		//	newWeapon = player.GetSelectedWeapon()

		newWeaponsArray = player.GetMainWeapons()
		newWeaponsArray.extend( player.GetOffhandWeapons() )
		shouldUpdate = false
		instantUpdate = false

		// If we previously had a weapon and now we dont, update
		if ( ( !IsValid( newWeapon ) && hadWeapon ) || ( IsValid( newWeapon ) && !hadWeapon ) )
			shouldUpdate = true

		if ( newWeapon != lastWeapon )
			shouldUpdate = true

		if ( newWeaponsArray.len() != lastWeaponsArray.len() )
		{
			shouldUpdate = true
			instantUpdate = true
		}
		else if ( newWeaponsArray.len() > 0 && lastWeaponsArray.len() > 0 )
		{
			for( local i = 0; i < newWeaponsArray.len(); i++ )
			{
				if ( GetIndexInArray( lastWeaponsArray, lastWeaponsArray[i] ) == -1 || !IsValid( lastWeaponsArray[i] ) )
				{
					shouldUpdate = true
					instantUpdate = true
					break
				}

				if ( IsValid( newWeaponsArray[i] ) && newWeaponsArray[i] != lastWeaponsArray[i] )
				{
					shouldUpdate = true
					instantUpdate = true
					break
				}
			}
		}

		if ( shouldUpdate )
		{
			thread HW_DelayedUpdateHolsteredWeapons( player, instantUpdate )
		}

		lastWeapon = newWeapon
		lastWeaponsArray = newWeaponsArray
		hadWeapon = IsValid( newWeapon )
	}
}

function HW_DelayedUpdateHolsteredWeapons( player, instantUpdate )
{
	if ( !instantUpdate )
		wait 0.3

	if ( IsAlive( player ) )
	{
		player.ClientCommand( "UpdateHolsteredWeapons" )
		printt( "weapons updated" )
	}
}

main()