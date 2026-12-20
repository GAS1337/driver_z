using Sandbox;
using System;

public sealed class Medikit : Component, Component.ITriggerListener
{
	[Property] float HealAmount = 1000f;

	SceneTraceResult GroundTrace;

	[Sync] bool IsUsed { get; set; } = false;
	Vector3 MittelPunkt;
	float SchwebeDistance = 50;
	float SchwebeFrequenz = 1f;

	protected override void OnStart()
	{
		GroundTrace = Scene.Trace
			.Ray( WorldPosition, WorldPosition + Vector3.Down * 10000 )
			.Radius( 1 )
			.IgnoreGameObjectHierarchy( GameObject )
			.WithoutTags( "enemy", "player", "dead" )
			.Run();

		MittelPunkt = GroundTrace.EndPosition + Vector3.Up * 80;

		GameObject.WorldPosition = MittelPunkt;
	}

	protected override void OnFixedUpdate()
	{
		// Rotiert das Kit langsam um die Y-Achse
		// Zeit schiebt Sinusfunktion(Welle) voran, multipliziert mit Frequenz für enge oder weite Wellen, dann mit Distanz multiplizieren und auf MittelPunkt addieren

		Transform transform = new Transform(
			MittelPunkt + Vector3.Up * (MathF.Sin( Time.Now * SchwebeFrequenz ) * SchwebeDistance),
			Rotation.From( 0, WorldRotation.Yaw() + 0.2f, 0 ),
			WorldScale
		);
		//DebugOverlay.Sphere(new Sphere( MittelPunkt, 50 ));
		WorldTransform = transform;
	}

	public void OnTriggerEnter( GameObject other )
	{
		if ( !other.Tags.Has( "player" ) || IsUsed ) return;
		GameObject.Parent.Network.TakeOwnership();
		// Log.Info( $"Collided with {other.Name}" );
		
		if ( other.GetComponentInParent<HealthSystem>().CurrentHealth < other.GetComponentInParent<HealthSystem>().SetHealth )
		{
			IsUsed = true;
			other.GetComponentInParent<HealthSystem>().Damage( -HealAmount, false );
			Sound.Play( "sounds/medikitsound.sound", WorldPosition );
			GameObject.Parent.Destroy();
		}
	}
}
