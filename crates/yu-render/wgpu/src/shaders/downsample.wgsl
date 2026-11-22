// Shrinks a target drawn at `scale` texture pixels per game pixel back to
// game size: each output pixel is the mean of its scale x scale block.

struct Params {
    scale: u32,
    _pad0: u32,
    _pad1: u32,
    _pad2: u32,
};

@group(0) @binding(0) var src: texture_2d<f32>;
@group(0) @binding(1) var<uniform> params: Params;

@vertex
fn vs(@builtin(vertex_index) index: u32) -> @builtin(position) vec4<f32> {
    var positions = array<vec2<f32>, 3>(
        vec2<f32>(-1.0, -1.0),
        vec2<f32>(3.0, -1.0),
        vec2<f32>(-1.0, 3.0),
    );
    return vec4<f32>(positions[index], 0.0, 1.0);
}

@fragment
fn fs(@builtin(position) position: vec4<f32>) -> @location(0) vec4<f32> {
    let s = i32(params.scale);
    let origin = vec2<i32>(position.xy) * s;
    var sum = vec4<f32>(0.0);
    for (var y = 0; y < s; y++) {
        for (var x = 0; x < s; x++) {
            sum += textureLoad(src, origin + vec2<i32>(x, y), 0);
        }
    }
    return sum / f32(s * s);
}
