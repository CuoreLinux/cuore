tmp=/tmp/cuore-generated
copy=$tmp
cat >"$tmp" <<EOF
command=$HOME/.local/share/cuore/bin/example
EOF
sudo install -m644 "$copy" /etc/cuore/example.conf
