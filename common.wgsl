// Shared, inexpensive colour helpers. Horizon supplies `frame` in each stage.
fn clear_luminance(c: vec3<f32>) -> f32 {
    return dot(c, vec3<f32>(0.2126, 0.7152, 0.0722));
}

fn clear_saturate(c: vec3<f32>, amount: f32) -> vec3<f32> {
    let y = clear_luminance(c);
    return mix(vec3<f32>(y), c, amount);
}

fn clear_daylight() -> f32 {
    if (frame.dimension != 0) {
        return 0.0;
    }
    return smoothstep(-0.08, 0.18, frame.sun_direction.y) * (1.0 - frame.rain * 0.55);
}
