function batteryPercentage(device) {
  if (!device || !device.isPresent) return -1
  return Math.round(Number(device.percentage || 0) * 100)
}

// Read the battery's own state, not UPower.onBattery: a dock or charger that supplies less than
// the machine draws keeps onBattery false while the battery drains.
function isDischarging(device, dischargingState) {
  return !!(device && device.isPresent && device.state === dischargingState)
}

function shouldWarnLowBattery(device, dischargingState, threshold, alreadyNotified) {
  var level = batteryPercentage(device)
  if (level < 0) return { level: level, notify: false, notifiedLowBattery: false }

  var low = isDischarging(device, dischargingState) && level <= threshold
  return {
    level: level,
    notify: low && !alreadyNotified,
    notifiedLowBattery: low
  }
}

// What to show on screen when the charger is connected or removed, or
// null. Quiet while the service is starting: UPower settles its first value
// then, and that is not a cable being moved.
function powerSourceNotice(device, onBattery, msSinceStart) {
  var level = batteryPercentage(device)
  if (level < 0 || msSinceStart < 5000) return null
  return onBattery
    ? { icon: "󰁹", message: "On battery  " + level + "%" }
    : { icon: "󰂄", message: "Charging  " + level + "%" }
}

if (typeof module !== "undefined") {
  module.exports = {
    batteryPercentage: batteryPercentage,
    isDischarging: isDischarging,
    shouldWarnLowBattery: shouldWarnLowBattery,
    powerSourceNotice: powerSourceNotice
  }
}
