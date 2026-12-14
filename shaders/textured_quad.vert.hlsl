// b0 represents uniform slot 0 (first slot)
// space1 is what constant uniforms must use according to https://wiki.libsdl.org/SDL3/SDL_CreateGPUShader (HLSL)
cbuffer Uniforms : register(b0, space1) {
    float2 WindowSize;
};

struct Input {
    float3 Position : TEXCOORD0;
    float2 UV : TEXCOORD1;
};

struct Output {
    float2 UV : TEXCOORD0;
    float4 Position : SV_Position;
};

Output main(Input input) {
    Output output;

    float4x4 worldProjection = float4x4(
            2.0f / WindowSize.x, 0.0f, 0.0f, -1.0f,
            0.0f, -2.0f / WindowSize.y, 0.0f, 1.0f,
            0.0f, 0.0f, 1.0f, 0.0f,
            0.0f, 0.0f, 0.0f, 1.0f
            );

    output.Position = mul(worldProjection, float4(input.Position, 1.0f));
    output.UV = input.UV;

    return output;
}
