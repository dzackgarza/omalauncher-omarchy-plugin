import QtQuick
import "owl" as Owl
import "owl/Owl.js" as OwlJs
import "BoardLayout.js" as Layout

Rectangle {
  id: root

  required property var app
  required property string file
  property Item stage: root
  property bool active: true
  readonly property int columns: 6
  readonly property real pitch: Layout.pitchFor(root.width, root.columns)
  readonly property real dp: root.pitch / Layout.PHONE_CELL

  function rootNode(tree) {
    if (!tree) return null
    return tree.children.length === 1 ? tree.children[0] : { kind: "Column", p: { gap: 0 }, h: {}, a: {}, c: tree.children }
  }

  color: widget.tree && widget.tree.background ? OwlJs.hex8(widget.tree.background) : widget.ink("background")

  WidgetHost {
    id: host
    app: root.app
  }

  Owl.OwlWidget {
    id: widget
    anchors.fill: parent
    anchors.margins: (widget.program ? widget.program.padding : 12) * root.dp
    path: root.app.dir + "/" + root.file
    host: host
    palette: root.app.palette
    active: root.active
    cols: root.columns
    rows: Math.floor(root.height / root.pitch)
    dp: root.dp
    screenWidth: card.cardWidth
    screenHeight: card.cardHeight
    onScreenRequested: card.widget = widget
    onScreenClosed: card.widget = null
  }

  TapHandler {
    enabled: !!(widget.tree && widget.tree.onTap)
    onTapped: (p) => widget.tree.onTap((p.position.x - widget.x) / root.dp, (p.position.y - widget.y) / root.dp)
  }

  Owl.OwlNode {
    anchors.fill: widget
    visible: !widget.error && !!widget.tree
    widget: widget
    node: root.rootNode(widget.tree)
  }

  Text {
    anchors.fill: widget
    visible: !!widget.error
    text: widget.error
    textFormat: Text.PlainText
    color: widget.ink("red")
    font.family: root.app.ui.font
    font.pixelSize: 10 * root.dp
    wrapMode: Text.Wrap
  }

  Rectangle {
    anchors.fill: parent
    visible: !widget.isFace
    color: "transparent"
    border.width: Math.max(1, 2 * root.dp)
    border.color: widget.ink("muted")
  }

  ScreenCard {
    id: card
    parent: root.stage
    anchors.fill: parent
    z: 1
    ui: root.app.ui
    dp: root.dp
    inset: Math.round(Layout.GAP * root.dp)
    node: card.widget ? root.rootNode(card.widget.screenTree) : null
  }
}
