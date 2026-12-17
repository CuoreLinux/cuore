import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons

// Base item for plugin popup widgets. Many first-party plugins expose a bar
// button plus a popup from one QML entry point; this base owns the shared
// IPC-backed open/close lifecycle while implementations own button behavior,
// keyboard navigation, and content.
Item {
  id: root

  property QtObject bar: null
  property string moduleName: ""
  property var settings: ({})
  property string ipcTarget: ""
  property bool manageIpc: true
  property alias controller: panelController
  property bool popoutSwitching: false
  property bool popoutSwitchClosing: false

  readonly property bool opened: panelController.open

  // One highlight serves the keyboard cursor and the pointer. The pointer
  // places it on entering a control and takes it away again on leaving, so
  // nothing stays lit that the pointer has left; a cursor the keyboard placed
  // stays. Every hover site of a panel reports through pointerHover(), and
  // the panel's PanelKeyCatcher reports keys through keyCursorUsed().
  property bool cursorActive: false
  property bool pointerPlacedCursor: false
  property int pointerHoverCount: 0

  // Returns `over`, so a handler can write `if (root.pointerHover(hovered))`.
  function pointerHover(over) {
    if (over) {
      pointerHoverCount++
      pointerPlacedCursor = true
    } else {
      pointerHoverCount = Math.max(0, pointerHoverCount - 1)
      // Later, because moving from one control to the next reports the
      // leave and the enter in either order.
      Qt.callLater(dropPointerCursor)
    }
    return over
  }

  function dropPointerCursor() {
    if (pointerHoverCount > 0 || !pointerPlacedCursor) return
    pointerPlacedCursor = false
    cursorActive = false
  }

  function keyCursorUsed() { pointerPlacedCursor = false }

  onOpenedChanged: {
    pointerHoverCount = 0
    pointerPlacedCursor = false
  }
  readonly property color barForeground: bar ? bar.barForeground : Commons.Color.foreground

  function open() { panelController.show() }
  function close() { panelController.hide() }
  function closeForPopoutSwitch() {
    popoutSwitchClosing = true
    close()
    Qt.callLater(function() { popoutSwitchClosing = false })
  }
  function toggle() { opened ? close() : open() }
  function switchPanel(direction) {
    if (bar && typeof bar.switchPanelFrom === "function") return bar.switchPanelFrom(root, direction)
    return false
  }

  // Read a single value from this panel's inline shell.json entry, with a
  // fallback for missing/null values. Matches BarWidget.setting().
  function setting(name, fallback) {
    var value = settings ? settings[name] : undefined
    return value === undefined || value === null ? fallback : value
  }

  PanelController {
    id: panelController
  }

  IpcHandler {
    enabled: root.manageIpc && root.ipcTarget !== ""
    target: root.ipcTarget

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
  }

}
