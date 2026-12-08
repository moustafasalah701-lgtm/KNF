override sun_shadows: bool = true;
override shadow_strength: f32 = 0.78;
override water_reflections: bool = true;
override water_reflection_strength: f32 = 0.68;

fn clear_shadow_visibility(position: vec3<f32>) -> f32 {
    if (!sun_shadows || frame.has_shadow == 0u) {
        return 1.0;
    }

    let p = shadow_position(position);
    if (p.x < 0.0 || p.x > 1.0 || p.y < 0.0 || p.y > 1.0 || p.z < 0.0 || p.z > 1.0) {
        return 1.0;
    }

    // One bilinear comparison sample: the engine's comparison sampler already
    // performs a small PCF filter. Keep the shader-side sample count low.
    let bias = 0.0012;
    return textureSampleCompareLevel(shadow_map, shadow_sampler, p.xy, p.z - bias);
}

fn clear_water(input: MaterialInput, base: vec3<f32>) -> Surface {
    let view_direction = normalize(-input.position);
    let normal = normalize(input.normal);
    let fresnel = 0.035 + 0.55 * pow(1.0 - clamp(abs(dot(normal, view_direction)), 0.0, 1.0), 5.0);

    // A tiny world-space distortion gives the reflection a water-like surface
    // without adding a separate wave simulation or extra render pass.
    let ripple = vec2<f32>(
        sin(input.position.x * 0.075 + frame.time * 0.62),
        cos(input.position.z * 0.082 + frame.time * 0.54)
    ) * 0.0012;

    var reflected = vec3<f32>(0.10, 0.18, 0.24);
    if (water_reflections && frame.has_reflection != 0u) {
        let uv = clamp(input.screen + ripple, vec2<f32>(0.001), vec2<f32>(0.999));
        reflected = textureSample(reflection, reflection_sampler, uv).rgb;
    }

    let water_body = base * vec3<f32>(0.48, 0.72, 0.82);
    let reflection_weight = clamp(fresnel * water_reflection_strength, 0.035, 0.72);
    let water_color = mix(water_body, reflected * vec3<f32>(0.88, 0.96, 1.0), reflection_weight);

    // Keep the engine's water coverage while slightly softening full-opacity texels.
    return Surface(vec4<f32>(water_color, input.albedo.a * 0.86));
}

fn material(input: MaterialInput) -> Surface {
    let base = input.albedo.rgb * input.tint.rgb;

    if (input.fluid == 1u) {
        return clear_water(input, base);
    }

    let visibility = clear_shadow_visibility(input.position);
    let sky_shadow = mix(1.0, visibility, clamp(input.light.y * shadow_strength, 0.0, 1.0));

    // Keep Horizon's lightmap and AO data; shadow only the sky-lit portion.
    let lightmap = input.lightmap * vec3<f32>(sky_shadow);
    let coloured = input.colored_light * 0.72;

    let sun_height = select(0.0, max(frame.sun_direction.y, 0.0), frame.dimension == 0);
    let n_dot_l = max(dot(normalize(input.normal), frame.light_direction), 0.0);
    let direct_sun = vec3<f32>(1.0, 0.965, 0.91)
        * n_dot_l * sun_height * input.light.y * visibility * 0.16;

    var color = base * (lightmap + coloured + direct_sun) * input.shade * input.ao;

    // Emissive blocks remain vivid, but do not turn the whole screen white.
    if (input.emission > 0.0) {
        color = max(color, base * (0.72 + input.emission * 0.52));
    }

    if (input.fluid == 2u) {
        color = max(color, base * 1.12);
    }

    if (frame.dimension == -1) {
        color = clear_nether_grade(color);
    } else if (frame.dimension == 1) {
        color = clear_end_grade(color);
    } else {
        color = clear_overworld_grade(color);
    }

    return Surface(vec4<f32>(max(color, vec3<f32>(0.0)), input.albedo.a));
}
