// testwater: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).

// HEADER: Description = "";

#include "sbox/pass.slangh"

Mode( Forward );
Mode( Depth );
Mode( ToolsShadingComplexity, "tools_shading_complexity.shader" );
#include "common/features.hlsl"

#ifndef S_ALPHA_TEST
#define S_ALPHA_TEST 0
#endif
#ifndef S_TRANSLUCENT
#define S_TRANSLUCENT 0
#endif

#include "common/shared.hlsl"
#include "procedural.hlsl"

#define S_UV2 1

struct VertexInput
{
	#include "common/vertexinput.hlsl"
	float4 vColor : COLOR0 < Semantic( Color ); >;
};

struct PixelInput
{
	#include "common/pixelinput.hlsl"
	float3 vPositionOs : TEXCOORD14;
	float3 vNormalOs : TEXCOORD15;
	float4 vTangentUOs_flTangentVSign : TANGENT	< Semantic( TangentU_SignV ); >;
	float4 vColor : COLOR0;
	float4 vTintColor : COLOR1;
	#if ( PROGRAM == VFX_PROGRAM_PS )
		bool vFrontFacing : SV_IsFrontFace;
	#endif
};

#if ( PROGRAM == VFX_PROGRAM_VS )
#include "common/vertex.hlsl"

[shader( "vertex" )] PixelInput MainVs( VertexInput v )
{
	
	PixelInput i = ProcessVertex( v );
	i.vPositionOs = v.vPositionOs.xyz;
	i.vColor = v.vColor;
	
	ExtraShaderData_t extraShaderData = GetExtraPerInstanceShaderData( v.nInstanceTransformID );
	i.vTintColor = extraShaderData.vTint;
	
	VS_DecodeObjectSpaceNormalAndTangent( v, i.vNormalOs, i.vTangentUOs_flTangentVSign );
	return FinalizeVertex( i );
	
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "common/pixel.hlsl"
RenderState( CullMode, F_RENDER_BACKFACES ? NONE : DEFAULT );
	
SamplerState g_sSampler0 < Filter( ANISO ); AddressU( WRAP ); AddressV( WRAP ); >;
CreateInputTexture2D( Texture_ps_0, Srgb, 8, "None", "_color", ",0/,0/0", DefaultFile( "materials/water/sea.color.png" ) );
CreateInputTexture2D( Texture_ps_1, Srgb, 8, "None", "_normal", ",0/,0/0", DefaultFile( "materials/water/fallback-normals1.tif" ) );
CreateInputTexture2D( Texture_ps_2, Srgb, 8, "None", "_color", ",0/,0/0", DefaultFile( "materials/water/water.normal.pillow.png" ) );
Texture2D g_tTexture_ps_0 < Channel( RGBA, Box( Texture_ps_0 ), Srgb ); OutputFormat( DXT5 ); SrgbRead( True ); >;
Texture2D g_tTexture_ps_1 < Channel( RGBA, Box( Texture_ps_1 ), Srgb ); OutputFormat( DXT5 ); SrgbRead( True ); >;
Texture2D g_tTexture_ps_2 < Channel( RGBA, Box( Texture_ps_2 ), Srgb ); OutputFormat( DXT5 ); SrgbRead( True ); >;
TextureAttribute( LightSim_DiffuseAlbedoTexture, g_tTexture_ps_0 )
TextureAttribute( RepresentativeTexture, g_tTexture_ps_0 )

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{
	
	Material m = Material::Init( i );
	m.Albedo = float3( 1, 1, 1 );
	m.Normal = float3( 0, 0, 1 );
	m.Roughness = 1;
	m.Metalness = 0;
	m.AmbientOcclusion = 1;
	m.TintMask = 1;
	m.Opacity = 1;
	m.Emission = float3( 0, 0, 0 );
	m.Transmission = 0;
	
	float l_0 = g_flTime / 7.5;
	float2 l_1 = TileAndOffsetUv( i.vTextureCoords.xy, float2( 1, 1 ), float2( l_0, l_0 ) );
	float4 l_2 = Tex2DS( g_tTexture_ps_0, g_sSampler0, l_1 );
	float4 l_3 = Tex2DS( g_tTexture_ps_1, g_sSampler0, l_1 );
	float4 l_4 = Tex2DS( g_tTexture_ps_2, g_sSampler0, l_1 );
	float4 l_5 = saturate( lerp( l_3, l_4, 1 ) );
	
	m.Albedo = l_2.xyz;
	m.Opacity = 1;
	m.Normal = l_5.xyz;
	m.Roughness = 0.52040815;
	m.Metalness = 0;
	m.AmbientOcclusion = 1;
	
	
	m.AmbientOcclusion = saturate( m.AmbientOcclusion );
	m.Roughness = saturate( m.Roughness );
	m.Metalness = saturate( m.Metalness );
	m.Opacity = saturate( m.Opacity );
	
	// Result node takes normal as tangent space, convert it to world space now
	m.Normal = TransformNormal( m.Normal, i.vNormalWs, i.vTangentUWs, i.vTangentVWs );
	
	// for some toolvis shit
	m.WorldTangentU = i.vTangentUWs;
	m.WorldTangentV = i.vTangentVWs;
	m.TextureCoords = i.vTextureCoords.xy;
			
	return ShadingModelStandard::Shade( m );
}

#endif // PS

