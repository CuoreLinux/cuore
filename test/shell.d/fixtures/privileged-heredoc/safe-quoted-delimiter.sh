cat <<'EOF' | sudo tee /etc/udev/rules.d/99-cuore.rules >/dev/null
SUBSYSTEM=="power_supply", RUN+="/usr/bin/cuore-powerprofiles-set $HOME"
EOF

cat <<"XML" | sudo tee /etc/cuore/agent.xml >/dev/null
<config path="$HOME/.local/share/cuore" />
XML
