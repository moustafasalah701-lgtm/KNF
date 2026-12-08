// A restrained blue lift at the zenith and a subtle low-sun halo.
// The vanilla sky remains the base, so fog and the horizon stay coherent.
fn sky(input: SkyInput) -> vec4<f32> {
    if (frame.dimension != 0) {
        return input.color;
    }

    let direction = normalize(input.direction);
    let day = clear_daylight();
    let zenith = smoothstep(0.02, 0.92, direction.y);
    let toward_sun = max(dot(direction, frame.sun_direction), 0.0);
    let low_sun = 1.0 - smoothstep(0.015, 0.38, frame.sun_direction.y);

    let cool_zenith = vec3<f32>(0.018, 0.045, 0.095) * zenith * day;
    let soft_halo = vec3<f32>(0.075, 0.040, 0.018)
        * pow(toward_sun, 5.0) * low_sun * day;

    return vec4<f32>(max(input.color.rgb + cool_zenith + soft_halo, vec3<f32>(0.0)), input.color.a);
}
