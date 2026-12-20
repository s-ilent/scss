#ifndef SCSS_FORWARD_VERTEX_INCLUDED
// UNITY_SHADER_NO_UPGRADE
#define SCSS_FORWARD_VERTEX_INCLUDED

// Only compile vertex functions for vert/geom shader, which should make compilation a bit faster.
#if (defined(SHADER_STAGE_VERTEX) || defined(SHADER_STAGE_GEOMETRY))

#include "SCSS_Attributes.cginc"

half OutlineMask(float2 uv)
{
	#if defined(SCSS_OUTLINE)
		// Needs LOD, sampled in vertex function
		return UNITY_SAMPLE_TEX2D_LOD(_OutlineMask, uv, 0).r;
	#else
		return 0;
	#endif
}

half FurMask(float2 uv)
{
	#if defined(SCSS_FUR)
		// Needs LOD, sampled in vertex function
		return UNITY_SAMPLE_TEX2D_LOD(_FurMask, uv, 0).r;
	#else
		return 0;
	#endif
}

half setupPackedFogData(half clipPosZ)
{
    // Store fog value mapped to 0..1 range.
	half outFog = UNITY_Z_0_FAR_FROM_CLIPSPACE(clipPosZ) / (_ProjectionParams.z + 32.0);

	// Store fog type in integer component.
	half fogTypeID = 0;
	#if defined(FOG_EXP2)
	fogTypeID = -1;
	#elif defined(FOG_EXP)
	fogTypeID = 0;
	#elif defined(FOG_LINEAR)
	fogTypeID = 1;
	#else
	return 0;
	#endif

	return outFog + fogTypeID;
}

half setupPackedFogData_geom(half clipPosZ, half fogTypeID)
{
    // Store fog value mapped to 0..1 range.
	half outFog = UNITY_Z_0_FAR_FROM_CLIPSPACE(clipPosZ) / (_ProjectionParams.z + 32.0);

	// Indicates no fog.;
	if (fogTypeID == 65504.0) return 0;

	return outFog + fogTypeID;
}


inline float4 ObjectToClipPosRelative(float3 pos)
{
	float4x4 matrixM = GetObjectToWorldMatrix();
	float4x4 matrixV = UNITY_MATRIX_V; // todo: verify
	matrixM._m03_m13_m23 -= _WorldSpaceCameraPos.xyz;
	matrixV._m03_m13_m23 = 0.0;

	float3 posWS = mul(matrixM, float4(pos, 1.0)).xyz;

#if defined(STEREO_CUBEMAP_RENDER_ON)
    float3 offset = ODSOffset(posWS, unity_HalfStereoSeparation.x);
#else
	float3 offset = 0;
#endif

	float3 posVS = mul(matrixV, float4(posWS+offset, 1.0)).xyz;

	float4 posCS = mul(UNITY_MATRIX_P, float4(posVS, 1.0));

	return posCS;
}

inline float4 WorldToClipPosRelative(float3 posWS)
{
	float4x4 matrixM = GetObjectToWorldMatrix();
	float4x4 matrixV = UNITY_MATRIX_V; // todo: verify
	matrixM._m03_m13_m23 -= _WorldSpaceCameraPos.xyz;
	matrixV._m03_m13_m23 = 0.0;

	posWS -= _WorldSpaceCameraPos.xyz;
	//float3 posWS = mul(matrixM, float4(pos, 1.0)).xyz;
	float3 posVS = mul(matrixV, float4(posWS, 1.0)).xyz;

	float4 posCS = mul(UNITY_MATRIX_P, float4(posVS, 1.0));

	return posCS;
}

inline float4 ObjectToClipPos(float3 pos)
{
	#if (SCSS_CAMERA_RELATIVE_VERTEX)
    return ObjectToClipPosRelative(pos);
    #else
    return UnityObjectToClipPos(pos);
    #endif
}

VertexOutput vert(appdata_full_local v) {
	VertexOutput o = (VertexOutput)0;

    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_INITIALIZE_OUTPUT(VertexOutput, o);
    UNITY_TRANSFER_INSTANCE_ID(v, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

	// This is mainly needed when Blender mangles vertex colour values.
	// If you notice major differences in vertex colour behaviour to expectations, try this.
	if (false) v.color.rgb = GammaToLinearSpace(v.color.rgb);

	SCSS_AnimData anim = initialiseAnimParam();

	float4 uvPack0 = float4(v.texcoord.xy, v.texcoord1.xy);
	float4 uvPack1 = float4(v.texcoord2.xy, v.texcoord3.xy);
	uvPack0.xy = AnimateTexcoords(uvPack0.xy, anim);
	o.uvPack0 = uvPack0;
	o.uvPack1 = uvPack1;

	SCSS_TexCoords postTexcoords = initialiseTexCoords(uvPack0, uvPack1);

	// Object-space normal from vertex
	float3 normalOS = normalize(v.normal);

	// Object-space vertex position
	o.pos = v.vertex;

	#if defined(SCSS_IS_URP)
	VertexNormalInputs normalInput = GetVertexNormalInputs(v.normal, v.tangent);
	half tangentSign = v.tangent.w * GetOddNegativeScale();

	o.tangentToWorldAndPackedData[0].xyz = normalInput.tangentWS;
	o.tangentToWorldAndPackedData[1].xyz = normalInput.bitangentWS;
	o.tangentToWorldAndPackedData[2].xyz = normalInput.normalWS;
	#else
	float3 normalDir = UnityObjectToWorldNormal(v.normal);
	float3 tangentDir = UnityObjectToWorldDir(v.tangent.xyz);
    half tangentSign = v.tangent.w * unity_WorldTransformParams.w;
	float3 bitangentDir = cross(normalDir, tangentDir) * tangentSign;

	o.tangentToWorldAndPackedData[0].xyz = tangentDir;
	o.tangentToWorldAndPackedData[1].xyz = bitangentDir;
	o.tangentToWorldAndPackedData[2].xyz = normalDir;
	#endif

	// Previously this was the object-space normal, which was only used for outline direction;
	// so it makes sense to use it as outline direction directly.

	float3 outlineDir = normalOS;

	float4 objPos = mul(GetObjectToWorldMatrix(), float4(0, 0, 0, 1));
	o.worldPos = mul(GetObjectToWorldMatrix(), v.vertex);

	float variousData[7] =
	{
		0.0, // 0 Default - not used
		1.0, // 1 Outline width
		1.0, // 2 Occlusion
		1.0, // 3 Outline depth offset
		1.0, // 4 Ramp ID/Softness
		1.0, // 5 Alpha
		1.0  // 6 Outline Alpha
	};

	variousData[_VertexColorAType] *= v.color.a;

	switch (_VertexColorType)
	{
		case 1: // Outline colour
		{
    		o.color = v.color;
    		o.color.a = variousData[5] * variousData[6]; // Can only be one at a time.
    		break;
		}
		case 2: // Additional data
		{
    		o.color = 1.0; // Reset
    		variousData[_VertexColorRType] *= v.color.r;
    		variousData[_VertexColorGType] *= v.color.g;
    		variousData[_VertexColorBType] *= v.color.b;
    		o.color.a = variousData[5];
    		o.color.r = variousData[6];
    		break;
		}
		case 3: // Ignore
		{
    		o.color = 1.0;  // Reset
    		o.color.a = variousData[5] * variousData[6]; // Can only be one at a time.
    		break;
		}
		case 4: // Outline direction + width
		{
    		o.color = 1.0; // Handled above
    		o.color.a = variousData[5] * variousData[6]; // Can only be one at a time.
    
    		// Outline direction needs to be transformed from tangent space to object space.
    		float3 bitangentDirOS = cross(v.normal.xyz, v.tangent.xyz) * tangentSign;
    		const float3x3 tangentToObject = float3x3(v.tangent.xyz, bitangentDirOS, v.normal.xyz);
    		outlineDir = mul((2.0 * v.color.xyz - 1.0), tangentToObject);
    		break;
		}
		default: // Colour
		{
    		o.color = v.color;
    		o.color.a = variousData[5] * variousData[6]; // Can only be one at a time.
    		break;
		}
	}

	o.extraData = float4(
		// Outline width
		variousData[1],
		// Softness/Ramp ID (inverted to start at 0 when colour is white)
		1.0 - variousData[4],
		// Outline depth offset
		variousData[3],
		// Shade bias
		variousData[2]);

	o.tangentToWorldAndPackedData[0].w = outlineDir.x;
	o.tangentToWorldAndPackedData[1].w = outlineDir.y;
	o.tangentToWorldAndPackedData[2].w = outlineDir.z;

	#if defined(SCSS_OUTLINE)
	o.extraData.z *= (1 - _OutlineZPush * 0.1); // Apply outline push parameter.

	#if defined(SCSS_USE_OUTLINE_TEXTURE)
	// Calculate the transformed texture coordinates so that the
	// outline mask matches with the scale/offset of the main texture.
	float2 outlineUVs = TRANSFORM_TEX(postTexcoords.uv[0], _MainTex);
	o.extraData.x *= OutlineMask(outlineUVs);
	#endif

	o.extraData.x *= _outline_width * 0.01; // Apply outline width and convert to cm

	// Scale outlines relative to the distance from the camera. Outlines close up look ugly in VR because
	// they can have holes, being shells. This is also why it is clamped to not make them bigger.
	// That looks good at a distance, but not perfect.

	// If the camera is orthographic, distance scaling doesn't need to apply.
    if (unity_OrthoParams.w == 0.0)
	{
		// We also need to tweak the scaling factor by the FOV.
		float fov = atan(1.0 / unity_CameraProjection._11) * 1.14591559;

		float distanceFactor = distance(o.worldPos, _WorldSpaceCameraPos) * fov;
		float finalScale = clamp(distanceFactor, _OutlineNearDistance, _OutlineFarDistance);
		o.extraData.x *= finalScale;
	}
	#endif

	#if defined(SCSS_FUR)
	o.extraData.x *= FurMask(postTexcoords.uv[0]);
	o.extraData.x *= _FurLength * 0.01;
	#endif

	// Todo: Does extraData.xz still need to be cleared?

    // Simple inventory handling.
    float inventoryMask = getInventoryMask(postTexcoords);

	// Apply the inventory mask.
    // Set the output variables based on the mask to completely remove it.
    // - Set the clip-space position to one that won't be rendered
    // - Set the vertex alpha to zero
    // - Disable outlines
    if (_UseInventory)
    {
		o.pos.z =     inventoryMask ? o.pos.z : 1e+9;
		o.worldPos =  inventoryMask ? o.worldPos : 0;
		o.color.a =   inventoryMask ? o.color.a : -1;
		o.extraData.xz = inventoryMask ? o.extraData.xz : 0;
    }

	// Unfortunately, we can't check the fog type while in geometry stage, so store it here.
	#if defined(FOG_EXP2)
	o.worldPos.w = -1;
	#elif defined(FOG_EXP)
	o.worldPos.w = 0;
	#elif defined(FOG_LINEAR)
	o.worldPos.w = 1;
	#else
	o.worldPos.w = 65504.0;
	#endif

	return o;
}

VertexOutput vert_nogeom(appdata_full_local v)
{
	VertexOutput o = (VertexOutput)0;

	o = vert(v);

	o.pos = ObjectToClipPos(o.pos);

	// Transfer non-squished Z for fog.
	o.worldPos.w = setupPackedFogData(o.pos.z);

	o.pos = ApplyNearVertexSquishing(o.pos);

	#if defined(USING_SHADOWS_UNITY) && defined(UNITY_SHADOW_COORDS)
	UNITY_TRANSFER_SHADOW(o, v.texcoord1);
	#endif

	o.extraData.x = false;
	return o;
}

void ObjectToClipAndTransferData(inout VertexOutput o)
{
	// Unity's shadow macros assume that we have
	// - a v struct, with v.vertex corresponding to position
	// - a struct, with [structName].pos correpsonding to clip position
	// This doesn't match our layout, but we don't want to mess around with the
	// shadow macros, so instead we fake it.
	appdata_full_local v = (appdata_full_local)0;
	v.vertex = o.pos;
	v.texcoord1 = o.uvPack0.zwzw;

	o.pos = ObjectToClipPos(o.pos);
	#if defined(USING_SHADOWS_UNITY) && defined(UNITY_SHADOW_COORDS)
	UNITY_TRANSFER_SHADOW(o, v.texcoord1);
	#endif

	o.worldPos.w = setupPackedFogData_geom(o.pos.z, o.worldPos.w);
}

#if defined(SCSS_OUTLINE)

// Based on code from MToon
inline VertexOutput CalculateOutlineVertexClipPosition(VertexOutput v)
{
	const float outlineWidth = v.extraData.r;
	switch(_OutlineCalculationMode)
	{
		case 0:
		{
			const half3 positionOS = v.pos.xyz;
			const half3 normalOS = float3(v.tangentToWorldAndPackedData[0][3], v.tangentToWorldAndPackedData[1][3], v.tangentToWorldAndPackedData[2][3]);

			float3 worldScale;
			worldScale.x = length(GetObjectToWorldMatrix()._m00_m10_m20);
			worldScale.y = length(GetObjectToWorldMatrix()._m01_m11_m21);
			worldScale.z = length(GetObjectToWorldMatrix()._m02_m12_m22);

			const float SCALE_EPSILON = 1e-6f;
			worldScale = max(worldScale, SCALE_EPSILON);

			float3 correctedOffsetOS = (1.0f / worldScale) * outlineWidth;

			half3 localPosition = positionOS + normalOS * correctedOffsetOS;

			v.pos = ObjectToClipPos(localPosition);
		}
		break;
		case 1:
		{
        	const float3 positionWS = mul(GetObjectToWorldMatrix(), float4(v.pos.xyz, 1)).xyz;
        	const half aspect = getScreenAspectRatio();

			float4 positionCS = ObjectToClipPos(v.pos.xyz);

        	const half3 normalOS = float3(v.tangentToWorldAndPackedData[0].w, v.tangentToWorldAndPackedData[1].w, v.tangentToWorldAndPackedData[2].w);
        	const half3 normalVS = getObjectToViewNormal(normalOS);
        	const half3 normalCS = TransformViewToProjection(normalVS.xyz);
        	half2 normalProjectedCS = normalize(normalCS.xy);
        	normalProjectedCS *= positionCS.w;
        	normalProjectedCS.x *= aspect;
        	positionCS.xy += outlineWidth * normalProjectedCS.xy * saturate(1 - abs(normalVS.z)); // ignore offset when normal toward camera

        	v.worldPos = float4(positionWS, 1);
        	v.pos = positionCS;
		}
		break;
	}
	return v;
}

float4 ApplyOutlineZBias (float4 clipPos, float bias ) {
    #if defined(UNITY_REVERSED_Z)
        const float far_clip_value_raw = 0.0;
    #else
        const float far_clip_value_raw = 1.0;
    #endif

	float zPushLimit = lerp(far_clip_value_raw, clipPos.z, 0.9);
	clipPos.z = lerp(zPushLimit, clipPos.z, bias);

	return clipPos;
}

[maxvertexcount(6)]
void geom(triangle VertexOutput IN[3], inout TriangleStream<VertexOutput> tristream)
{
	#if defined(UNITY_COMPILER_DXC) && defined(SHADER_API_VULKAN)
       IN[0].pos.y = -IN[0].pos.y;
       IN[1].pos.y = -IN[1].pos.y;
       IN[2].pos.y = -IN[2].pos.y;
   #endif
   
	if ((IN[0].color.a + IN[1].color.a + IN[2].color.a) >= 0)
	{
		#if !defined(USING_ALPHA_BLENDING)
		// Generate base vertex
		UNITY_UNROLL
		for (int ii = 0; ii < 3; ii++)
		{
			VertexOutput o = IN[ii];
			UNITY_SETUP_INSTANCE_ID(o);
			UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(IN[ii], o);
	    	UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(o);

			o.extraData.x = false;
			ObjectToClipAndTransferData(o);

			o.pos = ApplyNearVertexSquishing(o.pos);

			tristream.Append(o);
		}

		tristream.RestartStrip();
		#endif

		// Generate outline vertex
		// If the outline triangle is too small, don't emit it.
		if ((IN[0].extraData.r + IN[1].extraData.r + IN[2].extraData.r) >= 1.e-9)
		{
			UNITY_UNROLL
			for (int i = 2; i >= 0; i--)
			{
				VertexOutput o = IN[i];
				UNITY_SETUP_INSTANCE_ID(o);
				UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(IN[i], o);
	    		UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(o);

				o = CalculateOutlineVertexClipPosition(o);
				o.worldPos.w = setupPackedFogData_geom(o.pos.z, o.worldPos.w);
				o.pos = ApplyOutlineZBias(o.pos, o.extraData.z);
				o.pos = ApplyNearVertexSquishing(o.pos);
				o.extraData.x = true;

				tristream.Append(o);
			}

			tristream.RestartStrip();
		}

		#if defined(USING_ALPHA_BLENDING)
		// Generate base vertex
		UNITY_UNROLL
		for (int ii = 0; ii < 3; ii++)
		{
			VertexOutput o = IN[ii];
			UNITY_SETUP_INSTANCE_ID(o);
			UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(IN[ii], o);
	    	UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(o);

			o.extraData.x = false;
			ObjectToClipAndTransferData(o);
			o.pos = ApplyNearVertexSquishing(o.pos);

			tristream.Append(o);
		}

		tristream.RestartStrip();
		#endif
	}
}

#endif // SCSS_OUTLINE

#if defined(SCSS_FUR)

float3 randomPointForFur(float2 seed1, float2 seed2)
{
	float u1 = hashR2_2D(seed1);
	float u2 = hashR2_2D(seed2);
	float theta = 2.0 * UNITY_PI * u1;
	float phi = acos(2.0 * u2 - 1.0);
	return float3(sin(phi) * cos(theta), sin(phi) * sin(theta), cos(phi));
}

inline VertexOutput CalculateFurPosition(VertexOutput v, float furLength, int layerID, int maxLayers)
{
	const float furRange = 0.5 / maxLayers;
	const float furLengthCm = layerID * furLength * furRange;

	const half3 normalOS = float3(v.tangentToWorldAndPackedData[0][3], v.tangentToWorldAndPackedData[1][3], v.tangentToWorldAndPackedData[2][3]);

	v.pos.xyz = v.pos + normalOS * furLengthCm;
	// Todo: Finish randomization.
	v.pos.xyz += randomPointForFur(v.uvPack0.xy, v.uvPack0.yz) * _FurRandomization * furLengthCm;

	float3 gravityWS = float3(0, -_FurGravity, 0);
	float3 gravityOS = GetWorldToObjectMatrix()._m01_m11_m21 * (-_FurGravity * furLengthCm);
	v.pos.xyz += gravityOS;

	return v;
}

[maxvertexcount(3)]
[instance(32)] // Max layers is 32
void geom_fur(triangle VertexOutput IN[3], inout TriangleStream<VertexOutput> tristream, uint instanceID : SV_GSInstanceID)
{
	if ((IN[0].color.a + IN[1].color.a + IN[2].color.a) < 0) return;
	
	#if defined(UNITY_COMPILER_DXC) && defined(SHADER_API_VULKAN)
        IN[0].pos.y = -IN[0].pos.y;
        IN[1].pos.y = -IN[1].pos.y;
        IN[2].pos.y = -IN[2].pos.y;
    #endif
    
	// LOD scaling
	const float lodScale = 1.0;
	float layerCountScale = saturate(lodScale / (distance(IN[0].worldPos,_WorldSpaceCameraPos) ));
	// ref: https://discussions.unity.com/t/what-do-the-values-in-the-matrix4x4-for-camera-projectionmatrix-do/188320/2
	float fovScale = -UNITY_MATRIX_P[1][1];

	layerCountScale *= fovScale;

	uint maxLayers =  max(_FurLayerCount * layerCountScale, 1);

	#if defined(SCSS_HLSL_COMPAT) || defined(BASIS_DXC_SUPPORT)
	if(instanceID > maxLayers) return;
	#else
	if(instanceID > 1) return; // For now, skip additional layers if not HLSL or DXC. 
	#endif

	// Generate base vertex
	UNITY_UNROLL
	for (int ii = 0; ii < 3; ii++)
	{
		VertexOutput o = IN[ii];
		UNITY_SETUP_INSTANCE_ID(o);
		UNITY_TRANSFER_VERTEX_OUTPUT_STEREO(IN[ii], o);
	    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(o);

		int currentLayer = instanceID;

		o = CalculateFurPosition(o, o.extraData.x * layerCountScale, currentLayer, maxLayers);
		o.worldPos.xyz = mul(GetObjectToWorldMatrix(), o.pos).xyz;
		ObjectToClipAndTransferData(o);
		o.pos = ApplyNearVertexSquishing(o.pos);

		// Parameter goes to 32, but layers go from 0-31
		o.extraData.x = currentLayer / max(_FurLayerCount - 1.0, 1.0);

		tristream.Append(o);
	}
	// tristream.RestartStrip(); // Not needed.
}

#endif // SCSS_FUR

#endif // SHADER_STAGE_VERTEX
#endif // SCSS_FORWARD_VERTEX_INCLUDED
