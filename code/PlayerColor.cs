using Sandbox;

public sealed class PlayerColor : Component
{
	[Property] ModelRenderer ModelRenderer;
	[Sync] int PlayerColorIndex { get; set; } = 0;
	LobbyManager LobbyManager;
	[Property] List<Material> ColorList { get; set; }



	protected override void OnStart()
	{
		LobbyManager = Scene.Get<LobbyManager>();
		PlayerColorIndex = LobbyManager.ConnectedPlayers.Count;
		Log.Info( $"PlayerColorIndex: {PlayerColorIndex}" );
	}

	protected override void OnUpdate()
	{
		if ( !ModelRenderer.IsValid() ) return;
		if ( ModelRenderer.MaterialOverride == null && PlayerColorIndex > 0 )
		{
			ModelRenderer.MaterialOverride = ColorList[PlayerColorIndex - 1];
		}
	}
}
