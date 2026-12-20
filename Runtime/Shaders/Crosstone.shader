Shader "Silent's Cel Shading/Crosstone (Outline)"
{
	Properties
	{
		[Header(Main)]
		_MainTex("Main Texture", 2D) = "white" {}
		_Color("Tint", Color) = (1,1,1,1)
		_Cutoff("Alpha Cutoff", Range(0,1)) = 0.5
		[Enum(TransparencyMode)]_AlphaSharp("Transparency Mode", Float) = 0.0
		//[Space]
		[Toggle(_BACKFACE)]_UseBackfaceTexture("Enable Backface Texture", Float ) = 0.0
		_ColorBackface("Backface Tint", Color) = (1,1,1,1)
		_MainTexBackface("Backface Main Texture", 2D) = "white" {}
		//[Space]
		_ColorMask("Color Mask Map", 2D) = "white" {}
		_ClippingMask ("Alpha Transparency Map", 2D) = "white" {}
        _Tweak_Transparency ("Transparency Adjustment", Range(-1, 1)) = 0
		_BumpMap("Normal Map", 2D) = "bump" {}
		_BumpScale("Normal Map Scale", Float) = 1.0
		[Enum(VertexColorType)]_VertexColorType ("Vertex Colour Type", Float) = 2.0
		[Enum(VertexColorChannelType)]_VertexColorRType ("Vertex Red Type", Float) = 1.0
		[Enum(VertexColorChannelType)]_VertexColorGType ("Vertex Green Type", Float) = 4.0
		[Enum(VertexColorChannelType)]_VertexColorBType ("Vertex Blue Type", Float) = 3.0
		[Enum(VertexColorChannelType)]_VertexColorAType ("Vertex Alpha Type", Float) = 1.0
		//[Space]
		[Enum(TintApplyMode)]_ToggleHueControls("Show HSV Controls", Float) = 0.0
		_ShiftHue ("Hue Shift", Range(-180, 180)) = 0.0
		_ShiftSaturation ("Saturation Shift", Range(0, 6)) = 1.0
		_ShiftValue ("Value Shift", Range(0, 6)) = 1.0
		//[Space]
        _1st_ShadeMap ("1st_ShadeMap", 2D) = "white" {}
        _1st_ShadeColor ("1st_ShadeColor", Color) = (0,0,0,1)
        _2nd_ShadeMap ("2nd_ShadeMap", 2D) = "white" {}
        _2nd_ShadeColor ("2nd_ShadeColor", Color) = (0,0,0,1)
        _ShadingGradeMap ("ShadingGradeMap", 2D) = "white" {}
        _Tweak_ShadingGradeMapLevel ("ShadingGradeMap Adjustment", Range(-0.5, 0.5)) = 0
		//[Space]
        _1st_ShadeColor_Step ("1st_ShadeColor_Step", Range(0, 1)) = 0.5
        _1st_ShadeColor_Feather ("1st_ShadeColor_Feather", Range(0.001, 1)) = 0.01
        _2nd_ShadeColor_Step ("2nd_ShadeColor_Step", Range(0, 1)) = 0
        _2nd_ShadeColor_Feather ("2nd_ShadeColor_Feather", Range(0.001, 1)) = 0.01
		//[Space]
		[Enum(ToneSeparationType)]_CrosstoneToneSeparation ("Don't combine tone with albedo", Float) = 0
		[Enum(ToneSeparationType)]_Crosstone2ndSeparation ("Don't combine 1st with 2nd tone", Float) = 0
		//[Space]
        _ShadowBorderColor ("Shade Border Color", Color) = (0,0,0,1)
        _ShadowBorderRange ("Shade Border Range", Range(0, 1)) = 0
		//[Space]
		[Enum(SDFMode)]
		_SDFMode("SDF Mode", Float) = 0
		_SDFSmoothness("SDF Smoothness", Range(0, 1)) = 0.01
		[Enum(CardinalDir)]	_SDFFrontVector("SDF Front", Float) = 4
		[Enum(CardinalDir)]	_SDFRightVector("SDF Right", Float) = 1
		//[Space]
		[Enum(OutlineMode)] _OutlineMode("Outline Mode", Float) = 1.0
		_OutlineMask("Outline Map", 2D) = "white" {}
		_OutlineZPush("Outline Z Push", Float) = 0.0
		[Enum(OutlineCalculationMode)]_OutlineCalculationMode("Outline Calculation Mode", Float) = 0
		_outline_width("Outline Width", Float) = 0.1
		_OutlineNearDistance ("Outline Nearest Distance", Float) = 0.25
		_OutlineFarDistance ("Outline Farthest Distance", Float) = 10
		_outline_color("Outline Colour", Color) = (0.5,0.5,0.5,1)
		//[Space]
        _FurMode("Fur Mode", Float) = 0.0
        [IntRange]_FurLayerCount("Layer Count", Range(1, 32)) = 8
        _FurMask("Fur Mask", 2D) = "white" {}
		_FurNoise("Fur Shape Texture", 2D) = "white" {}
		_FurLength("Length", Float) = 1.0
		_FurRandomization("Randomization", Float) = 0.0
		[Gamma]_FurThickness("Thickness", Range(0.01, 2)) = 1.0
		_FurGravity("Gravity", Range(-0.99, 0.99)) = 1.0
		_FurAO("AO", Range(0.0, 1.0)) = 0.5
		//[Space]
		[Enum(AmbientFresnelType)]_UseFresnel ("Use Rim Light", Float) = 0.0
		_FresnelTint("Rim Light Tint", Color) = (1,1,1,1)
		_FresnelWidth ("Rim Light Strength", Range(0, 20)) = .5
		_FresnelStrength ("Rim Light Softness", Range(0.01, 0.9999)) = 0.5
		[ToggleUI]_UseFresnelLightMask("Mask Rim Light by Light Direction", Float) = 0.0
		_FresnelLightMask("Light Direction Mask Power", Range(1, 10)) = 1.0
		_FresnelTintInv("Inverse Rim Light Tint", Color) = (1,1,1,1)
		_FresnelWidthInv ("Inverse Rim Light Strength", Range(0, 20)) = .5
		_FresnelStrengthInv ("Inverse Rim Light Softness", Range(0.01, 0.9999)) = 0.5
		//[Space]
		[Enum(SpecularType)] _SpecularType ("Specular Type", Float) = 0.0
        _SpecColor("Specular", Color) = (1,1,1)
        _SpecColor2nd("_SpecColor2nd", Color) = (1,1,1,1)
		_SpecColor3rd("_SpecColor3rd", Color) = (1,1,1,1)
		_SpecGlossMap ("Specular Map", 2D) = "white" {}
		[ToggleUI]_UseMetallic ("Use as Metallic", Float) = 0.0
		[ToggleUI]_UseEnergyConservation ("Energy Conservation", Float) = 0.0
		[ToggleUI]_SpecularHighlights ("Specular Highlights", Float) = 1.0
		[ToggleUI]_GlossyReflections ("Glossy Reflections", Float) = 1.0
		_Smoothness ("Smoothness", Range(0, 1)) = 1
		_CelSpecularSoftness ("Softness", Range(1, 0)) = 0.02
		_CelSpecularSteps("Steps", Range(1, 4)) = 1
		_Anisotropy("Anisotropy", Range(-1,1)) = 0.8
		_SpecularGlintSize("Glint Size", Range(0, 1)) = 0.5
		_SpecularGlintDensity("Glint Density", Range(0, 1)) = 0.5
		_SpecIridescenceRamp ("Iridescence Ramp", 2D) = "white" {}
		//[Space]
		[Enum(MatcapType)]_UseMatcap ("Matcap Type", Float) = 0.0
		_MatcapMask("Matcap Mask", 2D) = "white" {}
		//[Space]
		_Matcap1("Matcap 1", 2D) = "black" {}
		_Matcap1Strength("Matcap 1 Strength", Range(0, 2)) = 1.0
		[Enum(MatcapBlendModes)]_Matcap1Blend("Matcap 1 Blend Mode", Float) = 0.0
		_Matcap1Tint("Matcap 1 Tint", Color) = (1, 1, 1, 1)
		//[Space]
		_Matcap2("Matcap 2", 2D) = "black" {}
		_Matcap2Strength("Matcap 2 Strength", Range(0, 2)) = 1.0
		[Enum(MatcapBlendModes)]_Matcap2Blend("Matcap 2 Blend Mode", Float) = 0.0
		_Matcap2Tint("Matcap 2 Tint", Color) = (1, 1, 1, 1)
		//[Space]
		_Matcap3("Matcap 3", 2D) = "black" {}
		_Matcap3Strength("Matcap 3 Strength", Range(0, 2)) = 1.0
		[Enum(MatcapBlendModes)]_Matcap3Blend("Matcap 3 Blend Mode", Float) = 0.0
		_Matcap3Tint("Matcap 3 Tint", Color) = (1, 1, 1, 1)
		//[Space]
		_Matcap4("Matcap 4", 2D) = "black" {}
		_Matcap4Strength("Matcap 4 Strength", Range(0, 2)) = 1.0
		[Enum(MatcapBlendModes)]_Matcap4Blend("Matcap 4 Blend Mode", Float) = 0.0
		_Matcap4Tint("Matcap 4 Tint", Color) = (1, 1, 1, 1)

		//[Space]
		//[Toggle(_EMISSION)]
		_EmissionMap("Emission Map", 2D) = "white" {}
		[Enum(Additive, 0, Mask, 1)]_EmissionMode("Emission Mode", Float) = 0.0
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_EmissionUVSec("Emission UV Source", Float) = 0
		[HDR]_EmissionColor("Emission Color", Color) = (0,0,0,1)
		//[Space]
		_DetailEmissionMap("Detail Emission Map", 2D) = "white" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_DetailEmissionUVSec("Detail Emission UV Source", Float) = 0
		[HDR]_EmissionDetailParams("Emission Detail Params", Vector) = (0,0,0,0)

		//[Space]
		//[Toggle(_EMISSION_2ND)]
		_EmissionMap2nd("2nd Emission Map", 2D) = "white" {}
		[Enum(Additive, 0, Mask, 1)]_EmissionMode2nd("2nd Emission Mode", Float) = 0.0
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_EmissionUVSec2nd("2nd Emission UV Source", Float) = 0
		[HDR]_EmissionColor2nd("2nd Emission Color", Color) = (0,0,0,1)
		//[Space]
		_DetailEmissionMap2nd("2nd Detail Emission Map", 2D) = "white" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_DetailEmissionUVSec2nd("2nd Detail Emission UV Source", Float) = 0
		[HDR]_EmissionDetailParams2nd("2nd Emission Detail Params", Vector) = (0,0,0,0)
		//[Space]
		_EmissionRimPower2nd("2nd Emission Rim Power", Float) = 0.0

		//[Space]
		[ToggleUI]_UseEmissiveLightSense ("Use Light-sensing Emission", Float) = 0.0
		_EmissiveLightSenseStart("Light Threshold Start", Range(0, 1)) = 1.0
		_EmissiveLightSenseEnd("Light Threshold End", Range(0, 1)) = 0.0
		_EmissionRimPower("Emission Rim Power", Float) = 0.0

		//[Space]
		[Toggle(_DETAIL_MULX2)]_UseDetailMaps("Enable Detail Maps", Float) = 0.0
		_DetailAlbedoMask ("Detail Mask", 2D) = "white" {}

        _DetailMap1 ("Detail Map 1", 2D) = "grey" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]
        _DetailMap1UV ("Detail Map 1 UV", Float) = 0.0
		[Enum(DetailMapType)]
        _DetailMap1Type ("Detail Map 1 Type", Float) = 0.0
		[Enum(DetailBlendMode)]
        _DetailMap1Blend ("Detail Map 1 Blend Mode", Float) = 0.0
        _DetailMap1Strength ("Detail Map 1 Power", Range(0, 1)) = 1.0

        _DetailMap2 ("Detail Map 2", 2D) = "grey" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]
        _DetailMap2UV ("Detail Map 2 UV", Float) = 0.0
		[Enum(DetailMapType)]
        _DetailMap2Type ("Detail Map 2 Type", Float) = 0.0
		[Enum(DetailBlendMode)]
        _DetailMap2Blend ("Detail Map 2 Blend Mode", Float) = 0.0
        _DetailMap2Strength ("Detail Map 2 Power", Range(0, 1)) = 1.0

        _DetailMap3 ("Detail Map 3", 2D) = "grey" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]
        _DetailMap3UV ("Detail Map 3 UV", Float) = 0.0
		[Enum(DetailMapType)]
        _DetailMap3Type ("Detail Map 3 Type", Float) = 0.0
		[Enum(DetailBlendMode)]
        _DetailMap3Blend ("Detail Map 3 Blend Mode", Float) = 0.0
        _DetailMap3Strength ("Detail Map 3 Power", Range(0, 1)) = 1.0

        _DetailMap4 ("Detail Map 4", 2D) = "grey" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]
        _DetailMap4UV ("Detail Map 4 UV", Float) = 0.0
		[Enum(DetailMapType)]
        _DetailMap4Type ("Detail Map 4 Type", Float) = 0.0
		[Enum(DetailBlendMode)]
        _DetailMap4Blend ("Detail Map 4 Blend Mode", Float) = 0.0
        _DetailMap4Strength ("Detail Map 4 Power", Range(0, 1)) = 1.0
		[Toggle(_HATCHING)] _UseHatching("Enable Hatching", Float) = 0.0
		_HatchingTex("Hatching Map", 2D) = "black" {}
		_HatchingScale("Hatching Scale", Float) = 1.0
		[IntRange]_HatchingMovementFPS("Hatching Movement FPS", Range(0, 30)) = 5.0
		_HatchingShadingAdd("Hatching Shading Add Level", Range(0, 1)) = 1.0
		_HatchingShadingMul("Hatching Shading Multiply Level",  Range(0, 1)) = 0.0
		_HatchingRimAdd("Hatching Rimlight Add Level",  Range(0, 1)) = 1.0
		_HatchingAlbedoMul("Hatching Albedo Mul Level",  Range(0, 1)) = 0.0

        [ToggleUI] _UseAlphaFresnel ("Enable Alpha Fresnel", Float) = 0
        _AlphaFresnelWidth ("Width", Range(0, 1)) = 1.0
        _AlphaFresnelSharpness ("Sharpness", Range(0, 1)) = 0.0
        _AlphaFresnelStrength ("Strength", Range(0, 1)) = 0.5
        _AlphaFresnelThreshold ("Threshold", Range(0, 1)) = 1.0
        [ToggleUI] _AlphaFresnelInvert ("Invert", Float) = 0

		[Toggle(_AUDIOLINK)]_UseEmissiveAudiolink("Enable Audiolink Emission", Float ) = 0.0
		_AudiolinkIntensity("Audiolink Emission Intensity", Float) = 1.0
		_AudiolinkMaskMap ("Audiolink Mask Map", 2D) = "white" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_AudiolinkMaskMapUVSec("Audiolink Mask UV Source", Float) = 0
		_AudiolinkSweepMap ("Audiolink Sweep Map", 2D) = "gray" {}
        [Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_AudiolinkSweepMapUVSec("Audiolink Sweep UV Source", Float) = 0
		[ToggleUI]_UseAudiolinkLightSense ("Use Light-sensing Audiolink", Float) = 0.0
		_AudiolinkLightSenseStart("Light Threshold Start", Range(0, 1)) = 1.0
		_AudiolinkLightSenseEnd("Light Threshold End", Range(0, 1)) = 0.0
		//[Space]
        _alColorR("Red Channel Tint", Color)   = (1, 0.333, 0, 0)
        _alColorG("Green Channel Tint", Color) = (0, 1, 0.333, 0)
        _alColorB("Blue Channel Tint", Color)  = (0.33, 0, 1, 0)
        _alColorA("Alpha Channel Tint", Color) = (0.333, 0.333, 0.333, 0)
        [IntRange]_alBandR("Red Channel Band", Range(0, 4)) = 1
        [IntRange]_alBandG("Green Channel Band", Range(0, 4)) = 2
        [IntRange]_alBandB("Blue Channel Band", Range(0, 4)) = 3
        [IntRange]_alBandA("Alpha Channel Band", Range(0, 4)) = 0
        [Enum(Pulse, 0, VU, 1)]_alModeR("AudioLink Mode", Float) = 0
        [Enum(Pulse, 0, VU, 1)]_alModeG("AudioLink Mode", Float) = 0
        [Enum(Pulse, 0, VU, 1)]_alModeB("AudioLink Mode", Float) = 0
        [Enum(Pulse, 0, VU, 1)]_alModeA("AudioLink Mode", Float) = 0
        [Gamma]_alTimeRangeR("Audio Link Time Range", Range(0, 1)) = 1.0
        [Gamma]_alTimeRangeG("Audio Link Time Range", Range(0, 1)) = 1.0
        [Gamma]_alTimeRangeB("Audio Link Time Range", Range(0, 1)) = 1.0
        [Gamma]_alTimeRangeA("Audio Link Time Range", Range(0, 1)) = 1.0
        [Enum(Disable, 0, Enable, 1, Force on, 2)]_alUseFallback("Enable fallback", Float) = 1
        _alFallbackBPM("Fallback BPM", Float) = 160
		[Enum(UV0,0,UV1,1)]_UVSec ("UV Set Secondary", Float) = 0
		//[Space]
		[Toggle(_SUNDISK_NONE)]_UseSubsurfaceScattering ("Use Subsurface Scattering", Float) = 0.0
		_ThicknessMap("Thickness Map", 2D) = "black" {}
		[ToggleUI]_ThicknessMapInvert("Invert Thickness", Float) = 0.0
		_ThicknessMapPower ("Thickness Map Power", Range(0.01, 10)) = 1
		_SSSCol ("Scattering Color", Color) = (1,1,1,1)
		_SSSIntensity ("Scattering Intensity", Range(0, 10)) = 1
		_SSSPow ("Scattering Power", Range(0.01, 10)) = 1
		_SSSDist ("Scattering Distance", Range(0, 10)) = 1
		_SSSAmbient ("Scattering Ambient", Range(0, 1)) = 0
		//[Space]
		[Toggle(_CONTACTSHADOWS)]_UseContactShadows ("Use Contact Shadows", Float) = 0
		_ContactShadowDistance("Max Distance", Range(0.01, 0.2)) = 0.1
		_ContactShadowSoftness("Shadow Softness", Range(0, 1)) = 1
		[IntRange]_ContactShadowSteps("Steps", Range(2, 32)) = 8
		//[Space]
		[ToggleUI]_UseAnimation ("Use Animation", Float) = 0.0
		_AnimationSpeed ("_AnimationSpeed", Float) = 10
		_TotalFrames ("_TotalFrames", Int) = 4
		_FrameNumber ("_FrameNumber", Int) = 0
		_Columns ("_Columns", Int) = 2
		_Rows ("_Rows", Int) = 2
		//[Space]
		[ToggleUI]_UseVanishing ("Use Vanishing", Float) = 0.0
		_VanishingStart("Vanishing Start", Float) = 0.0
		_VanishingEnd("Vanishing End", Float) = 0.0
		//[Space]
		[ToggleUI]_UseProximityShadow ("Use Proximity Shadow", Float) = 0.0
		_ProximityShadowDistance("Shadow Start Distance", Float) = 0.1
		_ProximityShadowDistancePower("Shadow Start Distance Power", Float) = 1.5
		_ProximityShadowFrontColor("Shadow Color (front)", Color) = (0,0,0,1)
		_ProximityShadowBackColor("Shadow Color (back)", Color) = (0,0,0,1)
		//[Space]
		[ToggleUI]_UseInventory("Use Inventory", Float) = 0.0
		_InventoryStride("Inventory Stride", Int) = 1
		[Enum(UV0, 0, UV1, 1, UV2, 2, UV3, 3)]_InventoryUVSec("Inventory UV Source", Float) = 0
		[ToggleUI]_InventoryItem01Animated("Toggle Item 1", Float) = 1.0
		[ToggleUI]_InventoryItem02Animated("Toggle Item 2", Float) = 1.0
		[ToggleUI]_InventoryItem03Animated("Toggle Item 3", Float) = 1.0
		[ToggleUI]_InventoryItem04Animated("Toggle Item 4", Float) = 1.0
		[ToggleUI]_InventoryItem05Animated("Toggle Item 5", Float) = 1.0
		[ToggleUI]_InventoryItem06Animated("Toggle Item 6", Float) = 1.0
		[ToggleUI]_InventoryItem07Animated("Toggle Item 7", Float) = 1.0
		[ToggleUI]_InventoryItem08Animated("Toggle Item 8", Float) = 1.0
		[ToggleUI]_InventoryItem09Animated("Toggle Item 9", Float) = 1.0
		[ToggleUI]_InventoryItem10Animated("Toggle Item 10", Float) = 1.0
		[ToggleUI]_InventoryItem11Animated("Toggle Item 11", Float) = 1.0
		[ToggleUI]_InventoryItem12Animated("Toggle Item 12", Float) = 1.0
		[ToggleUI]_InventoryItem13Animated("Toggle Item 13", Float) = 1.0
		[ToggleUI]_InventoryItem14Animated("Toggle Item 14", Float) = 1.0
		[ToggleUI]_InventoryItem15Animated("Toggle Item 15", Float) = 1.0
		[ToggleUI]_InventoryItem16Animated("Toggle Item 16", Float) = 1.0
		//[Space]
		_LightMultiplyAnimated("Modulate outgoing light", Range(0, 1)) = 1.0
		[ToggleUI]_LightClampAnimated("Reduce outgoing light", Range(0, 1)) = 0.0
		_LightAddAnimated("Boost outgoing light", Range(0, 1)) = 0.0
		_ShadowCrushAnimated("Crush material shadows", Range(1, 0)) = 1.0
		//[Space]
		[ToggleUI]_AlbedoAlphaMode("Albedo Alpha Mode", Float) = 0.0
		[ToggleUI]_PixelSampleMode("Sharp Sampling Mode", Float) = 0.0
		//[Space]
		[Enum(LightingCalculationType)] _LightingCalculationType ("Lighting Calculation Type", Float) = 3.0
		[Enum(IndirectShadingType)] _IndirectShadingType ("Indirect Shading Type", Float) = 0.0

        _DiffuseGeomShadowFactor ("Diffuse Geometric Shadowing Factor", Range(0, 1)) = 1
        _DiffuseFuzziness ("Diffuse Fuzziness", Range(0, 1)) = 0
        _LightWrappingCompensationFactor("Light Wrapping Compensation Factor", Range(0.5, 1)) = 0.8
		//[Space]
		//[Space]
        // Advanced options.
		//[Header(System Render Flags)]
        [Enum(RenderingMode)] _Mode("Rendering Mode", Float) = 0                                     // "Opaque"
        [Enum(CustomRenderingMode)] _CustomMode("Mode", Float) = 0                                   // "Opaque"
        [Enum(DepthWrite)] _AtoCMode("Alpha to Mask", Float) = 0                                     // "Off"
        [Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend("Source Blend", Float) = 1                 // "One"
        [Enum(UnityEngine.Rendering.BlendMode)] _DstBlend("Destination Blend", Float) = 0            // "Zero"
        [Enum(UnityEngine.Rendering.BlendOp)] _BlendOp("Blend Operation", Float) = 0                 // "Add"
        [Enum(UnityEngine.Rendering.CompareFunction)] _ZTest("Depth Test", Float) = 4                // "LessEqual"
        [Enum(DepthWrite)] _ZWrite("Depth Write", Float) = 1                                         // "On"
        [Enum(UnityEngine.Rendering.ColorWriteMask)] _ColorWriteMask("Color Write Mask", Float) = 15 // "All"
        [Enum(UnityEngine.Rendering.CullMode)] _CullMode("Cull Mode", Float) = 2                     // "Back"
        _RenderQueueOverride("Render Queue Override", Range(-1.0, 5000)) = -1
		//[Space]
        // Stencil options.
		//[Header(System Stencil Flags)]
	    [IntRange] _Stencil ("Stencil ID [0;255]", Range(0,255)) = 0
	    _ReadMask ("ReadMask [0;255]", Int) = 255
	    _WriteMask ("WriteMask [0;255]", Int) = 255
	    [Enum(UnityEngine.Rendering.CompareFunction)] _StencilComp ("Stencil Comparison", Int) = 0
	    [Enum(UnityEngine.Rendering.StencilOp)] _StencilOp ("Stencil Operation", Int) = 0
	    [Enum(UnityEngine.Rendering.StencilOp)] _StencilFail ("Stencil Fail", Int) = 0
	    [Enum(UnityEngine.Rendering.StencilOp)] _StencilZFail ("Stencil ZFail", Int) = 0
	    [HideInInspector]__Baked ("Is this material referencing a baked shader?", Float) = 0
		[NonModifiableTextureData][HideInInspector]_DFG("Specular Distribution", 2D) = "green" {}
	}

    SubShader
    {
        PackageRequirements
        {
            "com.unity.render-pipelines.universal"
        }

        Tags
        {
            "RenderPipeline" = "UniversalPipeline"
            "RenderType" = "Opaque"
            "Queue" = "Geometry"
            "VRCFallback"="toonstandardoutline"
            "PerformanceChecks" = "False"
        }

        Blend[_SrcBlend][_DstBlend], One One
        BlendOp[_BlendOp], Max
        ZTest[_ZTest]
        ZWrite[_ZWrite]
        Cull[_CullMode]
        ColorMask[_ColorWriteMask]

        Stencil
        {
            Ref [_Stencil]
            ReadMask [_ReadMask]
            WriteMask [_WriteMask]
            Comp [_StencilComp]
            Pass [_StencilOp]
            Fail [_StencilFail]
            ZFail [_StencilZFail]
        }

        HLSLINCLUDE
        #pragma target 5.0
        #pragma shader_feature _ _ALPHATEST_ON _ALPHABLEND_ON _ALPHAPREMULTIPLY_ON

        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

        #define SCSS_CROSSTONE
        #define SCSS_OUTLINE
        #define SCSS_USE_OUTLINE_TEXTURE
        #define SCSS_COVERAGE_OUTPUT
        #define SCSS_IS_URP
        ENDHLSL

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma require geometry
            #pragma geometry geom
            #pragma fragment frag

            // =========================================================================
            // URP core setup

            #define SHADERPASS SHADERPASS_FORWARD

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"

            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"

            // =========================================================================
            // URP keyword setup

            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile_fragment _ _LIGHT_LAYERS

            #if defined(SHADER_API_MOBILE) // Android/iOS
            // On mobile, disable some features for extra performance.
            #define _ADDITIONAL_LIGHTS_VERTEX 1

            #else // PC
            #pragma multi_compile _ _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _ADDITIONAL_LIGHT_SHADOWS

            #if UNITY_VERSION >= 60010000
            #pragma multi_compile _ _CLUSTER_LIGHT_LOOP
            #else
            #pragma multi_compile _ _FORWARD_PLUS
            #endif

            #pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS

            #pragma multi_compile _ _SCREEN_SPACE_OCCLUSION
            #endif

            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"

            #define PROBE_VOLUMES_L1  1

            #define _REFLECTION_PROBE_BOX_PROJECTION 1
            #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
            #pragma multi_compile_fragment _ REFLECTION_PROBE_ROTATION

            #pragma multi_compile_fragment _ _SHADOWS_SOFT

            #ifdef USE_DYNAMIC_BRANCH_FOG_KEYWORD
            #undef USE_DYNAMIC_BRANCH_FOG_KEYWORD
            #endif
            #define USE_DYNAMIC_BRANCH_FOG_KEYWORD 1
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Fog.hlsl"

            // =========================================================================
            // Material Keywords

            #pragma shader_feature_local _EMISSION
            #pragma shader_feature_local _EMISSION_2ND
            #pragma shader_feature_local_fragment _DETAIL_MULX2
            #pragma shader_feature_local _ _METALLICGLOSSMAP _SPECGLOSSMAP _SPEC_GLINTY
            #pragma shader_feature_local_fragment _SUNDISK_NONE
            #pragma shader_feature_local_fragment _BACKFACE
            #pragma shader_feature_local_fragment _AUDIOLINK
            #pragma shader_feature_local_fragment _CONTACTSHADOWS
            #pragma shader_feature_local_fragment _HATCHING

            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Core.cginc"
            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Forward.cginc"
            ENDHLSL
        }

        Pass
        {
            Name "DepthNormals"
            Tags { "LightMode" = "DepthNormals" }

            ZWrite On

            HLSLPROGRAM
            #pragma vertex vert
            #pragma require geometry
            #pragma geometry geom
            #pragma fragment frag

            #define SHADERPASS SHADERPASS_DEPTHNORMALS

            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"

            #define SCSS_DEPTH_NORMALS_PASS
            #pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"
            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Core.cginc"
            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Forward.cginc"
            ENDHLSL
        }

        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On ZTest LEqual
            Cull[_CullMode]
            AlphaToMask Off

            HLSLPROGRAM
            #pragma vertex vertShadowCaster
            #pragma fragment fragShadowCaster

            #define SHADERPASS SHADERPASS_SHADOWCASTER

            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"

            #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"
            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Shadows.cginc"
            ENDHLSL
        }

        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            ZWrite On ZTest LEqual
            Blend Off
            Cull[_CullMode]
            ColorMask 0
            AlphaToMask Off

            HLSLPROGRAM
            #pragma vertex vert
            #pragma require geometry
            #pragma geometry geom
            #pragma fragment frag
            #pragma target 5.0

            #define SHADERPASS SHADERPASS_DEPTHONLY

            #pragma multi_compile_instancing
            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"

            #define SCSS_DEPTH_ONLY_PASS

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"
            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Core.cginc"
            #include "Packages/com.s-ilent.crosstone/Runtime/Shaders/SCSS_Forward.cginc"
            ENDHLSL
        }

        Pass
        {
            Name "MotionVectors"
            Tags { "LightMode" = "MotionVectors" }
            ColorMask RG

            HLSLPROGRAM

            #define SHADERPASS SHADERPASS_MOTION_VECTORS

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"

            // Fix OOB instance property cbuffer index with DXC and android
            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #pragma shader_feature_local_vertex _ADD_PRECOMPUTED_VELOCITY

            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ObjectMotionVectors.hlsl"

            #ifndef UNIVERSAL_OBJECT_MOTION_VECTORS_INCLUDED
            #pragma vertex vert
            #pragma fragment frag
            #endif
            ENDHLSL
        }
        Pass
        {
            Name "XRMotionVectors"
            Tags { "LightMode" = "XRMotionVectors" }

            // Stencil write for obj motion pixels
            Stencil
            {
                WriteMask 1
                Ref 1
                Comp Always
                Pass Replace
            }

            HLSLPROGRAM

            #define SHADERPASS SHADERPASS_XR_MOTION_VECTORS

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include_with_pragmas "Packages/com.s-ilent.crosstone/Runtime/Shaders/DXCSupport.hlsl"

            // Fix OOB instance property cbuffer index with DXC and android
            #if defined(NEEDS_FORCE_MAX_INSTANCE_COUNT)
            #pragma instancing_options maxcount:128 forcemaxcount:128
            #endif

            #pragma shader_feature_local_vertex _ADD_PRECOMPUTED_VELOCITY
            #define APPLICATION_SPACE_WARP_MOTION 1

            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ObjectMotionVectors.hlsl"

            #ifndef UNIVERSAL_OBJECT_MOTION_VECTORS_INCLUDED
            #pragma vertex vert
            #pragma fragment frag
            #endif
            ENDHLSL
        }
    }

	SubShader
	{
		Tags
		{
            "RenderPipeline" = ""
			"RenderType" = "Opaque"
			"VRCFallback"="toonstandardoutline"
		}

        Blend[_SrcBlend][_DstBlend], One One
        BlendOp[_BlendOp], Max
        ZTest[_ZTest]
        ZWrite[_ZWrite]
        Cull[_CullMode]
        ColorMask[_ColorWriteMask]
		// AlphaToMask [_AtoCMode]

        Stencil
        {
            Ref [_Stencil]
            ReadMask [_ReadMask]
            WriteMask [_WriteMask]
            Comp [_StencilComp]
            Pass [_StencilOp]
            Fail [_StencilFail]
            ZFail [_StencilZFail]
        }

        CGINCLUDE
		#pragma target 5.0
		#pragma shader_feature_local _ _ALPHATEST_ON _ALPHABLEND_ON _ALPHAPREMULTIPLY_ON
		#pragma shader_feature_local_vertex _ FOG_EXP FOG_EXP2 FOG_LINEAR
        #pragma multi_compile_instancing
        #pragma skip_variants DYNAMICLIGHTMAP_ON LIGHTMAP_ON LIGHTMAP_SHADOW_MIXING DIRLIGHTMAP_COMBINED SHADOWS_SHADOWMASK
        
        // If compiling for Vulkan under BIRP (basically, Linux) then turn on DXC here.
    	#if defined(SHADER_API_VULKAN)
    	#include_with_pragmas "DXCSupport_BIRP.hlsl"
    	#endif

		#define SCSS_CROSSTONE
		#define SCSS_OUTLINE
		#define SCSS_USE_OUTLINE_TEXTURE
		#define SCSS_COVERAGE_OUTPUT
        ENDCG

		Pass
		{

			Name "FORWARD"
			Tags { "LightMode" = "ForwardBase" }

			CGPROGRAM

			#ifndef UNITY_PASS_FORWARDBASE
			#define UNITY_PASS_FORWARDBASE
			#endif

			#pragma require geometry

			#pragma multi_compile_fwdbase
			#pragma multi_compile_fragment _ UNITY_HDR_ON
			#pragma multi_compile _ VERTEXLIGHT_ON

			// Needs to be global for Unity reasons
			#pragma shader_feature _EMISSION
			#pragma shader_feature_local_fragment _EMISSION_2ND

			#pragma shader_feature_local_fragment _DETAIL_MULX2
			#pragma shader_feature_local_fragment _ _METALLICGLOSSMAP _SPECGLOSSMAP _SPEC_GLINTY
			#pragma shader_feature_local_fragment _SUNDISK_NONE
			#pragma shader_feature_local_fragment _BACKFACE
			#pragma shader_feature_local_fragment _AUDIOLINK
			#pragma shader_feature_local_fragment _CONTACTSHADOWS
			#pragma shader_feature_local_fragment _HATCHING
			#pragma shader_feature_local_fragment _BICUBIC

			#include "SCSS_Core.cginc"

			#pragma vertex vert
			#pragma geometry geom
			#pragma fragment frag

			#include "SCSS_Forward.cginc"

			ENDCG
		}


		Pass
		{
			Name "FORWARD_DELTA"
			Tags { "LightMode" = "ForwardAdd" }
			Blend [_SrcBlend] One, Zero One

			CGPROGRAM

			#ifndef UNITY_PASS_FORWARDADD
			#define UNITY_PASS_FORWARDADD
			#endif

			#pragma require geometry

			#pragma multi_compile_fwdadd_fullshadows
			#pragma multi_compile_fragment _ UNITY_HDR_ON

			#pragma shader_feature_local_fragment _DETAIL_MULX2
			#pragma shader_feature_local_fragment _ _METALLICGLOSSMAP _SPECGLOSSMAP _SPEC_GLINTY
			#pragma shader_feature_local_fragment _SUNDISK_NONE
			#pragma shader_feature_local_fragment _BACKFACE
			#pragma shader_feature_local_fragment _CONTACTSHADOWS
			#pragma shader_feature_local_fragment _HATCHING
			#pragma shader_feature_local_fragment _BICUBIC

			#include "SCSS_Core.cginc"

			#pragma vertex vert
			#pragma geometry geom
			#pragma fragment frag

			#include "SCSS_Forward.cginc"

			ENDCG
		}

		Pass
		{
			Name "SHADOW_CASTER"
			Tags{ "LightMode" = "ShadowCaster" }

            ZWrite On ZTest LEqual
            Cull[_CullMode]

			AlphaToMask Off

			CGPROGRAM

			#ifndef UNITY_PASS_SHADOWCASTER
			#define UNITY_PASS_SHADOWCASTER
			#endif

			#pragma multi_compile_shadowcaster

			#pragma shader_feature_local_fragment _ _METALLICGLOSSMAP _SPECGLOSSMAP _SPEC_GLINTY

			#include "SCSS_Shadows.cginc"

			#pragma vertex vertShadowCaster
			#pragma fragment fragShadowCaster
			ENDCG
		}
	}
	FallBack "Silent's Cel Shading/Crosstone"
	CustomEditor "SilentCelShading.Unity.Inspector"
}
