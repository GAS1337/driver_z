using Sandbox;

public sealed class RevivalZone : Component, Component.ITriggerListener
{
	[Sync] public int RevivingCounter { get; set; } = 0;
	TimeSince SinceReviveStart = 0;
	[Property] float ReviveTime = 5.0f;
	[Property] LobbyManager LobbyManager;
	[Property] HealthSystem HealthSystem;

	protected override void OnUpdate()
	{
		if ( RevivingCounter <= 0 )
		{
			SinceReviveStart = 0;
		}
		else if ( SinceReviveStart >= ReviveTime )
		{
			HealthSystem.Damage( -HealthSystem.SetHealth );
			LobbyManager.DeadPlayerCount--;
			GameObject.Enabled = false;
		}
	}

	public void OnTriggerEnter( GameObject other )
	{
		if ( other.Tags.Has( "carbody" ) && other.Network.Owner != GameObject.Network.Owner )
		{
			Log.Info( $"Player entered revival zone. Counter: {RevivingCounter}" );
			RevivingCounter++;
		}
	}

	public void OnTriggerExit( GameObject other )
	{
		if ( other.Tags.Has( "carbody" ) && other.Network.Owner != GameObject.Network.Owner )
		{
			Log.Info( $"Player left revival zone. Counter: {RevivingCounter}" );
			RevivingCounter--;
		}
	}
}

