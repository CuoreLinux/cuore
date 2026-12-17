tmp=/tmp/cuore-generated
cat >"$tmp" <<EOF
command=$HOME/.local/share/cuore/bin/example
EOF
sudo install -m644 "${tmp}" /etc/cuore/example.conf
