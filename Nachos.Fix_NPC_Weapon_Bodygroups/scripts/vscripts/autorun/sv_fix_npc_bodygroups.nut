function main()
{
	if ( IsLobby() )
		return

	level.bullshit1234567 <- {}
	SmarterAI_bullshit()
}

// Holy FUCK why cant GetWeaponInfoFileKeyField_WithMods_Global just work properly????
// Cant believe i have to do this dumb shit
function SmarterAI_bullshit()
{
	local weapons = []
	local numWeapons = PersistenceGetEnumCount( "loadoutItems" )

	local className
	for ( local i = 0 ; i < numWeapons ; i++ )
	{
		className = PersistenceGetEnumItemNameForIndex( "loadoutItems", i )
		if ( className == "NULL" )
			continue 

		if ( GetWeaponInfoFileKeyField_Global( className, "anim_prefix" ) == "Grenade" )
			continue

		if ( StringContains( className, "ability" ) )
			continue

		level.bullshit1234567[ className ] <- {}

		weapons.append( className )
	}

	local bodyGroup
	local bodyGroupState

	local globalMods

	foreach( weapon in weapons )
	{
		// Set the default bodygroup states with no mods
		for ( local i = 1; i < 11; i++ )
		{
			bodyGroup = GetWeaponInfoFileKeyField_Global( weapon, "bodygroup" + i + "_name" )

			if ( bodyGroup )
			{
				bodyGroupState = GetWeaponInfoFileKeyField_Global( weapon, "bodygroup" + i + "_set" )

				level.bullshit1234567[ weapon ][ bodyGroup ] <- {}
				level.bullshit1234567[ weapon ][ bodyGroup ].defaultState <- bodyGroupState
				level.bullshit1234567[ weapon ][ bodyGroup ].toggleForMods <- {}
			}
		}

		globalMods = GetWeaponMods_Global( weapon )

		foreach ( mod in globalMods )
		{
			for ( local i = 1; i < 11; i++ )
			{
				bodyGroup = GetWeaponInfoFileKeyField_Global( weapon, "bodygroup" + i + "_name" )

				if ( bodyGroup )
				{
					bodyGroupState = GetWeaponInfoFileKeyField_WithMods_Global( weapon, [mod], "bodygroup" + i + "_set" )

					if ( bodyGroupState != level.bullshit1234567[ weapon ][ bodyGroup ].defaultState )
					{
						level.bullshit1234567[ weapon ][ bodyGroup ].toggleForMods[ mod ] <- bodyGroupState
					}
				}
			}
		}
	}
}

function FixBodygroupsForNPCWeapon( entity, weapon, modsArray )
{
	local bodyGroup
	local bodyGroupState
	local bodyGroupIndex

	foreach ( mod in modsArray )
	{
		printt( "========================================" )
		for ( local i = 1; i < 11; i++ )
		{
			bodyGroup = GetWeaponInfoFileKeyField_Global( weapon, "bodygroup" + i + "_name" )

			if ( !bodyGroup )
				continue
			
			bodyGroupIndex = entity.FindBodyGroup( bodyGroup )
			if ( bodyGroupIndex == -1 )
				continue

			bodyGroupState = level.bullshit1234567[ weapon ][ bodyGroup ].defaultState
			if ( (mod in level.bullshit1234567[ weapon ][ bodyGroup ].toggleForMods) && bodyGroupState != level.bullshit1234567[ weapon ][ bodyGroup ].toggleForMods[mod] )
				bodyGroupState = level.bullshit1234567[ weapon ][ bodyGroup ].toggleForMods[ mod ]

			entity.SetBodygroup( bodyGroupIndex, bodyGroupState )

			printt( "set bodygroup", bodyGroup, "(" + bodyGroupIndex + ")", "on weapon:", weapon, "to:", bodyGroupState )
		}
	}
}

main()