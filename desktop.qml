import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  id: shell

  readonly property int gap: 22
  readonly property string page: "market-face-simonschubert-control.owl"
  readonly property var side: ["70-workstreams.owl", "usage-limits-rings.owl"]

  component Pane: PanelWindow {
    required property int slot
    anchors { left: true; top: true; bottom: true }
    margins { left: shell.gap + slot * (implicitWidth + shell.gap); top: shell.gap; bottom: shell.gap }
    implicitWidth: Math.floor((screen.width - 4 * shell.gap) / 3)
    exclusiveZone: 0
    color: main.ui.bg
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "widget-board"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  }

  Pane {
    slot: 0
    PageView {
      anchors.fill: parent
      app: main
      file: shell.page
    }
  }

  Pane {
    slot: 1
    App {
      id: main
      anchors.fill: parent
      shows: function(file) { return file !== shell.page && shell.side.indexOf(file) < 0 }
      Component.onCompleted: main.open()
    }
  }

  Pane {
    slot: 2
    App {
      id: second
      anchors.fill: parent
      ipcTarget: "widgets-side"
      layoutName: "board-side"
      shows: function(file) { return shell.side.indexOf(file) >= 0 }
      Component.onCompleted: second.open()
    }
  }
}
