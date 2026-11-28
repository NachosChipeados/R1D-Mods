function main()
{
	AutoCVar( "vmtweaks_drop_magazine", "1", "Drop magazines when reloading", "" )
	AutoCVar( "vmtweaks_smoketrail", "1", "Play a smoke trail particle effect after firing" )
	AutoCVar( "vmtweaks_shelleject_smoke", "1", "Play smoke cloud effects when your weapon ejects casings", "" )
	AutoCVar( "vmtweaks_shelleject_smoke_npc", "0", "Play smoke cloud effects when npcs or other players fire", "" )

	AutoCVar( "vmtweaks_servo_sounds", "1", "", "" )

	AutoCVar( "vmtweaks_clipammo_frac_low", "0.1", "", "" )
	AutoCVar( "vmtweaks_clipammo_frac_mid", "0.4", "", "" )

	AutoCVar( "vmtweaks_ammo_alt_screen_colors", "0", "", "" )
	AutoCVar( "vmtweaks_ammo_hide", "0", "Hide weapon ammo counters", "" )
	AutoCVar( "vmtweaks_ammo_magazine_out", "0", "Makes ammo counters display your ammo as 0 if the weapons magazine is out", "" )
	AutoCVar( "vmtweaks_ammo_emp", "0", "", "" )
}

main()