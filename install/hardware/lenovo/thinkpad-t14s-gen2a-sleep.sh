# The ThinkPad T14s Gen 2a stalls about ten seconds on every wake unless its
# NVMe, network and USB controllers are kept out of D3cold (D80). It is a fix
# for a fault, so this laptop gets it by itself (D194) rather than as a tick
# someone can miss; Remove > Hardware takes it out. The rule is read at boot.
if cuore-hw-thinkpad-t14s-gen2a; then
  sudo install -Dm644 "$CUORE_PATH/default/hardware/thinkpad-t14s-gen2a/90-cuore-no-d3cold.rules" \
    /etc/udev/rules.d/90-cuore-no-d3cold.rules
fi
