import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Quick Settings: the everyday switches in one panel (D186). Night Light, Do
// Not Disturb and Stay Awake are read from their shell services; the rest are
// files and devices the shell cannot see, so cuore-quick-settings-status
// reports them and the commands in Model.js flip them.
Panel {
  id: root
  moduleName: "cuore.quick-settings"
  ipcTarget: "cuore.quick-settings"

  readonly property var nightlightService: bar?.shell?.firstPartyServiceFor("cuore.nightlight")
  readonly property var notificationService: bar?.shell?.firstPartyServiceFor("cuore.notifications")
  readonly property var idleService: bar?.shell?.firstPartyServiceFor("cuore.idle")

  property var status: ({})
  // What a click just asked for, shown until the next status arrives.
  property var pending: ({})
  property int cursorIndex: 0

  readonly property var serviceStates: ({
    "night-light": nightlightService ? nightlightService.enabled === true : false,
    "do-not-disturb": notificationService ? notificationService.doNotDisturb === true : false,
    "stay-awake": idleService ? idleService.stayAwake === true : false
  })
  readonly property var rows: Model.rows(status, serviceStates, pending)

  function refresh() {
    if (!statusProc.running) statusProc.running = true
  }

  function flipService(id, checked) {
    if (id === "night-light" && nightlightService) nightlightService.setNightlight(!checked)
    else if (id === "do-not-disturb" && notificationService) notificationService.setDoNotDisturb(!checked)
    else if (id === "stay-awake" && idleService) idleService.setIdleEnabled(checked)
  }

  function flip(row) {
    if (!row) return
    if (row.service) {
      flipService(row.id, row.checked)
      return
    }
    if (actionProc.running || row.command.length === 0) return
    var next = Object.assign({}, pending)
    next[row.id] = !row.checked
    pending = next
    actionProc.command = row.command
    actionProc.running = true
  }

  function moveCursor(delta) {
    if (!cursorActive) {
      cursorActive = true
      return
    }
    cursorIndex = Model.clampIndex(cursorIndex + delta, rows.length)
  }

  onOpenedChanged: {
    if (!opened) return
    cursorActive = false
    cursorIndex = 0
    refresh()
  }

  Component.onCompleted: refresh()

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: statusProc
    command: ["cuore-quick-settings-status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.status = Model.parseStatus(text)
        root.pending = ({})
      }
    }
  }

  Process {
    id: actionProc
    onExited: root.refresh()
  }

  // Another way in (the menu, a key binding) may flip a switch while the panel
  // is open.
  Timer { interval: 3000; running: root.opened; repeat: true; onTriggered: root.refresh() }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰘮"
    tooltipText: "Quick Settings"
    onPressed: function(b) { root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(320))
    contentHeight: panel.fittedContentHeight(column.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      panel: root
      anchors.fill: parent
      onMoveRequested: function(dx, dy) { root.moveCursor(dy !== 0 ? dy : dx) }
      onActivateRequested: if (root.cursorActive) root.flip(root.rows[root.cursorIndex])
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(6)

        PanelSectionHeader {
          text: "QUICK SETTINGS"
          foreground: root.bar.foreground
          fontFamily: root.bar.fontFamily
        }

        Repeater {
          model: root.rows

          Toggle {
            required property var modelData
            required property int index
            width: column.width
            implicitHeight: Style.space(40)
            label: modelData.label
            checked: modelData.checked
            foreground: root.bar.foreground
            fontFamily: root.bar.fontFamily
            titleSize: Style.font.body
            hasCursor: root.cursorActive && root.cursorIndex === index
            onClicked: root.flip(modelData)
            onHovered: function(h) {
              root.pointerHover(h)
              if (h) {
                root.cursorActive = true
                root.cursorIndex = index
              }
            }
          }
        }
      }
    }
  }
}
