import Quickshell
import "owl" as Owl

Owl.OwlHost {
  id: host
  required property var app
  monoFamily: host.app.ui.font
  iconFamily: host.app.ui.font
  stateDir: host.app.stateDir
  launcherVersion: host.app.version

  function act(widget, name, args) {
    var a = args || []
    function s(i) { return a[i] === undefined || a[i] === null ? "" : String(a[i]) }
    switch (name) {
    case "terminal":
      return Quickshell.execDetached(["bash", "-c",
        "if command -v omarchy-launch-tui >/dev/null; then exec omarchy-launch-tui --app-id=org.omarchy.widgets bash -c \"$1; exec bash\"; " +
        "else exec xdg-terminal-exec bash -c \"$1; exec bash\"; fi", "terminal", s(0)])
    case "launcher":
      var route = { themes: "theme", drawer: "apps" }[s(0)]
      if (route) return Quickshell.execDetached(["bash", "-c", "command -v omarchy-menu >/dev/null && exec omarchy-menu summon \"$1\"", "launcher", route])
      return widget.report("launcher(\"" + s(0) + "\") opens a screen of the Android launcher's that the desktop has no counterpart for")
    }
    host.defaultAct(widget, name, a)
  }
}
