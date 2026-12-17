tmp=$(mktemp)

cat >"$tmp" <<EOF
#!/bin/bash
exec "$HOME/.local/share/cuore/bin/cuore-agent" "$@"
EOF

sudo install -m 0755 "$tmp" /usr/local/bin/cuore-agent-shim
