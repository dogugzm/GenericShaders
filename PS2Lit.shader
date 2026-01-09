Shader "Universal Render Pipeline/PS2/Lit"
{
    Properties
    {
        _BaseMap("Base Map", 2D) = "white" {}
        _BaseColor("Base Color", Color) = (1, 1, 1, 1)
        _Smoothness("Smoothness", Range(0.0, 1.0)) = 0.5
        _Metallic("Metallic", Range(0.0, 1.0)) = 0.0
        
        [Header(PS2 Settings)]
        _SnapStrength("Vertex Snap Strength", Range(0, 10)) = 1
        _Resolution("Snap Resolution", Float) = 240
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" "IgnoreProjector" = "True"}
        LOD 300

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // Universal Render Pipeline keywords
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ _SHADOWS_SOFT

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            struct Attributes
            {
                float4 positionOS   : POSITION;
                float3 normalOS     : NORMAL;
                float2 uv           : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS   : SV_POSITION;
                float2 uv           : TEXCOORD0;
                float3 normalWS     : TEXCOORD1;
            };

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float4 _BaseMap_ST;
                float _Smoothness;
                float _Metallic;
                float _SnapStrength;
                float _Resolution;
            CBUFFER_END

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInput = GetVertexPositionInputs(input.positionOS.xyz);
                output.normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);

                // --- PS2 VERTEX SNAPPING START ---
                float4 posCS = vertexInput.positionCS;
                
                // Only snap if we are in perspective
                if (posCS.w > 0.0)
                {
                   float4 clip = posCS;
                   // Convert to screen space (approx)
                   clip.xy /= clip.w;
                   
                   // Snap based on resolution and aspect
                   float2 res = float2(_Resolution * (_ScreenParams.x / _ScreenParams.y), _Resolution);
                   clip.xy = floor(clip.xy * res) / res;
                   
                   // Convert back to Clip space
                   clip.xy *= clip.w;
                   
                   // Lerp to apply strength
                   posCS = lerp(posCS, clip, _SnapStrength);
                }
                
                output.positionCS = posCS;
                // --- PS2 VERTEX SNAPPING END ---

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float4 albedo = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv) * _BaseColor;
                
                InputData inputData = (InputData)0;
                inputData.positionWS = float3(0,0,0); // Not needed for simple lighting here if we don't use it
                inputData.normalWS = normalize(input.normalWS);
                inputData.viewDirectionWS = float3(0,0,1); // Simplified
                inputData.shadowCoord = TransformWorldToShadowCoord(inputData.positionWS); // Needs real pos for shadows
                
                // Simple N dot L lighting for demo purposes, accessing main light
                Light mainLight = GetMainLight();
                float NdotL = saturate(dot(input.normalWS, mainLight.direction));
                float3 color = albedo.rgb * (mainLight.color * NdotL + float3(0.1, 0.1, 0.1)); // + Ambient
                
                return float4(color, albedo.a);
            }
            ENDHLSL
        }
    }
}
