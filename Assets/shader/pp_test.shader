// pp_test: a standalone module, the whole shader for Borealis.Vulkan (docs/reference/borealis-standalone-modules.md).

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
	
	PixelInput i;
	i.vPositionPs = float4(v.vPositionOs.xy, 0.0f, 1.0f );
	i.vPositionWs = float3(v.vTexCoord, 0.0f);
	
	return i;
	
}

#endif // VS

#if ( PROGRAM == VFX_PROGRAM_PS )
#include "common/pixel.hlsl"
#include "postprocess/functions.hlsl"
#include "postprocess/common.hlsl"
RenderState( CullMode, F_RENDER_BACKFACES ? NONE : DEFAULT );
	
Texture2D g_tColorBuffer < Attribute( "ColorBuffer" ); SrgbRead ( true ); >;

[shader( "pixel" )] float4 MainPs( PixelInput i ) : SV_Target0
{

	
	float l_0 = Depth::Get( i.vPositionSs.xy );
	float l_1 = Depth::GetLinear( i.vPositionSs.xy );
	

	return float4( float3( l_0, l_0, l_0 ), l_1 );
}

#endif // PS

