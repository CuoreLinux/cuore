# The camera stack for Intel IPU7 hardware was only on upstream's own package
# server, so Cuore doesn't install it (D109).
if grep -q "OVTI08F4" /sys/bus/acpi/devices/*/hid 2>/dev/null; then
  echo "This computer's built-in camera (Intel IPU7) isn't supported in Cuore yet."
fi
