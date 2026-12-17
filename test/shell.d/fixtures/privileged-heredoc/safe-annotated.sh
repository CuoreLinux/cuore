servers="1.1.1.1 9.9.9.9"

# cuore:heredoc-expands paths=none -- $servers is a validated IP list, not a path
cat <<EOF | sudo tee /etc/cuore/dns.conf >/dev/null
servers=$servers
EOF

# cuore:heredoc-expands paths=storage -- validated by valid_path and symlink-checked before use
cat <<EOF | sudo tee /var/lib/cuore/mounts.conf >/dev/null
source=$storage:/storage
EOF
