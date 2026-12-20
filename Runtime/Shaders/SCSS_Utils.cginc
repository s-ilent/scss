#ifndef SCSS_UTILS_INCLUDED
// UNITY_SHADER_NO_UPGRADE
#define SCSS_UTILS_INCLUDED

#ifndef USING_DIRECTIONAL_LIGHT
    #if defined (DIRECTIONAL_COOKIE) || defined (DIRECTIONAL)
        #define USING_DIRECTIONAL_LIGHT
    #endif
#endif

#if defined (SHADOWS_SHADOWMASK) || defined (SHADOWS_SCREEN) || ( defined (SHADOWS_DEPTH) && defined (SPOT) ) || defined (SHADOWS_CUBE) || (defined (UNITY_LIGHT_PROBE_PROXY_VOLUME) && UNITY_VERSION<600) || defined(_MAIN_LIGHT_SHADOWS) || defined(_MAIN_LIGHT_SHADOWS_CASCADE) || defined(_MAIN_LIGHT_SHADOWS_SCREEN)
    #define USING_SHADOWS_UNITY
#endif

#if defined (_ALPHATEST_ON) || defined (_ALPHABLEND_ON) || defined (_ALPHAPREMULTIPLY_ON)
    #define USING_TRANSPARENCY
#endif

#if defined (_ALPHABLEND_ON) || defined (_ALPHAPREMULTIPLY_ON)
    #define USING_ALPHA_BLENDING
#endif

#if defined (SCSS_COVERAGE_OUTPUT) && defined (_ALPHATEST_ON) && !defined(SHADER_API_GLES3) && !defined(SHADER_API_VULKAN)
    #define USING_COVERAGE_OUTPUT
#endif

#ifndef UNITY_POSITION
    #define UNITY_POSITION(pos) float4 pos : SV_POSITION
#endif

#define sRGB_Luminance float3(0.2126, 0.7152, 0.0722)

half luminance(const float3 linearCol) {
    return dot(linearCol, sRGB_Luminance);
}

#ifndef FLT_EPS
// Epsilon value for floating point numbers that we can't allow to reach 0

#define MEDIUMP_FLT_MAX    65504.0
#define MEDIUMP_FLT_MIN    0.00006103515625

#ifdef TARGET_MOBILE
#define FLT_EPS            MEDIUMP_FLT_MIN
#define saturateMediump(x) min(x, MEDIUMP_FLT_MAX)
#else
#define FLT_EPS            1e-5
#define saturateMediump(x) x
#endif

#endif

bool inMirror()
{
    return unity_CameraProjection[2][0] != 0.f || unity_CameraProjection[2][1] != 0.f;
}

half3 inferno_quintic(half x)
{
    x = saturate(x);
    half4 x1 = half4(1.0, x, x * x, x * x * x); // 1 x x2 x3
    half4 x2 = x1 * x1.w * x; // x4 x5 x6 x7
    return half3(
        dot(x1.xyzw, half4(-0.027780558, +1.228188385, +0.278906882, +3.892783760)) + dot(x2.xy, half2(-8.490712758, +4.069046086)),
        dot(x1.xyzw, half4(+0.014065206, +0.015360518, +1.605395918, -4.821108251)) + dot(x2.xy, half2(+8.389314011, -4.193858954)),
        dot(x1.xyzw, half4(-0.019628385, +3.122510347, -5.893222355, +2.798380308)) + dot(x2.xy, half2(-3.608884658, +4.324996022)));
}

half interleaved_gradient(float2 uv)
{
	float3 magic = float3(0.06711056, 0.00583715, 52.9829189);
	return frac(magic.z * frac(dot(uv, magic.xy)));
}

half Dither17(float2 Pos, float FrameIndexMod4)
{
    // 3 scalar float ALU (1 mul, 2 mad, 1 frac)
    return frac(dot(float3(Pos.xy, FrameIndexMod4), uint3(2, 7, 23) / 17.0f));
}

half max3 (half3 x)
{
	return max(x.x, max(x.y, x.z));
}

// "R2" dithering

// Triangle Wave
float T(float z) {
    return z >= 0.5 ? 2.-2.*z : 2.*z;
}

// R dither mask
float getR2(float2 pixel) {
    const float phi2 = pow((9. + sqrt(69.)) / 18., 1./3.) + pow((9. - sqrt(69.)) / 18., 1./3.);
    const float C1 = 1. - 1. / phi2;
    const float C2 = 1. - 1. / (phi2 * phi2);
    return frac(C1 * float(pixel.x) + C2 * float(pixel.y));
}

float2 getR2_2(float2 pixel) {
    const float phi2 = pow((9. + sqrt(69.)) / 18., 1./3.) + pow((9. - sqrt(69.)) / 18., 1./3.);
    const float C1 = 1. - 1. / phi2;
    const float C2 = 1. - 1. / (phi2 * phi2);
    return float2(frac(C1 * float(pixel.x)), frac(C2 * float(pixel.y)));
}

float4 getR2_RGBA(float2 pixel) {
    float h1 = getR2(pixel);
    float h2 = getR2(pixel+53);
    float h3 = getR2(pixel+49);
    float h4 = getR2(pixel+77);
    return float4(h1, h2, h3, h4);
}

float hashR2_2D( float2 fragCoord ) {
    return frac( 1.0e4 * sin( 17.0*fragCoord.x + 0.1*fragCoord.y ) *
    ( 0.1 + abs( sin( 13.0*fragCoord.y + fragCoord.x )))
    );
}

float hashR2_3D( float3 fragCoord ) {
    return hashR2_2D( float2( hashR2_2D( fragCoord.xy ), fragCoord.z ) );
}

float3 r3_modified(float idx, float3 seed)
{
    return frac(seed + float(idx) * float3(0.180827486604, 0.328956393296, 0.450299522098));
}

float r2Dither(float gray, float2 pos, float steps) {
	// pos is screen pixel position in 0-res range
    // Calculated noised gray value
    float noised = (2./steps) * T(getR2(float2(pos.xy))) + gray - (1./steps);
    // Clamp to the number of gray levels we want
    return floor(steps * noised) / (steps-1.);
}

// "R2" dithering -- end

// Bicubic weights
float4 cubic_weights(float v)
{
    float4 n = float4(1.0, 2.0, 3.0, 4.0) - v;
    float4 s = n * n * n;
    float4 o;
    o.x = s.x;
    o.y = s.y - 4.0 * s.x;
    o.z = s.z - 4.0 * s.y + 6.0 * s.x;
    o.w = 6.0 - o.x - o.y - o.z;
    return o;
}

uint getMSAASampleCount()
{
    // Get the number of MSAA samples present
    // On Vulkan, this fails due to not supporting GetRenderTargetSampleCount()?
    #if (SHADER_TARGET > 40) && !defined(UNITY_PASS_SHADOWCASTER) && defined(SHADER_API_D3D11)
    uint samplecount = GetRenderTargetSampleCount();
    #else
    uint samplecount = 1;
    #endif
    return samplecount;
}

#define ALPHA_SHOULD_DITHER_CLIP (defined(_ALPHATEST_ON) || defined(UNITY_PASS_SHADOWCASTER))

inline void applyAlphaSharpen(inout float alpha, float cutoff)
{
    // Use an epsilon above the normal float epsilon.
    alpha = ((alpha - cutoff) / max(fwidth(alpha), 1e-3) + 0.5);
}

inline void applyAlphaCutoff(inout float alpha, float cutoff)
{
    //alpha = (alpha - (cutoff-FLT_EPS)) / (1.0 - cutoff);
    float epsilon = max(abs(fwidth(alpha)), 1e-3);
    //alpha = smoothstep(cutoff - epsilon, cutoff + epsilon, alpha);
    float t = smoothstep(0.0, cutoff, alpha);
    alpha = lerp(0.0, alpha, t);
}

inline void applyAlphaClip(inout float alpha, float cutoff, float2 pos, bool sharpen, bool forceDither)
{
    // If this material isn't transparent, do nothing.
    #if !defined(USING_TRANSPARENCY)
        alpha = 1.0;
        return;
    #endif

    #if defined(USING_ALPHA_BLENDING)
    static bool isBlending = true;
    #else
    static bool isBlending = false;
    #endif

    half samplecount = getMSAASampleCount();

    float modAlpha = alpha;

    // Apply dithered alpha.
    if (sharpen)
    {
        applyAlphaSharpen(modAlpha, cutoff);
    }
    else
    {
        applyAlphaCutoff(modAlpha, cutoff);

        // The width of the dither changes how obvious it is,
        // so it might be useful as a user-adjustable value.
        // However, the visible width of the dither changes
        // based on the brightness of the scene/material..

        if (!isBlending || forceDither)
        {
            // Previously, this was passed through the T function to remap it
            // into a triangular distribution, but in practise this seems to
            // produce worse results.
            pos += _SinTime.x%4;
            float mask = (getR2(pos));
            modAlpha = modAlpha + mask / samplecount;
            modAlpha = floor(modAlpha * samplecount) / samplecount;
        }
    }

    // If 0, remove now.
    clip (modAlpha > FLT_EPS? modAlpha : -1);

    alpha = saturate(modAlpha);
}

inline half3 PreMultiplyAlpha_local (half3 diffColor, half alpha, half oneMinusReflectivity, out half outModifiedAlpha)
{
    #if defined(_ALPHAPREMULTIPLY_ON)
        // NOTE: shader relies on pre-multiply alpha-blend (_SrcBlend = One, _DstBlend = OneMinusSrcAlpha)

        // Transparency 'removes' from Diffuse component
        diffColor *= alpha;

        // Reflectivity 'removes' from the rest of components, including Transparency
        // outAlpha = 1-(1-alpha)*(1-reflectivity) = 1-(oneMinusReflectivity - alpha*oneMinusReflectivity) =
        //          = 1-oneMinusReflectivity + alpha*oneMinusReflectivity
        outModifiedAlpha = 1-oneMinusReflectivity + alpha*oneMinusReflectivity;
    #else
        outModifiedAlpha = alpha;
    #endif
    return diffColor;
}

half LerpOneTo_local(half b, half t)
{
    half oneMinusT = 1 - t;
    return oneMinusT + b * t;
}
#define LerpOneTo LerpOneTo_local

half3 LerpWhiteTo_local(half3 b, half t)
{
    half oneMinusT = 1 - t;
    return half3(oneMinusT, oneMinusT, oneMinusT) + b * t;
}

half SpecularStrength_local(half3 specular)
{
    #if (SHADER_TARGET < 30)
        // SM2.0: instruction count limitation
        // SM2.0: simplified SpecularStrength
        return specular.r; // Red channel - because most metals are either monocrhome or with redish/yellowish tint
    #else
        return max (max (specular.r, specular.g), specular.b);
    #endif
}

inline half OneMinusReflectivityFromMetallic_local(half metallic)
{
    // We'll need oneMinusReflectivity, so
    //   1-reflectivity = 1-lerp(dielectricSpec, 1, metallic) = lerp(1-dielectricSpec, 0, metallic)
    // store (1-dielectricSpec) in unity_ColorSpaceDielectricSpec.a, then
    //   1-reflectivity = lerp(alpha, 0, metallic) = alpha + metallic*(0 - alpha) =
    //                  = alpha - metallic * alpha
    half oneMinusDielectricSpec = unity_ColorSpaceDielectricSpec.a;
    return oneMinusDielectricSpec - metallic * oneMinusDielectricSpec;
}

half OneMinusReflectivityFromSpecular_local(half3 specularColor)
{
    return 1.0 - max(max(specularColor.r, specularColor.g), specularColor.b);
}

inline float3 BlendNormalsPD(float3 n1, float3 n2) {
	return normalize(float3(n1.xy*n2.z + n2.xy*n1.z, n1.z*n2.z));
}

float2 invlerp(float2 A, float2 B, float2 T){
    return (T - A)/(B - A);
}

// Stylish lighting helpers

float smooth_floor(float x, float c) {
    float a = frac(x);
    float b = floor(x);
    return ((pow(a,c)-pow(1.-a,c))/2.)+b;
}

float smooth_ceil(float x, float c) {
    float a = frac(x);
    float b = ceil(x);
    return ((pow(a,c)-pow(1.-a,c))/2.)+b;
}

float lerpstep( float a, float b, float t)
{
    return saturate( ( t - a ) / ( b - a ) );
}

float smootherstep(float a, float b, float t)
{
    t = saturate( ( t - a ) / ( b - a ) );
    return t * t * t * (t * (t * 6. - 15.) + 10.);
}

float sharpenLighting (float inLight, float softness)
{
    float2 lightStep = 0.5 + float2(-1, 1) * fwidth(inLight);
    lightStep = lerp(float2(0.0, 1.0), lightStep, 1-softness);
    inLight = smoothstep(lightStep.x, lightStep.y, inLight);
    return inLight;
}

float remapCubic(float x)
{
    return x = x * x * x * (x * (6 * x - 15) + 10);
}

// By default, use smootherstep because it has the best visual appearance.
// But some functions might work better with lerpstep.
float simpleSharpen (float x, float width, float mid, const float smoothnessMode = 2)
{
    float2 dx = float2(ddx(x), ddy(x));
    float rf = (dot(dx, dx)*2);
    width = max(width, rf);

    UNITY_FLATTEN
    switch (smoothnessMode)
    {
        case 0: x = lerpstep(mid-width, mid, x); break;
        case 1: x = smoothstep(mid-width, mid, x); break;
        case 2: x = smootherstep(mid-width, mid, x); break;
    }

    return x;
}

// Returns pixel sharpened to nearest pixel boundary.
// texelSize is Unity _Texture_TexelSize; zw is w/h, xy is 1/wh
float2 sharpSample( float4 texelSize , float2 coord )
{
    #if defined(SHADER_STAGE_FRAGMENT)
    // Vertex shader errors out on fwidth
    float2 boxSize = clamp(fwidth(coord) * texelSize.zw, 1e-5, 1);
    coord = coord * texelSize.zw - 0.5 * boxSize;
    float2 txOffset = smoothstep(1 - boxSize, 1, frac(coord));
    return(floor(coord) + 0.5 + txOffset) * texelSize.xy;
    #endif
    return coord;
}

float simpleRimHelper(float power, float NdotV)
{
	float absPower = abs(power);
	if (absPower > 0.0001)
	{
		// d.NdotV is not guaranteed to be positive, so clamp it here.
		float rimMask = saturate(pow(max(abs(NdotV), float(FLT_EPS)), absPower));
		return power < 0.0 ? 1.0 - rimMask : rimMask;
	}
	return 1.0;
}

// where x is depth and y is the modulator
float depthBlend(float x, float y)
{
	return (x+y) - (x*y);
}

// Colour transform helper functions
// Source: https://beesbuzz.biz/code/16-hsv-color-transforms

float3 TransformHSV(float3 col, float h, float s, float v)
{
    float vsu,vsw;
    sincos(h*UNITY_PI/180, vsw, vsu);
    vsu *= v*s;
    vsw *= v*s;
    float3 ret;
    ret.r = (.299*v + .701*vsu + .168*vsw)*col.r
        +   (.587*v - .587*vsu + .330*vsw)*col.g
        +   (.114*v - .114*vsu - .497*vsw)*col.b;
    ret.g = (.299*v - .299*vsu - .328*vsw)*col.r
        +   (.587*v + .413*vsu + .035*vsw)*col.g
        +   (.114*v - .114*vsu + .292*vsw)*col.b;
    ret.b = (.299*v - .300*vsu + 1.25*vsw)*col.r
        +   (.587*v - .588*vsu - 1.05*vsw)*col.g
        +   (.114*v + .886*vsu - .203*vsw)*col.b;
    return ret;
}

float3 gtaoMultiBounce(float visibility, const float3 albedo) {
    // Jimenez et al. 2016, "Practical Realtime Strategies for Accurate Indirect Occlusion"
    float3 a =  2.0404 * albedo - 0.3324;
    float3 b = -4.7951 * albedo + 0.6417;
    float3 c =  2.7552 * albedo + 0.6903;

    return max((visibility), ((visibility * a + b) * visibility + c) * visibility);
}

inline float4 ApplyNearVertexSquishing(float4 posCS)
{
    #if SCSS_NEAR_SQUISH
    if (unity_OrthoParams.w == 1.0) return posCS;
    // Compress meshes when they're close to the camera.
    // https://qiita.com/lilxyzw/items/3684d8f252ab1894773a#
    #if defined(UNITY_REVERSED_Z)
    // DirectX
        if(posCS.w < _ProjectionParams.y * 1.01 && posCS.w > 0) posCS.z = posCS.z * 0.0001 + posCS.w * 0.999;
    #else
    // OpenGL
        if(posCS.w < _ProjectionParams.y * 1.01 && posCS.w > 0) posCS.z = posCS.z * 0.0001 - posCS.w * 0.999;
    #endif
    #endif

    return posCS;
}

// MToon's implementation
inline half3 getObjectToViewNormal(const half3 normalOS)
{
    return normalize(mul((half3x3)UNITY_MATRIX_IT_MV, normalOS));
}

// Source: https://qiita.com/Santarh/items/428d2e0f33852e6f37b5
static float getScreenAspectRatio()
{
    // Take the position of the top-right vertice of the near plane in projection space,
    // and convert it back to view space.

    // Upper right corner, so (x, y) = (1, 1)
    // Since we want the near plane, z is dependant on API (0: DirectX, -1: OpenGL)
    // And w is the near clip plane itself.
    float4 projectionSpaceUpperRight = float4(1, 1, UNITY_NEAR_CLIP_VALUE, _ProjectionParams.y);

    // Apply the inverse projection matrix...
    float4 viewSpaceUpperRight = mul(unity_CameraInvProjection, projectionSpaceUpperRight);

    // ...and the aspect ratio is width / height.
    return viewSpaceUpperRight.x / viewSpaceUpperRight.y;
}

float4 SampleTexture2DBiplanar( sampler2D sam, float3 p, float3 n, float k )
{
    // grab coord derivatives for texturing
    float3 dpdx = ddx(p);
    float3 dpdy = ddy(p);
    n = abs(n);

    // determine major axis (in x; yz are following axis)
    int3 ma =  (n.x>n.y && n.x>n.z) ? int3(0,1,2) :
               (n.y>n.z)            ? int3(1,2,0) :
                                      int3(2,0,1) ;
    // determine minor axis (in x; yz are following axis)
    int3 mi =  (n.x<n.y && n.x<n.z) ? int3(0,1,2) :
               (n.y<n.z)            ? int3(1,2,0) :
                                      int3(2,0,1) ;
    // determine median axis (in x;  yz are following axis)
    int3 me = clamp(3 - mi - ma, 0, 2);

    // project+fetch
    float4 x = tex2Dgrad( sam, float2(   p[ma.y],   p[ma.z]),
                               float2(dpdx[ma.y],dpdx[ma.z]),
                               float2(dpdy[ma.y],dpdy[ma.z]) );
    float4 y = tex2Dgrad( sam, float2(   p[me.y],   p[me.z]),
                               float2(dpdx[me.y],dpdx[me.z]),
                               float2(dpdy[me.y],dpdy[me.z]) );

    // blend factors
    float2 w = float2(n[ma.x],n[me.x]);
    // make local support
    w = clamp( (w-0.5773)/(1.0-0.5773), 0.0, 1.0 );
    // shape transition
    w = pow( w, k/8.0 );
    // blend and return
    return (x*w.x + y*w.y) / (w.x + w.y);
}

void applyUnityFog(inout half4 col, half depth)
{
    half fogFactor = 1.0;
    int fogType = round(depth);
    depth = frac(depth) * (_ProjectionParams.z + 32);

    if (fogType == 1) // Is Linear fog active?
    {
        fogFactor = depth * unity_FogParams.z + unity_FogParams.w;
    }
    if (fogType == 0) // Is Exp fog active?
    {
        half exponent = unity_FogParams.y * depth;
        fogFactor = exp2(-exponent);
    }
    if (fogType == -1) // Is Exp2 fog active?
    {
        half exponent_val = unity_FogParams.x * depth;
        fogFactor = exp2(-exponent_val * exponent_val);
    }

    half3 appliedFogColor = unity_FogColor.rgb;

    #if defined(UNITY_PASS_FORWARDADD)
        appliedFogColor = fixed3(0,0,0);
    #endif

    col.rgb = lerp(appliedFogColor, col.rgb, saturate(fogFactor));
}

//-----------------------------------------------------------------------------
// Helper functions for roughness
//-----------------------------------------------------------------------------

#define MIN_N_DOT_V 1e-4

half clampNoV(half NoV) {
    // Neubelt and Pettineo 2013, "Crafting a Next-gen Material Pipeline for The Order: 1886"
    return max(NoV, MIN_N_DOT_V);
}

//-----------------------------------------------------------------------------
// Helper functions for matcaps
//-----------------------------------------------------------------------------

half2 getMatcapUVs(half3 normal, half3 viewDir)
{
    // Based on Masataka SUMI's implementation
    half3 worldUp = half3(0, 1, 0);
    half3 worldViewUp = normalize(worldUp - viewDir * dot(viewDir, worldUp));
    half3 worldViewRight = normalize(cross(viewDir, worldViewUp));
    return half2(dot(worldViewRight, normal), dot(worldViewUp, normal)) * 0.5 + 0.5;
}

half2 getMatcapUVsOriented(half3 normal, half3 viewDir, half3 upDir)
{
    // Based on Masataka SUMI's implementation
    half3 worldViewUp = normalize(upDir - viewDir * dot(viewDir, upDir));
    half3 worldViewRight = normalize(cross(viewDir, worldViewUp));
    return half2(dot(worldViewRight, normal), dot(worldViewUp, normal)) * 0.5 + 0.5;
}

// Used for matcaps
half3 applyBlendMode(int blendOp, half3 a, half3 b, half t)
{
    switch (blendOp)
    {
        default:
        case 0: return a + b * t;
        case 1: return a * LerpWhiteTo_local(b, t);
        case 2: return a + b * a * t;
    }
}

half3 applyMatcapTint(half4 matcap, half4 tint)
{
    // An adjustment to make matcap colour settings more useful.
    // Tint alpha controls whether matcaps are multiplied or "screen" blended.
    return lerp(1 - ((1 - matcap.rgb) * (1 - tint.rgb)),
                matcap.rgb * tint.rgb,
                tint.a);
}

SamplerState sampler_MatcapTrilinearClampSampler;
half3 applyMatcap(Texture2D src, half2 matcapUV, half3 dst, half4 tint, int blendMode, half blendStrength)
{
	// Skip if intensity is zero.
	if (blendStrength < 1.0/255.0) return dst;

    half4 matcap = src.Sample(sampler_MatcapTrilinearClampSampler, matcapUV);
    return applyBlendMode(blendMode, dst, applyMatcapTint(matcap, tint), blendStrength * matcap.a);
}

//-----------------------------------------------------------------------------
// These functions rely on data or functions not available in the shadow pass
//-----------------------------------------------------------------------------

half IsotropicNDFFiltering(half3 normal, half roughness2) {
    // Tokuyoshi and Kaplanyan 2021, "Stable Geometric Specular Antialiasing with
    // Projected-Space NDF Filtering"
    half SIGMA2 = 0.15915494;
    half KAPPA = 0.18;
    half3 dndu = ddx(normal);
    half3 dndv = ddy(normal);
    half kernelRoughness2 = 2.0 * SIGMA2 * (dot(dndu, dndu) + dot(dndv, dndv));
    half clampedKernelRoughness2 = min(kernelRoughness2, KAPPA);
    half filteredRoughness2 = saturate(roughness2 + clampedKernelRoughness2);
    return filteredRoughness2;
}

//------------------------------------------------------------------------------
// Screen-space Contact Shadows
// Based on Filament - https://github.com/google/filament
//------------------------------------------------------------------------------

float2 uvToRenderTargetUV(float2 uv) {
    #if UNITY_UV_STARTS_AT_TOP
    return float2(uv.x, 1.0 - uv.y);
    #else
    return uv;
    #endif
}

// NDC depth = dot(gradient, NDC.xy) + A + B / eyeDepth (perspective),
// or a linear function of eye depth (orthographic). Includes oblique projections.
float getDepthProjectionScale(float4x4 p, bool ortho) {
    float scale = ortho ? p._m22 : p._m23;
    if (any(float2(p._m20, p._m21) != 0.0)) {
        float2 gradient = float2(p._m20 * p._m11 - p._m21 * p._m10,
                                 p._m21 * p._m00 - p._m20 * p._m01) /
                          (p._m00 * p._m11 - p._m01 * p._m10);
        scale -= dot(gradient, ortho ? float2(p._m02, p._m12) : float2(p._m03, p._m13));
    }
    return abs(scale);
}

// For the same screen position, the view-depth gap is dz / this factor.
float viewDepthGapDenominator(float dz, float invW, float scale, bool ortho) {
    return ortho ? scale : invW * (scale * invW + dz);
}

// Convert Unity's sampled device depth to the GPU projection's NDC convention.
float sampleCameraDepthNDC(float2 uv) {
    #if defined(SCSS_IS_URP)
        float depth = SampleSceneDepth(uv);
    #else
        float depth = sampleRawCameraDepth(TransformStereoScreenSpaceTex(uv, 1.0));
    #endif
    #if defined(UNITY_REVERSED_Z)
        return depth;
    #else
        return lerp(UNITY_NEAR_CLIP_VALUE, 1.0, depth);
    #endif
}

// Positive when the sampled surface is closer to the camera than the ray.
bool sampleScreenSpaceDepthGap(float3 uvPosition, out float dz) {
    dz = 0.0;
    #if defined(UNITY_REVERSED_Z)
        if (uvPosition.z < 0.0 || uvPosition.z > 1.0) return false;
        dz = sampleCameraDepthNDC(uvPosition.xy) - uvPosition.z;
    #else
        if (uvPosition.z < UNITY_NEAR_CLIP_VALUE || uvPosition.z > 1.0) return false;
        dz = uvPosition.z - sampleCameraDepthNDC(uvPosition.xy);
    #endif
    return true;
}

float clipNearPlaneDistance(float4 clip) {
    #if defined(UNITY_REVERSED_Z)
    return clip.w - clip.z;
    #else
    return clip.z - UNITY_NEAR_CLIP_VALUE * clip.w;
    #endif
}

// Fraction of a screen-space segment inside the eye viewport.
float clipScreenRayToViewport(float2 origin, float2 delta) {
    float2 edge = lerp(origin, 1.0 - origin, step(0.0, delta));
    float2 t = edge / max(abs(delta), 1e-6);
    return min(1.0, min(t.x, t.y));
}

float screenEdgeFade(float2 uv) {
    float2 fade = max(12.0 * abs(uv - 0.5) - 5.0, 0.0);
    return saturate(1.0 - dot(fade, fade));
}

struct ScreenSpaceRay {
    float3 uvRayStart;
    float3 uvRay;
    float2 invW;
    float lengthFraction;
    float viewportFraction;
};

bool initScreenSpaceRay(out ScreenSpaceRay ray, float3 wsRayStart, float3 wsRayDirection, float wsRayLength) {
    ray = (ScreenSpaceRay)0;
    float4 csRayStart = mul(UNITY_MATRIX_VP, float4(wsRayStart, 1.0));
    float4 csRay = mul(UNITY_MATRIX_VP, float4(wsRayDirection * wsRayLength, 0.0));
    float4 csRayEnd = csRayStart + csRay;

    // Clip the world-space ray before performing the perspective divide.
    float nearStart = clipNearPlaneDistance(csRayStart);
    float nearEnd = clipNearPlaneDistance(csRayEnd);
    if (csRayStart.w <= 1e-5 || nearStart <= 0.0) return false;

    ray.lengthFraction = 1.0;
    if (nearEnd < 0.0)
        ray.lengthFraction = nearStart / (nearStart - nearEnd);
    if (csRayEnd.w <= 1e-5)
        ray.lengthFraction = min(ray.lengthFraction, (csRayStart.w - 1e-5) / -csRay.w);
    csRayEnd = csRayStart + csRay * ray.lengthFraction;
    if (csRayEnd.w <= 0.0) return false;

    // Convert to texture coordinates, keeping reciprocal W for ray distances.
    ray.invW = float2(rcp(csRayStart.w), rcp(csRayEnd.w));
    ray.uvRayStart = csRayStart.xyz * ray.invW.x;
    float3 uvRayEnd = csRayEnd.xyz * ray.invW.y;
    ray.uvRayStart.xy = uvToRenderTargetUV(ray.uvRayStart.xy * 0.5 + 0.5);
    uvRayEnd.xy = uvToRenderTargetUV(uvRayEnd.xy * 0.5 + 0.5);
    if (any(ray.uvRayStart.xy <= 0.0) || any(ray.uvRayStart.xy >= 1.0)) return false;

    ray.uvRay = uvRayEnd - ray.uvRayStart;
    ray.viewportFraction = clipScreenRayToViewport(ray.uvRayStart.xy, ray.uvRay.xy);
    return true;
}

// Evaluate the two confidence ramps with a single division in device depth.
float contactShadowConfidence(float dz, float denominator, float thickness, float bias, float radius) {
    float lower = max(0.5 * bias, bias - radius);
    float rise = 2.0 * bias - lower;
    float fall = 0.25 * thickness + radius;
    float nearRamp = (dz - lower * denominator) * fall;
    float farRamp = ((thickness + radius) * denominator - dz) * rise;
    return saturate(min(nearRamp, farRamp) / (denominator * rise * fall));
}

float screenSpaceContactShadow(float3 lightDirection, float3 shadingPosition,
    float maxDistance, uint maxSteps, float softness) {
    if (maxDistance <= 0.0 || maxSteps == 0) return 0.0;
    ScreenSpaceRay rayData;
    if (!initScreenSpaceRay(rayData, shadingPosition, lightDirection, maxDistance)) return 0.0;

    // Short screen-space rays need fewer depth samples.
    float2 pixelRay = abs(rayData.uvRay.xy) * _ScreenParams.xy * rayData.viewportFraction;
    float pixelSpan = max(pixelRay.x, pixelRay.y);
    uint steps = (uint)min(float(maxSteps), max(1.0, ceil(pixelSpan)));
    float dt = rcp(float(steps));

    // Dither undersampled rays to break up regular sampling artifacts.
    float noise = interleaved_gradient(floor(rayData.uvRayStart.xy * _ScreenParams.xy));
    float phase = 0.5 + (noise - 0.5) * 0.5 * saturate(pixelSpan * dt - 1.0);

    // Remap to 0-16 degree span.
    float thickness = clamp(maxDistance * 0.18, 0.002, 0.015);
    float bias = max(0.0005, thickness * 0.05);
    float penumbraScale = 0.0;
    if (softness > 0.0) {
        float lightZ = mul((float3x3)UNITY_MATRIX_V, lightDirection).z;
        penumbraScale = maxDistance * (0.2867454 * saturate(softness)) * sqrt(saturate(1.0 - lightZ * lightZ));
    }
    float maxGap = thickness + min(penumbraScale, 0.5 * thickness);
    bool ortho = unity_OrthoParams.w > 0.5;
    float depthScale = getDepthProjectionScale(UNITY_MATRIX_P, ortho);

    // Cast the ray towards the light, with more samples near the receiver.
    float occlusion = 0.0;
    [loop]
    for (uint i = 0; i < steps; ++i) {
        float u = (float(i) + phase) * dt;
        float t = rayData.viewportFraction * u * (0.45 + 0.55 * u);
        float3 uvRayPosition = rayData.uvRayStart + rayData.uvRay * t;
        float dz;
        if (!sampleScreenSpaceDepthGap(uvRayPosition, dz)) break;
        if (dz <= 0.0) continue;

        // Reject depths outside the shadow thickness and maximum penumbra.
        float invW = lerp(rayData.invW.x, rayData.invW.y, t);
        float denominator = viewDepthGapDenominator(dz, invW, depthScale, ortho);
        if (dz > maxGap * denominator || denominator <= 0.0) continue;

        // Use world-space distance for the penumbra and shadow falloff.
        float distanceFraction = rayData.lengthFraction * t * rayData.invW.y / invW;
        float radius = min(penumbraScale * distanceFraction, 0.5 * thickness);
        float confidence = contactShadowConfidence(dz, denominator, thickness, bias, radius);
        float fade = saturate(2.0 * (1.0 - distanceFraction));
        occlusion = max(occlusion, confidence * fade * screenEdgeFade(uvRayPosition.xy));
        if (occlusion >= fade) break;
    }
    return occlusion;
}

// RCP SQRT
// Source: https://github.com/michaldrobot/ShaderFastLibs/blob/master/ShaderFastMathLib.h

#define IEEE_INT_RCP_SQRT_CONST_NR0         0x5f3759df
#define IEEE_INT_RCP_SQRT_CONST_NR1         0x5F375A86
#define IEEE_INT_RCP_SQRT_CONST_NR2         0x5F375A86

// Approximate guess using integer float arithmetics based on IEEE floating point standard
float rcpSqrtIEEEIntApproximation(float inX, const int inRcpSqrtConst)
{
	int x = asint(inX);
	x = inRcpSqrtConst - (x >> 1);
	return asfloat(x);
}

float rcpSqrtNewtonRaphson(float inXHalf, float inRcpX)
{
	return inRcpX * (-inXHalf * (inRcpX * inRcpX) + 1.5f);
}

//
// Using 0 Newton Raphson iterations
// Relative error : ~3.4% over full
// Precise format : ~small float
// 2 ALU
//
float fastRcpSqrtNR0(float inX)
{
	float  xRcpSqrt = rcpSqrtIEEEIntApproximation(inX, IEEE_INT_RCP_SQRT_CONST_NR0);
	return xRcpSqrt;
}

//
// Using 1 Newton Raphson iterations
// Relative error : ~0.2% over full
// Precise format : ~half float
// 6 ALU
//
float fastRcpSqrtNR1(float inX)
{
	float  xhalf = 0.5f * inX;
	float  xRcpSqrt = rcpSqrtIEEEIntApproximation(inX, IEEE_INT_RCP_SQRT_CONST_NR1);
	xRcpSqrt = rcpSqrtNewtonRaphson(xhalf, xRcpSqrt);
	return xRcpSqrt;
}

//
// Using 2 Newton Raphson iterations
// Relative error : ~4.6e-004%  over full
// Precise format : ~full float
// 9 ALU
//
float fastRcpSqrtNR2(float inX)
{
	float  xhalf = 0.5f * inX;
	float  xRcpSqrt = rcpSqrtIEEEIntApproximation(inX, IEEE_INT_RCP_SQRT_CONST_NR2);
	xRcpSqrt = rcpSqrtNewtonRaphson(xhalf, xRcpSqrt);
	xRcpSqrt = rcpSqrtNewtonRaphson(xhalf, xRcpSqrt);
	return xRcpSqrt;
}

// Computes x^5 using only multiply operations.
half pow5(half x) {
    half x2 = x * x;
    return x2 * x2 * x;
}

// Isotropic thin-layer asperity scattering approximation.
// https://blog.selfshadow.com/publications/s2020-shading-course/patry/slides/
float AsperityScattering(float NoL, float NoV)
{
    float inv = rcp(max(NoL + NoV, 1e-5));
    float x = NoL * NoV * inv;
    return NoL * inv * (1.0 - 1.47936 * x * x);
}

// BRDF based on implementation in Filament.
// https://github.com/google/filament

#ifdef TARGET_HALF
#define PREVENT_DIV0(n, d, magic)   ((n) / max(d, magic))
#else
#define PREVENT_DIV0(n, d, magic)   ((n) / (d))
#endif

half D_GGX(half roughness, half NoH, half3 NxH) {
    // Walter et al. 2007, "Microfacet Models for Refraction through Rough Surfaces"

    // In mediump, there are two problems computing 1.0 - NoH^2
    // 1) 1.0 - NoH^2 suffers floating point cancellation when NoH^2 is close to 1 (highlights)
    // 2) NoH doesn't have enough precision around 1.0
    // Both problem can be fixed by computing 1-NoH^2 in highp and providing NoH in highp as well

    // However, we can do better using Lagrange's identity:
    //      ||a x b||^2 = ||a||^2 ||b||^2 - (a . b)^2
    // since N and H are unit vectors: ||N x H||^2 = 1.0 - NoH^2
    // This computes 1.0 - NoH^2 directly (which is close to zero in the highlights and has
    // enough precision).
    // Overall this yields better performance, keeping all computations in mediump
#if defined(TARGET_MOBILE)
    half oneMinusNoHSquared = dot(NxH, NxH);
#else
    half oneMinusNoHSquared = 1.0 - NoH * NoH;
#endif

    half a = NoH * roughness;
    half k = min(roughness / (oneMinusNoHSquared + a * a), 453.5); // 453.5 prevents fp16 overflow
    half d = k * (k * (1.0 / UNITY_PI));
    return d;
}

half D_GGX_Anisotropic(half at, half ab, half ToH, half BoH, half NoH) {
    // Burley 2012, "Physically-Based Shading at Disney"

    // The values at and ab are perceptualRoughness^2, a2 is therefore perceptualRoughness^4
    // The dot product below computes perceptualRoughness^8. We cannot fit in fp16 without clamping
    // the roughness to too high values so we perform the dot product and the division in fp32
    half a2 = at * ab;
    float3 d = float3(ab * ToH, at * BoH, a2 * NoH);
    float d2 = dot(d, d);
    half b2 = a2 / d2;
    return a2 * b2 * b2 * (1.0 / UNITY_PI);
}

#if !defined(SCSS_IS_URP)
half D_Charlie(half roughness, half NoH) {
    // Estevez and Kulla 2017, "Production Friendly Microfacet Sheen BRDF"
    half invAlpha  = 1.0 / roughness;
    half cos2h = NoH * NoH;
    half sin2h = max(1.0 - cos2h, 0.0078125); // 2^(-14/2), so sin2h^2 > 0 in fp16
    return (2.0 + invAlpha) * pow(sin2h, invAlpha * 0.5) / (2.0 * UNITY_PI);
}
#endif

half V_SmithGGXCorrelated(half roughness, half NoV, half NoL) {
    // Heitz 2014, "Understanding the Masking-Shadowing Function in Microfacet-Based BRDFs"
    half a2 = roughness * roughness;
    // TODO: lambdaV can be pre-computed for all the lights, it should be moved out of this function
    half lambdaV = NoL * sqrt((NoV - a2 * NoV) * NoV + a2);
    half lambdaL = NoV * sqrt((NoL - a2 * NoL) * NoL + a2);
    // 0.0000077 = nextafter(0.5 / MEDIUMP_FLT_MAX, 1.0) in fp16, so we don't overflow
    half v = PREVENT_DIV0(0.5, lambdaV + lambdaL, 0.0000077);
    // a2=0 => v = 1 / 4*NoL*NoV   => min=1/4, max=+inf
    // a2=1 => v = 1 / 2*(NoL+NoV) => min=1/4, max=+inf
    return v;
}

half V_SmithGGXCorrelated_Fast(half roughness, half NoV, half NoL) {
    // Hammon 2017, "PBR Diffuse Lighting for GGX+Smith Microsurfaces"
    // 0.0000077 = nextafter(0.5 / MEDIUMP_FLT_MAX, 1.0) in fp16, so we don't overflow
    half v = PREVENT_DIV0(0.5, lerp(2.0 * NoL * NoV, NoL + NoV, roughness), 0.0000077);
    return v;
}

half V_SmithGGXCorrelated_Anisotropic(half at, half ab, half ToV, half BoV,
        half ToL, half BoL, half NoV, half NoL) {
    // Heitz 2014, "Understanding the Masking-Shadowing Function in Microfacet-Based BRDFs"
    // TODO: lambdaV can be pre-computed for all the lights, it should be moved out of this function
    half lambdaV = NoL * length(half3(at * ToV, ab * BoV, NoV));
    half lambdaL = NoV * length(half3(at * ToL, ab * BoL, NoL));
    // 0.0000077 = nextafter(0.5 / MEDIUMP_FLT_MAX, 1.0) in fp16, so we don't overflow
    half v = PREVENT_DIV0(0.5, lambdaV + lambdaL, 0.0000077);
    return v;
}

half V_Kelemen(half LoH) {
    // Kelemen 2001, "A Microfacet Based Coupled Specular-Matte BRDF Model with Importance Sampling"
    // 0.0000039 = nextafter(0.25 / MEDIUMP_FLT_MAX, 1.0) in fp16, so we don't overflow
    return PREVENT_DIV0(0.25, LoH * LoH, 0.0000039);
}

half V_Neubelt(half NoV, half NoL) {
    // Neubelt and Pettineo 2013, "Crafting a Next-gen Material Pipeline for The Order: 1886"
    // 0.00001532 = nextafter(1.0 / MEDIUMP_FLT_MAX, 1.0) in fp16, so we don't overflow
    return PREVENT_DIV0(1.0, 4.0 * (NoL + NoV - NoL * NoV), 0.00001532);
}

half3 F_Schlick(const half3 f0, half f90, half VoH) {
    // Schlick 1994, "An Inexpensive BRDF Model for Physically-Based Rendering"
    return f0 + (f90 - f0) * pow5(1.0 - VoH);
}

// Co-oriented Kajiya-Kay lobes, in sharp / medium / broad order.
float3 SilkExponents(float smoothness)
{
    return float3(40.0, 9.0, 2.0) * (exp2(3.0 * saturate(smoothness) - 1.0) / 1.5);
}

float2 SilkProjection(float3 T, float3 B, float3 direction, float anisotropy)
{
    float2 ToD_BoD = float2(dot(T, direction), dot(B, direction));
    return anisotropy < 0.0 ? ToD_BoD.yx : ToD_BoD;
}

float SilkAspect(float anisotropy)
{
    float a = saturate(abs(anisotropy));
    return (1.0 - a) / (1.0 + a);
}

float3 D_Silk(float2 ToH_BoH, float smoothness, float anisotropy)
{
    float2 h2 = ToH_BoH * ToH_BoH;
    float strand = saturate(1.0 - h2.y - SilkAspect(anisotropy) * h2.x);
    return pow(strand.xxx, SilkExponents(smoothness));
}

float3 DFG_Silk(float NoV, float2 ToV_BoV, float smoothness, float anisotropy)
{
    float2 v2 = ToV_BoV * ToV_BoV;
    float k = SilkAspect(anisotropy);
    float3 e = SilkExponents(smoothness);
    float variance = 0.206837 + 0.022697 * NoV;
    float3 u = 1.0 + e * (variance + 0.082777 * v2.x);
    float3 v = 1.0 + e * k * (variance + 0.082777 * v2.y);
    float3 offset = (v2.y / u + k * v2.x / v) * (0.724055 * (1.0 - 0.775595 * NoV));
    return rsqrt(u * v) * exp(-e * offset);
}

half3 SilkPalette(float3 weights, half3 color2, half3 color3)
{
    // Fixed peak gains from the layered-strand prototype.
    return 1.25 * (1.25 * weights.x + weights.y * color2 + weights.z * color3);
}

half3 SpecularPalette(half intensity, half3 color2, half3 color3)
{
    half2 band = saturate(intensity * 2.0 - half2(0.0, 1.0));
    return lerp(lerp(color3, color2, band.x), 1.0, band.y);
}

#if !defined(SCSS_IS_URP)
half3 F_Schlick(const half3 f0, half VoH) {
    half f = pow(1.0 - VoH, 5.0);
    return f + f0 * (1.0 - f);
}

half F_Schlick(half f0, half f90, half VoH) {
    return f0 + (f90 - f0) * pow5(1.0 - VoH);
}

// From "From mobile to high-end PC: Achieving high quality anime style rendering on Unity"
half3 ShiftTangent (half3 T, half3 N, half shift)
{
	half3 shiftedT = T + shift * N;
	return normalize(shiftedT);
}

half shapeCelHighlight(half spec, half steps, half softness)
{
    spec *= steps;

    float width = min(0.5, max(fwidth(spec), 1e-4));
    width = lerp(width, 0.5, softness);

    return (floor(spec) + smoothstep(
        0.5 - width,
        0.5 + width,
        frac(spec)
    )) / steps;
}

half3 CelStrandSpecular (half NoH, half ToH, half anisotropy, half smoothness, half steps, half softness, half3 color2, half3 color3)
{
    const half shift = 0.25h;
    const half secondaryStrength = 0.35h;

    half a = abs(anisotropy);
    half exponent = max(smoothness * 80.0h, 0.02h);

    half iso = 0.5h * NoH + 0.5h;
    iso *= iso;

    // Tilt the secondary strand towards the surface normal
    half ToH2 = (ToH + shift * NoH) * rsqrt(1.0h + shift * shift);

    half base1 = lerp(iso, saturate(1.0h - ToH * ToH), a);
    half base2 = lerp(iso, saturate(1.0h - ToH2 * ToH2), a);

    half spec1 = pow(base1, exponent * 0.5h);
    half spec2 = pow(base2, exponent * 0.25h);

    spec1 *= lerp(1.0h, smoothstep(-1.0h, 0.0h, ToH), a);
    spec2 *= lerp(1.0h, smoothstep(-1.0h, 0.0h, ToH2), a);

    half3 tint1 = SpecularPalette(spec1, color2, color3);
    half3 tint2 = SpecularPalette(spec2, color2, color3);

    spec1 = shapeCelHighlight(spec1, steps, softness);
    spec2 = shapeCelHighlight(spec2, steps, softness);

    return spec1 * tint1 + spec2 * secondaryStrength * a * tint2;
}

#endif

half StrandSpecular(half3 T, half3 H, half exponent, half strength)
{
	//half3 H = normalize(L+V);
	half dotTH = clamp(dot(T, H), -1.0h, 1.0h);
    half sinTH = sqrt(saturate(1.0h - dotTH * dotTH));
	half dirAtten = smoothstep(-1.0h, 0.0h, dotTH);
	return dirAtten * pow(sinTH, exponent) * strength;
}

#endif // SCSS_UTILS_INCLUDED
