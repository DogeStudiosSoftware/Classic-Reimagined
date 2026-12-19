#version 460
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:fog.glsl>
#include <minecraft:dynamictransforms.glsl>

layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;

layout(location = 0) out vec4 fragColor;

void main() {
    float fogValue = total_fog_value(sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, 0.0, FogSkyEnd);
    if (min(FogRenderDistanceEnd, FogEnvironmentalEnd) <= 32.0) {
        fogValue = 1.0;
    }
    fragColor = mix(ColorModulator, FogColor, fogValue);
}
