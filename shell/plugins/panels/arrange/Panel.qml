import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

// Arrange Screens: the connected screens as tiles on a map,
// dragged to where they stand on the desk. A dropped tile comes to rest
// against the nearest edge of another one, so screens always touch and never
// overlap. Apply hands the layout to cuore-hyprland-monitor-arrange, which
// moves the screens at once and writes monitors.lua.
//
// Standalone panel plugin: summoned from Setup > Monitors > Arrange Screens
// and from the Display panel in the bar.
Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property bool loading: false
  property bool applying: false
  property string error: ""

  // The layout as the system has it, and as the map shows it.
  property var original: []
  property var screens: []

  // The tile under the pointer's grip, and how far it has been dragged, in
  // layout pixels.
  property int dragIndex: -1
  property real dragX: 0
  property real dragY: 0

  readonly property int mapWidth: Style.space(560)
  readonly property int mapHeight: Style.space(320)
  readonly property var view: Model.fit(screens, mapWidth, mapHeight, 0.6)
  readonly property bool dirty: Model.changed(original, screens)
  readonly property color foreground: Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property string fontFamily: Style.font.family

  function open(payloadJson) {
    root.error = ""
    root.dragIndex = -1
    root.applying = false
    root.loading = true
    root.opened = true
    listProc.running = true
    // The window is instantiated hidden, so `focus: true` is evaluated before
    // the surface is mapped. Re-acquire after mapping.
    Qt.callLater(function() {
      if (root.opened) keyCatcher.forceActiveFocus()
    })
  }

  function close() {
    root.opened = false
    root.dragIndex = -1
    root.screens = []
    root.original = []
    root.error = ""
  }

  function dismiss() {
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "cuore.arrange")
    else close()
  }

  function drop() {
    if (root.dragIndex < 0 || root.dragIndex >= root.screens.length) return
    var tile = root.screens[root.dragIndex]
    var spot = Model.snap(root.screens, root.dragIndex, tile.x + root.dragX, tile.y + root.dragY)
    var index = root.dragIndex
    root.dragIndex = -1
    root.dragX = 0
    root.dragY = 0
    root.screens = Model.place(root.screens, index, spot.x, spot.y)
  }

  function apply() {
    if (root.applying || root.loading) return
    if (!root.dirty) { dismiss(); return }
    root.error = ""
    root.applying = true
    applyProc.command = ["cuore-hyprland-monitor-arrange"].concat(Model.commandArguments(root.screens))
    applyProc.running = true
  }

  Process {
    id: listProc
    command: ["cuore-hyprland-monitor-arrange"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var listed = Model.parseScreens(text)
        root.original = listed
        root.screens = Model.place(listed, -1, 0, 0)
      }
    }
    onExited: function(exitCode) {
      root.loading = false
      if (exitCode !== 0) root.error = "Could not read the connected screens"
    }
  }

  Process {
    id: applyProc
    stderr: StdioCollector {
      id: applyErrors
      waitForEnd: true
    }
    onExited: function(exitCode) {
      root.applying = false
      if (exitCode === 0) root.dismiss()
      else root.error = String(applyErrors.text || "").trim() || "Could not arrange the screens"
    }
  }

  PanelWindow {
    visible: root.opened
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "cuore-arrange"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
      anchors.fill: parent
      color: Qt.rgba(0, 0, 0, 0.55)

      MouseArea {
        anchors.fill: parent
        onClicked: root.dismiss()
      }
    }

    Item {
      id: keyCatcher
      anchors.fill: parent
      focus: true

      Keys.onEscapePressed: root.dismiss()
      Keys.onReturnPressed: root.apply()
      Keys.onEnterPressed: root.apply()

      Rectangle {
        id: card
        anchors.centerIn: parent
        width: content.implicitWidth + Style.space(48)
        height: content.implicitHeight + Style.space(48)
        radius: Style.cornerRadius
        color: Commons.Color.popups.background
        border.color: Commons.Color.popups.border
        border.width: Math.max(1, Style.space(2))
        // Narrow or heavily scaled outputs: shrink the card rather than clip it.
        scale: Math.min(1,
          (keyCatcher.width - Style.space(32)) / Math.max(1, width),
          (keyCatcher.height - Style.space(32)) / Math.max(1, height))

        // Swallow clicks so only the scrim outside the card dismisses.
        MouseArea { anchors.fill: parent; onClicked: {} }

        ColumnLayout {
          id: content
          anchors.centerIn: parent
          spacing: Style.space(14)

          Text {
            text: "ARRANGE SCREENS"
            color: root.foreground
            opacity: 0.6
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 2
            Layout.alignment: Qt.AlignHCenter
          }

          // The map.
          Rectangle {
            id: map
            Layout.preferredWidth: root.mapWidth
            Layout.preferredHeight: root.mapHeight
            radius: Style.cornerRadius
            color: Qt.rgba(root.foreground.r, root.foreground.g, root.foreground.b, 0.06)
            clip: true

            Text {
              anchors.centerIn: parent
              visible: root.loading || root.screens.length === 0
              textFormat: Text.PlainText
              text: root.loading ? "Looking for screens…" : "No screen found"
              color: root.foreground
              opacity: 0.6
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
            }

            Repeater {
              model: root.screens

              Rectangle {
                id: tile
                required property var modelData
                required property int index

                readonly property bool held: root.dragIndex === index
                readonly property real layoutX: modelData.x + (held ? root.dragX : 0)
                readonly property real layoutY: modelData.y + (held ? root.dragY : 0)

                x: Math.round(root.view.offsetX + layoutX * root.view.scale)
                y: Math.round(root.view.offsetY + layoutY * root.view.scale)
                width: Math.max(Style.space(24), Math.round(modelData.width * root.view.scale))
                height: Math.max(Style.space(16), Math.round(modelData.height * root.view.scale))
                z: held ? 2 : 1
                radius: Math.max(2, Style.space(6))
                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, held ? 0.45 : (grip.containsMouse ? 0.34 : 0.24))
                border.color: root.accent
                border.width: Math.max(1, Style.space(2))

                // A tile glides to where it comes to rest, but follows the
                // pointer without lag while it is held.
                Behavior on x { enabled: !tile.held; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on y { enabled: !tile.held; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                Column {
                  anchors.centerIn: parent
                  width: parent.width - Style.space(12)
                  spacing: Style.space(2)

                  Text {
                    // The name comes from the monitor itself: plain text only.
                    textFormat: Text.PlainText
                    text: Model.label(tile.modelData)
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.bodySmall
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: tile.modelData.name + "  ·  " + tile.modelData.width + " × " + tile.modelData.height
                    color: root.foreground
                    opacity: 0.65
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    elide: Text.ElideRight
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: tile.height > Style.space(44)
                  }
                }

                MouseArea {
                  id: grip
                  anchors.fill: parent
                  hoverEnabled: true
                  enabled: root.screens.length > 1 && !root.applying
                  cursorShape: tile.held ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                  property real pressX: 0
                  property real pressY: 0

                  onPressed: function(mouse) {
                    var at = grip.mapToItem(map, mouse.x, mouse.y)
                    pressX = at.x
                    pressY = at.y
                    root.dragX = 0
                    root.dragY = 0
                    root.dragIndex = tile.index
                  }
                  onPositionChanged: function(mouse) {
                    if (root.dragIndex !== tile.index) return
                    var at = grip.mapToItem(map, mouse.x, mouse.y)
                    root.dragX = (at.x - pressX) / root.view.scale
                    root.dragY = (at.y - pressY) / root.view.scale
                  }
                  onReleased: root.drop()
                  onCanceled: {
                    root.dragIndex = -1
                    root.dragX = 0
                    root.dragY = 0
                  }
                }
              }
            }
          }

          Text {
            textFormat: Text.PlainText
            text: root.screens.length > 1
              ? "Drag a screen to where it stands on your desk."
              : "Connect a second screen to arrange them."
            visible: !root.loading && root.error === ""
            color: root.foreground
            opacity: 0.6
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            Layout.alignment: Qt.AlignHCenter
          }

          Text {
            textFormat: Text.PlainText
            visible: root.error !== ""
            text: root.error
            color: Commons.Color.urgent
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.Wrap
            Layout.maximumWidth: root.mapWidth
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
          }

          RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Style.space(12)

            Button {
              text: "Cancel"
              bordered: true
              onClicked: root.dismiss()
            }

            Button {
              text: root.applying ? "Applying…" : "Apply"
              bordered: true
              active: root.dirty
              opacity: root.dirty ? 1 : 0.5
              onClicked: root.apply()
            }
          }
        }
      }
    }
  }
}
