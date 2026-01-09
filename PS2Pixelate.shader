Shader "Hidden/PS2/Pixelate"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _PixelCount ("Pixel Count (Height)", Float) = 240
        _ColorDepth ("Color Depth", Float) = 16
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "RenderPipeline" = "UniversalPipeline"}
        LOD 100

        Pass
        {
            Name "PS2Pixelate"
            ZTest Always ZWrite Off
            Cull Off

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            float _PixelCount;
            float _ColorDepth;

            Varyings vert(Attributes input)
            {
                Varyings output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv;
                return output;
            }

            float3 ApplyColorDepth(float3 col, float depth)
            {
                return floor(col * depth) / depth;
            }

            half4 frag(Varyings input) : SV_Target
            {
                // 1. Pixelation Logic
                // Get screen aspect ratio
                float aspect = _ScreenParams.x / _ScreenParams.y;
                
                // Calculate scale based on desired height pixels
                float2 count = float2(_PixelCount * aspect, _PixelCount);
                
                // Snap UVs to the grid
                float2 steppedUV = floor(input.uv * count) / count;
                
                // Sample texture at snapped UVs
                float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, steppedUV);

                // 2. Color Depth Reduction
                col.rgb = ApplyColorDepth(col.rgb, _ColorDepth);

                return col;
            }
            ENDHLSL
        }
    }
}
