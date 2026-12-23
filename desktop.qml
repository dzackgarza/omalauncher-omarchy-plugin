import QtQuick
import Quickshell
import Quickshell.Wayland
import "BoardLayout.js" as Layout

ShellRoot {
  component Pane: PanelWindow {
    readonly property int side: Math.round((screen.width / 2 - implicitWidth) / 2)
    anchors { top: true; bottom: true }
    margins { left: side; right: side; top: 22; bottom: 22 }
    implicitWidth: Math.floor(Layout.pageWidth(height - app.footerHeight, 6, 10))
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
