DROP_IN=/etc/systemd/system/cuore-agent.service.d/override.conf

cat <<EOF | sudo tee "$DROP_IN" >/dev/null
[Service]
ExecStart=$CUORE_PATH/bin/cuore-agent
EOF
