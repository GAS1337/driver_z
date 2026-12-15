// HEADER: Description = "Grayscale to Color Revive Shader";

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
	float3 vPositionOs : TEXCOORD14;
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "common/vertex.hlsl"

[shader( "vertex" )] PixelInput MainVs( VertexInput v )
{
	PixelInput i = ProcessVertex( v );
	i.vPositionOs = v.vPositionOs.xyz;
	return FinalizeVertex( i );
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "common/pixel.hlsl"

CreateInputTexture2D( ColorTexture, Srgb, 8, "None", "_color", "Albedo", DefaultFile( "materials/default/default_color.tga" ) );
Texture2D g_tColor < Channel( RGBA, Box( ColorTexture ), Srgb ); OutputFormat( DXT5 ); SrgbRead( True ); >;
SamplerState g_sSampler < Filter( ANISO ); AddressU( WRAP ); AddressV( WRAP ); >;

// Runtime-steuerbar per ModelRenderer.SceneObject.Attributes.Set( "LineHeight", value )
float g_flLineHeight < Attribute( "LineHeight" ); Default( 0.0f ); >;

// Editor-Optionen
float g_flPreviewHeightOffset < UiType( Slider ); Range( -200.0, 200.0 ); Default( 0.0 ); UiGroup( "Revive Line,10/10" ); >;
float g_flLineThickness < UiType( Slider ); Range( 0.1, 20.0 ); Default( 2.0 ); UiGroup( "Revive Line,10/20" ); >;
float g_flLineSoftness < UiType( Slider ); Range( 0.0, 10.0 ); Default( 0.5 ); UiGroup( "Revive Line,10/30" ); >;
float g_flLineGlow < UiType( Slider ); Range( 0.0, 20.0 ); Default( 4.0 ); UiGroup( "Revive Line,10/40" ); >;

float g_flRoughness < UiType( Slider ); Range( 0.0, 1.0 ); Default( 0.6 ); UiGroup( "Surface,20/10" ); >;
float g_flMetalness < UiType( Slider ); Range( 0.0, 1.0 ); Default( 0.0 ); UiGroup( "Surface,20/20" ); >;

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	float4 colormap = Tex2DS( g_tColor, g_sSampler, i.vTextureCoords.xy );

	float z = i.vPositionOs.z;
	float targetHeight = g_flLineHeight + g_flPreviewHeightOffset;
	float softness = max( 0.001f, g_flLineSoftness );

	// 0 = unterhalb der Linie (Farbe), 1 = oberhalb der Linie (Grayscale)
	float aboveLine = smoothstep( targetHeight - softness, targetHeight + softness, z );

	float luma = dot( colormap.rgb, float3( 0.299f, 0.587f, 0.114f ) );
	float3 grayColor = float3( luma, luma, luma );
	float3 baseAlbedo = lerp( colormap.rgb, grayColor, aboveLine );

	// Horizontale weisse Linie an z == targetHeight
	float distToLine = abs( z - targetHeight );
	float halfWidth = g_flLineThickness * 0.5f;
	float lineMask = 1.0f - smoothstep( halfWidth, halfWidth + softness, distToLine );

	Material m = Material::Init( i );
	m.Albedo = lerp( baseAlbedo, float3( 1.0f, 1.0f, 1.0f ), lineMask );
	m.Emission = float3( 1.0f, 1.0f, 1.0f ) * (lineMask * g_flLineGlow);
	m.Opacity = 1.0f;
	m.Roughness = saturate( g_flRoughness );
	m.Metalness = saturate( g_flMetalness );
	m.Normal = normalize( i.vNormalWs );
	m.AmbientOcclusion = 1.0f;
	m.TextureCoords = i.vTextureCoords.xy;

	return ShadingModelStandard::Shade( m );
}

#endif // PS
