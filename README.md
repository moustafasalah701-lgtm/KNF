# Clear Horizon

A first-pass, original WGSL shader pack for Horizon Shader API 0.2.

## Visual direction

- Clean, neutral daylight with restrained blue in the sky.
- Vibrant but controlled colour; no heavy yellow filter.
- Sun shadows with a low shader-side sample count.
- Water mirror reflection with a small animated UV ripple.
- Gentle Nether warmth and a subtle cool End grade.
- Emissive blocks stay visible without an aggressive bloom pass.

## Pack structure

- `horizon-shaders.toml` — pack manifest and player options.
- `common.wgsl` — shared colour helpers.
- `sky.wgsl` — Overworld sky treatment.
- `material.wgsl` — terrain lighting, shadow lookup and water reflection.
- `tonemap.wgsl` — final colour curve.
- `dimensions/overworld.wgsl` — Overworld palette.
- `dimensions/nether.wgsl` — Nether palette.
- `dimensions/end.wgsl` — End palette.

Horizon does not use Iris-style `world0`, `world-1`, and `world1` shader directories in its native shader API. The dimension is selected through `frame.dimension` (0 Overworld, -1 Nether, 1 End), so this pack keeps dimension-specific code in separate WGSL files and selects it in the stages.

## Install

1. Use a Horizon build that serves Shader API `0.2`.
2. Put `ClearHorizon-0.1.0.hshader` in the Horizon `shaderpacks` folder, beside `options.txt`.
3. Select **Clear Horizon (Horizon)** in Options → Horizon Settings → Shader Packs.
4. Start with shadows at 1536 and reflections enabled. If a driver reports a shader error, keep the log and report the exact line.

## Important testing note

This is an original first prototype authored against the public Shader API 0.2 reference. It has not been run through Horizon's `horizon-shader check` or tested in the game in this environment. Treat it as an experimental build, not a verified release. The first validation should be the Horizon shader checker; then test Overworld, Nether, End, water, rain, night, and shadow edges.

## Performance choices

- No ray tracing.
- No temporal history or TAA buffers.
- No volumetric fog.
- No multi-pass bloom.
- One comparison-sampler shadow lookup per shaded terrain point.
- One half-resolution reflection supplied by Horizon, sampled only on water.

These choices keep the main costs predictable without intentionally lowering the target image quality.
