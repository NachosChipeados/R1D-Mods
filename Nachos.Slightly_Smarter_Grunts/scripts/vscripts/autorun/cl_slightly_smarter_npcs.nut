function main()
{
	AddCallback_OnClientScriptInit( SmarterAI_ClientScriptInit )
}

function SmarterAI_ClientScriptInit( player )
{
	player.ClientCommand( "exec smarter_grunts.cfg" )
}
