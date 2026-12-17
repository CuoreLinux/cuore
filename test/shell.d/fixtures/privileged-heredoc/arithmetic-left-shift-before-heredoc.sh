mask=$((1 << bits))

cat >/etc/cuore/agent.conf <<EOF
helper=$HOME/.local/share/cuore/bin/cuore-agent
EOF
