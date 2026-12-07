layout(std140) uniform Fog {
    vec4 FogColor;
    float FogEnvironmentalStart;
    float FogEnvironmentalEnd;
    float FogRenderDistanceStart;
    float FogRenderDistanceEnd;
    float FogSkyEnd;
    float FogCloudsEnd;
};

float linear_fog_value(float vertexDistance, float fogStart, float fogEnd) {
    if (vertexDistance <= fogStart) {
        return 0.0;
    } else if (vertexDistance >= fogEnd) {
        return 1.0;
    }

    return (vertexDistance - fogStart) / (fogEnd - fogStart);
}

float exponential_fog_value(float vertexDistance, float density) {
    return 1.0f - exp(-density * vertexDistance);
}

float env_fog_value(float vertexDistance, float envStart, float envEnd, float renderDistance) {
    float waterDensity = 0.1f;
    float Ambient = linear_fog_value(0.0, -8.0, 96.0);
    float AmbientMixel = (linear_fog_value(0.0, envStart, min(envEnd, renderDistance)) / Ambient) * waterDensity;
    // if the render distance is less than 80, we have to use the ambient mixel as the water density,
    // otherwise you will see chunks popping in and out of water fog when the render distance is low
    if (renderDistance <= 80.f) {
        waterDensity = AmbientMixel;
    }
    // environmental fog is a bit weird, so we have to handle it differently for different cases
    if (envStart == -8 && 24.0 <= envEnd && envEnd <= 96.0) { // is water fog
        return exponential_fog_value(vertexDistance, waterDensity);
    } else if (envStart == -8 && envEnd == renderDistance / 2.f) { // is thick fog
        return exponential_fog_value(vertexDistance, AmbientMixel);
    } else if (envStart == 0.25 && envEnd <= 1.0) { // is lava fog
        return exponential_fog_value(vertexDistance, 2.f);
    } else if (envStart == 10.0 && envEnd <= 96.0) { // is nether fog
        return 0.0;
    } else if (envEnd >= 512.0) { // is nether fog
        return 0.0;
    } else {
        return linear_fog_value(vertexDistance, min(envStart, envEnd * 0.25f), envEnd);
    }
}

float total_fog_value(float sphericalVertexDistance, float cylindricalVertexDistance, float environmentalStart, float environmentalEnd, float renderDistanceStart, float renderDistanceEnd) {
    float classicStart = min(renderDistanceEnd * 0.25f, max(environmentalStart, 0.f));
    if (environmentalEnd >= 512.0) {
        classicStart = renderDistanceEnd * 0.25f;
    }
    return max(env_fog_value(sphericalVertexDistance, environmentalStart, environmentalEnd, renderDistanceEnd), linear_fog_value(sphericalVertexDistance, classicStart, renderDistanceEnd));
}

vec4 apply_fog(vec4 inColor, float sphericalVertexDistance, float cylindricalVertexDistance, float environmentalStart, float environmentalEnd, float renderDistanceStart, float renderDistanceEnd, vec4 fogColor) {
    float fogValue = total_fog_value(sphericalVertexDistance, cylindricalVertexDistance, environmentalStart, environmentalEnd, renderDistanceStart, renderDistanceEnd);
    return vec4(mix(inColor.rgb, fogColor.rgb, fogValue * fogColor.a), inColor.a);
}

float fog_spherical_distance(vec3 pos) {
    return length(pos);
}

float fog_cylindrical_distance(vec3 pos) {
    float distXZ = length(pos.xz);
    float distY = abs(pos.y);
    return max(distXZ, distY);
}
