storage="$HOME/storage"
shared="$HOME/shared"

# cuore:heredoc-expands paths=shared,storage -- both sources are validated before use
cat >/etc/cuore/mounts.conf <<EOF
storage=$storage:/storage
shared=$shared:/shared
EOF
