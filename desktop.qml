import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  id: shell

  readonly property int gap: 22
  readonly property string page: "market-face-simonschubert-control.owl"
  readonly property string calendar: "calendar.owl"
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
    Item {
      id: left
      anchors.fill: parent

      PageView {
        width: left.width
        height: agenda.y
        app: main
        file: shell.page
      }

      PageView {
        id: agenda
        x: 15
        width: left.width - 30
        height: Math.round(left.height * 0.48)
        anchors.bottom: left.bottom
        anchors.bottomMargin: 8
        stage: left
        app: main
        file: shell.calendar
      }
    }
  }

  Pane {
    slot: 1
    App {
      id: main
      anchors.fill: parent
      shows: function(file) { return file !== shell.page && file !== shell.calendar && shell.side.indexOf(file) < 0 }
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
