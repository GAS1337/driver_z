// HEADER: Description = "Wet Puddle Surface PBR";

#include "sbox/pass.slangh"

Mode( Forward );
Mode( Depth );
Mode( ToolsShadingComplexity, "tools_shading_complexity.shader" );
#include "common/features.hlsl"
#include "common/shared.hlsl"

struct VertexInput
{
	#include "common/vertexinput.hlsl"
};

struct PixelInput
{
	#include "common/pixelinput.hlsl"
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "common/vertex.hlsl"

[shader( "vertex" )] PixelInput MainVs( VertexInput v )
{
	PixelInput i = ProcessVertex( v );
	return FinalizeVertex( i );
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "common/pixel.hlsl"

float3 BaseColor < UiType( Color ); Default3( 0.165, 0.188, 0.231 ); UiGroup( "Wet Puddle,10/10" ); >;
float3 PuddleColor < UiType( Color ); Default3( 0.055, 0.09, 0.149 ); UiGroup( "Wet Puddle,10/20" ); >;
float PuddleCoverage < UiType( Slider ); Range( 0.0, 1.0 ); Default( 0.48 ); UiGroup( "Wet Puddle,10/30" ); >;
float RippleSpeed < UiType( Slider ); Range( 0.0, 5.0 ); Default( 1.6 ); UiGroup( "Wet Puddle,10/40" ); >;
float BaseRoughness < UiType( Slider ); Range( 0.0, 1.0 ); Default( 0.78 ); UiGroup( "Wet Puddle,10/50" ); >;

float Hash21( float2 p )
{
	p = frac( p * float2( 123.34, 456.21 ) );
	p += dot( p, p + 45.32 );
	return frac( p.x * p.y );
}

float ValueNoise( float2 uv )
{
	float2 i = floor( uv );
	float2 f = frac( uv );
	f = f * f * (3.0 - 2.0 * f);
	float a = Hash21( i );
	float b = Hash21( i + float2( 1.0, 0.0 ) );
	float c = Hash21( i + float2( 0.0, 1.0 ) );
	float d = Hash21( i + float2( 1.0, 1.0 ) );
	return lerp( lerp( a, b, f.x ), lerp( c, d, f.x ), f.y );
}

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float2 uv = i.vTextureCoords.xy * 4.0;
	float n = ValueNoise( uv ) * 0.65 + ValueNoise( uv * 2.3 ) * 0.35;
	float puddleMask = smoothstep( 1.0 - PuddleCoverage - 0.08, 1.0 - PuddleCoverage + 0.08, n );

	float rippleDist = length( frac( uv * 3.0 ) - 0.5 );
	float ripple = sin( rippleDist * 28.0 - g_flTime * RippleSpeed * 4.0 ) * exp( -rippleDist * 4.5 );

	Material m = Material::Init( i );
	m.Albedo = lerp( BaseColor, PuddleColor, puddleMask );
	m.Roughness = saturate( lerp( BaseRoughness, 0.06 + max( 0.0, ripple ) * 0.12, puddleMask ) );
	m.Metalness = lerp( 0.08, 0.35, puddleMask );
	m.Normal = normalize( i.vNormalWs );
	m.AmbientOcclusion = 1.0;
	m.Opacity = 1.0;
	m.TextureCoords = i.vTextureCoords.xy;

	return ShadingModelStandard::Shade( m );
}

#endif // PS