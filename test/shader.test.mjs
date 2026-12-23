import test from "node:test"
import assert from "node:assert/strict"
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs"
import { spawnSync } from "node:child_process"
import { tmpdir } from "node:os"
import { join } from "node:path"

const source = readFileSync(new URL("../owl/OwlShader.js", import.meta.url), "utf8").replace(".pragma library", "")
const { translate, effect } = new Function(source + "; return { translate, effect }")()

const wave = `
  uniform half4 tint;
  uniform float speed, depth;
  float swell(float2 at) { return sin(at.x * depth + time * speed) * 0.5 + 0.5; }
  half4 main(float2 p) { return half4(tint.rgb * swell(p / size), 1.0); }
`

test("a translated shader compiles with qsb", () => {
  const dir = mkdtempSync(join(tmpdir(), "owl-shader-"))
  try {
    writeFileSync(join(dir, "wave.frag"), translate(wave).glsl)
    const env = { ...process.env, PATH: process.env.PATH + ":/usr/lib/qt6/bin" }
    const run = spawnSync("qsb", ["--glsl", "300 es,330", "-o", join(dir, "wave.qsb"), join(dir, "wave.frag")], { env, encoding: "utf8" })
    assert.equal(run.status, 0, run.stderr)
  } finally {
    rmSync(dir, { recursive: true })
  }
})

test("each declared uniform becomes a property of the effect", () => {
  const program = translate(wave)
  assert.deepEqual(program.uniforms.map(u => u.type + " " + u.name), ["vec2 size", "float time", "vec4 tint", "float speed", "float depth"])
  assert.match(effect(program.uniforms, "file:///wave.qsb"), /property vector4d u_tint/)
})

test("only a shader that reads time asks for frames", () => {
  assert.equal(translate(wave).animated, true)
  assert.equal(translate("half4 main(float2 p) { return half4(1.0); }").animated, false)
})

test("an image uniform and an array uniform are refused", () => {
  assert.throws(() => translate("uniform shader photo; half4 main(float2 p) { return photo.eval(p); }"), /uniform shader/)
  assert.throws(() => translate("uniform float3 lamps[8]; half4 main(float2 p) { return half4(1.0); }"), /lamps/)
})
