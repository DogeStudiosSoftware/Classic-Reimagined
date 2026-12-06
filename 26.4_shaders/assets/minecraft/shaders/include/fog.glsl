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
    float waterDensity = 0.0;
    if (envStart == -8 && envEnd <= 96.0) { // is water fog
        return exponential_fog_value(vertexDistance, 0.1f);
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
    return mix(
        env_fog_value(sphericalVertexDistance, environmentalStart, environmentalEnd, renderDistanceEnd),
        1.0,
        linear_fog_value(sphericalVertexDistance, classicStart, renderDistanceEnd)
    );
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
