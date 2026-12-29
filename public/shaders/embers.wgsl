// rayandu924/embers v1.0.0 — Atomic Tier-0 GPU-Instanced Rising Volcanic Embers
struct MwGlobals {
    resolution: vec2<f32>,
    inv_resolution: vec2<f32>,
    time: f32,
    dt: f32,
    frame: u32,
    dpr: f32,
    pointer: vec4<f32>,
    audio: vec4<f32>,
    layer_rect: vec4<f32>,
    opacity: f32,
    audio_active: f32,
    pass_index: u32,
    pointer_active: f32,
};

struct MwSettings {
    v: array<vec4<f32>, 16>,
};

@group(0) @binding(0) var<uniform> mw: MwGlobals;
@group(0) @binding(3) var<uniform> s: MwSettings;

struct VsOut {
    @builtin(position) pos: vec4<f32>,
    @location(0) local: vec2<f32>,
    @location(1) alpha: f32,
    @location(2) color_t: f32,
    @location(3) plane_f: f32,
};

fn hash1(n: u32) -> f32 {
    var x = n * 747796405u + 2891336453u;
    x = ((x >> ((x >> 28u) + 4u)) ^ x) * 277803737u;
    x = (x >> 22u) ^ x;
    return f32(x) / 4294967295.0;
}

@vertex
fn vs_main(@builtin(vertex_index) vid: u32, @builtin(instance_index) iid: u32) -> VsOut {
    let density = clamp(select(s.v[0].x, 75.0, s.v[0].x < 1.0), 10.0, 150.0);
    let active_count = clamp(u32(round(density * 2.2)), 20u, 420u);
    if iid >= active_count {
        var deg: VsOut;
        deg.pos = vec4<f32>(2.0, 2.0, 2.0, 1.0);
        deg.local = vec2<f32>(0.0);
        deg.alpha = 0.0;
        deg.color_t = 0.0;
        deg.plane_f = 0.0;
        return deg;
    }

    let speed = clamp(s.v[0].y, 0.2, 2.5);
    let size_mul = clamp(s.v[0].z, 0.4, 2.5);
    let wind = clamp(s.v[0].w, -1.0, 1.0);
    let depth_blur = s.v[1].x;
    let user_opacity = clamp(s.v[1].y, 0.1, 1.0);
    let flicker = clamp(s.v[1].w, 0.0, 1.0);
    let interaction = s.v[2].x;
    let inter_strength = clamp(s.v[2].y, 0.0, 1.0);
    let turb = clamp(s.v[2].z, 0.0, 2.0);
    let seed_base = u32(max(s.v[2].w, 0.0)) + iid * 13u;

    let r0 = hash1(seed_base + 1u);
    let r1 = hash1(seed_base + 2u);
    let r2 = hash1(seed_base + 3u);
    let r3 = hash1(seed_base + 4u);
    let r4 = hash1(seed_base + 5u);
    let r5 = hash1(seed_base + 6u);

    var plane_f = 1.0;
    var p_speed = 0.88;
    var p_parallax = 0.64;
    var p_alpha = 0.78;
    var p_size = 1.0;
    if r2 < 0.42 {
        plane_f = 0.0;
        p_speed = 0.46;
        p_parallax = 0.24;
        p_alpha = 0.48;
        p_size = 0.56;
    } else if r2 > 0.80 {
        plane_f = 2.0;
        p_speed = 1.42;
        p_parallax = 1.32;
        p_alpha = 0.96;
        p_size = select(1.45, 1.95, depth_blur > 0.5);
    }

    let t = mw.time * speed * p_speed;
    let phase = r3 * 6.2831853;
    let freq = 0.45 + r4 * 1.15;
    let spd_var = 0.72 + r5 * 0.62;

    let rise = (0.042 + 0.055 * spd_var) * t;
    let y = fract(r1 - rise);
    let sway = (sin(t * freq * 1.35 + phase) * 0.022 + cos(t * freq * 0.65 - phase) * 0.012) * turb;
    var pos = vec2<f32>(fract(r0 + wind * rise * 0.85 + sway), y);

    let rad = (5.5 + 11.0 * r4) * p_size * size_mul;
    let edge_fade = smoothstep(0.0, 0.14, y) * smoothstep(1.0, 0.88, y);
    let pulse = (1.0 - 0.55 * flicker + 0.55 * flicker * (0.5 + 0.5 * sin(mw.time * (3.2 + 4.0 * r5) + phase))) * edge_fade;

    if mw.pointer_active > 0.5 {
        if interaction > 0.5 && interaction < 1.5 {
            let ptr_off = (mw.pointer.xy - vec2<f32>(0.5, 0.5)) * (0.048 * inter_strength * p_parallax);
            pos = fract(pos - ptr_off);
        } else if interaction >= 1.5 {
            let aspect = mw.resolution.x / max(mw.resolution.y, 1.0);
            let delta = pos - mw.pointer.xy;
            let scaled = vec2<f32>(delta.x * aspect, delta.y);
            let d = length(scaled);
            let radius = 0.16 + 0.08 * inter_strength;
            if d > 1e-4 && d < radius {
                let push = pow(1.0 - d / radius, 2.0) * (0.075 * inter_strength * p_parallax);
                let dir = scaled / d;
                pos = fract(pos + vec2<f32>(dir.x / max(aspect, 0.01), dir.y) * push);
            }
        }
    }

    var corners = array<vec2<f32>, 6>(
        vec2<f32>(-1.0, -1.0),
        vec2<f32>( 1.0, -1.0),
        vec2<f32>(-1.0,  1.0),
        vec2<f32>(-1.0,  1.0),
        vec2<f32>( 1.0, -1.0),
        vec2<f32>( 1.0,  1.0),
    );
    let corner = corners[vid % 6u];
    let screen_uv = pos + (corner * vec2<f32>(rad, rad) * mw.dpr) * mw.inv_resolution;
    let ndc = vec2<f32>(screen_uv.x * 2.0 - 1.0, 1.0 - screen_uv.y * 2.0);

    var out: VsOut;
    out.pos = vec4<f32>(ndc, 0.0, 1.0);
    out.local = corner;
    out.alpha = clamp(p_alpha * pulse * user_opacity * mw.opacity, 0.0, 1.0);
    out.color_t = select(0.15 + 0.2 * r4, 0.70 + 0.25 * r4, r3 > 0.62);
    out.plane_f = plane_f;
    return out;
}

@fragment
fn fs_main(in: VsOut) -> @location(0) vec4<f32> {
    let r2 = dot(in.local, in.local);
    if r2 > 1.0 {
        discard;
    }
    let depth_blur = s.v[1].x;
    let glow = clamp(s.v[1].z, 0.0, 1.5);
    let near_bokeh = depth_blur > 0.5 && in.plane_f > 1.5;

    let pal_rgb = mix(s.v[3].rgb, s.v[4].rgb, in.color_t);
    let core_tint = mix(pal_rgb, vec3<f32>(1.0, 0.99, 0.95), 0.8);

    let core_k = select(14.0, 5.5, near_bokeh);
    let hot = exp(-r2 * core_k);
    let halo = exp(-r2 * 3.2) * (0.35 + 0.42 * glow);
    let shape = clamp(hot * 0.95 + halo * 0.55, 0.0, 1.0);

    let glow_boost = select(1.0, 1.15, glow >= 0.35);
    let a = clamp(shape * in.alpha * glow_boost, 0.0, 1.0);
    if a <= 0.002 {
        discard;
    }
    let rgb = mix(pal_rgb, core_tint, clamp(hot * 0.82, 0.0, 0.92));
    return vec4<f32>(rgb * a, a);
}
