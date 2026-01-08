Shader "Survival/StylizedSkybox"
{
    Properties
    {
        [Header(Colors)]
        _TopColor ("Top Color", Color) = (0.2, 0.4, 0.8, 1)
        _MiddleColor ("Middle Color", Color) = (0.4, 0.6, 0.9, 1)
        _BottomColor ("Bottom Color", Color) = (0.8, 0.8, 0.9, 1)
        
        [Header(Gradient)]
        _Exponent ("Gradient Exponent", Range(0.1, 10)) = 1.0
        _HorizonHeight ("Horizon Height", Range(-1, 1)) = 0.0
        
        [Header(Sun)]
        _SunDirection ("Sun Direction", Vector) = (0, 0.5, 0.5, 0)
        _SunColor ("Sun Color", Color) = (1, 0.9, 0.7, 1)
        _SunSize ("Sun Size", Range(0, 1)) = 0.1
        _SunBloom ("Sun Bloom", Range(0.01, 1)) = 0.5
    }
    SubShader
    {
        Tags { "RenderType"="Background" "Queue"="Background" "PreviewType"="Skybox" }
        ZWrite Off Cull Off

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float3 viewDir : TEXCOORD0;
            };

            float4 _TopColor;
            float4 _MiddleColor;
            float4 _BottomColor;
            float _Exponent;
            float _HorizonHeight;
            
            float4 _SunColor;
            float4 _SunDirection;
            float _SunSize;
            float _SunBloom;

            v2f vert (appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.viewDir = normalize(v.vertex.xyz);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 dir = normalize(i.viewDir);
                float y = dir.y - _HorizonHeight;
                
                // Gradient
                float p = pow(abs(y), _Exponent);
                float4 skyColor = y > 0 ? lerp(_MiddleColor, _TopColor, p) : lerp(_MiddleColor, _BottomColor, p);
                
                // Sun
                float sunDot = dot(dir, normalize(_SunDirection.xyz));
                float sun = 0;
                
                if (sunDot > 0)
                {
                    // Hard disk
                    if (sunDot > (1.0 - _SunSize * 0.1))
                    {
                        sun = 1.0;
                    }
                    // Bloom/Glow
                    float bloom = pow(sunDot, 1.0 / _SunBloom);
                    sun += bloom;
                }
                
                return skyColor + _SunColor * sun;
            }
            ENDHLSL
        }
    }
    FallBack "Skybox/Procedural"
}
