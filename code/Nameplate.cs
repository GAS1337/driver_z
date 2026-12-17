using Sandbox;

public sealed class Nameplate : Component
{
	[Property] TextRenderer NameRenderer;
	[Property] CameraComponent MainCamera;

	protected override void OnUpdate()
	{
		MainCamera = Scene.Get<CameraComponent>();
		NameRenderer.Enabled = true;

		if ( !IsProxy )
		{
			NameRenderer.Enabled = false;
		}
		else
		{
			NameRenderer.Text = GameObject.Network.Owner?.Name ?? "NAME-NOT-FOUND";
		}
	}
}
