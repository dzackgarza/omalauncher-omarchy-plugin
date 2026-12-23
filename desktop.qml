import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  component Pane: PanelWindow {
    anchors { top: true; bottom: true }
    margins { left: 22; right: 22; top: 22; bottom: 22 }
    implicitWidth: (screen.width - 68) / 2
    exclusiveZone: 0
    color: app.ui.bg
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "widget-board"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  }

  Pane {
    anchors.left: true
    PageView {
      anchors.fill: parent
      app: app
    }
  }

  Pane {
    anchors.right: true
    App {
      id: app
      anchors.fill: parent
      pageFile: "market-face-simonschubert-control.owl"
      Component.onCompleted: app.open()
    }
  }
}
