.pragma library

var TYPES = { half: "float", short: "int", half2: "vec2", half3: "vec3", half4: "vec4", float2: "vec2", float3: "vec3", float4: "vec4",
  int2: "ivec2", int3: "ivec3", int4: "ivec4", bool2: "bvec2", bool3: "bvec3", bool4: "bvec4",
  half2x2: "mat2", half3x3: "mat3", half4x4: "mat4", float2x2: "mat2", float3x3: "mat3", float4x4: "mat4" }
var PROPERTIES = { float: "real", int: "int", vec2: "vector2d", vec3: "vector3d", vec4: "vector4d" }

function translate(agsl) {
  var uniforms = [{ type: "vec2", name: "size" }, { type: "float", name: "time" }]
  var source = String(agsl).replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, " ")
    .replace(/\b[a-z]+\d?(?:x\d)?\b/g, function(word) { return TYPES.hasOwnProperty(word) ? TYPES[word] : word })
  source = source.replace(/(?:layout\s*\(\s*color\s*\)\s*)?\buniform\s+(\w+)\s+([^;]+);/g, function(all, type, names) {
    if (!PROPERTIES.hasOwnProperty(type)) throw new Error("this shell can't pass a \"uniform " + type + "\" to a Shader")
    names.split(",").forEach(function(name) {
      if (!/^\s*\w+\s*$/.test(name)) throw new Error("this shell can't pass the uniform \"" + name.trim() + "\" to a Shader")
      uniforms.push({ type: type, name: name.trim() })
    })
    return ""
  })
  var body = source.replace(/\bvec4\s+main\s*\(/, "vec4 owl_main(")
  if (body === source) throw new Error("a Shader needs half4 main(float2 p)")
  return {
    uniforms: uniforms,
    animated: /\btime\b/.test(source),
    glsl: "#version 440\n"
      + "layout(location = 0) in vec2 qt_TexCoord0;\nlayout(location = 0) out vec4 fragColor;\n"
      + "layout(std140, binding = 0) uniform buf {\n  mat4 qt_Matrix;\n  float qt_Opacity;\n"
      + uniforms.map(function(u) { return "  " + u.type + " u_" + u.name + ";\n" }).join("") + "};\n"
      + "#define saturate(x) clamp(x, 0.0, 1.0)\n"
      + uniforms.map(function(u) { return u.type + " " + u.name + ";\n" }).join("")
      + body
      + "\nvoid main() {\n"
      + uniforms.map(function(u) { return "  " + u.name + " = u_" + u.name + ";\n" }).join("")
      + "  fragColor = owl_main(qt_TexCoord0 * u_size) * qt_Opacity;\n}\n"
  }
}

function effect(uniforms, url) {
  return "import QtQuick\nShaderEffect {\n  anchors.fill: parent\n"
    + uniforms.map(function(u) { return "  property " + PROPERTIES[u.type] + " u_" + u.name + "\n" }).join("")
    + "  fragmentShader: " + JSON.stringify(url) + "\n}\n"
}
