override exposure: f32 = 1.0;
override saturation: f32 = 1.08;
override contrast: f32 = 1.03;

fn clear_aces(x: vec3<f32>) -> vec3<f32> {
    let a = 2.51;
    let b = 0.03;
    let c = 2.43;
    let d = 0.59;
    let e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), vec3<f32>(0.0), vec3<f32>(1.0));
}

fn tonemap(input: TonemapInput) -> vec3<f32> {
    var color = max(input.color * exposure, vec3<f32>(0.0));

    if (frame.dimension == -1) {
        color = clear_nether_grade(color);
    } else if (frame.dimension == 1) {
        color = clear_end_grade(color);
    } else {
        color = clear_overworld_grade(color);
    }

    color = clear_saturate(color, saturation);
    color = max((color - vec3<f32>(0.18)) * contrast + vec3<f32>(0.18), vec3<f32>(0.0));
    color = clear_aces(color);

    return min(color, vec3<f32>(frame.headroom));
}
