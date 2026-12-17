if true; then
  cat <<-EOF | sudo tee /etc/cuore/indented.conf >/dev/null
	helper=$HOME/.local/share/cuore/bin/cuore-agent
	EOF
fi
