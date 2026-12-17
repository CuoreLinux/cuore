mkdir -p ~/.config/cuore

cat >~/.config/cuore/agent.conf <<EOF
helper=$HOME/.local/share/cuore/bin/cuore-agent
EOF

cat >"$HOME/.local/bin/cuore-shim" <<EOF
exec "$CUORE_PATH/bin/cuore-agent" "$@"
EOF
