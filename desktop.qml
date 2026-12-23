import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    anchors { left: true; top: true; bottom: true }
    margins { left: 22; top: 22; bottom: 22 }
    implicitWidth: 926
    exclusiveZone: 0
    color: app.ui.bg
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "widget-board"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    App {
      id: app
      anchors.fill: parent
      Component.onCompleted: app.open()
    }
  }
}
