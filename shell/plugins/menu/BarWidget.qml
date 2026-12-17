import QtQuick
import qs.Ui

BarWidget {
  id: root
  moduleName: "cuore.menu"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\ue900"
    fontFamily: "cuore"
    horizontalMargin: 7.5
    onPressed: function(button) {
      if (!root.bar) return
      if (button === Qt.RightButton) root.bar.run("xdg-terminal-exec")
      else root.bar.run("cuore-shell shell toggle cuore.menu '{\"menu\":\"root\"}'")
    }
  }
}
