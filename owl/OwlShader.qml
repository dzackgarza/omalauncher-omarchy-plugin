import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import "OwlShader.js" as S

Rectangle {
  id: root

  property var node: null
  property var widget: null

  readonly property var p: root.node ? root.node.p : ({})
  readonly property string code: root.p.code ? String(root.p.code) : ""
  readonly property string cache: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/owl/shaders"
  property var program: null
  property var effect: null
  readonly property bool drawsTime: !!root.effect && !!root.program && root.program.animated
  property var countedIn: null

  color: root.effect ? "transparent" : root.p.fallback || (root.widget ? root.widget.ink("surface") : "transparent")

  onCodeChanged: root.build()
  onDrawsTimeChanged: root.countIn(root.drawsTime ? root.widget : null)
  onWidgetChanged: root.countIn(root.drawsTime ? root.widget : null)
  Component.onCompleted: root.build()
  Component.onDestruction: root.countIn(null)

  function countIn(now) {
    if (now === root.countedIn) return
    if (root.countedIn) root.countedIn.timeCanvases -= 1
    root.countedIn = now
    if (now) now.timeCanvases += 1
  }

  function fail(why) {
    if (root.widget) root.widget.report("Shader: " + why)
  }

  function drop() {
    if (root.effect) root.effect.destroy()
    root.effect = null
  }

  function build() {
    if (root.program && root.program.code === root.code) return
    root.drop()
    root.program = null
    if (!root.code) return
    try {
      var program = S.translate(root.code)
    } catch (e) {
      return root.fail(e.message)
    }
    program.code = root.code
    program.file = root.cache + "/" + Qt.md5(program.glsl) + ".qsb"
    root.program = program
    compiler.createObject(root, { program: program }).running = true
  }

  function show(program) {
    if (!root.program || root.program.file !== program.file) return
    root.drop()
    root.effect = Qt.createQmlObject(S.effect(program.uniforms, "file://" + program.file), root)
    root.pass()
  }

  function number(v) { return typeof v === "number" && isFinite(v) ? v : 0 }

  function value(type, v) {
    if (type === "float" || type === "int") return root.number(v)
    var n = [0, 0, 0, 0]
    if (Array.isArray(v)) n = n.map(function(zero, i) { return root.number(v[i]) })
    else if (v) {
      var c = Qt.color(String(v))
      n = [c.r, c.g, c.b, c.a]
    }
    return type === "vec2" ? Qt.vector2d(n[0], n[1]) : type === "vec3" ? Qt.vector3d(n[0], n[1], n[2]) : Qt.vector4d(n[0], n[1], n[2], n[3])
  }

  function pass() {
    if (!root.effect) return
    var given = root.p.uniforms || {}
    root.program.uniforms.forEach(function(u, i) {
      if (i > 1) root.effect["u_" + u.name] = root.value(u.type, given instanceof Map ? given.get(u.name) : given[u.name])
    })
    root.effect.u_size = Qt.vector2d(root.width * Screen.devicePixelRatio, root.height * Screen.devicePixelRatio)
    root.tick()
  }

  function tick() {
    if (root.effect && root.widget) root.effect.u_time = (Date.now() - root.widget.clockStart) / 1000
  }

  readonly property var deps: [root.node, root.width, root.height, root.widget ? root.widget.renders : 0]
  onDepsChanged: root.pass()
  Connections {
    target: root.widget
    enabled: root.drawsTime
    function onFrameChanged(): void { root.tick() }
  }

  Component {
    id: compiler
    Process {
      id: qsb
      required property var program
      command: ["sh", "-c", "[ -s \"$1\" ] && exit; mkdir -p \"${1%/*}\" && t=$(mktemp -d) && cat >\"$t/owl.frag\" && PATH=\"$PATH:/usr/lib/qt6/bin\" qsb --glsl '300 es,330' -o \"$t/owl.qsb\" \"$t/owl.frag\" >&2 && mv \"$t/owl.qsb\" \"$1\"; s=$?; rm -r \"$t\"; exit $s", "sh", qsb.program.file]
      stdinEnabled: true
      onStarted: {
        qsb.write(qsb.program.glsl)
        qsb.stdinEnabled = false
      }
      stderr: StdioCollector { id: said }
      onExited: (code) => {
        if (code === 0) root.show(qsb.program)
        else root.fail("qsb exited with " + code + ". " + said.text.trim().slice(0, 600))
        qsb.destroy()
      }
    }
  }
}
