import QtQuick
import qs.Commons
import qs.Ui

BarIndicator {
  id: root

  readonly property var notificationService: bar?.shell?.firstPartyServiceFor("cuore.notifications")
  readonly property bool dnd: notificationService ? notificationService.doNotDisturb : false

  // Switched on from Quick Settings (D187); `activeOnly: false` on the entry
  // in shell.json offers it on hover again.
  activeOnly: !(settings && settings.activeOnly === false)
  active: dnd
  activeText: "󰂛"
  inactiveText: "󰂛"
  activeTooltipText: "Allow Notifications"
  inactiveTooltipText: "Silence Notifications"

  onPressed: function() {
    if (root.notificationService) {
      root.notificationService.setDoNotDisturb(!root.notificationService.doNotDisturb)
    }
  }
}
